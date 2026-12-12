// R6.4 offline extraction only, generalized to a new trace and tester PID.
// Raw PerfInfo payload, target-thread lifecycle and switch/ready events.
// Never infer a WDF completion timestamp from a ready event.
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <evntrace.h>
#include <evntcons.h>
#include <cstdio>
#include <cstdlib>
#include <cwchar>
#include <cstring>
#include <set>
namespace {
constexpr GUID perfInfo={0xce1dbfb4,0x137e,0x4da6,{0x87,0xb0,0x3f,0x59,0xaa,0x10,0x2c,0xbc}};
constexpr GUID threadGuid={0x3d6fa8d1,0xfe05,0x11d0,{0x9d,0xda,0x00,0xc0,0x4f,0xd7,0xba,0x7c}};
struct Context {
    ULONG pid=0;
    std::set<ULONG> tids;
    bool discover=true, failed=false;
    FILE* output=nullptr;
    unsigned long long timer=0, lifecycle=0, cswitch=0, ready=0;
    LONGLONG frequency=0;
    ULONG losses[2]={}, buffersLost[2]={};
};
ULONG ReadU32(const void* p) {
    ULONG x=0; std::memcpy(&x,p,sizeof(x)); return x;
}
void WINAPI Record(PEVENT_RECORD e) {
    auto& c=*static_cast<Context*>(e->UserContext);
    if(c.failed) return;
    const auto& h=e->EventHeader;
    if(!(h.Flags & EVENT_HEADER_FLAG_CLASSIC_HEADER)) return;
    const auto op=h.EventDescriptor.Opcode;
    const auto ver=h.EventDescriptor.Version;
    const auto* p=static_cast<const unsigned char*>(e->UserData);
    const auto n=e->UserDataLength;
    if(!p || !n) return;
    const bool th=IsEqualGUID(h.ProviderId,threadGuid)!=0;
    const bool pf=IsEqualGUID(h.ProviderId,perfInfo)!=0;
    // Documented Thread_TypeGroup1 starts with ProcessId,TThreadId.
    const bool life=th && op>=1 && op<=4 && ver>=2 && ver<=4 && n>=8 && ReadU32(p)==c.pid;
    if(c.discover) {
        if(life) try { c.tids.insert(ReadU32(p+4)); } catch(...) {c.failed=true;}
        return;
    }
    const bool timer=pf && (op==0x4f || op==0x50 || op==0x53 ||
                           op==0x68 || op==0x69 || op==0x6a || op==0x6b || op==0x6c);
    const bool cs=th && op==36 && n>=8 &&
        (c.tids.count(ReadU32(p)) || c.tids.count(ReadU32(p+4)));
    const bool rd=th && op==50 && n>=4 && c.tids.count(ReadU32(p));
    if(!life && !timer && !cs && !rd) return;
    const char* kind=timer?"PerfInfo":life?"ThreadLifecycle":cs?"CSwitch":"ReadyThread";
    const auto cpu=(h.Flags & EVENT_HEADER_FLAG_PROCESSOR_INDEX)?
        e->BufferContext.ProcessorIndex:e->BufferContext.ProcessorNumber;
    if(std::fprintf(c.output,"%s,%lld,%u,%lu,%lu,0x%02x,%u,%u,",
        kind,static_cast<long long>(h.TimeStamp.QuadPart),static_cast<unsigned>(cpu),
        h.ProcessId,h.ThreadId,static_cast<unsigned>(op),static_cast<unsigned>(ver),
        static_cast<unsigned>(n))<0){c.failed=true;return;}
    static constexpr char hex[]="0123456789abcdef";
    for(USHORT i=0;i<n;++i){
        if(std::fputc(hex[p[i]>>4],c.output)==EOF || std::fputc(hex[p[i]&15],c.output)==EOF){
            c.failed=true;return;
        }
    }
    if(std::fputc('\n',c.output)==EOF){c.failed=true;return;}
    if(timer) ++c.timer; else if(life) ++c.lifecycle; else if(cs) ++c.cswitch; else ++c.ready;
}
bool Scan(wchar_t* name,Context& c,unsigned pass) {
    EVENT_TRACE_LOGFILEW log{};
    log.LogFileName=name;
    log.ProcessTraceMode=PROCESS_TRACE_MODE_EVENT_RECORD|PROCESS_TRACE_MODE_RAW_TIMESTAMP;
    log.EventRecordCallback=Record;log.Context=&c;
    const TRACEHANDLE t=OpenTraceW(&log);
    if(t==INVALID_PROCESSTRACE_HANDLE){std::fprintf(stderr,"OpenTrace=%lu\n",GetLastError());return false;}
    const LONGLONG freq=log.LogfileHeader.PerfFreq.QuadPart;
    if(pass==0)c.frequency=freq;
    const ULONG status=ProcessTrace(&t,1,nullptr,nullptr);
    const ULONG close=CloseTrace(t);
    c.losses[pass]=log.EventsLost;
    c.buffersLost[pass]=log.LogfileHeader.BuffersLost;
    std::printf("pass=%u freq=%lld clock_flags=%lu events_lost=%lu buffers_lost=%lu process=%lu close=%lu\n",
        pass,static_cast<long long>(freq),log.LogfileHeader.ReservedFlags,
        c.losses[pass],c.buffersLost[pass],status,close);
    return status==ERROR_SUCCESS && close==ERROR_SUCCESS && !c.failed &&
           freq>0 && freq==c.frequency;
}
}
int wmain(int argc,wchar_t** argv){
    if(argc!=4){std::fputs("Usage: Export_R64_BoundedTiming input.etl targetPID output.csv\n",stderr);return 2;}
    wchar_t* end=nullptr;
    const unsigned long pid=std::wcstoul(argv[2],&end,10);
    if(!pid || !end || *end){std::fputs("Invalid PID\n",stderr);return 2;}
    Context c;c.pid=pid;
    if(!Scan(argv[1],c,0) || c.tids.empty()){std::fputs("Target thread lifecycle unavailable\n",stderr);return 1;}
    if(_wfopen_s(&c.output,argv[3],L"wb")!=0)return 1;
    c.discover=false;
    std::fputs("kind,event_qpc,cpu,header_pid,header_tid,opcode,version,bytes,userdata_hex\n",c.output);
    const bool ok=Scan(argv[1],c,1);
    const int err=std::ferror(c.output);
    const int closed=std::fclose(c.output);
    std::printf("pid=%lu tids=%zu timer=%llu lifecycle=%llu cswitch=%llu ready=%llu\n",
        pid,c.tids.size(),c.timer,c.lifecycle,c.cswitch,c.ready);
    // Loss metadata is retained; independent coverage review is still required.
    if(!ok||err||closed||!c.timer||!c.lifecycle||!c.cswitch||!c.ready||
       c.losses[0]||c.losses[1]||c.buffersLost[0]||c.buffersLost[1])return 1;
    return 0;
}
