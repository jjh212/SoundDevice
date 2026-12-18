#pragma once
// Original Windows local transport. No SDK dependency. x64 only.
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <sddl.h>
#include <bcrypt.h>
#include <memory>
#include <string>
#include <vector>
#include <new>
#include "AsioSharedQueue.h"
namespace sd::asio_win {
using namespace sd::asio_supply;
static_assert(sizeof(void*)==8);
class Handle {
    HANDLE h_{};
public:
    Handle()=default; explicit Handle(HANDLE h):h_(h==INVALID_HANDLE_VALUE?nullptr:h){}
    Handle(const Handle&)=delete;Handle& operator=(const Handle&)=delete;
    ~Handle(){reset();} void reset(HANDLE h=nullptr){if(h_)CloseHandle(h_);h_=h==INVALID_HANDLE_VALUE?nullptr:h;}
    HANDLE get()const{return h_;} explicit operator bool()const{return h_!=nullptr;}
};
template<class T>class View {
    T* p_{};
public:
    ~View(){reset();} View()=default;View(const View&)=delete;View&operator=(const View&)=delete;
    void reset(T* p=nullptr){if(p_)UnmapViewOfFile(p_);p_=p;}
    T* get()const{return p_;}T& operator*()const{return *p_;}explicit operator bool()const{return p_!=nullptr;}
};
inline std::vector<BYTE> userSid(HANDLE proc){
    Handle t;HANDLE token{};if(!OpenProcessToken(proc,TOKEN_QUERY,&token))return {};t.reset(token);
    DWORD n=0;GetTokenInformation(t.get(),TokenUser,nullptr,0,&n);if(!n)return {};
    std::vector<BYTE> buf(n);if(!GetTokenInformation(t.get(),TokenUser,buf.data(),n,&n))return {};
    auto sid=reinterpret_cast<TOKEN_USER*>(buf.data())->User.Sid;if(!IsValidSid(sid))return {};
    std::vector<BYTE> out(GetLengthSid(sid));if(!CopySid(DWORD(out.size()),out.data(),sid))return {};return out;
}
inline bool samePeer(HANDLE proc,DWORD pid){
    DWORD here=0,there=0;if(!ProcessIdToSessionId(GetCurrentProcessId(),&here)||!ProcessIdToSessionId(pid,&there)||here!=there)return false;
    auto a=userSid(GetCurrentProcess()),b=userSid(proc);return !a.empty()&&!b.empty()&&EqualSid(a.data(),b.data());
}
inline std::wstring pipeName(){DWORD session=0;if(!ProcessIdToSessionId(GetCurrentProcessId(),&session))return {};return L"\\\\.\\pipe\\DSDPCM-ASIO-A03-81482BB3-"+std::to_wstring(session);}
class Security {
    PSECURITY_DESCRIPTOR sd_{};
public:
    SECURITY_ATTRIBUTES sa{sizeof(SECURITY_ATTRIBUTES),nullptr,FALSE};
    ~Security(){if(sd_)LocalFree(sd_);}
    bool init(const wchar_t* access=L"GA"){auto sid=userSid(GetCurrentProcess());if(sid.empty())return false;LPWSTR str{};
        if(!ConvertSidToStringSidW(sid.data(),&str))return false;
        std::wstring s=L"D:P(A;;GA;;;SY)(A;;";s+=access;s+=L";;;";s+=str;LocalFree(str);s+=L")";
        if(!ConvertStringSecurityDescriptorToSecurityDescriptorW(s.c_str(),SDDL_REVISION_1,&sd_,nullptr))return false;sa.lpSecurityDescriptor=sd_;return true;}
};
// Control protocol revision 3 (direct record schema v2). Session-local
// random names, no remote handle insertion or remote close. Each peer owns
// only handles it opens. DACL is not a hostile same-user security boundary.
#ifdef SDPCM_A0603_LATE_CAPTURE
constexpr std::uint64_t controlVersion=4;
constexpr bool lateOrigin=true;
#else
constexpr std::uint64_t controlVersion=3;
constexpr bool lateOrigin=false;
#endif
constexpr std::uint64_t controlSchema(Encoding encoding) noexcept {
    return encoding == Encoding::dsdLsb1 ? 5 : controlVersion;
}
struct Hello {std::uint64_t magic=queueMagic, schema=controlVersion;};
struct Ack {std::uint64_t magic=queueMagic,nonce{};};
struct Grant {std::uint64_t magic=queueMagic,schema=controlVersion,nonce{},epoch{};};
static_assert(sizeof(Hello)==16 && sizeof(Grant)==32);
inline bool transfer(HANDLE pipe,bool writing,void* data,DWORD n,DWORD timeout){
    Handle event(CreateEventW(nullptr,TRUE,FALSE,nullptr));if(!event)return false;
    OVERLAPPED ov{};ov.hEvent=event.get();DWORD bytes=0;
    BOOL ok=writing?WriteFile(pipe,data,n,&bytes,&ov):ReadFile(pipe,data,n,&bytes,&ov);
    if(!ok){if(GetLastError()!=ERROR_IO_PENDING)return false;
        if(WaitForSingleObject(event.get(),timeout)!=WAIT_OBJECT_0){CancelIoEx(pipe,&ov);GetOverlappedResult(pipe,&ov,&bytes,TRUE);return false;}
        if(!GetOverlappedResult(pipe,&ov,&bytes,FALSE))return false;}
    return bytes==n;
}
inline bool connectPipe(HANDLE pipe,DWORD timeout,HANDLE stop=nullptr){
    Handle e(CreateEventW(nullptr,TRUE,FALSE,nullptr));if(!e)return false;OVERLAPPED ov{};ov.hEvent=e.get();
    if(ConnectNamedPipe(pipe,&ov))return true;auto err=GetLastError();if(err==ERROR_PIPE_CONNECTED)return true;if(err!=ERROR_IO_PENDING)return false;
        HANDLE events[]={e.get(),stop};
    DWORD n{};if(WaitForMultipleObjects(stop?2:1,events,FALSE,timeout)!=WAIT_OBJECT_0){CancelIoEx(pipe,&ov);GetOverlappedResult(pipe,&ov,&n,TRUE);return false;}
    return GetOverlappedResult(pipe,&ov,&n,FALSE)!=FALSE;
}
inline std::wstring objectName(std::uint64_t nonce,const wchar_t* suffix){return L"Local\\DSDPCM-ASIO-SH-"+std::to_wstring(nonce)+suffix;}
class Producer {
    Handle pipe_,peer_,data_,credit_,event_;View<DataPage> d_;View<CreditPage> c_;std::unique_ptr<Writer> writer_;bool notifyFailed_{};const char* stage_="connect";
#ifdef SDPCM_A0603_STOP_EVIDENCE
    Handle stopResult_;
#endif
public:
    void resetUnattached() noexcept {
        writer_.reset();d_.reset();c_.reset();event_.reset();credit_.reset();data_.reset();
        peer_.reset();pipe_.reset();notifyFailed_=false;
#ifdef SDPCM_A0603_STOP_EVIDENCE
        stopResult_.reset();
#endif
    }
    bool listen(){
        Security s;if(!s.init())return false;auto name=pipeName();if(name.empty())return false;
        pipe_.reset(CreateNamedPipeW(name.c_str(),PIPE_ACCESS_DUPLEX|FILE_FLAG_OVERLAPPED|FILE_FLAG_FIRST_PIPE_INSTANCE,PIPE_TYPE_MESSAGE|PIPE_READMODE_MESSAGE|PIPE_WAIT|PIPE_REJECT_REMOTE_CLIENTS,1,4096,4096,0,&s.sa));
        return bool(pipe_);
    }
    bool open(std::uint64_t epoch,DWORD timeout=10000,Encoding encoding=Encoding::pcm32le){
        return epoch&&listen()&&attach(epoch,timeout,timeout,nullptr,encoding);
    }
    bool attach(std::uint64_t epoch,DWORD connectTimeout,DWORD timeout,HANDLE stop=nullptr,
                Encoding encoding=Encoding::pcm32le){
        if(!epoch||!pipe_||!connectPipe(pipe_.get(),connectTimeout,stop))return false;
        if(stop&&WaitForSingleObject(stop,0)!=WAIT_TIMEOUT)return false;
        ULONG pid{};if(!GetNamedPipeClientProcessId(pipe_.get(),&pid)||pid==GetCurrentProcessId())return false;
        peer_.reset(OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION|SYNCHRONIZE,FALSE,pid));if(!peer_||!samePeer(peer_.get(),pid))return false;
        stage_="hello";Hello hello{};
        if(!transfer(pipe_.get(),false,&hello,sizeof hello,timeout)||hello.magic!=queueMagic)return false;
        Grant g{};g.schema=controlSchema(encoding);
        if(hello.schema!=g.schema){
            // A zero nonce is an explicit refusal. No mapping is created.
            (void)transfer(pipe_.get(),true,&g,sizeof g,timeout);
            return false;
        }
        stage_="objects";g.epoch=epoch;if(BCryptGenRandom(nullptr,reinterpret_cast<PUCHAR>(&g.nonce),sizeof g.nonce,BCRYPT_USE_SYSTEM_PREFERRED_RNG)<0||!g.nonce)return false;
        // Creator receives its creation handle; later opens are restricted by DACL.
        Security ds,cs,es;if(!ds.init(L"0x00000004")||!cs.init(L"0x00000006")||!es.init(L"0x00100000"))return false;
        data_.reset(CreateFileMappingW(INVALID_HANDLE_VALUE,&ds.sa,PAGE_READWRITE,0,DWORD(sizeof(DataPage)),objectName(g.nonce,L"-data").c_str()));
        if(!data_||GetLastError()==ERROR_ALREADY_EXISTS)return false;
        credit_.reset(CreateFileMappingW(INVALID_HANDLE_VALUE,&cs.sa,PAGE_READWRITE,0,DWORD(sizeof(CreditPage)),objectName(g.nonce,L"-credit").c_str()));
        if(!credit_||GetLastError()==ERROR_ALREADY_EXISTS)return false;
        event_.reset(CreateEventW(&es.sa,FALSE,FALSE,objectName(g.nonce,L"-event").c_str()));
        if(!event_||GetLastError()==ERROR_ALREADY_EXISTS)return false;
#ifdef SDPCM_A0603_STOP_EVIDENCE
        stopResult_.reset(CreateEventW(&es.sa,TRUE,FALSE,objectName(g.nonce,L"-stop-result").c_str()));
        if(!stopResult_||GetLastError()==ERROR_ALREADY_EXISTS)return false;
#endif
        d_.reset(static_cast<DataPage*>(MapViewOfFile(data_.get(),FILE_MAP_WRITE,0,0,sizeof(DataPage))));
        c_.reset(static_cast<CreditPage*>(MapViewOfFile(credit_.get(),FILE_MAP_WRITE,0,0,sizeof(CreditPage))));if(!d_||!c_)return false;
        new(d_.get()) DataPage{};new(c_.get()) CreditPage{};writer_=std::make_unique<Writer>(*d_,*c_,g.nonce,epoch,lateOrigin,encoding);
        stage_="grant";if(!transfer(pipe_.get(),true,&g,sizeof g,timeout))return false;
        stage_="ack";Ack ack{};if(!transfer(pipe_.get(),false,&ack,sizeof ack,timeout)||ack.magic!=queueMagic||ack.nonce!=g.nonce)return false;
        stage_="connected";return true;
    }
    const char* openStage()const noexcept{return stage_;}
    bool alive()const{return !notifyFailed_&&peer_&&WaitForSingleObject(peer_.get(),0)==WAIT_TIMEOUT;}
    bool push(const Record& r){if(!alive()||!writer_||writer_->push(r)!=QueueResult::ok)return false;
        if(!SetEvent(event_.get()))notifyFailed_=true;return true;}
    // A final normal terminal is published only AFTER all data credits are returned.
    // Once committed, notification is advisory; reader polls the shared state.
    bool finish(std::uint64_t frames,std::uint64_t records,Fault reason){
        if(!writer_)return false;
        if(reason==Fault::none&&(!alive()||load(c_.get()->read)!=writer_->published()))reason=Fault::aborted;
        if(!writer_->finish(frames,records,reason))return false;
        SetEvent(event_.get());return reason==Fault::none;
    }
    bool drained()const{return writer_&&load(c_.get()->read)==writer_->published();}
    bool awaitDrain(DWORD ms){const auto start=GetTickCount64();while(load(c_.get()->read)!=writer_->published()){
        if(!alive()||GetTickCount64()-start>=ms)return false;Sleep(1);}return alive();}
#ifdef SDPCM_A0603_STOP_EVIDENCE
    void signalStopResult() noexcept {if(stopResult_)SetEvent(stopResult_.get());}
#endif
};
class Consumer {
    Handle pipe_,data_,credit_,event_,producer_;View<const DataPage> d_;View<CreditPage> c_;std::unique_ptr<Reader> reader_;
    bool refused_{};
#ifdef SDPCM_A0603_STOP_EVIDENCE
    Handle stopResult_;
#endif
    void close(){
        reader_.reset();d_.reset();c_.reset();data_.reset();credit_.reset();event_.reset();producer_.reset();pipe_.reset();
#ifdef SDPCM_A0603_STOP_EVIDENCE
        stopResult_.reset();
#endif
    }
    bool connect(DWORD timeout,DWORD expectedPid,bool requireListeningNow,Encoding encoding){auto name=pipeName();if(name.empty())return false;auto start=GetTickCount64();
        do{pipe_.reset(CreateFileW(name.c_str(),GENERIC_READ|GENERIC_WRITE,0,nullptr,OPEN_EXISTING,FILE_FLAG_OVERLAPPED|SECURITY_SQOS_PRESENT|SECURITY_IDENTIFICATION,nullptr));
            if(pipe_)break;if(requireListeningNow)return false;Sleep(10);}while(GetTickCount64()-start<timeout);if(!pipe_)return false;
        ULONG pid{};if(!GetNamedPipeServerProcessId(pipe_.get(),&pid)||pid==GetCurrentProcessId()||(expectedPid&&pid!=expectedPid))return false;
        Handle p(OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION|SYNCHRONIZE,FALSE,pid));if(!p||!samePeer(p.get(),pid))return false;
        DWORD mode=PIPE_READMODE_MESSAGE;if(!SetNamedPipeHandleState(pipe_.get(),&mode,nullptr,nullptr))return false;
        Hello h{};h.schema=controlSchema(encoding);Grant g{};
        if(!transfer(pipe_.get(),true,&h,sizeof h,timeout)||
           !transfer(pipe_.get(),false,&g,sizeof g,timeout)||g.magic!=queueMagic)return false;
        refused_=g.schema!=h.schema&&!g.nonce&&!g.epoch;
        if(g.schema!=h.schema||!g.nonce||!g.epoch)return false;
        data_.reset(OpenFileMappingW(FILE_MAP_READ,FALSE,objectName(g.nonce,L"-data").c_str()));
        credit_.reset(OpenFileMappingW(FILE_MAP_READ|FILE_MAP_WRITE,FALSE,objectName(g.nonce,L"-credit").c_str()));
        event_.reset(OpenEventW(SYNCHRONIZE,FALSE,objectName(g.nonce,L"-event").c_str()));
#ifdef SDPCM_A0603_STOP_EVIDENCE
        stopResult_.reset(OpenEventW(SYNCHRONIZE,FALSE,objectName(g.nonce,L"-stop-result").c_str()));
        if(!stopResult_)return false;
#endif
        producer_.reset(OpenProcess(SYNCHRONIZE|PROCESS_QUERY_LIMITED_INFORMATION,FALSE,pid));
        if(!data_||!credit_||!event_||!producer_||GetProcessId(producer_.get())!=pid)return false;
        if(auto denied=OpenFileMappingW(FILE_MAP_WRITE,FALSE,objectName(g.nonce,L"-data").c_str())){CloseHandle(denied);return false;}
        if(GetLastError()!=ERROR_ACCESS_DENIED)return false;
        if(auto unexpected=MapViewOfFile(data_.get(),FILE_MAP_WRITE,0,0,sizeof(DataPage))){UnmapViewOfFile(unexpected);return false;}
        d_.reset(static_cast<const DataPage*>(MapViewOfFile(data_.get(),FILE_MAP_READ,0,0,sizeof(DataPage))));c_.reset(static_cast<CreditPage*>(MapViewOfFile(credit_.get(),FILE_MAP_WRITE,0,0,sizeof(CreditPage))));if(!d_||!c_)return false;
        reader_=std::make_unique<Reader>(*d_,*c_,g.nonce,g.epoch,lateOrigin||encoding==Encoding::dsdLsb1,encoding);if(!reader_->valid())return false;Ack ack{};ack.nonce=g.nonce;return transfer(pipe_.get(),true,&ack,sizeof ack,timeout);
    }
