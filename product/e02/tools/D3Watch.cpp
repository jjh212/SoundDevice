// A06 lifecycle-only ETW consumer. No render, PCM capture, or API admission.
#define NOMINMAX
#include <windows.h>
#include <evntrace.h>
#include <evntcons.h>
#include <atomic>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <thread>
#include <array>
#include <cstring>
#include <string>
#include <cstddef>
#include <cwchar>
namespace fs=std::filesystem;
static const GUID kernel={0x6c29ae5b,0x903f,0x40ca,{0x98,0x75,0x46,0xf5,0x38,0x14,0x19,0xd3}};
static const GUID asio={0x6c29ae5c,0x903f,0x40ca,{0x98,0x75,0x46,0xf5,0x38,0x14,0x19,0xd3}};
static std::ofstream csv;
static std::atomic<unsigned long long> malformed{0};
static unsigned long long pair(const ULONG* p){return p[0]|(static_cast<unsigned long long>(p[1])<<32);}
static VOID WINAPI record(PEVENT_RECORD e){
    const bool k=IsEqualGUID(e->EventHeader.ProviderId,kernel),a=IsEqualGUID(e->EventHeader.ProviderId,asio);
    if(!k&&!a)return;
    ULONG w[16]{};
    if(e->EventHeader.EventDescriptor.Id!=1||!e->UserData||e->UserDataLength!=(k?64:44)){++malformed;return;}
    std::memcpy(w,e->UserData,e->UserDataLength);
    if(w[0]!=1){++malformed;return;}
    // Kernel: seq, qpc, generation, active generation, running, online, device count, revoked.
    // ASIO: actual API result, QPC, generation, Win32 error, transport epoch.
    if(k)csv<<"kernel,"<<w[1]<<','<<w[2]<<','<<w[3]<<','<<pair(w+4)<<','<<pair(w+6)<<','<<pair(w+8)<<','<<pair(w+10)<<','<<w[12]<<','<<w[13]<<','<<w[14]<<','<<w[15]<<",,\n";
    else csv<<"asio,"<<w[1]<<','<<w[2]<<','<<w[3]<<",,"<<pair(w+4)<<','<<pair(w+6)<<",,,,,"<<','<<w[8]<<','<<pair(w+9)<<'\n';
    csv.flush();if(!csv)++malformed;
}
int wmain(int argc,wchar_t** argv){
    if(argc!=2)return 2;
    fs::path dir=argv[1];fs::create_directories(dir);
    csv.open(dir/L"D3Events.csv");if(!csv)return 2;
    csv<<"provider,action,status_u32,pid,kernel_seq,qpc,generation,active_generation,wasapi_running,online,device_count,revoked,win32,transport_epoch\n";csv.flush();
    struct Properties {EVENT_TRACE_PROPERTIES p;wchar_t logger[256];wchar_t file[4096];} x{};
    std::wstring name=L"DSDPCM_A06_D3_"+std::to_wstring(GetCurrentProcessId());
    auto etl=(dir/L"D3Events.etl").wstring();
    if(etl.size()>=4096)return 2;
    x.p.Wnode.BufferSize=sizeof(x);x.p.Wnode.Flags=WNODE_FLAG_TRACED_GUID;x.p.Wnode.ClientContext=1;
    x.p.LoggerNameOffset=offsetof(Properties,logger);x.p.LogFileNameOffset=offsetof(Properties,file);
    x.p.LogFileMode=EVENT_TRACE_REAL_TIME_MODE|EVENT_TRACE_FILE_MODE_SEQUENTIAL;
    x.p.BufferSize=64;x.p.MinimumBuffers=16;x.p.MaximumBuffers=64;x.p.FlushTimer=1;
    wcscpy_s(x.logger,name.c_str());wcscpy_s(x.file,etl.c_str());
    TRACEHANDLE h=0;ULONG status=StartTraceW(&h,name.c_str(),&x.p);
    if(status!=ERROR_SUCCESS){std::cerr<<"StartTrace="<<status<<'\n';return 2;}
    auto stop=[&]{return ControlTraceW(h,name.c_str(),&x.p,EVENT_TRACE_CONTROL_STOP);};
    EVENT_TRACE_LOGFILEW l{};l.LoggerName=name.data();l.ProcessTraceMode=PROCESS_TRACE_MODE_REAL_TIME|PROCESS_TRACE_MODE_EVENT_RECORD;l.EventRecordCallback=record;
    TRACEHANDLE read=OpenTraceW(&l);
    if(read==INVALID_PROCESSTRACE_HANDLE){stop();return 2;}
    std::atomic<bool> done{false};ULONG process=ERROR_GEN_FAILURE;
    std::thread worker([&]{process=ProcessTrace(&read,1,nullptr,nullptr);done=true;});
    status=EnableTraceEx2(h,&kernel,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr);
    if(status==ERROR_SUCCESS)status=EnableTraceEx2(h,&asio,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr);
    if(status==ERROR_SUCCESS){std::ofstream ready(dir/L"Ready.txt");ready<<"ready\n";ready.close();
        while(!done&&!fs::exists(dir/L"Done.txt"))Sleep(100);}
    const ULONG stopStatus=stop();worker.join();CloseTrace(read);csv.close();
    std::ofstream meta(dir/L"D3TraceStatus.txt");
    meta<<"enable_status="<<status<<"\nstop_status="<<stopStatus<<"\nprocess_status="<<process<<"\nmalformed="<<malformed.load()
        <<"\nevents_lost="<<x.p.EventsLost<<"\nlog_buffers_lost="<<x.p.LogBuffersLost<<"\nrealtime_buffers_lost="<<x.p.RealTimeBuffersLost<<'\n';
    return status==ERROR_SUCCESS&&stopStatus==ERROR_SUCCESS&&(process==ERROR_SUCCESS||process==ERROR_CANCELLED)&&!malformed&&!x.p.EventsLost&&!x.p.LogBuffersLost&&!x.p.RealTimeBuffersLost?0:1;
}
