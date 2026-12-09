# SoundDeviceLab 1ms acquisition search, E01 and E02. Reuse instrumented drivers; no driver rebuild or boot/security changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$lab = (Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim()
if (-not (Test-Path "$lab\E01\SimpleAudioSample.sys") -or -not (Test-Path "$lab\E02\AudioCodec.sys")) { throw 'Instrumented packages not found' }
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run from administrator PowerShell' }
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if (-not $vs) { throw 'Visual C++ installation not found' }
$devcmd = Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
if (-not (Test-Path $devcmd)) { throw 'VsDevCmd not found' }
if ((Split-Path $lab -Leaf) -ne "E01_E02_1ms_20261210-035959") { throw "Expected installed 1ms experiment package pointer; no changes made" }
$run = Join-Path $lab ("PCM_1ms_Search_" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run | Out-Null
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
struct Submit{UINT32 first,count;LONGLONG t;};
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
struct Result{
    bool pass=false;uint64_t expected=0,matched=0,missing=0,bad=0,outside=0,seqgaps=0,malformed=0,lost=0,flagged=0,events=0;double initial=0,actualPeriod=0;UINT32 buffer=0;Stats block,interval,latency,jitter;double intervalMean=0,intervalSD=0;uint64_t gapOver2Periods=0;std::string reason;
};
static Result analyze(Capture& c,const std::vector<Submit>& subs,UINT32 count,uint32_t seed,uint64_t lost,const fs::path& csv,double nominalMs){
    Result r;r.expected=count;r.lost=lost;r.malformed=c.malformed;
    struct Span{Native* n;uint64_t first,last;};std::vector<Span> spans;std::vector<uint32_t> data;data.reserve(count+FS*2);
    uint64_t lastSeq=0;for(auto& kv:c.ev){auto& n=kv.second;
        if(lastSeq&&kv.first!=lastSeq+1)r.seqgaps+=kv.first-lastSeq-1;lastSeq=kv.first;
        if(n.h.flags)++r.flagged;
        uint32_t off=0;bool good=true;n.bytes.reserve(n.h.total);
        for(auto& ck:n.chunks){if(ck.first!=off){good=false;break;}n.bytes.insert(n.bytes.end(),ck.second.begin(),ck.second.end());off+=(uint32_t)ck.second.size();}
        if(!good||off!=n.h.total||off%ALIGN){++r.malformed;continue;}
        uint64_t first=data.size();for(size_t j=0;j<n.bytes.size();j+=4){uint32_t x;memcpy(&x,n.bytes.data()+j,4);data.push_back(x);}
        spans.push_back({&n,first,data.size()});
    }
    r.events=spans.size();
    // Exact start marker is a sequence of eight full stereo frames; no internal trimming.
    size_t start=data.size();for(size_t i=0;i+8<=data.size();++i){bool same=true;for(UINT32 j=0;j<8;++j)if(data[i+j]!=token(j,seed)){same=false;break;}if(same){start=i;break;}}
    size_t end=start;uint64_t available=0;
    if(start<data.size()){
        available=std::min<uint64_t>(count,data.size()-start);end=start+available;
        for(uint64_t j=0;j<available;++j){if(data[start+j]==token((UINT32)j,seed))++r.matched;else ++r.bad;}
        r.missing=count-available;
        for(size_t j=0;j<start;++j)if(data[j])++r.outside;
        for(size_t j=end;j<data.size();++j)if(data[j])++r.outside;
    }else{r.missing=count;}
    std::vector<double> blocks,intervals,latencies;LONGLONG prev=0;size_t si=0;bool first=true;uint64_t unmatchedTiming=0;
    std::ofstream f(csv);if(!f)throw std::runtime_error("cannot write event CSV");
    f<<"seq,qpc,native_frames,signal_frames,first_signal_frame,interval_ms,first_frame_submit_to_acquire_ms,flags\n"<<std::fixed<<std::setprecision(6);
    if(start<data.size())for(auto& s:spans){auto& n=*s.n;uint64_t a=std::max<uint64_t>(s.first,start),b=std::min<uint64_t>(s.last,end);if(a>=b)continue;
        UINT32 idx=(UINT32)(a-start);while(si<subs.size()&&uint64_t(subs[si].first)+subs[si].count<=idx)++si;
        double d=0,dt=0;bool valid=si<subs.size()&&subs[si].first<=idx&&n.h.qpc>=subs[si].t;
        if(valid){d=ms(n.h.qpc-subs[si].t);if(first){r.initial=d;first=false;}
            // Full matched-frame weighted T01, even if event crosses multiple submit packets.
            size_t k=si;uint64_t x=a-start,stop=b-start;
            while(x<stop&&k<subs.size()){
                auto& u=subs[k];if(x<u.first||n.h.qpc<u.t){++unmatchedTiming;break;}
                uint64_t next=std::min<uint64_t>(stop,uint64_t(u.first)+u.count);
                if(next<=x){++k;continue;}latencies.insert(latencies.end(),(size_t)(next-x),ms(n.h.qpc-u.t));x=next;++k;
            }
            if(x!=stop)++unmatchedTiming;
        }else ++unmatchedTiming;
        bool fullyInside=(a==s.first&&b==s.last);
        if(fullyInside){blocks.push_back(double(n.h.total/ALIGN));if(prev){dt=ms(n.h.qpc-prev);if(dt<=0)++unmatchedTiming;else intervals.push_back(dt);}prev=n.h.qpc;}
        f<<n.h.seq<<','<<n.h.qpc<<','<<n.h.total/ALIGN<<','<<b-a<<','<<idx<<','<<dt<<','<<d<<','<<n.h.flags<<'\n';
    }
    // Timing jitter is scheduling variation, not DAC clock jitter. Retain every interval.
    if(!intervals.empty()){
        double sum=0,ss=0;std::vector<double> absJitter;absJitter.reserve(intervals.size());
        for(double x:intervals){sum+=x;absJitter.push_back(std::abs(x-nominalMs));if(x>2*nominalMs)++r.gapOver2Periods;}
        r.intervalMean=sum/intervals.size();for(double x:intervals){double d=x-r.intervalMean;ss+=d*d;}
        r.intervalSD=std::sqrt(ss/intervals.size());r.jitter=stats(std::move(absJitter));
    }
    r.block=stats(std::move(blocks));r.interval=stats(std::move(intervals));r.latency=stats(std::move(latencies));
    r.pass=r.matched==count&&!r.bad&&!r.missing&&!r.outside&&!r.seqgaps&&!r.malformed&&!r.lost&&!r.flagged&&!unmatchedTiming&&r.block.min>0&&r.interval.min>0;
    if(!r.pass)r.reason="exactness/trace/continuity gate failed or no native event evidence";
    return r;
}
static WAVEFORMATEXTENSIBLE fmt(){WAVEFORMATEXTENSIBLE w{};w.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;w.Format.nChannels=2;w.Format.nSamplesPerSec=FS;w.Format.wBitsPerSample=16;w.Format.nBlockAlign=ALIGN;w.Format.nAvgBytesPerSec=FS*ALIGN;w.Format.cbSize=22;w.Samples.wValidBitsPerSample=16;w.dwChannelMask=3;w.SubFormat=PCM_GUID;return w;}
static ComPtr<IAudioClient> activate(IMMDevice* dev){ComPtr<IAudioClient> c;hr(dev->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient");return c;}
struct Opened{ComPtr<IAudioClient> c;UINT32 n;double period;};
static Opened open(IMMDevice* dev,REFERENCE_TIME requested){
    auto w=fmt();WAVEFORMATEX plain=w.Format;plain.wFormatTag=WAVE_FORMAT_PCM;plain.cbSize=0;
    auto c=activate(dev);WAVEFORMATEX* use=&w.Format;HRESULT h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);
    if(h!=S_OK){use=&plain;h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);if(h!=S_OK)throw std::runtime_error("48 kHz PCM16 stereo exclusive unsupported");}
    h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
    if(h==AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED){UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize alignment");requested=(REFERENCE_TIME)llround(10000000.0*n/FS);c=activate(dev);h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);}
    hr(h,"Initialize exclusive/event");UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize");if(!n||n>FS)throw std::runtime_error("unexpected buffer size");return {c,n,1000.0*n/FS};
}
static Result run(IMMDevice* dev,const GUID& guid,REFERENCE_TIME requested,UINT32 seconds,uint32_t seed,const fs::path& path){
    Result r;r.expected=uint64_t(FS)*seconds;try{
        auto o=open(dev,requested);r.buffer=o.n;r.actualPeriod=o.period;
        std::cout<<"  negotiated frames="<<o.n<<" nominal buffer ms="<<o.period<<std::endl;
        Handle e;e.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!e.h)win(GetLastError(),"CreateEvent");
        hr(o.c->SetEventHandle(e.h),"SetEventHandle");ComPtr<IAudioRenderClient> render;hr(o.c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf())),"GetService render");
        fs::path etl=path;etl+=L".etl";fs::path csv=path;csv+=L"_events.csv";
        Trace trace(guid,etl);std::vector<Submit> subs;const UINT32 total=FS*seconds;subs.reserve(total/o.n+3);UINT32 sent=0;
        auto packet=[&](bool tail){BYTE* p=nullptr;hr(render->GetBuffer(o.n,&p),"GetBuffer");UINT32 n=tail?0:std::min(o.n,total-sent);for(UINT32 j=0;j<n;++j){uint32_t v=token(sent+j,seed);memcpy(p+4ull*j,&v,4);}if(n<o.n)memset(p+4ull*n,0,4ull*(o.n-n));LONGLONG t=qpc();hr(render->ReleaseBuffer(o.n,0),"ReleaseBuffer");if(n)subs.push_back({sent,n,t});sent+=n;};
        auto wait=[&](){DWORD w=WaitForSingleObject(e.h,3000);if(w!=WAIT_OBJECT_0)throw std::runtime_error("render event timeout/failure");};
        bool started=false;DWORD task=0;HANDLE mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        try{packet(false);hr(o.c->Start(),"Start");started=true;UINT32 nextProgress=FS*10u;while(sent<total){wait();packet(false);if(seconds>=60&&sent>=nextProgress){std::cout<<"  PCM_SUBMITTED "<<sent/FS<<" / "<<seconds<<" seconds"<<std::endl;nextProgress+=FS*10u;}}for(int k=0;k<2;++k){wait();packet(true);}wait();hr(o.c->Stop(),"Stop");started=false;}
        catch(...){if(started)o.c->Stop();if(mm)AvRevertMmThreadCharacteristics(mm);throw;}
        if(mm)AvRevertMmThreadCharacteristics(mm);o.c->Reset();render.Reset();o.c.Reset();trace.stop();
        std::ofstream sf(fs::path(path.wstring()+L"_submissions.csv"));sf<<"seed,qpc_frequency,first_frame,frame_count,submit_qpc\n";for(const auto& sub:subs)sf<<seed<<','<<freq<<','<<sub.first<<','<<sub.count<<','<<sub.t<<'\n';sf.close();
        std::cout<<"  Submission finished; reading ETL and checking exact PCM..."<<std::endl;auto captured=readTrace(guid,etl);r=analyze(captured,subs,total,seed,trace.lost,csv,o.period);r.buffer=o.n;r.actualPeriod=o.period;
    }catch(const std::exception& e){r.reason=e.what();}
    return r;
}
static void row(std::ofstream& f,const char* id,const char* stage,int request,UINT32 seconds,const Result& r){
    f<<id<<','<<stage<<','<<request<<','<<seconds<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<r.buffer<<','<<r.actualPeriod<<','<<r.expected<<','<<r.matched<<','<<r.missing<<','<<r.bad<<','<<r.outside<<','<<r.seqgaps<<','<<r.malformed<<','<<r.lost<<','<<r.flagged<<','<<r.events<<','<<r.initial<<','<<r.block.min<<','<<r.block.p50<<','<<r.block.max<<','<<r.interval.min<<','<<r.interval.p50<<','<<r.interval.p95<<','<<r.interval.p99<<','<<r.interval.max<<','<<r.latency.min<<','<<r.latency.p50<<','<<r.latency.p95<<','<<r.latency.p99<<','<<r.latency.max<<','<<r.intervalMean<<','<<r.intervalSD<<','<<r.jitter.p95<<','<<r.jitter.p99<<','<<r.jitter.max<<','<<r.gapOver2Periods<<",\""<<r.reason<<"\"\n";f.flush();
    std::cout<<id<<' '<<stage<<" requested_100ns="<<request<<" status="<<(r.pass?"PASS":"HOLD_OR_FAIL")<<" expected="<<r.expected<<" matched="<<r.matched<<" native_min_frames="<<r.block.min<<" initial_ms="<<r.initial<<" T01_min_ms="<<r.latency.min<<" recurring_p50_ms="<<r.interval.p50<<" max_gap_ms="<<r.interval.max<<" jitter_p99_ms="<<r.jitter.p99<<" T01_p99_ms="<<r.latency.p99<<" gaps_over_2_periods="<<r.gapOver2Periods<<" trace_lost="<<r.lost<<" reason="<<r.reason<<std::endl;
}
static std::string utf8(const std::wstring& v){if(v.empty())return {};int n=WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0,nullptr,nullptr);if(n<=0)return {};std::string s(n,0);WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),s.data(),n,nullptr,nullptr);return s;}
static std::wstring lower(std::wstring v){for(auto& c:v)c=(wchar_t)towlower(c);return v;}
int wmain(int argc,wchar_t** argv){
    if(argc!=2){std::cerr<<"usage: SdLabTest.exe output_folder\n";return 2;}
    HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(com))return 2;
    int result=0;try{
        LARGE_INTEGER q;QueryPerformanceFrequency(&q);freq=q.QuadPart;fs::path dir=argv[1];fs::create_directories(dir);
        ComPtr<IMMDeviceEnumerator> en;hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"MMDeviceEnumerator");
        ComPtr<IMMDeviceCollection> coll;hr(en->EnumAudioEndpoints(eRender,DEVICE_STATEMASK_ALL,coll.GetAddressOf()),"enumerate render endpoints");UINT n=0;hr(coll->GetCount(&n),"GetCount");
        std::vector<ComPtr<IMMDevice>> devs[2];std::ofstream endpointFile(dir/L"Endpoints.txt");
        for(UINT i=0;i<n;++i){ComPtr<IMMDevice> d;hr(coll->Item(i,d.GetAddressOf()),"endpoint item");DWORD state=0;d->GetState(&state);ComPtr<IPropertyStore> props;PROPVARIANT v;PropVariantInit(&v);std::wstring name;
            if(SUCCEEDED(d->OpenPropertyStore(STGM_READ,props.GetAddressOf()))&&SUCCEEDED(props->GetValue(PKEY_Device_FriendlyName,&v))&&v.vt==VT_LPWSTR&&v.pwszVal)name=v.pwszVal;PropVariantClear(&v);
            LPWSTR pid=nullptr;d->GetId(&pid);std::wstring eid=pid?pid:L"";CoTaskMemFree(pid);
            endpointFile<<state<<" "<<utf8(name)<<" "<<utf8(eid)<<"\n";
            auto l=lower(name);if(state==DEVICE_STATE_ACTIVE){if(l.find(L"simple audio sample")!=std::wstring::npos)devs[0].push_back(d);if(l.find(L"audiocodec")!=std::wstring::npos)devs[1].push_back(d);}
        }
        std::ofstream report(dir/L"Results.csv");if(!report)throw std::runtime_error("cannot create results CSV");
        report<<"candidate,stage,requested_period_100ns,seconds,status,allocated_frames,allocated_buffer_ms,expected_frames,matched_frames,missing_tail_frames,wrong_position_frames,nonzero_outside_frames,sequence_gaps,malformed_events,trace_loss,flagged_events,native_events,initial_acquisition_ms,native_block_min_frames,native_block_p50_frames,native_block_max_frames,recurring_min_ms,recurring_p50_ms,recurring_p95_ms,recurring_p99_ms,recurring_max_ms,T01_min_ms,T01_p50_ms,T01_p95_ms,T01_p99_ms,T01_max_ms,recurring_mean_ms,recurring_sd_ms,abs_nominal_jitter_p95_ms,abs_nominal_jitter_p99_ms,abs_nominal_jitter_max_ms,gaps_over_2_nominal_periods,reason\n"<<std::fixed<<std::setprecision(6);
        for(int k=0;k<2;++k){const char* id=k?"E02":"E01";std::wstring wid=k?L"E02":L"E01";const GUID& g=k?G2:G1;
            if(devs[k].size()!=1){Result r;r.reason=devs[k].empty()?"no active matching render endpoint":"multiple matching active render endpoints";row(report,id,"endpoint",0,0,r);result=1;continue;}
            auto d=devs[k][0];REFERENCE_TIME def=0,mn=0;try{auto c=activate(d.Get());hr(c->GetDevicePeriod(&def,&mn),"GetDevicePeriod");}catch(const std::exception& e){Result r;r.reason=e.what();row(report,id,"device_period",0,0,r);result=1;continue;}
            std::cout<<id<<" default_period_100ns="<<def<<" reported_min_period_100ns="<<mn<<std::endl;
            // Scope: existing 1ms declaration, 48kHz PCM16 stereo exclusive. No new driver changes.
            auto period=[](int frames){return (REFERENCE_TIME)llround(10000000.0*frames/FS);};
            int lower=std::max(48,(int)std::ceil(double(mn)*FS/10000000.0));
            // Open only the minimum first. Enumerate other supported sizes only if its PCM test fails.
            std::vector<int> supported;std::ofstream caps(dir/(wid+L"_supported.csv"));
            caps<<"requested_frames,actual_frames,status\n";
            auto check=[&](int n){try{auto o=open(d.Get(),period(n));caps<<n<<','<<o.n<<','<<(o.n==(UINT32)n?"EXACT":"ALIGNED_OTHER")<<'\n';return o.n==(UINT32)n;}catch(const std::exception& e){caps<<n<<",0,OPEN_FAILED\n";if(std::string(e.what()).find("0x88890020")==std::string::npos){std::cout<<id<<" CAPABILITY_ERROR frames="<<n<<" "<<e.what()<<std::endl;throw;}return false;}};
            for(int n=lower;n<=144;++n){if(check(n)){supported.push_back(n);break;}}
            if(supported.empty()){std::cout<<id<<" NO_SUPPORTED_SIZE"<<std::endl;result=1;continue;}
            std::cout<<id<<" MIN_SUPPORTED_FRAMES="<<supported.front()<<std::endl;
            std::map<int,int> verdict;int serial=0;bool hold=false;
            // 1=PASS, 0=valid comparison failed, -1=measurement unavailable/invalid.
            auto probe=[&](int idx){int frames=supported[idx];auto old=verdict.find(idx);if(old!=verdict.end())return old->second;
                ++serial;bool pass=true;int v=1;
                for(int j=1;j<=3;++j){std::cout<<id<<" PROBE frames="<<frames<<" repetition="<<j<<"/3 (10s)"<<std::endl;
                    uint32_t seed=0xa5a5a5a5u^(uint32_t)(k*10000+serial*10+j)*0x01020305u;
                    auto r=run(d.Get(),g,period(frames),10,seed,dir/(wid+L"_f"+std::to_wstring(frames)+L"_r"+std::to_wstring(j)));
                    if(r.buffer!=(UINT32)frames){r.pass=false;r.reason+="; actual buffer differs from requested";}
                    row(report,id,"probe",(int)period(frames),10,r);
                    if(!r.events||r.lost||r.malformed||r.seqgaps||r.flagged||r.buffer!=(UINT32)frames||(!r.pass&&r.matched==r.expected)){v=-1;hold=true;break;}
                    if(!r.pass)pass=false;
                }
                if(v!=-1)v=pass?1:0;verdict[idx]=v;return v;
            };
            int lo=-1,hi=-1;int v=probe(0);
            if(v==1)hi=0;else if(v==0){lo=0;
                std::cout<<id<<" Minimum failed; checking supported settings without playback"<<std::endl;
                for(int n=supported.front()+1;n<=144;++n){if(check(n))supported.push_back(n);}
                std::cout<<id<<" CAPABILITY_DONE supported="<<supported.size()<<" max="<<supported.back()<<std::endl;
                // Try ASIO-sized ceiling first, not every intermediate setting.
                auto it=std::upper_bound(supported.begin(),supported.end(),67);
                int target=(int)(it-supported.begin())-1;
                if(target>lo){v=probe(target);if(v==1)hi=target;else if(v==0)lo=target;}
                if(!hold&&hi<0&&lo<(int)supported.size()-1){int top=(int)supported.size()-1;v=probe(top);if(v==1)hi=top;else if(v==0)lo=top;}
            }
            while(!hold&&hi>=0&&hi-lo>1){int mid=lo+(hi-lo)/2;v=probe(mid);if(v==1)hi=mid;else if(v==0)lo=mid;}
            if(hold||hi<0){std::cout<<id<<" SEARCH_HOLD_OR_NO_PASS (no 60s trial)"<<std::endl;result=1;continue;}
            int frames=supported[hi];std::cout<<id<<" FINAL_60S frames="<<frames<<" (binary search assumes monotonic pass/fail)"<<std::endl;
            auto f=run(d.Get(),g,period(frames),60,0x731df93bu^(uint32_t)(k*1000+frames),dir/(wid+L"_f"+std::to_wstring(frames)+L"_60s"));
            if(f.buffer!=(UINT32)frames){f.pass=false;f.reason+="; actual buffer differs from requested";}
            row(report,id,"final",(int)period(frames),60,f);
            std::cout<<id<<" SEARCH_RESULT frames="<<frames<<" lower_tested_fail="<<(lo<0?0:supported[lo])<<" untested_lower="<<([&](){int n=0;for(int i=0;i<hi;++i)if(!verdict.count(i))++n;return n;})()<<" final="<<(f.pass?"PASS":"HOLD_OR_FAIL")<<std::endl;
            if(!f.pass){
                int fallback=-1;
                if(f.events&&!f.lost&&!f.malformed&&!f.seqgaps&&!f.flagged&&f.buffer==(UINT32)frames&&f.matched!=f.expected){
                    for(const auto& kv:verdict)if(kv.first>hi&&kv.second==1){fallback=kv.first;break;}
                }
                if(fallback<0){result=1;std::cout<<id<<" FINAL_FAILED: no proven fallback; stop"<<std::endl;}
                else{int fb=supported[fallback];std::cout<<id<<" FALLBACK_60S frames="<<fb<<std::endl;
                    auto ff=run(d.Get(),g,period(fb),60,0x934da731u^(uint32_t)(k*1000+fb),dir/(wid+L"_f"+std::to_wstring(fb)+L"_fallback60s"));
                    if(ff.buffer!=(UINT32)fb){ff.pass=false;ff.reason+="; actual buffer differs from requested";}
                    row(report,id,"fallback_final",(int)period(fb),60,ff);
                    std::cout<<id<<" FALLBACK_RESULT frames="<<fb<<" final="<<(ff.pass?"PASS":"HOLD_OR_FAIL")<<std::endl;if(!ff.pass)result=1;
                }
            }
        }
        std::cout<<"RESULT_FOLDER="<<utf8(dir.wstring())<<std::endl;
    }catch(const std::exception& e){std::cerr<<"FATAL: "<<e.what()<<std::endl;result=2;}
    CoUninitialize();return result;
}

