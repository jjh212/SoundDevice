# SoundDeviceLab E02 49-frame sender scheduling experiment. Reuse existing instrumented driver. No system setting changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$lab = (Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim()
if (-not (Test-Path "$lab\E02\AudioCodec.sys")) { throw 'Instrumented packages not found' }
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run from administrator PowerShell' }
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if (-not $vs) { throw 'Visual C++ installation not found' }
$devcmd = Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
if (-not (Test-Path $devcmd)) { throw 'VsDevCmd not found' }
if ((Split-Path $lab -Leaf) -ne "E01_E02_1ms_20261210-035959") { throw "Expected installed 1ms experiment package pointer; no changes made" }
$run = Join-Path $lab ("PCM_E02_49_Tuned_" + (Get-Date -Format yyyyMMdd-HHmmss))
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
// Scheduling changes are scoped to this sender thread only.
struct Scheduling {
    HANDLE mm=nullptr; DWORD_PTR oldMask=0;
    ~Scheduling(){if(mm)AvRevertMmThreadCharacteristics(mm);if(oldMask)SetThreadAffinityMask(GetCurrentThread(),oldMask);}
    void enter(bool pin){
        if(pin){
            if(GetActiveProcessorGroupCount()!=1)throw std::runtime_error("affinity test requires single processor group");
            DWORD_PTR allowed=0,system=0;
            if(!GetProcessAffinityMask(GetCurrentProcess(),&allowed,&system))throw std::runtime_error("GetProcessAffinityMask failed");
            DWORD_PTR chosen=0; int cpu=-1;
            for(int i=(int)(sizeof(DWORD_PTR)*8)-1;i>=1;--i){DWORD_PTR bit=(DWORD_PTR(1)<<i);if(allowed&bit){chosen=bit;cpu=i;break;}}
            if(!chosen)throw std::runtime_error("no permitted nonzero logical CPU");
            oldMask=SetThreadAffinityMask(GetCurrentThread(),chosen);
            if(!oldMask)throw std::runtime_error("SetThreadAffinityMask failed");
            std::cout<<"  AFFINITY_LOGICAL_CPU="<<cpu<<" (not an isolated core)"<<std::endl;
        }else std::cout<<"  AFFINITY=unchanged"<<std::endl;
        DWORD task=0;mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        if(!mm)throw std::runtime_error("MMCSS Pro Audio registration failed: "+std::to_string(GetLastError()));
        if(!AvSetMmThreadPriority(mm,AVRT_PRIORITY_CRITICAL))throw std::runtime_error("MMCSS Critical priority failed: "+std::to_string(GetLastError()));
    }
};
struct Progress {
    std::atomic<UINT32> submitted{0}; std::mutex m; std::condition_variable cv; bool done=false; std::thread worker;
    explicit Progress(UINT32 seconds){if(seconds>=60)worker=std::thread([this,seconds](){
        std::unique_lock<std::mutex> lk(m);
        while(!cv.wait_for(lk,std::chrono::seconds(10),[this]{return done;})){
            auto n=submitted.load(std::memory_order_relaxed);lk.unlock();
            std::cout<<"  PCM_SUBMITTED "<<double(n)/FS<<" / "<<seconds<<" seconds"<<std::endl;lk.lock();
        }
    });}
    ~Progress(){ {std::lock_guard<std::mutex> lk(m);done=true;}cv.notify_one();if(worker.joinable())worker.join(); }
};
static void senderStats(const std::vector<Submit>& subs,double nominal,const fs::path& path){
    std::vector<double> intervals,jit,wake,release,fill;
    // Exclude the first prefill-to-running interval from steady-state cadence.
    for(size_t i=0;i<subs.size();++i){auto& u=subs[i];
        if(i>=2){double x=ms(u.t-subs[i-1].t);intervals.push_back(x);jit.push_back(std::abs(x-nominal));}
        if(u.ready){wake.push_back(ms(u.t-u.ready));fill.push_back(ms(u.t-u.getStart));}
        release.push_back(ms(u.after-u.t));
    }
    std::ofstream f(fs::path(path.wstring()+L"_sender_stats.csv"));if(!f)throw std::runtime_error("cannot write sender stats");
    f<<"metric,count,min_ms,p50_ms,p95_ms,p99_ms,max_ms\n"<<std::fixed<<std::setprecision(6);
    auto emit=[&](const char* name,const std::vector<double>& data){auto t=stats(data);f<<name<<','<<data.size()<<','<<t.min<<','<<t.p50<<','<<t.p95<<','<<t.p99<<','<<t.max<<'\n';return t;};
    auto i=emit("submit_interval",intervals),j=emit("submit_abs_nominal_jitter",jit),w=emit("wake_to_submit",wake),r=emit("release_buffer_duration",release);emit("getbuffer_and_fill",fill);
    std::cout<<"  SENDER_TIMING interval_p50_ms="<<i.p50<<" jitter_p99_ms="<<j.p99<<" jitter_max_ms="<<j.max<<" wake_to_submit_p99_ms="<<w.p99<<" release_p99_ms="<<r.p99<<std::endl;
}
static Result run(IMMDevice* dev,const GUID& guid,REFERENCE_TIME requested,UINT32 seconds,uint32_t seed,const fs::path& path,bool pin){
    Result r;r.expected=uint64_t(FS)*seconds;try{
        auto o=open(dev,requested);r.buffer=o.n;r.actualPeriod=o.period;
        std::cout<<"  negotiated frames="<<o.n<<" nominal buffer ms="<<o.period<<std::endl;
        Handle e;e.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!e.h)win(GetLastError(),"CreateEvent");
        hr(o.c->SetEventHandle(e.h),"SetEventHandle");ComPtr<IAudioRenderClient> render;hr(o.c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf())),"GetService render");
        const UINT32 total=FS*seconds;
        std::vector<uint32_t> pcm(total);for(UINT32 i=0;i<total;++i)pcm[i]=token(i,seed);
        // Allocate and touch all submission storage before streaming.
        std::vector<Submit> subs((total+o.n-1)/o.n);size_t used=0;UINT32 sent=0;
        fs::path etl=path;etl+=L".etl";fs::path csv=path;csv+=L"_events.csv";
        Trace trace(guid,etl);
        auto packet=[&](bool tail,LONGLONG ready){LONGLONG begin=qpc();BYTE* p=nullptr;hr(render->GetBuffer(o.n,&p),"GetBuffer");UINT32 n=tail?0:std::min(o.n,total-sent);
            if(n)memcpy(p,pcm.data()+sent,size_t(n)*ALIGN);if(n<o.n)memset(p+size_t(n)*ALIGN,0,size_t(o.n-n)*ALIGN);
            LONGLONG t=qpc();hr(render->ReleaseBuffer(o.n,0),"ReleaseBuffer");LONGLONG after=qpc();
            if(n)subs[used++]={sent,n,t,after,ready,begin};sent+=n;
        };
        auto wait=[&](){DWORD w=WaitForSingleObject(e.h,3000);LONGLONG ready=qpc();if(w!=WAIT_OBJECT_0)throw std::runtime_error("render event timeout/failure");return ready;};
        bool started=false;
        {
            Progress progress(seconds);Scheduling scheduling;
            std::cout<<"  MMCSS=Pro Audio / Critical (required; failure aborts)"<<std::endl;
            scheduling.enter(pin);
            try{
                packet(false,0);hr(o.c->Start(),"Start");started=true;
                while(sent<total){auto ready=wait();packet(false,ready);if(seconds>=60)progress.submitted.store(sent,std::memory_order_relaxed);}
                for(int k=0;k<2;++k){auto ready=wait();packet(true,ready);}wait();hr(o.c->Stop(),"Stop");started=false;
            }catch(...){if(started)o.c->Stop();throw;}
        }
        if(seconds>=60)std::cout<<"  PCM_SUBMITTED "<<double(sent)/FS<<" / "<<seconds<<" seconds (complete)"<<std::endl;
        o.c->Reset();render.Reset();o.c.Reset();trace.stop();subs.resize(used);
        std::ofstream sf(fs::path(path.wstring()+L"_submissions.csv"));if(!sf)throw std::runtime_error("cannot write submission CSV");
        sf<<"seed,qpc_frequency,first_frame,frame_count,submit_qpc,release_return_qpc,event_wake_qpc,getbuffer_begin_qpc\n";for(const auto& sub:subs)sf<<seed<<','<<freq<<','<<sub.first<<','<<sub.count<<','<<sub.t<<','<<sub.after<<','<<sub.ready<<','<<sub.getStart<<'\n';sf.close();
        senderStats(subs,o.period,path);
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
        const char* id="E02";const GUID& g=G2;const int frames=49;const REFERENCE_TIME period=(REFERENCE_TIME)llround(10000000.0*frames/FS);
        if(devs[1].size()!=1)throw std::runtime_error("E02 requires exactly one active matching render endpoint");
        auto d=devs[1][0];{auto c=activate(d.Get());REFERENCE_TIME def=0,mn=0;hr(c->GetDevicePeriod(&def,&mn),"GetDevicePeriod");std::cout<<"E02 reported_min_period_100ns="<<mn<<std::endl;}
        {auto o=open(d.Get(),period);if(o.n!=frames)throw std::runtime_error("49 frame exact negotiation failed");}
        bool success=false,hold=false;
        auto valid=[&](const Result& r){return r.buffer==frames&&r.events&&!r.lost&&!r.malformed&&!r.seqgaps&&!r.flagged&&(r.pass||(r.matched>0&&r.matched!=r.expected&&r.reason=="exactness/trace/continuity gate failed or no native event evidence"));};
        for(int profile=0;profile<2&&!success&&!hold;++profile){
            bool pin=profile==1;std::string label=pin?"affinity":"tuned";std::wstring wlabel=pin?L"affinity":L"tuned";bool all=true;
            std::cout<<"E02 PROFILE="<<label<<" frames=49"<<std::endl;
            for(int j=1;j<=3;++j){
                std::cout<<"E02 "<<label<<" PROBE "<<j<<"/3 (10s)"<<std::endl;
                // identical stimulus seeds across scheduling profiles
                uint32_t seed=0xa5a5a5a5u^(uint32_t)(j+10010)*0x01020305u;
                auto r=run(d.Get(),g,period,10,seed,dir/(L"E02_49_"+wlabel+L"_r"+std::to_wstring(j)),pin);
                if(r.buffer!=frames){r.pass=false;r.reason+="; unexpected buffer";}
                row(report,id,(label+"_probe").c_str(),(int)period,10,r);
                if(!valid(r)){hold=true;all=false;break;}if(!r.pass)all=false;
            }
            if(hold)break;
            if(!all){std::cout<<"E02 "<<label<<" PROBES_FAILED; no 60s trial for this profile"<<std::endl;continue;}
            std::cout<<"E02 "<<label<<" FINAL_60S"<<std::endl;
            auto f=run(d.Get(),g,period,60,0x731df93bu^1049u,dir/(L"E02_49_"+wlabel+L"_60s"),pin);
            if(f.buffer!=frames){f.pass=false;f.reason+="; unexpected buffer";}
            row(report,id,(label+"_final").c_str(),(int)period,60,f);
            if(!valid(f)){hold=true;break;}success=f.pass;
        }
        std::cout<<"E02_49_RESULT="<<(success?"PASS":hold?"HOLD":"FAIL")<<"; previous 67-frame result preserved; no further frame search"<<std::endl;
        if(!success)result=1;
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
    Write-Host "`n=== E02 49-FRAME SENDER TUNING ==="
    Write-Host '10s x 3; 60s only after all three pass. If valid PCM mismatch, one additional logical CPU affinity profile. No driver rebuild or system setting changes.'
    & .\SdLabTest.exe $run | Tee-Object -FilePath (Join-Path $run 'Console.txt')
    $code = $LASTEXITCODE
    Write-Host "`n=== RESULTS CSV ==="
    if (Test-Path '.\Results.csv') { Get-Content '.\Results.csv' }
    Write-Host "`n=== SENDER TIMING CSV ==="
    Get-ChildItem -File -Filter "*_sender_stats.csv" | Sort-Object Name | ForEach-Object { Write-Host $_.Name; Get-Content -LiteralPath $_.FullName }
    Write-Host "TEST_EXIT=$code"
    Write-Host "RESULT_FOLDER=$run"
    Write-Host 'Preserve raw ETL, submission CSV, sender stats CSV, native-event CSV. No driver, registry, boot or security changes.'
} finally { Pop-Location }
