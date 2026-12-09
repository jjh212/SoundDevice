# Read-only E02 offline analysis. No playback, driver, registry, or boot changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$in = "$root\E01_E02_1ms_20261210-035959\PCM_E02_49_Tuned_20261210-042019"
if (-not (Test-Path -LiteralPath $in -PathType Container)) { throw "Existing result folder missing: $in" }
$run = Join-Path $in ('OfflineDiagnosis_' + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run | Out-Null
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if (-not $vs) { throw 'Visual C++ installation not found' }
$devcmd = Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
if (-not (Test-Path $devcmd)) { throw 'VsDevCmd not found' }
Write-Host "RESULT_FOLDER=$run"
$source = @'
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <initguid.h>
#include <functiondiscoverykeys_devpkey.h>
#include <wrl/client.h>
#include <mmreg.h>
#include <ks.h>
#include <ksmedia.h>
#include <evntrace.h>
#include <evntcons.h>
#include <avrt.h>
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include <stdexcept>
#include <cmath>
#include <cstdio>
#include <cwctype>
#include <atomic>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
using Microsoft::WRL::ComPtr;
namespace fs = std::filesystem;
constexpr UINT32 FS=48000, ALIGN=4;
const GUID G1={0xd5014711,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x01}};
const GUID G2={0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}};
const GUID PCM_GUID={1,0,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
static LONGLONG freq;
static LONGLONG qpc(){LARGE_INTEGER q; QueryPerformanceCounter(&q); return q.QuadPart;}
static double ms(LONGLONG t){return 1000.0*double(t)/double(freq);}
static void hr(HRESULT r,const char* op){if(FAILED(r)){char s[128];sprintf_s(s,"%s HRESULT=0x%08lX",op,(unsigned long)r);throw std::runtime_error(s);}}
static void win(ULONG r,const char* op){if(r!=ERROR_SUCCESS){char s[128];sprintf_s(s,"%s Win32=%lu",op,r);throw std::runtime_error(s);}}
struct Handle{HANDLE h=nullptr;~Handle(){if(h)CloseHandle(h);}};
struct Submit{UINT32 first,count;LONGLONG t,after,ready,getStart;};
struct Head{uint64_t seq;int64_t qpc;uint32_t total,offset,bytes,flags;};
static_assert(sizeof(Head)==32,"header layout");
struct Native{Head h{};std::map<uint32_t,std::vector<BYTE>> chunks;std::vector<BYTE> bytes;};
struct Capture{GUID guid{};std::map<uint64_t,Native> ev;uint64_t malformed=0;};
static Capture* cap=nullptr;
static VOID WINAPI callback(PEVENT_RECORD e){
    if(!cap||!IsEqualGUID(e->EventHeader.ProviderId,cap->guid)||e->EventHeader.EventDescriptor.Id!=1)return;
    try {
        if(e->UserDataLength<sizeof(Head)){++cap->malformed;return;}
        Head h;memcpy(&h,e->UserData,sizeof(h));
        if(!h.seq||!h.total||!h.bytes||h.total>16*1024*1024u||h.offset>h.total||h.bytes>h.total-h.offset||e->UserDataLength!=sizeof(Head)+h.bytes){++cap->malformed;return;}
        auto& n=cap->ev[h.seq];
        if(n.h.seq && (n.h.qpc!=h.qpc||n.h.total!=h.total||n.h.flags!=h.flags)){++cap->malformed;return;}
        n.h=h;
        auto p=static_cast<const BYTE*>(e->UserData)+sizeof(Head);
        if(!n.chunks.emplace(h.offset,std::vector<BYTE>(p,p+h.bytes)).second)++cap->malformed;
    }catch(...){++cap->malformed;}
}
struct Trace{
    std::vector<BYTE> store;EVENT_TRACE_PROPERTIES* p;TRACEHANDLE h=0;std::wstring name,file;uint64_t lost=0;
    Trace(const GUID& guid,const fs::path& path):store(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t)),name(L"SoundDeviceLab_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(qpc())),file(path.wstring()){
        p=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(store.data());
        if(name.size()>=256||file.size()>=1792)throw std::runtime_error("trace path too long");
        p->Wnode.BufferSize=(ULONG)store.size();p->Wnode.Flags=WNODE_FLAG_TRACED_GUID;p->Wnode.ClientContext=1;
        p->BufferSize=256;p->MinimumBuffers=32;p->MaximumBuffers=128;p->FlushTimer=1;p->LogFileMode=EVENT_TRACE_FILE_MODE_SEQUENTIAL;
        p->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
        memcpy(store.data()+p->LogFileNameOffset,file.c_str(),(file.size()+1)*sizeof(wchar_t));
        win(StartTraceW(&h,name.c_str(),p),"StartTrace");
        ULONG rc=EnableTraceEx2(h,&guid,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr);
        if(rc){stop();win(rc,"EnableTraceEx2");}
    }
    void stop(){if(h){ULONG r=ControlTraceW(h,name.c_str(),p,EVENT_TRACE_CONTROL_STOP);h=0;lost=uint64_t(p->EventsLost)+p->LogBuffersLost+p->RealTimeBuffersLost;if(r!=ERROR_SUCCESS)lost+=1;}}
    ~Trace(){stop();}
};
static Capture readTrace(const GUID& guid,const fs::path& file){
    Capture c;c.guid=guid;EVENT_TRACE_LOGFILEW l{};std::wstring path=file.wstring();l.LogFileName=path.data();l.ProcessTraceMode=PROCESS_TRACE_MODE_EVENT_RECORD;l.EventRecordCallback=callback;
    TRACEHANDLE t=OpenTraceW(&l);if(t==INVALID_PROCESSTRACE_HANDLE)win(GetLastError(),"OpenTrace");
    cap=&c;ULONG r=ProcessTrace(&t,1,nullptr,nullptr);cap=nullptr;CloseTrace(t);win(r,"ProcessTrace");return c;
}
struct Stats{double min=0,p50=0,p95=0,p99=0,max=0;};
static Stats stats(std::vector<double> v){if(v.empty())return {};std::sort(v.begin(),v.end());auto p=[&](double x){return v[(size_t)std::ceil(x*double(v.size()-1))];};return {v.front(),p(.5),p(.95),p(.99),v.back()};}
static uint32_t token(UINT32 i,uint32_t seed){return ((i+1u)*0x9e3779b1u)^seed;}

