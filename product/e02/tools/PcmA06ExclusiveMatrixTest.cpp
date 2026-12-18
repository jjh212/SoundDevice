// A06-02 matrix host; derived from PcmStep04Test.cpp at 7fb412cfd04f625c6b0362268c85bb576db20922.
#include <array>
// STEP04 synthetic-only field harness. Adapted R20 stimulus, trace session and QPC
// helpers from experiments/E01_E02/20261210/R20_originals/SdLabTest.cpp.
// Frozen R20 source/evidence is not modified. No device installation or setting changes.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <devicetopology.h>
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
#include "../consumer/PcmClient.h"
#include <atomic>
#include <thread>
#include <exception>
#include <psapi.h>
#include <cwchar>
#include <limits>
#include <initializer_list>
#include <utility>
using Microsoft::WRL::ComPtr;
namespace fs = std::filesystem;
// STEP05-07: existing tester, explicit per-run configuration. The legacy
// three-argument invocation retains the original 48k PCM16 3-second stimulus.
static UINT32 FS=48000, ALIGN=4, Seconds=3;
static USHORT ContainerBits=16, ValidBits=16;
static UINT32 Encoding=1, LoadThreads=0;
static bool Require72=true;
static UINT32 RequestedFrames=0, ActualH=0;
static std::ofstream* negotiation=nullptr;
static void api(const char* op, HRESULT h, uint64_t value=0) {
    if(negotiation) { *negotiation<<op<<"=0x"<<std::hex<<uint32_t(h)<<std::dec<<","<<value<<'\n'; negotiation->flush(); }
}
static constexpr uint32_t TestPayloadCap=307200;
static constexpr uint32_t TestCreditCap=8;
static uint32_t ExpectedChannelMask=3;
static REFERENCE_TIME RequestedHns=15000;
static UINT32 parseUInt(const wchar_t* s) {
    wchar_t* end=nullptr;
    unsigned long v=std::wcstoul(s,&end,10);
    if (!s[0] || !end || *end || v>std::numeric_limits<UINT32>::max() || s[0]==L'-')
        throw std::runtime_error("invalid numeric test parameter");
    return static_cast<UINT32>(v);
}
static void configure(int argc,wchar_t** argv) {
    if(argc==4 && std::wstring(argv[2])==L"--identify-only") return;
    if(argc!=11 || std::wstring(argv[2])!=L"--confirm-isolated-synthetic") throw std::runtime_error("A06-02 matrix only");
    FS=parseUInt(argv[4]); const auto bits=parseUInt(argv[5]), valid=parseUInt(argv[6]);
    Encoding=parseUInt(argv[7]); Seconds=parseUInt(argv[8]); LoadThreads=parseUInt(argv[9]); RequestedFrames=parseUInt(argv[10]);
    if(!(FS==44100||FS==48000||FS==88200||FS==96000||FS==176400||FS==192000||FS==352800||FS==384000)
       || bits!=32 || valid!=32 || Encoding!=1 || Seconds!=30 || LoadThreads)
        throw std::runtime_error("A06-02 requires PCM32 stereo, 30 seconds, no artificial load");
    bool mapped=false;
    for(UINT32 ref:{32u,64u,128u,256u}) if(RequestedFrames==(uint64_t(ref)*FS+24000)/48000) mapped=true;
    if(!mapped) throw std::runtime_error("unapproved matrix target");
    ContainerBits=ValidBits=32; ALIGN=8; Require72=false;
    RequestedHns=static_cast<REFERENCE_TIME>((10000000ull*RequestedFrames+FS/2)/FS);
}
const GUID G1={0xd5014711,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x01}};
const GUID G2={0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}};
const GUID PCM_GUID={1,0,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
const GUID FLOAT_GUID={3,0,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
static LONGLONG freq;
static LONGLONG qpc(){LARGE_INTEGER q; QueryPerformanceCounter(&q); return q.QuadPart;}
static double ms(LONGLONG t){return 1000.0*double(t)/double(freq);}
static void hr(HRESULT r,const char* op){if(FAILED(r)){char s[128];sprintf_s(s,"%s HRESULT=0x%08lX",op,(unsigned long)r);throw std::runtime_error(s);}}
static void win(ULONG r,const char* op){if(r!=ERROR_SUCCESS){char s[128];sprintf_s(s,"%s Win32=%lu",op,r);throw std::runtime_error(s);}}
struct Handle{HANDLE h=nullptr;~Handle(){if(h)CloseHandle(h);}};
struct Submit{UINT32 first,count;LONGLONG t;LONGLONG after=0;};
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
static uint32_t token(UINT32 i,uint32_t seed){return ((i+1u)*0x9e3779b1u)^seed;}
// Deterministic bit patterns. Legacy PCM16 is byte-identical to R20/STEP04.
static void sampleFrame(uint8_t* dst,UINT32 frame,uint32_t seed) {
    if(ContainerBits==16) {uint32_t v=token(frame,seed);std::memcpy(dst,&v,4);return;}
    const UINT32 bytes=ContainerBits/8u;
    for(UINT32 ch=0;ch<2;++ch) {
        uint32_t v=token(frame*2u+ch,seed);
        if(Encoding==3) v=(v&0x807fffffu)|0x3e800000u; // finite float, +/- [0.25,0.5)
        else if(ContainerBits==32&&ValidBits==24) v &= 0xffffff00u;
        std::memcpy(dst+ch*bytes,&v,bytes);
    }
}
static WAVEFORMATEXTENSIBLE fmt(){WAVEFORMATEXTENSIBLE w{};w.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;w.Format.nChannels=2;w.Format.nSamplesPerSec=FS;w.Format.wBitsPerSample=ContainerBits;w.Format.nBlockAlign=static_cast<WORD>(ALIGN);w.Format.nAvgBytesPerSec=FS*ALIGN;w.Format.cbSize=22;w.Samples.wValidBitsPerSample=ValidBits;w.dwChannelMask=3;w.SubFormat=Encoding==3?FLOAT_GUID:PCM_GUID;return w;}
static ComPtr<IAudioClient> activate(IMMDevice* dev){ComPtr<IAudioClient> c;hr(dev->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient");return c;}
struct Opened{ComPtr<IAudioClient> c;UINT32 n;double period;};
static Opened open(IMMDevice* dev,REFERENCE_TIME requested){
    auto w=fmt();WAVEFORMATEX plain=w.Format;plain.wFormatTag=WAVE_FORMAT_PCM;plain.cbSize=0;
    auto c=activate(dev);WAVEFORMATEX* use=&w.Format;ExpectedChannelMask=3;HRESULT h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr); api("IsFormatSupported_extensible",h);
    if(h!=S_OK){
        // Plain PCM cannot express 24 valid bits in a 32-bit container.
        if(Encoding!=1||ValidBits!=ContainerBits) hr(FAILED(h)?h:E_FAIL,"exact extensible format unsupported");
        use=&plain;ExpectedChannelMask=0;h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr); api("IsFormatSupported_plain",h);
        if(h!=S_OK)hr(FAILED(h)?h:E_FAIL,"exact PCM format unsupported");
    }
    h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
    api("Initialize_exclusive_event",h,requested);
    if(h==AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED){
        UINT32 n=0;auto ah=c->GetBufferSize(&n);api("GetBufferSize_alignment",ah,n);hr(ah,"GetBufferSize alignment");
        requested=static_cast<REFERENCE_TIME>((10000000ull*n+FS/2)/FS);c=activate(dev);
        h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
        api("Initialize_alignment_retry",h,requested);
    }
    hr(h,"Initialize exclusive/event");UINT32 n=0;auto bh=c->GetBufferSize(&n);api("GetBufferSize_actual",bh,n);hr(bh,"GetBufferSize");
    if(!n||uint64_t(n)*ALIGN>TestPayloadCap)throw std::runtime_error("actual H outside existing payload capacity");
    return {c,n,1000.0*n/FS};
}

struct TraceChunk {
    sdpcm::Record record;
    uint32_t offset, bytes;
};
static_assert(sizeof(TraceChunk) == 104, "STEP04 trace layout");
struct NativeRecord {
    sdpcm::Record header{};
    std::map<uint32_t, std::vector<uint8_t>> chunks;
    std::vector<uint8_t> payload;
};
struct TraceData {
    std::map<uint64_t, NativeRecord> records;
    uint64_t malformed = 0;
    uint64_t session = 0;
    std::vector<std::array<uint32_t,26>> boundary;
    uint64_t boundaryMalformed = 0;
};
static TraceData* reading = nullptr;
static VOID WINAPI onP1(PEVENT_RECORD e) {
    if (!reading || !IsEqualGUID(e->EventHeader.ProviderId, G2)) return;
    if (e->EventHeader.EventDescriptor.Id == 3) {
        try {
            std::array<uint32_t,26> words{};
            if (e->UserDataLength != sizeof(words)) { ++reading->boundaryMalformed; return; }
            std::memcpy(words.data(), e->UserData, sizeof(words));
            if (words[0] != 1 || (uint64_t(words[5]) | (uint64_t(words[6]) << 32)) != reading->session) {
                ++reading->boundaryMalformed; return;
            }
            reading->boundary.push_back(words);
        } catch (...) { ++reading->boundaryMalformed; }
        return;
    }
    if (e->EventHeader.EventDescriptor.Id != 2) return;
    try {
        if (e->UserDataLength < sizeof(TraceChunk)) { ++reading->malformed; return; }
        TraceChunk c{};
        std::memcpy(&c, e->UserData, sizeof(c));
        const auto& h = c.record;
        if (h.version != sdpcm::Version || h.header_bytes != sizeof(h) ||
            h.session_id != reading->session || h.qpc_frequency != uint64_t(freq) ||
            h.payload_bytes > TestPayloadCap || !h.block_align ||
            uint64_t(h.frame_count) * h.block_align != h.payload_bytes ||
            c.offset > h.payload_bytes || c.bytes > h.payload_bytes - c.offset ||
            (!c.bytes && (h.payload_bytes || c.offset || !(h.flags & sdpcm::Eos))) ||
            e->UserDataLength != sizeof(c) + c.bytes) {
            ++reading->malformed; return;
        }
        auto& r = reading->records[h.record_seq];
        if (!r.chunks.empty() && std::memcmp(&r.header, &h, sizeof(h))) {
            ++reading->malformed; return;
        }
        r.header = h;
        auto p = static_cast<const uint8_t*>(e->UserData) + sizeof(c);
        if (!r.chunks.emplace(c.offset, std::vector<uint8_t>(p, p+c.bytes)).second)
            ++reading->malformed;
    } catch (...) { ++reading->malformed; }
}
static TraceData loadP1(const fs::path& path, uint64_t session) {
    TraceData data{};
    data.session = session;
    EVENT_TRACE_LOGFILEW log{};
    std::wstring filename = path.wstring();
    log.LogFileName = filename.data();
    log.ProcessTraceMode = PROCESS_TRACE_MODE_EVENT_RECORD;
    log.EventRecordCallback = onP1;
    auto h = OpenTraceW(&log);
    if (h == INVALID_PROCESSTRACE_HANDLE) win(GetLastError(), "OpenTrace P1");
    reading = &data;
    ULONG rc = ProcessTrace(&h, 1, nullptr, nullptr);
    reading = nullptr;
    CloseTrace(h);
    win(rc, "ProcessTrace P1");
    for (auto& kv : data.records) {
        auto& r = kv.second;
        uint32_t offset = 0;
        for (auto& chunk : r.chunks) {
            if (chunk.first != offset) { ++data.malformed; break; }
            r.payload.insert(r.payload.end(), chunk.second.begin(), chunk.second.end());
            offset += static_cast<uint32_t>(chunk.second.size());
        }
        if (offset != r.header.payload_bytes) ++data.malformed;
    }
    return data;
}
static void append(std::vector<uint8_t>& dst, const void* data, size_t bytes) {
    auto p = static_cast<const uint8_t*>(data);
    if (bytes) dst.insert(dst.end(), p, p + bytes);
}
static void save(const fs::path& name, const void* data, size_t bytes) {
    std::ofstream out(name, std::ios::binary);
    if (!out) throw std::runtime_error("cannot save evidence");
    if (bytes) out.write(static_cast<const char*>(data), bytes);
    if (!out) throw std::runtime_error("evidence write failed");
}
// Reuse the connected-filter identity approach from the existing E03 field
// resolver. Friendly name alone is not proof of the target adapter.
static bool belongsToAdapter(IMMDeviceEnumerator* en, IMMDevice* endpoint,
                             const wchar_t* expected, const std::wstring& friendlyName,
                             std::ofstream& evidence) {
    ComPtr<IDeviceTopology> top;
    ComPtr<IConnector> connector;
    ComPtr<IMMDevice> filter;
    ComPtr<IPropertyStore> props;
    LPWSTR link = nullptr, id = nullptr;
    PROPVARIANT v;
    PropVariantInit(&v);
    HRESULT h = endpoint->GetId(&id);
    if (SUCCEEDED(h)) h = endpoint->Activate(__uuidof(IDeviceTopology), CLSCTX_ALL, nullptr,
                                             reinterpret_cast<void**>(top.GetAddressOf()));
    UINT count = 0;
    if (SUCCEEDED(h)) h = top->GetConnectorCount(&count);
    if (SUCCEEDED(h) && count != 1) h = E_UNEXPECTED;
    if (SUCCEEDED(h)) h = top->GetConnector(0, connector.GetAddressOf());
    if (SUCCEEDED(h)) h = connector->GetDeviceIdConnectedTo(&link);
    if (SUCCEEDED(h) && !link) h = E_UNEXPECTED;
    if (SUCCEEDED(h)) h = en->GetDevice(link, filter.GetAddressOf());
    if (SUCCEEDED(h)) h = filter->OpenPropertyStore(STGM_READ, props.GetAddressOf());
    if (SUCCEEDED(h)) h = props->GetValue(PKEY_Device_InstanceId, &v);
    if (SUCCEEDED(h) && (v.vt != VT_LPWSTR || !v.pwszVal)) h = E_UNEXPECTED;
    bool match = SUCCEEDED(h) && _wcsicmp(v.pwszVal, expected) == 0;
    auto utf8 = [](const wchar_t* value) {
        if (!value) return std::string{};
        int n = WideCharToMultiByte(CP_UTF8, 0, value, -1, nullptr, 0, nullptr, nullptr);
        if (n <= 0) return std::string{};
        std::string result(size_t(n), '\0');
        if (!WideCharToMultiByte(CP_UTF8, 0, value, -1, result.data(), n, nullptr, nullptr))
            return std::string{};
        result.pop_back();
        return result;
    };
    evidence << utf8(id) << '|' << utf8(link) << '|'
             << (SUCCEEDED(h) ? utf8(v.pwszVal) : "") << '|'
             << std::hex << static_cast<unsigned long>(h) << std::dec << '|' << match
             << '|' << utf8(friendlyName.c_str()) << '\n';
    PropVariantClear(&v);
    CoTaskMemFree(link);
    CoTaskMemFree(id);
    if (!evidence) throw std::runtime_error("endpoint identity evidence write failed");
    return match;
}
static ComPtr<IMMDevice> selectEndpoint(const wchar_t* adapter, const fs::path& directory) {
    ComPtr<IMMDeviceEnumerator> en;
    hr(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                         IID_PPV_ARGS(en.GetAddressOf())), "MMDeviceEnumerator");
    ComPtr<IMMDeviceCollection> coll;
    hr(en->EnumAudioEndpoints(eRender, DEVICE_STATE_ACTIVE, coll.GetAddressOf()), "render endpoints");
    UINT n = 0;
    hr(coll->GetCount(&n), "GetCount");
    ComPtr<IMMDevice> selected;
    std::ofstream identity(directory / L"EndpointIdentity.txt");
    identity << "EndpointId|FilterId|AdapterInstance|HRESULT|Match|FriendlyName\n";
    if (!identity) throw std::runtime_error("endpoint identity output failed");
    for (UINT i=0; i<n; ++i) {
        ComPtr<IMMDevice> d;
        hr(coll->Item(i, d.GetAddressOf()), "endpoint item");
        ComPtr<IPropertyStore> props;
        PROPVARIANT v;
        PropVariantInit(&v);
        std::wstring name;
        if (SUCCEEDED(d->OpenPropertyStore(STGM_READ, props.GetAddressOf())) &&
            SUCCEEDED(props->GetValue(PKEY_Device_FriendlyName, &v)) &&
            v.vt == VT_LPWSTR && v.pwszVal) name = v.pwszVal;
        PropVariantClear(&v);
        // Select by connected adapter identity first; preserve the literal
        // Windows display name before testing the exact approved name.
        if (belongsToAdapter(en.Get(), d.Get(), adapter, name, identity)) {
            if (selected) throw std::runtime_error("multiple active Sound Device endpoints");
            if (name != L"DSDPCM(Sound-Device)" && name != L"DSDPCM (Sound-Device)")
                throw std::runtime_error("Sound Device endpoint display name mismatch");
            selected = d;
        }
    }
    if (!selected) throw std::runtime_error("no active endpoint bound to the Sound Device adapter");
    return selected;
}
// STEP07: actual public-interface control/lifecycle checks on an idle,
// identity-checked isolated endpoint. No synthetic driver fault injection.
// Each event/OVERLAPPED/input/output remains owned until completion;
// never abandon pinned storage on timeout. These checks do not prove ACX EOS.
struct ControlRequest {
    HANDLE device;
    sdclient::Handle event;
    OVERLAPPED ov{};
    sdpcm::Input input{};
    std::vector<uint8_t> output;
    bool pending=false, finished=false;
    DWORD error=ERROR_SUCCESS, bytes=0;
    ControlRequest(HANDLE d, sdpcm::Input in, DWORD outputBytes)
        :device(d),event(CreateEventW(nullptr,TRUE,FALSE,nullptr)),input(in),output(outputBytes) {
        if(!event.get()) win(GetLastError(),"control test event");
        ov.hEvent=event.get();
    }
    ControlRequest(const ControlRequest&)=delete;
    ControlRequest& operator=(const ControlRequest&)=delete;
    ~ControlRequest() {
        if(pending) {
            CancelIoEx(device,&ov);
            DWORD ignored=0;
            // Wait for true completion before releasing input/output/OVERLAPPED.
            GetOverlappedResult(device,&ov,&ignored,TRUE);
        }
    }
    void start(DWORD code,DWORD inputBytes=sizeof(sdpcm::Input)) {
        if(pending||finished||inputBytes>sizeof(input)) throw std::runtime_error("control test request ownership");
        BOOL ok=DeviceIoControl(device,code,&input,inputBytes,
            output.empty()?nullptr:output.data(),static_cast<DWORD>(output.size()),&bytes,&ov);
        if(ok) {finished=true;error=ERROR_SUCCESS;return;}
        error=GetLastError();
        if(error==ERROR_IO_PENDING) {pending=true;error=ERROR_SUCCESS;}
        else finished=true;
    }
    void complete(DWORD timeout=2000) {
        if(finished) return;
        if(!pending) throw std::runtime_error("control test request not submitted");
        DWORD w=WaitForSingleObject(event.get(),timeout);
        if(w!=WAIT_OBJECT_0) throw std::runtime_error("control test completion deadline; safe cancellation/drain");
        BOOL ok=GetOverlappedResult(device,&ov,&bytes,FALSE);
        DWORD e=ok?ERROR_SUCCESS:GetLastError();
        if(!ok&&e==ERROR_IO_INCOMPLETE) throw std::runtime_error("control test completion still pending");
        error=e;pending=false;finished=true;
    }
    void cancel() {
        if(!pending) throw std::runtime_error("expected pending RECEIVE");
        if(!CancelIoEx(device,&ov)) win(GetLastError(),"CancelIoEx exact request");
        complete();
    }
};
struct ControlSession {
    sdclient::Handle device;
    sdpcm::Caps caps{};
    sdpcm::Input input{};
    ControlSession():device(CreateFileW(sdpcm::DevicePath,GENERIC_READ|GENERIC_WRITE,0,nullptr,
                                 OPEN_EXISTING,FILE_FLAG_OVERLAPPED,nullptr)) {
        if(device.get()==INVALID_HANDLE_VALUE) win(GetLastError(),"control test open");
        ControlRequest req(device.get(),{sdpcm::Version,sizeof(sdpcm::Input),0},sizeof(caps));
        req.start(sdpcm::GetCaps);req.complete();
        if(req.error||req.bytes!=sizeof(caps)) throw std::runtime_error("control test GET_CAPS");
        std::memcpy(&caps,req.output.data(),sizeof(caps));
        if(caps.version!=sdpcm::Version||caps.struct_bytes!=sizeof(caps)||!caps.session_id||
           caps.qpc_frequency!=uint64_t(freq)||caps.max_payload_bytes!=TestPayloadCap||
           caps.max_pending_requests!=TestCreditCap||caps.min_arm_credits!=2||caps.reserved||
           caps.max_retained_output_bytes!=uint64_t(TestCreditCap)*(sizeof(sdpcm::Record)+TestPayloadCap))
            throw std::runtime_error("control test caps contract");
        input={sdpcm::Version,sizeof(sdpcm::Input),caps.session_id};
    }
    sdpcm::Status status() {
        ControlRequest req(device.get(),input,sizeof(sdpcm::Status));
        req.start(sdpcm::GetStatus);req.complete();
        sdpcm::Status st{};
        if(req.error||req.bytes!=sizeof(st)) throw std::runtime_error("control test GET_STATUS");
        std::memcpy(&st,req.output.data(),sizeof(st));
        if(st.version!=sdpcm::Version||st.struct_bytes!=sizeof(st)||st.session_id!=input.session_id||
           st.state>sdpcm::StateFault||st.reason>sdpcm::ReasonClientCancel||
           st.status_flags||st.reserved||st.published_records>st.accepted_records||
           st.published_frames>st.accepted_frames) throw std::runtime_error("control test status ABI");
        return st;
    }
    void control(DWORD code) {
        ControlRequest req(device.get(),input,0);req.start(code);req.complete();
        if(req.error||req.bytes) throw std::runtime_error("control test command failed");
    }
    void waitQueued(unsigned expected) {
        auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(2);
        for(;;) {
            auto st=status();
            if(st.state!=sdpcm::StateOpen||st.accepted_records||st.published_records||
               st.in_flight_requests||st.accepted_frames||st.published_frames)
                throw std::runtime_error("unexpected source activity during idle control checks");
            if(st.pending_requests==expected) return;
            if(std::chrono::steady_clock::now()>=deadline) throw std::runtime_error("control test queue deadline");
            Sleep(1);
        }
    }
};
static void requireControl(bool value,const char* what) {
    if(!value) throw std::runtime_error(what);
}
static void runIdleControls(const fs::path& dir) {
    std::ofstream evidence(dir/L"ControlChecks.csv");
    evidence<<"scenario,error,bytes,session,state,reason,pending,inflight,accepted_records,published_records,accepted_frames,published_frames,result\n";
    auto record=[&](const char* name,DWORD err,DWORD bytes,const sdpcm::Status& st,bool ok) {
        evidence<<name<<','<<err<<','<<bytes<<','<<st.session_id<<','<<st.state<<','<<st.reason<<','
            <<st.pending_requests<<','<<st.in_flight_requests<<','<<st.accepted_records<<','
            <<st.published_records<<','<<st.accepted_frames<<','<<st.published_frames<<','<<(ok?"PASS":"FAIL")<<'\n';
        evidence.flush();
        requireControl(bool(evidence),"control evidence write failed");
        requireControl(ok,name);
    };
    auto idle=[](const sdpcm::Status& st,unsigned queued) {
        return st.state==sdpcm::StateOpen&&st.reason==sdpcm::ReasonNone&&
            st.pending_requests==queued&&!st.in_flight_requests&&!st.accepted_records&&
            !st.published_records&&!st.accepted_frames&&!st.published_frames;
    };
    auto terminal=[](const sdpcm::Status& st) {
        return st.state==sdpcm::StateStopped&&st.reason==sdpcm::ReasonClientStop&&
            sdclient::exactNormal(st)&&!st.pending_requests&&!st.in_flight_requests&&
            !st.accepted_records&&!st.published_records&&!st.accepted_frames&&!st.published_frames&&st.terminal_qpc;
    };
    uint64_t prior=0;
    {
        ControlSession c;prior=c.caps.session_id;
        save(dir/L"Caps.bin",&c.caps,sizeof(c.caps));
        const DWORD outBytes=sizeof(sdpcm::Record)+TestPayloadCap;
        auto rejected=[&](const char* name,DWORD op,sdpcm::Input in,DWORD inBytes,DWORD size,unsigned queued) {
            ControlRequest req(c.device.get(),in,size);req.start(op,inBytes);req.complete();
            auto st=c.status();
            record(name,req.error,req.bytes,st,req.error!=ERROR_SUCCESS&&req.bytes==0&&idle(st,queued));
        };
        record("C07_OPEN",0,0,c.status(),idle(c.status(),0));
        auto bad=c.input;bad.version++;
        rejected("C07_VERSION",sdpcm::GetStatus,bad,sizeof(bad),sizeof(sdpcm::Status),0);
        bad=c.input;bad.struct_bytes--;
        rejected("C07_STRUCT_BYTES",sdpcm::GetStatus,bad,sizeof(bad),sizeof(sdpcm::Status),0);
        rejected("C07_INPUT_LENGTH",sdpcm::GetStatus,c.input,sizeof(c.input)-1,sizeof(sdpcm::Status),0);
        bad=c.input;bad.session_id=0;
        rejected("C07_SESSION",sdpcm::GetStatus,bad,sizeof(bad),sizeof(sdpcm::Status),0);
        rejected("C07_ARM_NO_CREDIT",sdpcm::Arm,c.input,sizeof(c.input),0,0);
        rejected("C07_RECEIVE_SHORT",sdpcm::Receive,c.input,sizeof(c.input),outBytes-1,0);
        rejected("C07_RECEIVE_LONG",sdpcm::Receive,c.input,sizeof(c.input),outBytes+1,0);
        std::vector<std::unique_ptr<ControlRequest>> queued;
        for(unsigned i=0;i<TestCreditCap;++i) {
            auto req=std::make_unique<ControlRequest>(c.device.get(),c.input,outBytes);
            req->start(sdpcm::Receive);
            requireControl(req->pending,"expected preposted RECEIVE pending");
            queued.push_back(std::move(req));
            c.waitQueued(i+1);
        }
        auto st=c.status();
        record("C07_EIGHT_CREDITS",0,0,st,idle(st,TestCreditCap));
        rejected("C07_NINTH_REJECT",sdpcm::Receive,c.input,sizeof(c.input),outBytes,TestCreditCap);
        queued.back()->cancel();
        c.waitQueued(TestCreditCap-1);
        st=c.status();
        record("C06_IDLE_PENDING_CANCEL",queued.back()->error,queued.back()->bytes,st,
               queued.back()->error==ERROR_OPERATION_ABORTED&&!queued.back()->bytes&&idle(st,TestCreditCap-1));
        c.control(sdpcm::Stop);
        for(auto& req:queued) {
            req->complete();
            requireControl(req->error==ERROR_OPERATION_ABORTED&&!req->bytes,"STOP must cancel idle RECEIVE exactly once");
        }
        st=c.status();
        record("C05_STOP_DRAIN",0,0,st,terminal(st));
        save(dir/L"TerminalStatus.bin",&st,sizeof(st));
        c.control(sdpcm::Stop);auto again=c.status();
        record("C05_REPEAT_STOP",0,0,again,terminal(again)&&std::memcmp(&st,&again,sizeof(st))==0);
    } // completed requests destroyed before the device handle
    {
        ControlSession next;
        auto st=next.status();
        record("C05_RECONNECT",0,0,st,next.caps.session_id>prior&&idle(st,0));
        save(dir/L"ReconnectedCaps.bin",&next.caps,sizeof(next.caps));
        next.control(sdpcm::Stop);st=next.status();
        record("C05_RECONNECT_STOP",0,0,st,terminal(st));
    }
    std::ofstream result(dir/L"ControlResult.txt");
    result<<"IDLE_PUBLIC_CONTROL_GATE=PASS\n"
          <<"Scope=idle malformed IOCTL, exact RECEIVE length, 8/9 credit, pending cancel, STOP/drain/reconnect only\n"
          <<"Active_cancel_no_credit_EOS_power_source_release=NOT_COVERED\n";
    requireControl(bool(result),"control result write failed");
}

// Actual intentional credit exhaustion: two preposted receives, no
// repost, real exclusive/event render packets. P1 ETL must contain the
// accepted-but-unpublished packet; compare every delivered prefix byte.
// P2 is observed after controlled fault/STOP, never used for latency claims.
static void runNoCredit(IMMDevice* dev,const fs::path& dir,bool activeCancel=false) {
    // Reuse the actual fault/prefix path. A longer existing HQ period gives
    // the user-mode cancel operation a real scheduling window, not a guarantee.
    RequestedFrames=activeCancel?4800:480; RequestedHns=activeCancel?1000000:100000; FS=48000; ALIGN=4;
    ContainerBits=ValidBits=16; Encoding=1;
    auto o=open(dev,RequestedHns);
    requireControl(o.n==RequestedFrames,"no-credit exact negotiation");
    Handle event;event.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);
    if(!event.h) win(GetLastError(),"no-credit render event");
    hr(o.c->SetEventHandle(event.h),"no-credit SetEventHandle");
    ComPtr<IAudioRenderClient> render;
    hr(o.c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf())),"no-credit render service");
    ControlSession c;
    save(dir/L"Caps.bin",&c.caps,sizeof(c.caps));
    Trace trace(G2,dir/L"P1.etl");
    const DWORD outBytes=sizeof(sdpcm::Record)+TestPayloadCap;
    ControlRequest first(c.device.get(),c.input,outBytes),second(c.device.get(),c.input,outBytes);
    first.start(sdpcm::Receive);second.start(sdpcm::Receive);
    requireControl(first.pending&&second.pending,"no-credit prepost");
    std::unique_ptr<ControlRequest> cancelTarget;
    if(activeCancel){
        cancelTarget=std::make_unique<ControlRequest>(c.device.get(),c.input,outBytes);
        cancelTarget->start(sdpcm::Receive);
        requireControl(cancelTarget->pending,"active cancel prepost");
    }
    const unsigned credits=activeCancel?3:2;
    c.waitQueued(credits);c.control(sdpcm::Arm);
    auto armed=c.status();
    requireControl(armed.state==sdpcm::StateArmed&&armed.pending_requests==credits,"no-credit ARM state");
    const uint32_t seed=0xa5a5a5a5u ^ 0x01020305u;
    UINT32 sent=0;
    std::ofstream submits(dir/L"Submissions.csv");
    submits<<"seed,qpc_frequency,first_signal_frame,signal_frames,submit_qpc,submitted_frames\n";
    auto packet=[&]() {
        BYTE* p=nullptr;hr(render->GetBuffer(o.n,&p),"no-credit GetBuffer");
        for(UINT32 j=0;j<o.n;++j) sampleFrame(p+size_t(j)*ALIGN,sent+j,seed);
        auto t=qpc();hr(render->ReleaseBuffer(o.n,0),"no-credit ReleaseBuffer");
        submits<<seed<<','<<freq<<','<<sent<<','<<o.n<<','<<t<<','<<o.n<<'\n';
        submits.flush();requireControl(bool(submits),"no-credit submission evidence");
        sent+=o.n;
    };
    // Keep render submission on the existing event/packet loop. The cancel
    // observer must never consume a render event or delay its next submission.
    bool cancelObserved=!activeCancel;
    sdpcm::Status cancelBefore{},cancelAfter{};
    std::exception_ptr cancelError;
    std::thread cancelWorker;
    struct JoinGuard { std::thread& worker;
        ~JoinGuard(){if(worker.joinable())worker.join();}
    } joinGuard{cancelWorker};
    struct StopGuard { IAudioClient* client;bool active=false;
        ~StopGuard(){if(active)(void)client->Stop();}
    } guard{o.c.Get()};
    packet();
    if(activeCancel){
        cancelWorker=std::thread([&]{
            try {
                first.complete();
                requireControl(first.error==ERROR_SUCCESS&&first.bytes==sizeof(sdpcm::Record)+o.n*ALIGN,"active cancel prefix first completion");
                cancelBefore=c.status();
                requireControl(cancelBefore.state==sdpcm::StateRunning&&cancelBefore.reason==sdpcm::ReasonNone&&
                               cancelBefore.accepted_records==1&&cancelBefore.published_records==1&&cancelBefore.pending_requests==2&&
                               !cancelBefore.in_flight_requests,"active cancel window not observed");
                cancelTarget->cancel();
                cancelAfter=c.status();
                cancelObserved=cancelTarget->finished&&cancelTarget->error==ERROR_OPERATION_ABORTED&&cancelTarget->bytes==0&&
                               cancelAfter.state==sdpcm::StateRunning&&cancelAfter.reason==sdpcm::ReasonNone&&
                               cancelAfter.accepted_records==1&&cancelAfter.published_records==1&&cancelAfter.pending_requests==1&&
                               !cancelAfter.in_flight_requests;
            } catch (...) {cancelError=std::current_exception();}
        });
    }
    hr(o.c->Start(),"no-credit Start");guard.active=true;
    bool faultObserved=false;
    for(unsigned i=0;i<8;++i) {
        auto st=c.status();
        if(st.state==sdpcm::StateDraining||st.state==sdpcm::StateFault) {
            faultObserved=st.reason==sdpcm::ReasonNoCredit;break;
        }
        DWORD w=WaitForSingleObject(event.h,1000);
        if(w!=WAIT_OBJECT_0) throw std::runtime_error("no-credit render event timeout");
        st=c.status();
        if(st.state==sdpcm::StateDraining||st.state==sdpcm::StateFault) {
            faultObserved=st.reason==sdpcm::ReasonNoCredit;break;
        }
        packet();
    }
    {auto observed=c.status();if((observed.state==sdpcm::StateDraining||observed.state==sdpcm::StateFault)&&observed.reason==sdpcm::ReasonNoCredit)faultObserved=true;}
    hr(o.c->Stop(),"no-credit source Stop");guard.active=false;
    if(cancelWorker.joinable())cancelWorker.join();
    c.control(sdpcm::Stop);auto st=c.status();
    if(activeCancel){
        // Preserve the actual status snapshots and exact cancellation evidence
        // after the producer is stopped, not on its packet deadline.
        save(dir/L"CancelBeforeStatus.bin",&cancelBefore,sizeof(cancelBefore));
        save(dir/L"CancelAfterStatus.bin",&cancelAfter,sizeof(cancelAfter));
        std::ofstream evidence(dir/L"ActiveCancel.txt");
        evidence<<"cancel_error="<<cancelTarget->error<<"\ncancel_bytes="<<cancelTarget->bytes
                <<"\nactual_running_queued_cancel="<<cancelObserved<<"\n";
        if(cancelError){
            try {std::rethrow_exception(cancelError);}
            catch(const std::exception& e){evidence<<"observer_failure="<<e.what()<<'\n';}
            catch(...){evidence<<"observer_failure=unknown\n";}
        }
        requireControl(bool(evidence),"active cancel evidence write");
    }
    save(dir/L"TerminalStatus.bin",&st,sizeof(st));
    first.complete();uint64_t t0=qpc();second.complete();uint64_t t1=qpc();
    std::vector<uint8_t> p2;
    for(auto pair : {std::make_pair(&first,t0),std::make_pair(&second,t1)}) {
        auto& req=*pair.first;
        if(req.error==ERROR_SUCCESS&&req.bytes<=req.output.size()&&req.bytes>=sizeof(sdpcm::Record)) {
            append(p2,&pair.second,sizeof(pair.second));append(p2,req.output.data(),req.bytes);
        }
    }
    save(dir/L"P2.bin",p2.data(),p2.size());
    trace.stop();auto p1=loadP1(dir/L"P1.etl",c.caps.session_id);
    std::ofstream boundary(dir/L"Boundary.csv");
    boundary<<"version,seq,branch,qpc_lo,qpc_hi,session_lo,session_hi,packet,current,next,running,packet_count,slot_index,slot_valid,slot_packet,flags,eos_bytes,packet_bytes,block_align,eos_submitted,submission_fault,accepted_records,ntstatus,slot_bytes,slot_flags,source_attached\n";
    for(const auto& row:p1.boundary) {
        for(size_t i=0;i<row.size();++i) boundary<<(i?",":"")<<row[i];
        boundary<<'\n';
    }
    requireControl(bool(boundary),"no-credit boundary evidence");
    bool pass=cancelObserved&&!cancelError&&faultObserved&&st.state==sdpcm::StateFault&&st.reason==sdpcm::ReasonNoCredit&&
        st.accepted_records==3&&st.published_records==2&&st.accepted_frames==3ull*o.n&&
        st.published_frames==2ull*o.n&&st.first_missing_frame==2ull*o.n&&st.missing_frames==o.n&&
        st.terminal_qpc&&st.fault_acx_packet==2&&!st.pending_requests&&!st.in_flight_requests&&
        !trace.lost&&!p1.malformed&&!p1.boundaryMalformed&&p1.records.size()==3;
    std::ofstream result(dir/L"NoCreditResult.txt");
    result<<"fault_observed="<<faultObserved<<"\nstate="<<st.state<<"\nreason="<<st.reason
          <<"\naccepted_records="<<st.accepted_records<<"\npublished_records="<<st.published_records
          <<"\naccepted_frames="<<st.accepted_frames<<"\npublished_frames="<<st.published_frames
          <<"\nfirst_missing_frame="<<st.first_missing_frame<<"\nmissing_frames="<<st.missing_frames
          <<"\npending="<<st.pending_requests<<"\ninflight="<<st.in_flight_requests
          <<"\nfirst_error="<<first.error<<"\nsecond_error="<<second.error
          <<"\nfirst_bytes="<<first.bytes<<"\nsecond_bytes="<<second.bytes
          <<"\nETW_lost="<<trace.lost<<"\nmalformed="<<p1.malformed
          <<"\nboundary_malformed="<<p1.boundaryMalformed<<'\n';
    for(uint64_t seq=0;seq<3;++seq) {
        auto it=p1.records.find(seq);
        if(it==p1.records.end()) {pass=false;continue;}
        const auto& n=it->second;const auto& h=n.header;
        bool header=h.version==sdpcm::Version&&h.header_bytes==sizeof(h)&&
            h.session_id==c.caps.session_id&&h.record_seq==seq&&h.first_frame==seq*o.n&&
            h.acx_packet==seq&&h.flags==0&&h.frame_count==o.n&&h.payload_bytes==o.n*ALIGN&&
            h.sample_rate_hz==FS&&h.channels==2&&h.container_bits==16&&h.valid_bits==16&&
            h.block_align==ALIGN&&h.encoding==1&&h.channel_mask==ExpectedChannelMask&&
            h.avg_bytes_per_sec==FS*ALIGN&&h.qpc_frequency==uint64_t(freq)&&
            h.p1_qpc&&!h.reserved0&&!h.reserved1&&n.payload.size()==h.payload_bytes;
        if(!header) {pass=false;continue;}
        for(UINT32 j=0;j<o.n;++j) {
            uint8_t expected[4];sampleFrame(expected,static_cast<UINT32>(seq*o.n+j),seed);
            if(std::memcmp(expected,n.payload.data()+size_t(j)*ALIGN,ALIGN)) pass=false;
        }
        if(seq<2) {
            auto& req=seq==0?first:second;
            uint64_t observed=seq==0?t0:t1;
            if(req.error||req.bytes!=sizeof(h)+h.payload_bytes||h.p1_qpc>observed||
               std::memcmp(req.output.data(),&h,sizeof(h))||
               std::memcmp(req.output.data()+sizeof(h),n.payload.data(),h.payload_bytes)) pass=false;
        }
    }
    auto again=c.status();pass=pass&&std::memcmp(&st,&again,sizeof(st))==0;
    result<<"NO_CREDIT_EXACT_PREFIX_GATE="<<(pass?"PASS":"HOLD_OR_FAIL")
          <<"\nACTIVE_QUEUED_CANCEL_EXACT_PREFIX_GATE="<<(activeCancel?(pass?"PASS":"HOLD_OR_FAIL"):"NOT_RUN")
          <<"\nP2_observed_after_stop=1; no timing performance claim\n";
    requireControl(bool(result),"no-credit result evidence");
    requireControl(pass,"no-credit exact-prefix gate");
}

