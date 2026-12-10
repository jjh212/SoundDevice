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
struct Capture{GUID guid{};std::map<uint64_t,Native> ev;uint64_t malformed=0,skipEvents=0,skippedFrames=0;};
static Capture* cap=nullptr;
static VOID WINAPI callback(PEVENT_RECORD e){
    if(!cap||!IsEqualGUID(e->EventHeader.ProviderId,cap->guid))return;
    if(e->EventHeader.EventDescriptor.Id==2){uint64_t n=0;if(e->UserDataLength!=sizeof(n)){++cap->malformed;return;}memcpy(&n,e->UserData,sizeof(n));if(!n){++cap->malformed;return;}++cap->skipEvents;cap->skippedFrames+=n;return;}
    if(e->EventHeader.EventDescriptor.Id!=1)return;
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
    bool pass=false;uint64_t expected=0,matched=0,missing=0,bad=0,outside=0,seqgaps=0,malformed=0,lost=0,flagged=0,events=0;double initial=0,actualPeriod=0;UINT32 buffer=0;Stats block,interval,latency,jitter;double intervalMean=0,intervalSD=0;uint64_t gapOver2Periods=0; uint64_t clockFrames=0; double clockElapsed=0,clockNominal=0,clockDrift=0,clockRate=0; double latencyMean=0; uint64_t latencySamples=0,skipEvents=0,skippedFrames=0; bool analyzed=false,unsupported=false; std::string reason;
};
static Result analyze(Capture& c,const std::vector<Submit>& subs,UINT32 count,uint32_t seed,uint64_t lost,const fs::path& csv,double nominalMs){
    Result r;r.expected=count;r.lost=lost;r.malformed=c.malformed;r.skipEvents=c.skipEvents;r.skippedFrames=c.skippedFrames;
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
    // Supplemental offline evidence only. Never changes the original exact-position gate.
    // Token permutation inverse: 0x9e3779b1 * 0x0e8b2f51 == 1 mod 2^32.
    // Observational counts, not causal classification; a mutated word may equal another valid token.
    std::ofstream raw(fs::path(csv.wstring()+L".pcm"),std::ios::binary);
    if(!raw)throw std::runtime_error("cannot create raw PCM");
    if(!data.empty())raw.write(reinterpret_cast<const char*>(data.data()),static_cast<std::streamsize>(data.size()*4));
    raw.close();if(!raw)throw std::runtime_error("cannot preserve raw PCM");
    std::ofstream detail(fs::path(csv.wstring()+L"_integrity.csv"));
    if(!detail)throw std::runtime_error("cannot create integrity CSV");
    detail<<"marker_found,marker_offset_frames,captured_frames,window_frames,unseen_source_tokens,repeated_source_tokens,foreign_nonzero_words,unexpected_zero_words,earlier_token_wrong_position,discontinuity_runs\n";
    if(start<data.size()){
        std::vector<uint32_t> seen(count,0);uint64_t repeats=0,foreign=0,zeros=0,earlier=0,runs=0;bool lastBad=false;
        for(uint64_t j=0;j<available;++j){
            const uint32_t word=data[start+j];
            const uint32_t idx=(word^seed)*0x0e8b2f51u-1u;
            if(idx<count){if(seen[idx]++)++repeats;if(idx<j)++earlier;}
            else if(word==0)++zeros;else ++foreign;
            bool bad=word!=token((UINT32)j,seed);if(bad&&!lastBad)++runs;lastBad=bad;
        }
        uint64_t unseen=0;for(auto v:seen)if(!v)++unseen;
        detail<<1<<','<<start<<','<<data.size()<<','<<available<<','<<unseen<<','<<repeats<<','<<foreign<<','<<zeros<<','<<earlier<<','<<runs<<'\n';
    }else{detail<<"0,NA,"<<data.size()<<",0,NA,NA,NA,NA,NA,NA\n";}
    detail.close();if(!detail)throw std::runtime_error("cannot preserve integrity CSV");
    std::vector<double> blocks,intervals,latencies;LONGLONG prev=0;size_t si=0;bool first=true;uint64_t unmatchedTiming=0; LONGLONG clockFirst=0,clockLast=0; UINT32 clockFirstFrame=0,clockLastFrame=0;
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
        if(fullyInside){if(!clockFirst){clockFirst=n.h.qpc;clockFirstFrame=idx;}clockLast=n.h.qpc;clockLastFrame=idx;blocks.push_back(double(n.h.total/ALIGN));if(prev){dt=ms(n.h.qpc-prev);if(dt<=0)++unmatchedTiming;else intervals.push_back(dt);}prev=n.h.qpc;}
        f<<n.h.seq<<','<<n.h.qpc<<','<<n.h.total/ALIGN<<','<<b-a<<','<<idx<<','<<dt<<','<<d<<','<<n.h.flags<<'\n';
    }
    // Timing jitter is scheduling variation, not DAC clock jitter. Retain every interval.
    if(!intervals.empty()){
        double sum=0,ss=0;std::vector<double> absJitter;absJitter.reserve(intervals.size());
        for(double x:intervals){sum+=x;absJitter.push_back(std::abs(x-nominalMs));if(x>2*nominalMs)++r.gapOver2Periods;}
        r.intervalMean=sum/intervals.size();for(double x:intervals){double d=x-r.intervalMean;ss+=d*d;}
        r.intervalSD=std::sqrt(ss/intervals.size());r.jitter=stats(std::move(absJitter));
    }
    if(clockFirst && clockLast>clockFirst && clockLastFrame>clockFirstFrame){r.clockFrames=clockLastFrame-clockFirstFrame;r.clockElapsed=ms(clockLast-clockFirst);r.clockNominal=1000.0*r.clockFrames/FS;r.clockDrift=r.clockElapsed-r.clockNominal;r.clockRate=1000.0*r.clockFrames/r.clockElapsed;}
    r.latencySamples=latencies.size();for(double v:latencies)r.latencyMean+=v;if(r.latencySamples)r.latencyMean/=r.latencySamples;
    r.block=stats(std::move(blocks));r.interval=stats(std::move(intervals));r.latency=stats(std::move(latencies));
    r.pass=!r.skipEvents&&r.latencySamples==count&&r.matched==count&&!r.bad&&!r.missing&&!r.outside&&!r.seqgaps&&!r.malformed&&!r.lost&&!r.flagged&&!unmatchedTiming&&r.block.min>0&&r.interval.min>0;
    r.analyzed=true;
    if(!r.pass)r.reason="exactness/trace/continuity gate failed or no native event evidence";
    return r;
}
static WAVEFORMATEXTENSIBLE fmt(){WAVEFORMATEXTENSIBLE w{};w.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;w.Format.nChannels=2;w.Format.nSamplesPerSec=FS;w.Format.wBitsPerSample=16;w.Format.nBlockAlign=ALIGN;w.Format.nAvgBytesPerSec=FS*ALIGN;w.Format.cbSize=22;w.Samples.wValidBitsPerSample=16;w.dwChannelMask=3;w.SubFormat=PCM_GUID;return w;}
static ComPtr<IAudioClient> activate(IMMDevice* dev){ComPtr<IAudioClient> c;hr(dev->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient");return c;}
struct Opened{ComPtr<IAudioClient> c;UINT32 n;double period;};
// Only explicit negotiation rejection is UNSUPPORTED. Other HRESULTs remain HOLD.
struct NegotiationError:std::runtime_error{
    bool unsupported;
    NegotiationError(const std::string& reason,bool u):std::runtime_error(reason),unsupported(u){}
};
static std::string hresultText(const char* op,HRESULT h){
    char buf[160];sprintf_s(buf,"%s HRESULT=0x%08lX",op,(unsigned long)h);return buf;
}
static bool initializeUnsupported(HRESULT h){
    return h==AUDCLNT_E_UNSUPPORTED_FORMAT||h==AUDCLNT_E_INVALID_DEVICE_PERIOD;
}
static Opened open(IMMDevice* dev,REFERENCE_TIME requested){
    auto w=fmt();WAVEFORMATEX plain=w.Format;plain.wFormatTag=WAVE_FORMAT_PCM;plain.cbSize=0;
    auto c=activate(dev);WAVEFORMATEX* use=&w.Format;HRESULT h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);
    const std::string ext=hresultText("IsFormatSupported extensible",h);
    std::cout<<ext<<std::endl;
    if(h!=S_OK){
        if(h!=AUDCLNT_E_UNSUPPORTED_FORMAT)throw NegotiationError(ext,false);
        use=&plain;h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);
        const std::string pcm=hresultText("IsFormatSupported PCM",h);
        std::cout<<pcm<<std::endl;
        if(h!=S_OK)throw NegotiationError(ext+"; "+pcm,h==AUDCLNT_E_UNSUPPORTED_FORMAT);
    }
    h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
    if(h==AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED){UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize alignment");requested=(REFERENCE_TIME)llround(10000000.0*n/FS);c=activate(dev);h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);}
    if(FAILED(h))throw NegotiationError(hresultText("Initialize exclusive/event",h),initializeUnsupported(h));
    UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize");if(!n||n>FS)throw std::runtime_error("unexpected buffer size");return {c,n,1000.0*n/FS};
}
static Result run(IMMDevice* dev,const GUID& guid,REFERENCE_TIME requested,UINT32 seconds,uint32_t seed,const fs::path& path){
    Result r;r.expected=uint64_t(FS)*seconds;try{
        auto o=open(dev,requested);r.buffer=o.n;r.actualPeriod=o.period;
        if(o.n!=UINT32(llround(double(requested)*FS/10000000.0))){r.unsupported=true;r.reason="allocated frames differs from request; no PCM sent";return r;}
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
    }catch(const NegotiationError& e){r.unsupported=e.unsupported;r.reason=e.what();}
    catch(const std::exception& e){r.reason=e.what();}
    return r;
}
static void row(std::ofstream& f,const char* id,const char* stage,int request,UINT32 seconds,const Result& r,bool skipObservable){
    f<<id<<','<<stage<<','<<request<<','<<seconds<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<r.buffer<<','<<r.actualPeriod<<','<<r.expected<<','<<r.matched<<','<<r.missing<<','<<r.bad<<','<<r.outside<<','<<r.seqgaps<<','<<r.malformed<<','<<r.lost<<','<<r.flagged<<','<<r.events<<','<<r.initial<<','<<r.block.min<<','<<r.block.p50<<','<<r.block.max<<','<<r.interval.min<<','<<r.interval.p50<<','<<r.interval.p95<<','<<r.interval.p99<<','<<r.interval.max<<','<<r.latency.min<<','<<r.latency.p50<<','<<r.latency.p95<<','<<r.latency.p99<<','<<r.latency.max<<','<<r.intervalMean<<','<<r.intervalSD<<','<<r.jitter.p95<<','<<r.jitter.p99<<','<<r.jitter.max<<','<<r.gapOver2Periods<<','<<r.latencyMean<<','<<r.latencySamples<<','<<(skipObservable&&r.analyzed?std::to_string(r.skipEvents):"NA")<<','<<(skipObservable&&r.analyzed?std::to_string(r.skippedFrames):"NA")<<','<<(r.analyzed?1:0)<<",\""<<r.reason<<"\"\n";f.flush();
    std::cout<<id<<' '<<stage<<" requested_100ns="<<request<<" status="<<(r.pass?"PASS":"HOLD_OR_FAIL")<<" expected="<<r.expected<<" matched="<<r.matched<<" native_min_frames="<<r.block.min<<" initial_ms="<<r.initial<<" T01_min_ms="<<r.latency.min<<" recurring_p50_ms="<<r.interval.p50<<" max_gap_ms="<<r.interval.max<<" jitter_p99_ms="<<r.jitter.p99<<" T01_p99_ms="<<r.latency.p99<<" gaps_over_2_periods="<<r.gapOver2Periods<<" trace_lost="<<r.lost<<" reason="<<r.reason<<std::endl;
}
static std::string utf8(const std::wstring& v){if(v.empty())return {};int n=WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0,nullptr,nullptr);if(n<=0)return {};std::string s(n,0);WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),s.data(),n,nullptr,nullptr);return s;}
static std::wstring lower(std::wstring v){for(auto& c:v)c=(wchar_t)towlower(c);return v;}
int wmain(int argc,wchar_t** argv){
    if(argc!=7||(std::wstring(argv[2])!=L"query"&&std::wstring(argv[2])!=L"run")){std::cerr<<"usage: SdLabTest.exe output_folder query|run candidate endpoint_id {provider-guid} observed|unavailable\n";return 2;}
    const std::wstring candidate=argv[3],endpointId=argv[4],skipMode=argv[6];
    const bool skipObservable=skipMode==L"observed";
    GUID g{};
    if(candidate.size()!=3||candidate[0]!=L'E'||candidate[1]!=L'0'||candidate[2]<L'3'||candidate[2]>L'7'||endpointId.empty()||FAILED(CLSIDFromString(argv[5],&g))||IsEqualGUID(g,GUID_NULL)||(!skipObservable&&skipMode!=L"unavailable")){std::cerr<<"invalid candidate configuration\n";return 2;}
    const std::string candidateText=utf8(candidate);const char* id=candidateText.c_str();
    HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(com))return 2;
    int result=0;try{
        LARGE_INTEGER q;QueryPerformanceFrequency(&q);freq=q.QuadPart;fs::path dir=argv[1];fs::create_directories(dir);
        ComPtr<IMMDeviceEnumerator> en;hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"MMDeviceEnumerator");
        ComPtr<IMMDeviceCollection> coll;hr(en->EnumAudioEndpoints(eRender,DEVICE_STATEMASK_ALL,coll.GetAddressOf()),"enumerate render endpoints");UINT n=0;hr(coll->GetCount(&n),"GetCount");
        std::vector<ComPtr<IMMDevice>> devs;std::ofstream endpointFile(dir/L"Endpoints.txt");
        for(UINT i=0;i<n;++i){ComPtr<IMMDevice> d;hr(coll->Item(i,d.GetAddressOf()),"endpoint item");DWORD state=0;d->GetState(&state);ComPtr<IPropertyStore> props;PROPVARIANT v;PropVariantInit(&v);std::wstring name;
            if(SUCCEEDED(d->OpenPropertyStore(STGM_READ,props.GetAddressOf()))&&SUCCEEDED(props->GetValue(PKEY_Device_FriendlyName,&v))&&v.vt==VT_LPWSTR&&v.pwszVal)name=v.pwszVal;PropVariantClear(&v);
            LPWSTR pid=nullptr;d->GetId(&pid);std::wstring eid=pid?pid:L"";CoTaskMemFree(pid);
            endpointFile<<state<<" "<<utf8(name)<<" "<<utf8(eid)<<"\n";
            if(state==DEVICE_STATE_ACTIVE && lower(eid)==lower(endpointId))devs.push_back(d);
        }
        std::ofstream report(dir/L"Results.csv");if(!report)throw std::runtime_error("cannot create results CSV");
        report<<"candidate,stage,requested_period_100ns,seconds,status,allocated_frames,allocated_buffer_ms,expected_frames,matched_frames,missing_tail_frames,wrong_position_frames,nonzero_outside_frames,sequence_gaps,malformed_events,trace_loss,flagged_events,native_events,initial_acquisition_ms,native_block_min_frames,native_block_p50_frames,native_block_max_frames,recurring_min_ms,recurring_p50_ms,recurring_p95_ms,recurring_p99_ms,recurring_max_ms,T01_min_ms,T01_p50_ms,T01_p95_ms,T01_p99_ms,T01_max_ms,recurring_mean_ms,recurring_sd_ms,abs_nominal_jitter_p95_ms,abs_nominal_jitter_p99_ms,abs_nominal_jitter_max_ms,gaps_over_2_nominal_periods,T01_mean_ms,T01_sample_count,driver_skip_events,driver_skipped_frames,analysis_complete,reason\n"<<std::fixed<<std::setprecision(6);
        if(devs.size()!=1)throw std::runtime_error("expected exactly one active render endpoint matching supplied endpoint ID");
        auto d=devs[0];
        {auto c=activate(d.Get());REFERENCE_TIME def=0,mn=0;hr(c->GetDevicePeriod(&def,&mn),"GetDevicePeriod");std::cout<<id<<"_REPORTED_MIN_PERIOD_100NS="<<mn<<" DEFAULT_100NS="<<def<<std::endl;std::ofstream contract(dir/L"Contract.csv");if(!contract)throw std::runtime_error("cannot write Contract.csv");contract<<"minimum_100ns,default_100ns\n"<<mn<<','<<def<<'\n';contract.close();if(!contract)throw std::runtime_error("cannot preserve Contract.csv");}
        if(std::wstring(argv[2])==L"run"){
        std::ofstream clocks(dir/L"Clock.csv");
        if(!clocks)throw std::runtime_error("cannot write Clock.csv");
        clocks<<"frames,stage,trial,pcm_gate,clock_screen,span_frames,elapsed_ms,nominal_ms,drift_ms,effective_rate_hz,rate_error_ppm,jitter_p99_ms,max_gap_ms,gaps_over_2T\n"<<std::fixed<<std::setprecision(6);
        auto period=[](int frames){return (REFERENCE_TIME)llround(10000000.0*frames/FS);};
        int safe=0; bool hold=false;
        std::ofstream verdicts(dir/L"Verdicts.csv");if(!verdicts)throw std::runtime_error("cannot create verdict CSV");verdicts<<"frames,trial,seconds,verdict,reason\n";
        for(int frames=72;frames>=4;frames-=4){
            bool all=true;
            for(int trial=1;trial<=4;++trial){
                UINT32 sec=trial==4?60:10;
                const char* stage=trial==4?"final":"probe";
                std::cout<<id<<" frames="<<frames<<" trial="<<trial<<"/4 seconds="<<sec<<std::endl;
                uint32_t seed=0xa5a5a5a5u^(uint32_t)(10000+frames*10+trial)*0x01020305u;
                auto r=run(d.Get(),g,period(frames),sec,seed,dir/(candidate+L"_f"+std::to_wstring(frames)+L"_r"+std::to_wstring(trial)));
                if(r.buffer!=(UINT32)frames)r.pass=false;
                row(report,id,stage,(int)period(frames),sec,r,skipObservable);
                bool valid=r.pass&&r.clockFrames>0&&r.clockElapsed>0;
                // Provisional screen only: no gaps >2T; absolute span drift <=2T.
                bool screen=valid&&r.gapOver2Periods==0&&std::abs(r.clockDrift)<=2*r.actualPeriod;
                clocks<<frames<<','<<stage<<','<<trial<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<(screen?"SCREEN_PASS":valid?"CLOCK_REVIEW":"HOLD")<<','<<r.clockFrames<<','<<r.clockElapsed<<','<<r.clockNominal<<','<<r.clockDrift<<','<<r.clockRate<<','<<(r.clockRate>0?(r.clockRate/FS-1)*1e6:0)<<','<<r.jitter.p99<<','<<r.interval.max<<','<<r.gapOver2Periods<<'\n';clocks.flush();
                std::cout<<id<<"_CLOCK frames="<<frames<<" trial="<<trial<<" span_frames="<<r.clockFrames<<" elapsed_ms="<<r.clockElapsed<<" nominal_ms="<<r.clockNominal<<" drift_ms="<<r.clockDrift<<" effective_rate_hz="<<r.clockRate<<" clock_screen="<<(screen?"PASS":valid?"REVIEW":"HOLD")<<std::endl;
                const bool unsupported=r.unsupported;
                const bool invalidTrace=r.lost||r.malformed||r.seqgaps||(!skipObservable&&r.skipEvents);
                const bool measuredFailure=!invalidTrace&&(r.skipEvents||(r.events>0&&(r.bad||r.missing||r.outside||r.flagged)));
                const char* verdict=screen?"PASS":unsupported?"UNSUPPORTED":measuredFailure?"FAIL":(valid?"FAIL":"HOLD");
                verdicts<<frames<<','<<trial<<','<<sec<<','<<verdict<<",\""<<r.reason<<"\"\n";verdicts.flush();std::cout<<id<<"_VERDICT="<<verdict<<std::endl;
                if(!screen){all=false;hold=true;break;}
            }
            if(!all)break;
            safe=frames;
            std::cout<<id<<"_FRAME_SCREEN_PASS="<<safe<<std::endl;
        }
        std::cout<<id<<"_SCREENED_FRAMES="<<safe<<" STOPPED_ON_NONPASS="<<(hold?1:0)<<" NOT_PRODUCT_APPROVAL"<<std::endl;
        if(hold)result=1;
        }
        std::cout<<"RESULT_FOLDER="<<utf8(dir.wstring())<<std::endl;
    }catch(const std::exception& e){std::cerr<<"FATAL: "<<e.what()<<std::endl;result=2;}
    CoUninitialize();return result;
}