'@
[IO.File]::WriteAllText((Join-Path $run 'SdLabTest.cpp'), $source, (New-Object Text.UTF8Encoding($false)))
$batch = @"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE SdLabTest.cpp /Fe:SdLabTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
[IO.File]::WriteAllText((Join-Path $run 'build.cmd'), $batch, [Text.Encoding]::ASCII)
Push-Location $run
try {
    Write-Host "`n=== COMMON TEST TOOL BUILD ==="
    & $env:ComSpec /d /c build.cmd
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path '.\SdLabTest.exe')) { throw 'Common test tool build failed' }
    Write-Host "`n=== E01 DRIVER PARAMETER AND RELOAD ==="
    $devcon = "${env:ProgramFiles(x86)}\Windows Kits\10\Tools\10.0.28000.0\x64\devcon.exe"
    if (-not (Test-Path -LiteralPath $devcon)) { throw 'DevCon unavailable' }
    $instance = 'ROOT\MEDIA\0001'
    $device = Get-PnpDevice -InstanceId $instance -PresentOnly
    $ids = (Get-PnpDeviceProperty -InstanceId $instance -KeyName 'DEVPKEY_Device_HardwareIds').Data
    if ($ids -notcontains 'ROOT\SimpleAudioSample' -or $device.Status -ne 'OK') { throw 'E01 identity/status mismatch' }
    $reg = 'HKLM:\SYSTEM\CurrentControlSet\Services\SimpleAudioSample\Parameters'
    $serviceReg = Split-Path $reg -Parent
    if (-not (Test-Path -LiteralPath $serviceReg)) { throw 'E01 service registry not found' }
    $prop = 'DoNotCreateDataFiles'
    $hadKey = Test-Path -LiteralPath $reg
    $hadValue = $false; $oldValue = $null; $oldKind = $null
    if ($hadKey) {
        $key = Get-Item -LiteralPath $reg
        $hadValue = $key.GetValueNames() -contains $prop
        if ($hadValue) { $oldValue = $key.GetValue($prop); $oldKind = $key.GetValueKind($prop).ToString() }
        $key.Close()
    }
    if ($hadValue -and $oldKind -ne 'DWord') { throw 'Unexpected E01 parameter type; no changes made' }
    @{ RegistryPath=$reg; Name=$prop; HadKey=$hadKey; HadValue=$hadValue; OriginalValue=$oldValue; OriginalKind=$oldKind; Device=$instance } | ConvertTo-Json | Set-Content (Join-Path $run 'E01_ParameterBackup.json') -Encoding UTF8
    function Device-Command([string]$verb) {
        & $devcon $verb ('@' + $instance)
        if ($LASTEXITCODE -ne 0) { throw "E01 $verb failed or reboot required (exit=$LASTEXITCODE)" }
    }
    function Wait-Unloaded {
        for ($i=0; $i -lt 20; $i++) {
            $drv = Get-CimInstance Win32_SystemDriver -Filter "Name='SimpleAudioSample'"
            if ($null -eq $drv -or $drv.State -eq 'Stopped') { return }
            Start-Sleep -Milliseconds 250
        }
        throw 'E01 driver did not unload; cannot prove new setting was loaded. No automatic reboot.'
    }
    $parameterTouched=$false; $restartAttempted=$false
    try {
        $parameterTouched=$true
        if (-not $hadKey) { New-Item -Path $reg -Force | Out-Null }
        New-ItemProperty -LiteralPath $reg -Name $prop -Value 0 -PropertyType DWord -Force | Out-Null
        Write-Host 'E01 DoNotCreateDataFiles=0 (temporary original sample setting)'
        $restartAttempted=$true
        Device-Command 'disable'
        Wait-Unloaded
        Device-Command 'enable'
        Start-Sleep -Seconds 2
        Device-Command 'status'
        Write-Host "`n=== E01/E02 1MS ACQUISITION SEARCH ==="
        Write-Host 'Minimum open first; further open-only scan only on failure; 10s x 3 per tested size; one 60s final per candidate (one previously proven fallback only if valid final failure); 10s progress. No driver rebuild. If measurement is invalid, stop that candidate.'
        & .\SdLabTest.exe $run | Tee-Object -FilePath (Join-Path $run 'Console.txt')
        $code = $LASTEXITCODE
    } finally {
        if ($parameterTouched) {
            if ($hadValue) { New-ItemProperty -LiteralPath $reg -Name $prop -Value $oldValue -PropertyType DWord -Force | Out-Null }
            elseif (Test-Path -LiteralPath $reg) { Remove-ItemProperty -LiteralPath $reg -Name $prop -ErrorAction SilentlyContinue }
            if (-not $hadKey -and (Test-Path -LiteralPath $reg)) {
                $key = Get-Item -LiteralPath $reg
                $empty = $key.ValueCount -eq 0 -and $key.SubKeyCount -eq 0
                $key.Close()
                if ($empty) { Remove-Item -LiteralPath $reg }
            }
            Write-Host 'E01 registry parameter restored.'
        }
        if ($restartAttempted) {
            try {
                $state = Get-PnpDevice -InstanceId $instance -PresentOnly
                if ($state.Status -eq 'OK') { Device-Command 'disable'; Wait-Unloaded }
                Device-Command 'enable'
                Write-Host 'E01 device restarted with original parameter.'
            } catch {
                Write-Warning "E01 runtime restoration incomplete: $($_.Exception.Message). Registry backup: $run\E01_ParameterBackup.json"
                & $devcon enable ('@' + $instance)
            }
        }
    }
    Write-Host "`n=== RESULTS CSV ==="
    if (Test-Path '.\Results.csv') { Get-Content '.\Results.csv' }
    Write-Host "TEST_EXIT=$code"
    Write-Host "RESULT_FOLDER=$run"
    Write-Host 'Preserve raw ETL, submission CSV, native-event CSV, and parameter backup. Boot/security settings unchanged.'
} finally { Pop-Location }