static bool compare(const TraceData& p1, const std::vector<uint8_t>& p2,
                    const sdpcm::Status& status, uint64_t lost,
                    UINT32 signalFrames, uint32_t seed, uint64_t submittedFrames,
                    const fs::path& directory, bool executionOk, bool statusValid, const std::vector<uint8_t>& p0) {
    uint64_t matched=0, modified=0, missing=0, extra=0, metadata=0;
    uint64_t p1Frames=0, p2Frames=0, p2Records=0, sequenceErrors=0, p0Bad=0;
    uint64_t duplicateRecords=0, outOfOrderRecords=0, gapRecords=0, hsErrors=0, actualP0Errors=0, p0p1Errors=0;
    uint64_t p1Seq=0, p1First=0;
    for (const auto& kv : p1.records) {
        const auto& h = kv.second.header;
        if (kv.first != p1Seq || h.first_frame != p1First) ++sequenceErrors;
        ++p1Seq;
        p1First += h.frame_count;
        if(h.block_align!=ALIGN || p1Frames+h.frame_count>p0.size()/ALIGN || kv.second.payload.size()!=uint64_t(h.frame_count)*ALIGN) ++p0p1Errors;
        else for(uint32_t i=0;i<h.frame_count;++i) if(std::memcmp(p0.data()+size_t(p1Frames+i)*ALIGN,kv.second.payload.data()+size_t(i)*ALIGN,ALIGN)) ++p0p1Errors;
        p1Frames += h.frame_count;
    }
    std::ofstream timing(directory / L"P2_observations.csv");
    timing << "record_seq,first_frame,frame_count,p1_qpc,p2_qpc,qpc_frequency,acx_packet,flags\n";
    if (!timing) throw std::runtime_error("timing output");
    size_t offset=0;
    std::map<uint64_t,bool> seen;
    while (offset < p2.size()) {
        if (p2.size()-offset < sizeof(uint64_t)+sizeof(sdpcm::Record)) {
            ++sequenceErrors; break;
        }
        uint64_t observed{};
        sdpcm::Record h{};
        std::memcpy(&observed,p2.data()+offset,sizeof(observed)); offset+=sizeof(observed);
        std::memcpy(&h,p2.data()+offset,sizeof(h)); offset+=sizeof(h);
        if (h.payload_bytes > p2.size()-offset || !h.block_align ||
            uint64_t(h.frame_count)*h.block_align!=h.payload_bytes) {
            ++sequenceErrors; break;
        }
        const uint8_t* payload=p2.data()+offset;
        if (!seen.emplace(h.record_seq,true).second) ++duplicateRecords;
        if (h.record_seq < p2Records) ++outOfOrderRecords;
        if (h.record_seq > p2Records) ++gapRecords;
        if (h.record_seq!=p2Records || h.first_frame!=p2Frames) ++sequenceErrors;
        auto it=p1.records.find(h.record_seq);
        if (it==p1.records.end()) extra+=h.frame_count;
        else {
            const auto& n=it->second;
            if (std::memcmp(&n.header,&h,sizeof(h))) ++metadata;
            if (n.header.block_align!=h.block_align || n.payload.size()!=n.header.payload_bytes) {
                ++metadata;
            } else {
                uint32_t common=std::min(n.header.frame_count,h.frame_count);
                for (uint32_t i=0;i<common;++i) {
                    if (std::memcmp(n.payload.data()+size_t(i)*h.block_align,
                                    payload+size_t(i)*h.block_align,h.block_align)) ++modified;
                    else ++matched;
                }
                missing+=n.header.frame_count-common;
                extra+=h.frame_count-common;
            }
        }
        if(h.frame_count!=ActualH) ++hsErrors;
        if(h.block_align!=ALIGN || p2Frames+h.frame_count>p0.size()/ALIGN) ++actualP0Errors;
        else for(uint32_t i=0;i<h.frame_count;++i) if(std::memcmp(p0.data()+size_t(p2Frames+i)*ALIGN,payload+size_t(i)*ALIGN,ALIGN)) ++actualP0Errors;
        if ((ActualH && h.frame_count!=ActualH) || h.sample_rate_hz!=FS || h.block_align!=ALIGN || h.channels!=2 ||
            h.container_bits!=ContainerBits || h.valid_bits!=ValidBits || h.encoding!=Encoding ||
            h.avg_bytes_per_sec!=FS*ALIGN || h.channel_mask!=ExpectedChannelMask || h.qpc_frequency!=uint64_t(freq)) ++p0Bad;
        else for (uint32_t i=0;i<h.frame_count;++i) {
            uint8_t expected[8]{};
            uint64_t index=p2Frames+i;
            if(index<signalFrames) sampleFrame(expected,static_cast<UINT32>(index),seed);
            if (std::memcmp(expected,payload+size_t(i)*ALIGN,ALIGN)) ++p0Bad;
        }
        timing << h.record_seq << ',' << h.first_frame << ',' << h.frame_count << ','
               << h.p1_qpc << ',' << observed << ',' << h.qpc_frequency << ','
               << h.acx_packet << ',' << h.flags << '\n';
        p2Frames+=h.frame_count;
        ++p2Records;
        offset+=h.payload_bytes;
    }
    for (const auto& kv:p1.records)
        if (!seen.count(kv.first)) missing+=kv.second.header.frame_count;
    if (!timing) throw std::runtime_error("timing output failed");
    // P1/P2 comparison never trims any record or frame. P0 separately checks the
    // R20 deterministic signal and at most two explicit source-submitted zero tails.
    bool pass=executionOk && statusValid && sdclient::exactNormal(status) && !status.pending_requests && !status.in_flight_requests && p1Frames>0 &&
        !duplicateRecords && !outOfOrderRecords && !gapRecords &&
        !lost && !p1.malformed && !p1.boundaryMalformed && !modified && !missing && !extra && !metadata &&
        !sequenceErrors && !p0Bad && !actualP0Errors && !p0p1Errors && !hsErrors && matched==p1Frames && matched==p2Frames &&
        p1.records.size()==p2Records && p1.records.size()==status.accepted_records &&
        p1Frames==status.accepted_frames && p2Frames>=signalFrames &&
        p2Frames<=submittedFrames;
    std::ofstream report(directory/L"Results.txt");
    report << "P1_records=" << p1.records.size() << "\nP2_records=" << p2Records
           << "\nP1_frames=" << p1Frames << "\nP2_frames=" << p2Frames
           << "\nmatched_frames=" << matched << "\nmodified_frames=" << modified
           << "\nmissing_frames=" << missing << "\nextra_frames=" << extra
           << "\nmetadata_mismatches=" << metadata << "\nsequence_errors=" << sequenceErrors
           << "\nduplicate_records=" << duplicateRecords << "\nout_of_order_records=" << outOfOrderRecords
           << "\nsequence_gap_records=" << gapRecords << "\nexecution_ok=" << executionOk
           << "\nH_actual="<<ActualH<<"\nH_target="<<RequestedFrames<<"\nH_S_errors="<<hsErrors<<"\nH_S="<<(p2Records&&!hsErrors?"MATCH":"MISMATCH_OR_UNOBSERVED")<<"\nP0_P1_errors="<<p0p1Errors<<"\nP0_P2_errors="<<actualP0Errors<<"\nP0_submitted_frames="<<submittedFrames<<"\nP0_signal_frames="<<signalFrames<<"\nP0_complete_submission_match="<<(p0p1Errors==0&&actualP0Errors==0&&p1Frames==submittedFrames&&p2Frames==submittedFrames?"MATCH":"NOT_FULLY_OBSERVED_OR_MISMATCH")<<"\nP0_unobserved_signal_frames="<<(signalFrames>p2Frames?signalFrames-p2Frames:0)<<"\nP0_unobserved_terminal_tail_frames="<<(submittedFrames>std::max<uint64_t>(p2Frames,signalFrames)?submittedFrames-std::max<uint64_t>(p2Frames,signalFrames):0)<<"\nP0_signal_or_tail_errors=" << p0Bad << "\nETW_lost=" << lost
           << "\nmalformed_events=" << p1.malformed << "\nterminal_status_valid=" << statusValid;
    if (statusValid) report << "\nterminal_state=" << status.state
           << "\nterminal_reason=" << status.reason << "\naccepted_records=" << status.accepted_records
           << "\naccepted_frames=" << status.accepted_frames << "\npublished_records=" << status.published_records
           << "\npublished_frames=" << status.published_frames << "\nfirst_missing_frame=" << status.first_missing_frame
           << "\nstatus_missing_frames=" << status.missing_frames
           << "\npending_requests=" << status.pending_requests << "\nin_flight_requests=" << status.in_flight_requests;
    else report << "\nterminal_state=UNAVAILABLE";
    report << "\nP1_P2_AND_SYNTHETIC_SIGNAL=" << (pass?"PASS":"HOLD_OR_FAIL") << '\n';
    if (!report) throw std::runtime_error("result output failed");
    std::cout << "P1_frames=" << p1Frames << " P2_frames=" << p2Frames
              << " exact_matched=" << matched << " gate=" << (pass?"PASS":"HOLD_OR_FAIL") << '\n';
    return pass;
}
// Reuse actual P0 submit and P1/P2 records, not nominal delay or
// sum of percentiles. T01/T02 weighted by actual signal frames; T12
// per observed record, including explicit tails. "Higher" quantile.
struct WeightedDelay { double ms; uint64_t weight; };
static double delayQuantile(std::vector<WeightedDelay>& v,double p) {
    if(v.empty()) throw std::runtime_error("empty delay distribution");
    std::sort(v.begin(),v.end(),[](const auto& a,const auto& b){return a.ms<b.ms;});
    uint64_t count=0;
    for(const auto& row:v) count+=row.weight;
    if(!count) throw std::runtime_error("zero delay distribution weight");
    const uint64_t index=static_cast<uint64_t>(std::ceil(p*double(count-1)));
    uint64_t sum=0;
    for(const auto& row:v) {sum+=row.weight;if(sum>index)return row.ms;}
    throw std::runtime_error("delay distribution rank");
}
static void writeDelayMetrics(const std::vector<Submit>& subs,const std::vector<uint8_t>& p2,
                              UINT32 signalFrames,const fs::path& dir) {
    std::map<uint64_t,Submit> signal;
    for(const auto& sub:subs) if(sub.count) {
        if(!signal.emplace(sub.first,sub).second) throw std::runtime_error("duplicate P0 signal mapping");
    }
    std::vector<WeightedDelay> t01,t12,t02;
    std::ofstream rows(dir/L"DelayObservations.csv");
    rows<<"record_seq,first_frame,signal_weight,p0_submit_qpc,p1_qpc,p2_qpc,t01_ms,t12_ms,t02_ms\n";
    rows<<std::setprecision(12);
    uint64_t weighted=0;size_t offset=0;
    while(offset<p2.size()) {
        if(p2.size()-offset<sizeof(uint64_t)+sizeof(sdpcm::Record)) throw std::runtime_error("truncated delay observation");
        uint64_t observed=0;sdpcm::Record h{};
        std::memcpy(&observed,p2.data()+offset,sizeof(observed));offset+=sizeof(observed);
        std::memcpy(&h,p2.data()+offset,sizeof(h));offset+=sizeof(h);
        if(h.payload_bytes>p2.size()-offset||h.qpc_frequency!=uint64_t(freq)||observed<h.p1_qpc)
            throw std::runtime_error("delay observation QPC/bounds");
        const double d12=1000.0*double(observed-h.p1_qpc)/double(freq);
        t12.push_back({d12,1});
        if(h.first_frame<signalFrames) {
            auto it=signal.find(h.first_frame);
            if(it==signal.end()||!it->second.count||it->second.count>h.frame_count||
               it->second.t<=0||h.p1_qpc<uint64_t(it->second.t))
                throw std::runtime_error("P0/P1 frame mapping/QPC mismatch");
            const auto w=it->second.count;const uint64_t p0=it->second.t;
            const double d01=1000.0*double(h.p1_qpc-p0)/double(freq);
            const double d02=1000.0*double(observed-p0)/double(freq);
            t01.push_back({d01,w});t02.push_back({d02,w});weighted+=w;signal.erase(it);
            rows<<h.record_seq<<','<<h.first_frame<<','<<w<<','<<p0<<','<<h.p1_qpc<<','<<observed<<','
                <<d01<<','<<d12<<','<<d02<<'\n';
        } else {
            rows<<h.record_seq<<','<<h.first_frame<<",0,,"<<h.p1_qpc<<','<<observed<<",,"<<d12<<",\n";
        }
        offset+=h.payload_bytes;
    }
    if(!rows||!signal.empty()||weighted!=signalFrames||t01.empty()||t12.empty())
        throw std::runtime_error("incomplete P0/P1/P2 delay mapping");
    std::ofstream report(dir/L"DelayMetrics.csv");
    report<<"metric,measurement_status,records,weight,p50_ms,p99_ms,max_ms\n"<<std::setprecision(12);
    auto write=[&](const char* name,std::vector<WeightedDelay>& v,uint64_t w) {
        const double med=delayQuantile(v,.5),p99=delayQuantile(v,.99),mx=delayQuantile(v,1);
        report<<name<<",MEASURED,"<<v.size()<<','<<w<<','<<med<<','<<p99<<','<<mx<<'\n';
    };
    write("T01",t01,weighted);write("T12",t12,t12.size());write("T02",t02,weighted);
    if(!report) throw std::runtime_error("delay metrics write failed");
}