struct Report { uint64_t events=0, badEvents=0, wrong=0, stale=0, future=0, zero=0, mixed=0, before=0, during=0, after=0, priorShort=0, priorLong=0, beforeAll=0, duringAll=0, shortAll=0; };
static uint32_t decode(uint32_t v,uint32_t seed){return (v^seed)*0x0e8b2f51u-1u;}
static std::vector<Submit> loadSubs(const fs::path& path,uint32_t& seed,UINT32& total){
    std::ifstream f(path); if(!f)throw std::runtime_error("submission CSV missing");
    std::string l;std::getline(f,l); if(l!="seed,qpc_frequency,first_frame,frame_count,submit_qpc,release_return_qpc,event_wake_qpc,getbuffer_begin_qpc")throw std::runtime_error("unexpected CSV header");
    std::vector<Submit> a; total=0; while(std::getline(f,l)){
        if(l.empty())continue; unsigned long sd=0,first=0,n=0;long long fr=0,t=0,after=0,ready=0,beg=0;
        if(sscanf_s(l.c_str(),"%lu,%lld,%lu,%lu,%lld,%lld,%lld,%lld",&sd,&fr,&first,&n,&t,&after,&ready,&beg)!=8)throw std::runtime_error("malformed submission CSV");
        if(a.empty()){seed=sd;freq=fr;} if(sd!=seed||fr!=freq||freq<=0||first!=total||!n||t<=0||after<t)throw std::runtime_error("inconsistent submission CSV");
        a.push_back({(UINT32)first,(UINT32)n,t,after,ready,beg});total+=n;
    }if(a.empty()||total!=480000)throw std::runtime_error("expected complete 10-second synthetic input");return a;
}
static Report diagnose(const fs::path& etl,const fs::path& out){
    uint32_t seed=0;UINT32 total=0;auto stem=etl.stem().wstring();auto subs=loadSubs(etl.parent_path()/(stem+L"_submissions.csv"),seed,total);
    auto c=readTrace(G2,etl); if(c.malformed||c.ev.empty())throw std::runtime_error("malformed or missing native trace");
    struct Span{uint64_t seq;LONGLONG qpc;size_t first,last;};std::vector<Span> spans;std::vector<uint32_t> data;uint64_t last=0;
    for(auto& kv:c.ev){auto& n=kv.second;if((last&&kv.first!=last+1)||n.h.flags)throw std::runtime_error("sequence gap or flagged event");last=kv.first;uint32_t off=0;size_t first=data.size();
        for(auto& ck:n.chunks){if(ck.first!=off||ck.second.size()%4)throw std::runtime_error("invalid native chunk");for(size_t j=0;j<ck.second.size();j+=4){uint32_t v;memcpy(&v,ck.second.data()+j,4);data.push_back(v);}off+=(uint32_t)ck.second.size();}
        if(off!=n.h.total||off/4!=49)throw std::runtime_error("unexpected native size");spans.push_back({kv.first,n.h.qpc,first,data.size()});}
    size_t start=data.size();for(size_t i=0;i+8<=data.size();++i){bool match=true;for(UINT32 j=0;j<8;++j)if(data[i+j]!=token(j,seed)){match=false;break;}if(match){start=i;break;}}
    if(start==data.size()||data.size()-start<total)throw std::runtime_error("missing complete signal span");
    std::ofstream f(out/(stem+L"_packet_diagnosis.csv"));if(!f)throw std::runtime_error("output open failed");
    f<<"seq,expected_first,frames,wrong_frames,kind,decoded_first,delta_frames,acquire_qpc,expected_submit_before_qpc,expected_submit_after_qpc,acquire_minus_submit_before_ms,acquire_minus_submit_after_ms,prior_native_interval_ms,prior_submit_interval_ms,observed_packet_submit_before_ms,observed_packet_submit_after_ms\n"<<std::fixed<<std::setprecision(6);
    Report r;size_t si=0;LONGLONG prev=0;const double period=49.0/48.0;
    for(auto& s:spans){auto a=std::max(s.first,start),b=std::min(s.last,start+total);if(a>=b)continue;
        UINT32 idx=(UINT32)(a-start),n=(UINT32)(b-a);while(si+1<subs.size()&&subs[si].first+subs[si].count<=idx)++si;
        auto& u=subs[si];if(idx<u.first||idx>=u.first+u.count)throw std::runtime_error("submit matching failed");
        uint64_t wrong=0;bool zero=true,contig=true;uint32_t first=decode(data[a],seed);for(UINT32 j=0;j<n;++j){auto v=data[a+j];if(v!=token(idx+j,seed))++wrong;if(v)zero=false;if(decode(v,seed)!=first+j)contig=false;}
        double dt=prev?ms(s.qpc-prev):0;prev=s.qpc;double before=ms(s.qpc-u.t),after=ms(s.qpc-u.after);++r.events;
        if(before<0)++r.beforeAll;else if(after<0)++r.duringAll;if(dt>0&&dt<period*.25)++r.shortAll;
        if(!wrong)continue;++r.badEvents;r.wrong+=wrong;
        std::string kind="mixed";int64_t delta=0;bool decoded=contig&&first<total&&uint64_t(first)+n<=total;
        if(zero){kind="zero";++r.zero;}else if(decoded){delta=int64_t(first)-idx;if(delta<0){kind="stale";++r.stale;}else if(delta>0){kind="future";++r.future;}else{kind="mixed";++r.mixed;}}else ++r.mixed;
        if(before<0)++r.before;else if(after<0)++r.during;else ++r.after;if(dt>0&&dt<period*.25)++r.priorShort;if(dt>period*1.5)++r.priorLong;
        f<<s.seq<<','<<idx<<','<<n<<','<<wrong<<','<<kind<<',';if(decoded)f<<first<<','<<delta;else f<<',';
        f<<','<<s.qpc<<','<<u.t<<','<<u.after<<','<<before<<','<<after<<','<<dt<<','<<(si?ms(u.t-subs[si-1].t):0)<<',';
        if(decoded){auto it=std::upper_bound(subs.begin(),subs.end(),first,[](UINT32 x,const Submit& z){return x<z.first;});if(it!=subs.begin()){--it;f<<ms(s.qpc-it->t)<<','<<ms(s.qpc-it->after);}else f<<',';}else f<<',';f<<'\n';
    }
    std::cout<<" events="<<r.events<<" wrong_frames="<<r.wrong<<" wrong_events="<<r.badEvents<<" stale="<<r.stale<<" future="<<r.future<<" zero="<<r.zero<<" mixed="<<r.mixed<<" wrong_before_submit="<<r.before<<" wrong_during_submit="<<r.during<<" wrong_after_submit="<<r.after<<" wrong_after_short_interval="<<r.priorShort<<" wrong_after_long_interval="<<r.priorLong<<" all_before="<<r.beforeAll<<" all_during="<<r.duringAll<<" all_short="<<r.shortAll<<std::endl;return r;
}
int wmain(int argc,wchar_t** argv){if(argc!=3)return 2;try{fs::path in=argv[1],out=argv[2];fs::create_directories(out);std::vector<fs::path> files;for(auto& e:fs::directory_iterator(in))if(e.is_regular_file()&&e.path().extension()==L".etl"&&e.path().filename().wstring().find(L"E02_49_")==0)files.push_back(e.path());std::sort(files.begin(),files.end());if(files.size()!=6)throw std::runtime_error("expected six existing 49-frame ETL traces");
    std::ofstream f(out/L"DiagnosisSummary.csv");if(!f)throw std::runtime_error("summary output failed");f<<"trial,events,wrong_frames,wrong_events,stale,future,zero,mixed,wrong_before_submit,wrong_during_submit,wrong_after_submit,wrong_after_short_interval,wrong_after_long_interval,all_before,all_during,all_short\n";
    for(auto& p:files){std::wcout<<L"TRACE "<<p.filename().wstring()<<std::flush;auto r=diagnose(p,out);f<<p.stem().string()<<','<<r.events<<','<<r.wrong<<','<<r.badEvents<<','<<r.stale<<','<<r.future<<','<<r.zero<<','<<r.mixed<<','<<r.before<<','<<r.during<<','<<r.after<<','<<r.priorShort<<','<<r.priorLong<<','<<r.beforeAll<<','<<r.duringAll<<','<<r.shortAll<<'\n';f.flush();}return 0;
}catch(const std::exception& e){std::cerr<<"HOLD: "<<e.what()<<std::endl;return 2;}}

'@
[IO.File]::WriteAllText((Join-Path $run 'AnalyzeE02.cpp'), $source, (New-Object Text.UTF8Encoding($false)))
$batch = @"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE AnalyzeE02.cpp /Fe:AnalyzeE02.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
[IO.File]::WriteAllText((Join-Path $run 'build.cmd'), $batch, [Text.Encoding]::ASCII)
Push-Location $run
try {
    Write-Host '=== OFFLINE ANALYZER BUILD ==='
    & $env:ComSpec /d /c build.cmd
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path '.\AnalyzeE02.exe')) { throw 'Analyzer build failed; no driver change' }
    Write-Host '=== EXISTING ETL AND SUBMISSION CSV ONLY ==='
    & .\AnalyzeE02.exe $in $run | Tee-Object -FilePath (Join-Path $run 'Console.txt')
    $code = $LASTEXITCODE
    Write-Host "DIAG_EXIT=$code"
    if (Test-Path '.\DiagnosisSummary.csv') { Get-Content '.\DiagnosisSummary.csv' }
    Write-Host "RESULT_FOLDER=$run"
    Write-Host 'No PCM replay, no driver or system changes. Retain packet diagnosis CSVs.'
} finally { Pop-Location }