public:
    bool open(DWORD timeout=30000,DWORD expectedPid=0,bool requireListeningNow=false,
              Encoding encoding=Encoding::pcm32le){close();refused_=false;try{if(connect(timeout,expectedPid,requireListeningNow,encoding))return true;}catch(...){close();throw;}close();return false;}
    bool refused()const noexcept{return refused_;}
    QueueResult pop(Record& r){return reader_?reader_->pop(r):QueueResult::invalid;}
    bool wait(DWORD ms){HANDLE a[]={event_.get(),producer_.get()};return WaitForMultipleObjects(2,a,FALSE,ms)==WAIT_OBJECT_0;}
    bool peerExited()const{return !producer_||WaitForSingleObject(producer_.get(),0)!=WAIT_TIMEOUT;}
    bool normalEnd()const{return reader_&&reader_->normalEnd();}
#ifdef SDPCM_A0603_STOP_EVIDENCE
    bool stopResultSignaled() const {return stopResult_&&WaitForSingleObject(stopResult_.get(),0)==WAIT_OBJECT_0;}
    bool terminalSnapshot(std::uint64_t& epoch,std::uint64_t& frames,std::uint64_t& records,std::uint64_t& reason) const {
        return reader_&&reader_->terminalSnapshot(epoch,frames,records,reason);
    }
#endif
};
} // namespace sd::asio_win