int wmain(int argc, wchar_t** argv) {
    const bool probe=argc==4 && std::wstring(argv[2])==L"--identify-only";
    const bool controls=argc==4 && std::wstring(argv[2])==L"--confirm-isolated-control";
    const bool noCredit=argc==4 && std::wstring(argv[2])==L"--confirm-isolated-no-credit";
    const bool activeCancel=argc==4 && std::wstring(argv[2])==L"--confirm-isolated-active-cancel";
    if ((argc!=11 && !probe) || (argc!=4 && argc!=11) || (!probe && std::wstring(argv[2])!=L"--confirm-isolated-synthetic") || !argv[3][0]) {
        std::cerr << "Usage: PcmStep04Test.exe NEW_OUTPUT_DIRECTORY --confirm-isolated-synthetic ADAPTER_INSTANCE_ID [rate containerBits validBits encoding seconds loadThreads [requestedFrames]]\n"
                     "Idle public ABI: --confirm-isolated-control ADAPTER_INSTANCE_ID; intentional no-credit: --confirm-isolated-no-credit ADAPTER_INSTANCE_ID\n"
                     "Only an approved isolated test host with the separately built synthetic-trace driver.\n"
                     "Close all other audio sources. No driver install or system change is performed here.\n";
        return 2;
    }
    fs::path dir=argv[1];
    HRESULT com=CoInitializeEx(nullptr, COINIT_MULTITHREADED);
    if (FAILED(com)) return 2;
    int exitCode=2;
    bool created=false;
    try {
        if (fs::exists(dir) || !fs::create_directories(dir)) throw std::runtime_error("output must be a new directory");
        created=true;
        configure(argc,argv);
        LARGE_INTEGER q{};
        if(!QueryPerformanceFrequency(&q)||q.QuadPart<=0) throw std::runtime_error("QPC frequency unavailable");freq=q.QuadPart;
        auto d=selectEndpoint(argv[3], dir);
        if(probe) {
            // Read-only topology/name check, no audio client, trace, or consumer.
            d.Reset();
            CoUninitialize();
            return 0;
        }
        if(controls || noCredit || activeCancel) {
            if(controls) runIdleControls(dir);else runNoCredit(d.Get(),dir,activeCancel);
            d.Reset();CoUninitialize();return 0;
        }
        { std::ofstream out(dir/L"Negotiation.txt"); out<<"requested_frames="<<(RequestedFrames?RequestedFrames:72)<<"\nrequested_100ns="<<RequestedHns<<'\n'; if(!out)throw std::runtime_error("negotiation evidence write failed"); }
        // HQ03: read-only device period before Initialize; no stream is started here.
        {
            auto query=activate(d.Get());
            REFERENCE_TIME def=0,min=0;
            HRESULT periodHr=query->GetDevicePeriod(&def,&min);
            std::ofstream period(dir/L"DevicePeriod.txt");
            period<<"get_device_period_hr=0x"<<std::hex<<static_cast<uint32_t>(periodHr)<<std::dec
                  <<"\ndefault_hns="<<def<<"\nminimum_hns="<<min<<'\n';
            if(!period)throw std::runtime_error("device period evidence write failed");
            period.close();
            hr(periodHr,"GetDevicePeriod");
            // Record live minimum, but obtain the actual Initialize HRESULT even below it.
            std::cout<<"DEVICE_PERIOD_DEFAULT_HNS="<<def<<" MINIMUM_HNS="<<min<<'\n';
        }
        Opened o{};
        { std::ofstream log(dir/L"Negotiation.txt",std::ios::app); negotiation=&log;
          try{o=open(d.Get(),RequestedHns);}catch(...){negotiation=nullptr;throw;} negotiation=nullptr; }
        ActualH=o.n;
        { std::ofstream out(dir/L"Negotiation.txt",std::ios::app); out<<"negotiated_frames="<<o.n<<'\n'; if(!out)throw std::runtime_error("negotiation evidence write failed"); }
        // Differing negotiated H is measured, not a target-combination PASS.
        Handle e;
        e.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);
        if (!e.h) win(GetLastError(),"CreateEvent render");
        hr(o.c->SetEventHandle(e.h),"SetEventHandle");
        ComPtr<IAudioRenderClient> render;
        hr(o.c->GetService(__uuidof(IAudioRenderClient),
                            reinterpret_cast<void**>(render.GetAddressOf())),"GetService render");
        Trace trace(G2,dir/L"P1.etl");
        sdclient::Client consumer;
        // R5.1: keep the published cap and one in-flight accounting headroom.
        if (consumer.caps().max_payload_bytes != TestPayloadCap || consumer.caps().max_pending_requests != TestCreditCap ||
            consumer.caps().max_retained_output_bytes != uint64_t(TestCreditCap) * (sizeof(sdpcm::Record) + TestPayloadCap))
            throw std::runtime_error("integrated candidate capacity contract mismatch");
        save(dir/L"Caps.bin", &consumer.caps(), sizeof(consumer.caps()));
        consumer.prepare(7);
        const unsigned actualCredits=static_cast<unsigned>(std::min<uint64_t>(7, std::min<uint64_t>(consumer.caps().max_pending_requests, consumer.caps().max_retained_output_bytes/(sizeof(sdpcm::Record)+consumer.caps().max_payload_bytes))-1));
        consumer.arm();
        UINT32 total=0; const UINT32 capacityFrames=FS*(Seconds+20)+4*o.n;
        std::atomic<uint64_t> firstP2{0}, lastP2{0};
        const uint32_t seed=0xa5a5a5a5u ^ 0x01020305u;
        std::vector<Submit> subs;
        subs.reserve(capacityFrames/o.n+4);
        std::vector<uint8_t> p0; p0.reserve(size_t(capacityFrames)*ALIGN);
        std::vector<uint8_t> p2;
        p2.reserve(size_t(capacityFrames/o.n+32)*(sizeof(uint64_t)+sizeof(sdpcm::Record)+o.n*ALIGN));
        // Measure the live test process (producer + receiver + trace control)
        // and machine-wide CPU separately. This is NOT driver-only accounting.
        struct ResourceSample { uint64_t qpc,process100ns,idle100ns,kernel100ns,user100ns,ws,privateBytes,peakWs; };
        auto ft=[](FILETIME t)->uint64_t{return uint64_t(t.dwLowDateTime)|(uint64_t(t.dwHighDateTime)<<32);};
        bool resourceValid=true;
        auto snapshot=[&](){
            FILETIME a{},b{},k{},u{},idle{},sk{},su{};
            PROCESS_MEMORY_COUNTERS_EX mem{};mem.cb=sizeof(mem);
            if(!GetProcessTimes(GetCurrentProcess(),&a,&b,&k,&u)||
               !GetSystemTimes(&idle,&sk,&su)||
               !GetProcessMemoryInfo(GetCurrentProcess(),reinterpret_cast<PROCESS_MEMORY_COUNTERS*>(&mem),sizeof(mem)))
                resourceValid=false;
            return ResourceSample{uint64_t(qpc()),ft(k)+ft(u),ft(idle),ft(sk),ft(su),
                mem.WorkingSetSize,mem.PrivateUsage,mem.PeakWorkingSetSize};
        };
        std::vector<ResourceSample> resource;resource.reserve(Seconds+10);
        resource.push_back(snapshot());
        // One ordinary-priority CPU worker, no affinity or OS/power changes.
        // Bounded 1-thread load, actual CPU deltas recorded, not a saturation claim.
        std::atomic<bool> loadStop{false};
        std::thread load;
        struct JoinLoad {std::atomic<bool>& stop;std::thread& thread;
            ~JoinLoad(){stop.store(true);if(thread.joinable())thread.join();}
        } joinLoad{loadStop,load};
        if(LoadThreads) load=std::thread([&]{
            volatile uint64_t value=1;
            while(!loadStop.load(std::memory_order_relaxed))
                for(unsigned i=0;i<4096;++i) value=value*6364136223846793005ull+1;
        });
        // Elevate only the receiver thread using the same MMCSS class as the producer.
        // Register before source RUN; failure is explicit, not a silently different load test.
        struct ReceiverMmcss {
            HANDLE handle=nullptr;
            ~ReceiverMmcss(){if(handle) AvRevertMmThreadCharacteristics(handle);}
        } receiverMmcss;
        DWORD receiverTask=0;
        receiverMmcss.handle=AvSetMmThreadCharacteristicsW(L"Pro Audio", &receiverTask);
        if(!receiverMmcss.handle) win(GetLastError(),"receiver MMCSS Pro Audio");
        // R6.1: controlled receiver-only relative priority; no timing boundary change.
        wchar_t priorityText[16]{};
        const DWORD priorityLen=GetEnvironmentVariableW(L"SDPCM_R61_RECEIVER_PRIORITY",priorityText,16);
        if(!priorityLen || priorityLen>=16)
            throw std::runtime_error("R6.1 receiver priority must be NORMAL or HIGH");
        const std::wstring priorityName(priorityText);
        if(priorityName!=L"NORMAL" && priorityName!=L"HIGH")
            throw std::runtime_error("R6.1 invalid receiver priority");
        const bool receiverHigh=priorityName==L"HIGH";
        if(!AvSetMmThreadPriority(receiverMmcss.handle,receiverHigh?AVRT_PRIORITY_HIGH:AVRT_PRIORITY_NORMAL))
            win(GetLastError(),"receiver MMCSS relative priority");
        {
            std::ofstream out(dir/L"ConsumerScheduling.txt");
            out<<"requested_credits=7\n"; 
            out<<"actual_credits="<<actualCredits<<"\nreceiver_mmcss=Pro Audio\nreceiver_mmcss_registered=1\n";
            out<<"receiver_relative_priority="<<(receiverHigh?"HIGH":"NORMAL")<<"\nreceiver_priority_applied=1\n";
            if(!out) throw std::runtime_error("consumer scheduling evidence write failed");
        }
        std::atomic<bool> done{false}, abort{false};
        std::exception_ptr producerError;
        HRESULT startHr=E_PENDING, stopHr=E_PENDING;
        uint64_t startTick=0, stopTick=0;
        std::thread producer([&] {
            HRESULT init=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
            bool started=false;
            DWORD task=0;
            HANDLE mm=nullptr;
            try {
                hr(init,"producer COM");
                mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
                UINT32 sent=0;
                auto packet=[&](bool tail) {
                    BYTE* p=nullptr;
                    hr(render->GetBuffer(o.n,&p),"GetBuffer");
                    UINT32 n=tail?0:o.n;
                    for (UINT32 j=0;j<n;++j) {
                        sampleFrame(p+size_t(ALIGN)*j,sent+j,seed);
                    }
                    if (n<o.n) std::memset(p+size_t(ALIGN)*n,0,size_t(ALIGN)*(o.n-n));
                    const size_t old=p0.size();
                    append(p0,p,size_t(o.n)*ALIGN);
                    LONGLONG t=qpc();auto releaseHr=render->ReleaseBuffer(o.n,0);const auto after=qpc();
                    if(FAILED(releaseHr)){p0.resize(old);hr(releaseHr,"ReleaseBuffer");}
                    subs.push_back({sent,n,t,after});
                    sent+=n;
                };
                auto wait=[&] {
                    DWORD w=WaitForSingleObject(e.h,3000);
                    if (w!=WAIT_OBJECT_0 || abort.load()) throw std::runtime_error("render event timeout or abort");
                };
                packet(false);
                startHr=o.c->Start();startTick=qpc();hr(startHr,"Start"); started=true;
                while (!firstP2.load() || uint64_t(qpc())<firstP2.load()+uint64_t(freq)*Seconds) {
                    wait(); if(sent+o.n>capacityFrames-3*o.n)throw std::runtime_error("observation capacity deadline"); packet(false);
                }
                total=sent;
                for (int k=0;k<2;++k) { wait(); packet(true); }
                wait();
                stopHr=o.c->Stop();stopTick=qpc();hr(stopHr,"Stop"); started=false;
            } catch (...) {
                producerError=std::current_exception();
                if (started) (void)o.c->Stop();
            }
            if (mm) AvRevertMmThreadCharacteristics(mm);
            if (SUCCEEDED(init)) CoUninitialize();
            done.store(true);
        });
        sdclient::Consumer receive=[&](const sdpcm::Record& h,uint64_t observed,const uint8_t* pcm) {
            append(p2,&observed,sizeof(observed));
            append(p2,&h,sizeof(h));
            append(p2,pcm,h.payload_bytes);
            if(h.frame_count){uint64_t zero=0;firstP2.compare_exchange_strong(zero,observed);lastP2.store(observed);}
        };
        std::exception_ptr readError;
        try {
            auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(Seconds+20);
            while (!done.load()) {
                bool progress=consumer.pump(100,receive);
                if(qpc()-static_cast<LONGLONG>(resource.back().qpc)>=freq) resource.push_back(snapshot());
                if (!progress || consumer.aborted()) {
                    auto s=consumer.status();
                    if (s.state==sdpcm::StateFault) { abort.store(true); break; }
                }
                if (std::chrono::steady_clock::now()>deadline) throw std::runtime_error("producer deadline");
            }
        } catch (...) { readError=std::current_exception(); abort.store(true); }
        producer.join();
        // Account for every successfully released signal block even on exception.
        // Only explicit successful zero-drain submissions are excluded from signalFrames.
        total=0;
        for(const auto& sub:subs) total+=sub.count;
        {std::ofstream log(dir/L"RunApi.txt");log<<"start_hr=0x"<<std::hex<<uint32_t(startHr)<<"\nstop_hr=0x"<<uint32_t(stopHr)<<std::dec<<"\nstart_return_qpc="<<startTick<<"\nstop_return_qpc="<<stopTick<<'\n';}
        loadStop.store(true);if(load.joinable())load.join();
        sdpcm::Status terminal{};
        bool statusValid=false;
        std::exception_ptr terminalError;
        try { terminal=consumer.stopAndDrain(receive); statusValid=true; }
        catch (...) { terminalError=std::current_exception(); }
        // Evidence only; preserve original error, do not retry or bypass STOP.
        {
            std::ofstream errors(dir/L"ExecutionErrors.txt");
            auto describe=[&](const char* stage, const std::exception_ptr& error) {
                errors<<stage<<'=';
                if(!error) errors<<"NONE";
                else {
                    try { std::rethrow_exception(error); }
                    catch(const std::exception& e) { errors<<e.what(); }
                    catch(...) { errors<<"NON_STD_EXCEPTION"; }
                }
                errors<<'\n';
            };
            describe("producer",producerError);
            describe("receiver",readError);
            describe("stop_and_drain",terminalError);
            errors<<"terminal_status_valid="<<statusValid<<'\n';
            if(!errors) throw std::runtime_error("exception evidence write failed");
        }
        if(receiverMmcss.handle) {
            if(!AvRevertMmThreadCharacteristics(receiverMmcss.handle)) resourceValid=false;
            else receiverMmcss.handle=nullptr;
        }
        resource.push_back(snapshot());
        trace.stop();
        {
            std::ofstream out(dir/L"Resources.csv");
            out<<"qpc,process_cpu_100ns,system_idle_100ns,system_kernel_100ns,system_user_100ns,working_set_bytes,private_bytes,peak_working_set_bytes\n";
            for(const auto& x:resource)
                out<<x.qpc<<','<<x.process100ns<<','<<x.idle100ns<<','<<x.kernel100ns<<','<<x.user100ns<<','<<x.ws<<','<<x.privateBytes<<','<<x.peakWs<<'\n';
            if(!out) resourceValid=false;
        }
        save(dir/L"P0.bin",p0.data(),p0.size());
        save(dir/L"P2.bin",p2.data(),p2.size());
        if (statusValid) save(dir/L"TerminalStatus.bin",&terminal,sizeof(terminal));
        std::ofstream sf(dir/L"Submissions.csv");
        sf<<"seed,qpc_frequency,first_signal_frame,signal_frames,submit_qpc,submitted_frames,release_success_qpc,getbuffer_hresult,release_hresult\n";
        for (const auto& sub:subs)
            sf<<seed<<','<<freq<<','<<sub.first<<','<<sub.count<<','<<sub.t<<','<<o.n<<','<<sub.after<<",0,0\n";
        if (!sf) throw std::runtime_error("submission output failed");
        sf.close();
        std::ofstream context(dir/L"Context.txt");
        context<<"sample_rate="<<FS<<"\nchannels=2\ncontainer_bits="<<ContainerBits<<"\nvalid_bits="<<ValidBits<<"\nencoding="<<Encoding<<"\nseconds="<<Seconds<<"\nload_threads="<<LoadThreads<<"\nrequested_100ns="<<RequestedHns<<"\nnegotiated_frames="<<o.n
               <<"\nqpc_frequency="<<freq<<"\nsession_id="<<consumer.caps().session_id
               <<"\nmax_payload="<<consumer.caps().max_payload_bytes
               <<"\nmax_requests="<<consumer.caps().max_pending_requests
               <<"\nmax_retained_output_bytes="<<consumer.caps().max_retained_output_bytes
               <<"\nwindow_start_qpc="<<firstP2.load()<<"\nwindow_cutoff_qpc="<<(firstP2.load()?firstP2.load()+uint64_t(freq)*Seconds:0)<<"\nlast_p2_qpc="<<lastP2.load()<<"\nactual_signal_frames="<<total<<"\nexpected_channel_mask="<<ExpectedChannelMask
               <<"\ntrace_lost="<<trace.lost<<"\nresource_counters_valid="<<resourceValid<<"\naborted_requests="<<consumer.aborted()<<'\n';
        context.close();
        // Decode native trace even if STOP/drain failed. Terminal gate remains mandatory.
        auto p1=loadP1(dir/L"P1.etl",consumer.caps().session_id);
        {
            std::ofstream out(dir/L"Boundary.csv");
            out<<"version,seq,branch,qpc_lo,qpc_hi,session_lo,session_hi,packet,current,next,running,packet_count,slot_index,slot_valid,slot_packet,flags,eos_bytes,packet_bytes,block_align,eos_submitted,submission_fault,accepted_records,ntstatus,slot_bytes,slot_flags,source_attached\n";
            for (const auto& row:p1.boundary) {
                for (size_t i=0;i<row.size();++i) out<<(i?",":"")<<row[i];
                out<<'\n';
            }
            if (!out) throw std::runtime_error("boundary diagnostic output failed");
            std::ofstream summary(dir/L"BoundaryStatus.txt");
            summary<<"events="<<p1.boundary.size()<<"\nmalformed="<<p1.boundaryMalformed<<"\ntrace_lost="<<trace.lost<<'\n';
        }
        const bool windowComplete=firstP2.load() && lastP2.load()>=firstP2.load()+uint64_t(freq)*Seconds;
        bool pass=compare(p1,p2,terminal,trace.lost,total,seed,uint64_t(subs.size())*o.n,dir,!producerError && !readError && !terminalError && windowComplete,statusValid,p0);
        // R1 descent: measure clock on full signal packets, without applying
        // any historical timing acceptance limits. PCM gate stays independent.
        bool delayValid=false;
        if(pass)try{writeDelayMetrics(subs,p2,total,dir);delayValid=true;}catch(const std::exception& e){std::ofstream(dir/L"DelayFailure.txt")<<e.what();}
        const bool unexpectedSubmissionFault=std::any_of(p1.boundary.begin(),p1.boundary.end(),[](const auto& row){return row[2]==11||row[2]==13||row[2]==31;});
        // P02/P03/P04: fixed observed window, independent P1 and P2 clocks, no extra gate.
        for(bool useP2:{false,true}) {
            uint64_t firstQ=0,lastQ=0,firstFrame=0,lastFrame=0,intervals=0,gaps=0,bad=0,records=0;
            double minGap=0,maxGap=0,sumGap=0,minPhase=0,maxPhase=0;
            std::vector<double> jit;
            const double nominal=1000.0*ActualH/FS;
            size_t pos=0;
            while(pos<p2.size()) {
                if(p2.size()-pos<sizeof(uint64_t)+sizeof(sdpcm::Record)){++bad;break;}
                uint64_t observed=0;sdpcm::Record h{};
                std::memcpy(&observed,p2.data()+pos,sizeof(observed));pos+=sizeof(observed);
                std::memcpy(&h,p2.data()+pos,sizeof(h));pos+=sizeof(h);
                if(h.payload_bytes>p2.size()-pos){++bad;break;}pos+=h.payload_bytes;
                if(!firstP2.load() || observed<firstP2.load() || observed>=firstP2.load()+uint64_t(freq)*Seconds)continue;
                ++records;const uint64_t tick=useP2?observed:h.p1_qpc;
                if(h.frame_count!=ActualH || h.sample_rate_hz!=FS || h.qpc_frequency!=uint64_t(freq)){++bad;continue;}
                if(!firstQ){firstQ=tick;firstFrame=h.first_frame;}
                else if(tick<=lastQ || h.first_frame!=lastFrame+ActualH)++bad;
                else {
                    const double gap=ms(tick-lastQ);
                    if(!intervals||gap<minGap)minGap=gap;
                    maxGap=std::max(maxGap,gap);sumGap+=gap;
                    if(gap>2*nominal)++gaps;
                    jit.push_back(std::abs(gap-nominal));++intervals;
                    const double phase=ms(tick-firstQ)-1000.0*double(h.first_frame-firstFrame)/FS;
                    minPhase=std::min(minPhase,phase);maxPhase=std::max(maxPhase,phase);
                }
                lastQ=tick;lastFrame=h.first_frame;
            }
            const bool valid=!bad&&intervals&&lastQ>firstQ&&lastFrame>firstFrame;
            const double elapsed=valid?ms(lastQ-firstQ):0, span=valid?1000.0*double(lastFrame-firstFrame)/FS:0;
            const double rate=valid?1000.0*double(lastFrame-firstFrame)/elapsed:0;
            std::sort(jit.begin(),jit.end());
            auto qtile=[&](double p){return jit.empty()?0.0:jit[std::min(jit.size()-1,size_t(std::ceil(p*(jit.size()-1))))];};
            std::ofstream clock(dir/(useP2?L"Clock.csv":L"ClockP1.csv"));
            clock<<"frames,seconds,pcm_gate,measurement_status,span_frames,elapsed_ms,nominal_ms,drift_ms,effective_rate_hz,rate_error_ppm,min_gap_ms,max_gap_ms,mean_gap_ms,jitter_p50_ms,jitter_p95_ms,jitter_p99_ms,jitter_max_ms,gaps_over_2T,intervals,bad,phase_pp_ms,records\n"<<std::setprecision(12)
                 <<ActualH<<','<<Seconds<<','<<(pass?"PASS":"FAIL")<<','<<(valid?"MEASURED":"INSUFFICIENT")<<','<<(valid?lastFrame-firstFrame:0)<<','<<elapsed<<','<<span<<','<<elapsed-span<<','<<rate<<','<<(valid?(rate/FS-1)*1e6:0)<<','<<minGap<<','<<maxGap<<','<<(intervals?sumGap/intervals:0)<<','<<qtile(.5)<<','<<qtile(.95)<<','<<qtile(.99)<<','<<(jit.empty()?0:jit.back())<<','<<gaps<<','<<intervals<<','<<bad<<','<<maxPhase-minPhase<<','<<records<<'\n';
            if(!clock)throw std::runtime_error("clock evidence write failed");
        }
        {std::ofstream summary(dir/L"MatrixVerdict.txt");
         summary<<"window_complete="<<windowComplete<<"\nactual_H="<<ActualH<<"\ntarget_H="<<RequestedFrames<<"\ntarget_match="<<(ActualH==RequestedFrames)<<"\nP01="<<(pass&&!unexpectedSubmissionFault?"PASS":"FAIL_OR_OPEN")<<"\nP05="<<(delayValid?"MEASURED":"OPEN")<<"\nP06="<<(resourceValid?"MEASURED":"OPEN")<<"\n";}
        if (producerError) std::rethrow_exception(producerError);
        if (readError) std::rethrow_exception(readError);
        if (terminalError) std::rethrow_exception(terminalError);
        if (!statusValid) throw std::runtime_error("terminal state unavailable; raw evidence retained");
        // Resource validity is reported separately, not a P01 gate.
        if(unexpectedSubmissionFault) std::cerr<<"Unexpected B11/B13/B31 in normal supply\n";
        exitCode=pass&&!unexpectedSubmissionFault&&ActualH==RequestedFrames?0:1;
    } catch (const std::exception& e) {
        if (created) {
            std::ofstream error(dir/L"Failure.txt");
            error<<"HOLD_OR_FAIL: "<<e.what()<<'\n';
        }
        std::cerr<<"HOLD_OR_FAIL: "<<e.what()<<'\n';
    }
    CoUninitialize();
    return exitCode;
}
