#define NOMINMAX
#include "DriverIdentity.h"
#include "AsioBufferAdapter.h"
#include "WinTransport.h"
#ifdef SDPCM_A0603_LATE_CAPTURE
#include "LateCapture.h"

#endif
#include "R3Schedule.h"
#include "Rc3RepaymentPolicy.h"
#include "AdaptiveWake.h"
#include "Rc4WakePolicy.h"
#include <avrt.h>
#include <evntprov.h>
#include <mmsystem.h>
#include <atomic>
#include <bit>
#include <cmath>
#include <new>
#include <thread>
#include <mutex>
using namespace sd::asio_capture;
namespace {
std::atomic<long> objects{}, locks{};
std::atomic<void*> instance{};
uint64_t qpc() noexcept { LARGE_INTEGER x{}; return QueryPerformanceCounter(&x)?uint64_t(x.QuadPart):0; }
uint64_t systemNs() noexcept {
    // SDK Windows timestamp is based on timeGetTime, extended across wrap.
    auto tick64=GetTickCount64(); auto low=uint64_t(timeGetTime());
    auto ms=(tick64&~0xffffffffull)|low;
    if(ms>tick64 && ms-tick64>0x80000000ull && ms>=0x100000000ull) ms-=0x100000000ull;
    else if(tick64>ms && tick64-ms>0x80000000ull) ms+=0x100000000ull;
    return ms*1000000ull;
}
template<class T> void split(T& x,uint64_t n) noexcept { x.hi=ASIOUInt32(n>>32);x.lo=ASIOUInt32(n); }
class Driver final : public IASIO {
    std::atomic<ULONG> refs_{1};
    Core core_; BufferAdapter adapter_{core_};
    std::mutex ctl_; // only non-callback lifecycle calls, never scheduler
    ASIOCallbacks cb_{}; ASIOBufferInfo* info_{};
    uint32_t rate_=48000, frames_=128;
    uint32_t alternateRate_=2822400;
    Encoding encoding_=Encoding::pcm32le;
    uint64_t epoch_=0, freq_=0;
    bool initialized_=false, prepared_=false, timeInfo_=false;
#ifdef SDPCM_A0603_LATE_CAPTURE
    std::unique_ptr<sd::asio_win::LateCapture> transport_;
#else
    std::unique_ptr<sd::asio_win::Producer> transport_;
#endif
    std::thread supplyThread_;
    // D3 lease is acquired only in start(), never init()/consumer attachment.
    // The kernel owns admission; the file lifetime protects process-exit cleanup.
    std::atomic<HANDLE> d3Lease_{nullptr};
    HANDLE d3Revoked_=nullptr;
    std::thread d3Watch_;
    uint64_t d3Generation_=0;
    std::atomic<DWORD> d3Error_{0};
    REGHANDLE d3Trace_=0;
#ifdef SDPCM_A0603_STOP_EVIDENCE
    bool destructorCleanup_{};
#endif
#ifdef SDPCM_A0603_PREFERRED32
    const uint64_t traceInstance_=qpc();
    void traceNegotiation(uint32_t stage, ASIOError result, uint32_t arg0=0, uint32_t arg1=0,
                          uint32_t arg2=0, uint32_t arg3=0) const noexcept {
        static const EVENT_DESCRIPTOR desc={2,0,0,4,0,0,0};
        if(!d3Trace_||!EventEnabled(d3Trace_,&desc))return;
        const auto ticks=qpc();
        const auto rate=std::bit_cast<uint64_t>(double(rate_));
        const uint32_t words[]={1,stage,uint32_t(result),GetCurrentProcessId(),uint32_t(ticks),uint32_t(ticks>>32),
            uint32_t(traceInstance_),uint32_t(traceInstance_>>32),uint32_t(d3Generation_),uint32_t(d3Generation_>>32),
            uint32_t(epoch_),uint32_t(epoch_>>32),uint32_t(rate),uint32_t(rate>>32),arg0,arg1,arg2,arg3};
        EVENT_DATA_DESCRIPTOR data{};
        EventDataDescCreate(&data,words,sizeof(words));
        EventWrite(d3Trace_,&desc,1,&data);
    }
#endif
    // Test-only lifecycle ETW; no trace calls from the callback/scheduler.
    ASIOError d3Result(uint32_t action, ASIOError result) noexcept {
#ifdef SDPCM_A0603_PREFERRED32
        if(action==1)traceNegotiation(8,result,frames_);
#endif
        static const EVENT_DESCRIPTOR desc={1,0,0,4,0,0,0};
        const uint64_t q=qpc();
        const uint32_t words[]={1,action,uint32_t(result),GetCurrentProcessId(),uint32_t(q),uint32_t(q>>32),
            uint32_t(d3Generation_),uint32_t(d3Generation_>>32),d3Error_.load(),uint32_t(epoch_),uint32_t(epoch_>>32)};
        if(d3Trace_&&EventEnabled(d3Trace_,&desc)){
            EVENT_DATA_DESCRIPTOR data{};EventDataDescCreate(&data,words,sizeof(words));EventWrite(d3Trace_,&desc,1,&data);
        }
        return result;
    }
    void releaseD3() noexcept {
        auto h=d3Lease_.exchange(nullptr);if(h)CloseHandle(h);
    }
    void closeD3() noexcept {
        SetEvent(stop_);if(d3Watch_.joinable())d3Watch_.join();
        releaseD3();if(d3Revoked_)CloseHandle(d3Revoked_);d3Revoked_=nullptr;
    }
    bool acquireD3() noexcept {
        d3Error_=0;d3Generation_=0;
        d3Revoked_=CreateEventW(nullptr,TRUE,FALSE,nullptr);
        if(!d3Revoked_){d3Error_=GetLastError();return false;}
#ifdef SDPCM_A0603_STOP_FIXTURE
        // Only the separately named no-install fixture DLL omits the kernel lease.
        d3Generation_=1;
        return true;
#else
        HANDLE h=CreateFileW(L"\\\\.\\DSDPCM-SoundDevice-D3-v1",GENERIC_READ,
            FILE_SHARE_READ|FILE_SHARE_WRITE,nullptr,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,nullptr);
        if(h==INVALID_HANDLE_VALUE){d3Error_=GetLastError();closeD3();return false;}
        d3Lease_=h;
        uint64_t eventHandle=uint64_t(reinterpret_cast<ULONG_PTR>(d3Revoked_));DWORD bytes=0;
#ifdef SDPCM_A0603_LATE_CAPTURE
        constexpr DWORD acquireCode=0x80016008;
#else
        constexpr DWORD acquireCode=0x80016000;
#endif
        if(!DeviceIoControl(h,acquireCode,&eventHandle,sizeof(eventHandle),
                &d3Generation_,sizeof(d3Generation_),&bytes,nullptr)){
            d3Error_=GetLastError();closeD3();return false;
        }
        if(bytes!=sizeof(d3Generation_)||!d3Generation_){d3Error_=ERROR_INVALID_DATA;closeD3();return false;}
        return true;
#endif
    }
    void watchD3() noexcept {
        HANDLE handles[]={d3Revoked_,stop_};
        auto w=WaitForMultipleObjects(2,handles,FALSE,INFINITE);
        if(w!=WAIT_OBJECT_0+1){d3Error_=w==WAIT_OBJECT_0?ERROR_DEVICE_NOT_CONNECTED:GetLastError();fail();}
    }
    std::atomic<bool> captureDone_{false};
    using Observer=BOOL(WINAPI*)(const Block*,void*);
    Observer observer_{}; void* observerContext_{};
    HANDLE stop_=nullptr, timer_=nullptr, data_=nullptr, owner_=nullptr;
    std::thread thread_;
    std::atomic<bool> active_{false}, failed_{false}, inCallback_{false};
    std::atomic<DWORD> worker_{0};
    std::atomic<uint64_t> pos_{0}, stamp_{0}, pairSeq_{0};
    std::atomic<bool> ready_{false}, readyProbe_{true};
    bool started_=false;
    sd::asio_r3::Schedule schedule_;
    sd::asio_wake::AdaptiveWake wake_;
    sd::asio_wake::RecoveryStats recovery_{};
    sd::asio_rc3::RepaymentStats repayment_{};
    sd::asio_rc4::Stats stability_{};
    void latch(uint64_t p,uint64_t t) noexcept {
        pairSeq_.fetch_add(1,std::memory_order_acq_rel); pos_.store(p,std::memory_order_relaxed);
        stamp_.store(t,std::memory_order_relaxed); pairSeq_.fetch_add(1,std::memory_order_release);
    }
    void fail() noexcept { failed_.store(true);SetEvent(stop_);SetEvent(data_); }
    void supply() noexcept {
        using namespace sd::asio_supply;
        DirectSupply rb; bool ok=rb.start(epoch_,rate_,frames_,freq_,encoding_);Block b;uint64_t accepted=0;
#ifdef SDPCM_A0603_LATE_CAPTURE
#ifdef SDPCM_A0603_STOP_EVIDENCE
        auto emit=[&](const Record& r){
            const bool first=!transport_->hasPublished();
            const bool ok=transport_->emit(r);
            if(first&&transport_->hasPublished())
                traceNegotiation(9,ASE_OK,uint32_t(r.seq),uint32_t(r.seq>>32),r.hostFrames,r.frames);
            return ok;
        };
#else
        auto emit=[&](const Record& r){return transport_->emit(r);};
#endif
#else
        auto emit=[&](const Record& r){return transport_->push(r);};
#endif
        for(;;){
            while(core_.pop(b)){
                accepted+=b.frames;
                if(observer_ && !observer_(&b,observerContext_)){ok=false;fail();}
                if(ok&&!rb.push(b,emit)){ok=false;fail();}
            }
            if(captureDone_.load(std::memory_order_acquire))break;
#ifdef SDPCM_A0603_LATE_CAPTURE
            transport_->service();
#else
            if(!transport_->alive()){ok=false;fail();}
#endif
            auto w=WaitForSingleObject(data_,10);if(w!=WAIT_OBJECT_0&&w!=WAIT_TIMEOUT){ok=false;fail();}
        }
        // Last publication may race with the first empty observation.
        while(core_.pop(b)){
                accepted+=b.frames;
            if(observer_&&!observer_(&b,observerContext_)){ok=false;fail();}
            if(ok&&!rb.push(b,emit)){ok=false;fail();}
        }
#ifdef SDPCM_A0603_LATE_CAPTURE
        const bool normal=rb.finish(ok&&!failed_.load()&&core_.fault()==sd::asio_capture::Fault::none,emit);
        transport_->finish(normal);
#else
        const bool normal=ok&&transport_->alive()&&!failed_.load()&&core_.fault()==sd::asio_capture::Fault::none;
        const bool flushed=rb.finish(normal,emit);
        auto reason=flushed?sd::asio_supply::Fault::none:rb.fault();
        if(!flushed&&reason==sd::asio_supply::Fault::none)reason=sd::asio_supply::Fault::aborted;
        if(flushed&&!transport_->awaitDrain(2000))reason=sd::asio_supply::Fault::aborted;
        // Accepted P1 includes the exact prefix even if subsequent transport fails.
        // Records count refers to actual published records; read credits are separate.
        if(!transport_->finish(accepted,rb.records(),reason)||!flushed||reason!=sd::asio_supply::Fault::none)fail();
#endif
        // captureDone is published after adapter stop, and all P1/P2 drain has
        // finished. Only now can the other API activate, also on worker faults.
        releaseD3();
    }
    void run() noexcept {
        worker_.store(GetCurrentThreadId());DWORD task=0;HANDLE mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        const auto origin=qpc();uint64_t frame=0;unsigned half=0;
        uint64_t period=0, halfNumerator=0;
#ifdef SDPCM_A0603_STOP_EVIDENCE
        bool scheduleInitialized=false;
#endif
        if(!origin||!ticksForFrames(frames_,rate_,freq_,period)||freq_>UINT64_MAX/frames_){fail();}
        else {halfNumerator=uint64_t(frames_)*freq_;const uint64_t denominator=2ull*rate_;
            const auto halfTicks=halfNumerator/denominator+(halfNumerator%denominator!=0);
            const auto floor650=period>=freq_/1000+(freq_%1000!=0)?freq_/1000000*650+(freq_%1000000*650+999999)/1000000:0;
            if(!schedule_.init(period,halfTicks,floor650)||!wake_.init(period,freq_))fail();
#ifdef SDPCM_A0603_STOP_EVIDENCE
            else scheduleInitialized=true;
#endif
        }
        recovery_={};repayment_={};stability_={};
        const auto wakePolicy=sd::asio_rc4::policy(rate_,frames_);
        const bool stabilityTarget=sd::asio_rc4::target(rate_,frames_);
        const bool recoveryTarget=wakePolicy!=sd::asio_rc4::Policy::baseline;
        sd::asio_rc4::Bucket* planBucket=nullptr;
        const bool quarterTarget=sd::asio_rc3::quarterTarget(rate_,frames_);
        if(recoveryTarget){
            recovery_.target=1;
            recovery_.baseCap=std::min(period/2,freq_/2000);
            recovery_.expandedCap=std::min(period,freq_/2000);
            repayment_.repaymentCap=sd::asio_rc3::cap(period,quarterTarget);
            if(stabilityTarget){stability_.target=1;stability_.policy=static_cast<uint64_t>(wakePolicy);
                stability_.baseCap=recovery_.baseCap;stability_.expandedCap=recovery_.expandedCap;}
        }
        uint64_t selected=origin;
        // No global timer-resolution or power configuration change.
        while(!failed_.load() && WaitForSingleObject(stop_,0)==WAIT_TIMEOUT) {
            const auto now=qpc();if(!schedule_.entered(now,selected) || !adapter_.beforeSwitch(half,now)){fail();break;}
            if(recoveryTarget){
                ++recovery_.entries;
                if(now>selected){++recovery_.lateEntries;recovery_.maxEntryLate=std::max(recovery_.maxEntryLate,now-selected);}
            }
            if(planBucket){++planBucket->entries;if(now>selected){const auto late=now-selected;
                ++planBucket->lateEntries;planBucket->entryLateTicks+=late;
                planBucket->maxEntryLate=std::max(planBucket->maxEntryLate,late);}}
            SetEvent(data_);latch(frame,systemNs());
            ready_.store(false);inCallback_.store(true);
            if(timeInfo_) { ASIOTime t{};t.timeInfo.speed=1;t.timeInfo.sampleRate=rate_;
                t.timeInfo.flags=kSystemTimeValid|kSamplePositionValid|kSampleRateValid|kSpeedValid;
                split(t.timeInfo.samplePosition,frame);split(t.timeInfo.systemTime,stamp_.load());
                cb_.bufferSwitchTimeInfo(&t,ASIOInt32(half),ASIOTrue);
            } else cb_.bufferSwitch(ASIOInt32(half),ASIOTrue);
            inCallback_.store(false);
            if(failed_.load()||WaitForSingleObject(stop_,0)!=WAIT_TIMEOUT)break;
            half^=1;frame+=frames_;
            uint64_t delta=0;if(!ticksForFrames(frame,rate_,freq_,delta)||origin>UINT64_MAX-delta){fail();break;}
            // Callback return is later than its explicit completion; use it only
            // as a conservative spacing anchor, never as PCM ownership proof.
            const auto completion=qpc();
            const auto repaidBefore=recoveryTarget?schedule_.stats().repaid:0;
            uint64_t aboveCapSlack=0;
            if(!schedule_.plan(origin+delta,completion,completion,selected,quarterTarget,quarterTarget?&aboveCapSlack:nullptr)){fail();break;}
            bool recoveryActive=false;
            if(recoveryTarget){
                const auto& st=schedule_.stats();
                recoveryActive=st.debt>0;
                const auto repayment=st.repaid-repaidBefore;
                if(repayment){++recovery_.repaymentPlans;if(repayment==repayment_.repaymentCap)++recovery_.repaymentAtCap;}
                if(quarterTarget){
                    if(aboveCapSlack){++repayment_.aboveCapSlackPlans;repayment_.aboveCapSlackTicks+=aboveCapSlack;repayment_.maxAboveCapSlack=std::max(repayment_.maxAboveCapSlack,aboveCapSlack);}
                    if(repayment>period/8){++repayment_.aboveOldCapPlans;repayment_.aboveOldCapTicks+=repayment-period/8;}
                }
                if(recoveryActive)++recovery_.debtPlans;
                wake_.selectRecoveryCap(sd::asio_rc4::expand(wakePolicy,recoveryActive),period,freq_);
                if(stabilityTarget){planBucket=recoveryActive?&stability_.positiveDebt:&stability_.zeroDebt;
                    ++planBucket->plans;if(wake_.stats().cap>recovery_.baseCap)++planBucket->expandedPlans;}
                if(recoveryActive&&wake_.stats().cap>recovery_.baseCap)++recovery_.expandedPlans;
            }
            // First reservation may wake early; selected remains the only callback deadline.
            bool first=true; const auto budget=wake_.lead();
            while(!failed_.load()&&WaitForSingleObject(stop_,0)==WAIT_TIMEOUT){
                const auto tick=qpc();if(!tick){fail();break;}if(tick>=selected)break;
                const auto rem=selected-tick;
                // Bounded QPC tail wait, cancellable. No early callback, no timer-resolution change.
                if(budget&&rem<=budget){
                    auto current=tick; unsigned polls=0;
                    while(current<selected){
                        if((polls++&31u)==0&&(failed_.load()||WaitForSingleObject(stop_,0)!=WAIT_TIMEOUT))break;
                        YieldProcessor();current=qpc();if(!current){fail();break;}
                    }
                    if(current>=tick)wake_.tail(current-tick);
                    break;
                }
                const auto applied=first?budget:0; const auto delay=rem-applied;
                LARGE_INTEGER due{};due.QuadPart=-LONGLONG(std::ceil(double(delay)*10000000.0/double(freq_)));
                if(!due.QuadPart)due.QuadPart=-1;
                const auto predictedDue=tick+delay; // <= selected; includes timer-arm overhead in observed excess
                if(first){
                    wake_.firstArm(applied);
                    if(planBucket){++planBucket->firstArms;planBucket->appliedLeadTicks+=applied;
                        planBucket->maxAppliedLead=std::max(planBucket->maxAppliedLead,applied);}
                    if(recoveryTarget&&recoveryActive){
                        ++recovery_.recoveryArms;recovery_.appliedLeadTicks+=applied;
                        recovery_.maxAppliedLead=std::max(recovery_.maxAppliedLead,applied);
                    }
                }else wake_.rearm();
                if(!SetWaitableTimer(timer_,&due,0,nullptr,nullptr,FALSE)){fail();break;}
                HANDLE hs[]={stop_,timer_};auto w=WaitForMultipleObjects(2,hs,FALSE,INFINITE);
                if(w==WAIT_OBJECT_0)break;if(w!=WAIT_OBJECT_0+1){fail();break;}
                if(first){
                    const auto actual=qpc();if(!actual){fail();break;}
                    const auto clipsBefore=(recoveryTarget&&recoveryActive)||planBucket?wake_.stats().clipped:0;
                    wake_.observe(predictedDue,actual);
                    if(planBucket){++planBucket->samples;planBucket->clipped+=wake_.stats().clipped-clipsBefore;}
                    if(recoveryTarget&&recoveryActive){
                        ++recovery_.recoverySamples;recovery_.recoveryClipped+=wake_.stats().clipped-clipsBefore;
                    }
                }
                first=false;
            }
        }
        if(recoveryTarget){
            const auto& st=schedule_.stats();
            recovery_.repaid=st.repaid;recovery_.finalDebt=st.debt;
            recovery_.added=st.repaid+st.debt;
            if(!st.debt||stabilityTarget)wake_.selectRecoveryCap(false,period,freq_);
        }
        // Only completed generations can drain. Unknown last half is explicit failure.
        if(!adapter_.stop(false,qpc()))failed_.store(true);
#ifdef SDPCM_A0603_STOP_EVIDENCE
        if(scheduleInitialized){
            const auto debt=schedule_.stats().debt;
            traceNegotiation(10,failed_.load()?ASE_HWMalfunction:ASE_OK,uint32_t(debt),uint32_t(debt>>32),
                             uint32_t(freq_),uint32_t(freq_>>32));
        }
#endif
        active_.store(false);worker_.store(0);captureDone_.store(true,std::memory_order_release);SetEvent(data_);
        if(mm)AvRevertMmThreadCharacteristics(mm);
    }
public:
    Driver(){++objects;static const GUID provider={0x6c29ae5c,0x903f,0x40ca,{0x98,0x75,0x46,0xf5,0x38,0x14,0x19,0xd3}};EventRegister(&provider,nullptr,nullptr,&d3Trace_);}
    ~Driver(){
#ifdef SDPCM_A0603_STOP_EVIDENCE
        destructorCleanup_=true;
#endif
        stop();
        if(d3Trace_)EventUnregister(d3Trace_);
        if(prepared_)disposeBuffers();
        if(data_)CloseHandle(data_);
        if(timer_)CloseHandle(timer_);
        if(stop_)CloseHandle(stop_);
        if(owner_)CloseHandle(owner_);
        void* me=this;instance.compare_exchange_strong(me,nullptr);--objects;
    }
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid,void** p) override {if(!p)return E_POINTER;*p=nullptr;if(IsEqualIID(iid,IID_IUnknown)||IsEqualIID(iid,SDClsid)){*p=static_cast<IASIO*>(this);AddRef();return S_OK;}return E_NOINTERFACE;}
    ULONG STDMETHODCALLTYPE AddRef() override{return ++refs_;}
    ULONG STDMETHODCALLTYPE Release() override{auto n=--refs_;if(!n)delete this;return n;}
    ASIOBool init(void*) override {
        std::lock_guard l(ctl_);if(initialized_)return ASIOTrue;
        LARGE_INTEGER f{};if(!QueryPerformanceFrequency(&f)||f.QuadPart<=0)return ASIOFalse;freq_=uint64_t(f.QuadPart);
        // ASIO init reservation is separate from D3 active lease.
        owner_=CreateEventW(nullptr,TRUE,FALSE,L"Local\\DSDPCM-ASIO-A02-81482BB3");
        if(!owner_||GetLastError()==ERROR_ALREADY_EXISTS){if(owner_)CloseHandle(owner_);owner_=nullptr;return ASIOFalse;}
        stop_=CreateEventW(nullptr,TRUE,FALSE,nullptr);data_=CreateEventW(nullptr,FALSE,FALSE,nullptr);
        timer_=CreateWaitableTimerExW(nullptr,nullptr,0x00000002,TIMER_ALL_ACCESS);
        if(!timer_)timer_=CreateWaitableTimerW(nullptr,FALSE,nullptr);
        initialized_=stop_&&data_&&timer_;
        if(!initialized_){if(stop_)CloseHandle(stop_);if(data_)CloseHandle(data_);if(timer_)CloseHandle(timer_);CloseHandle(owner_);stop_=data_=timer_=owner_=nullptr;}
        return initialized_?ASIOTrue:ASIOFalse;
    }
    void getDriverName(char* p) override{if(p)std::strcpy(p,SDName);}
    ASIOInt32 getDriverVersion() override{return 1;}
    void getErrorMessage(char* p) override{if(p)std::strcpy(p,d3Error_.load()?"D3 activation rejected or revoked; inspect API result":failed_.load()?"A02 capture fault; inspect test evidence":"A02 internal test driver");}
    ASIOError getChannels(ASIOInt32* i,ASIOInt32* o) override{if(!i||!o)return ASE_InvalidParameter;*i=0;*o=2;return ASE_OK;}
    // Logical host presentation: prefill at start, each completed callback half
    // belongs to the next H-frame slice. No extra prior-half copy path or DAC.
    // This is host logical latency, not measured P1/P2 or physical output.
    ASIOError getLatencies(ASIOInt32* i,ASIOInt32* o) override{if(!i||!o)return ASE_InvalidParameter;*i=0;*o=ASIOInt32(frames_);return ASE_OK;}
    ASIOError getBufferSize(ASIOInt32* a,ASIOInt32* b,ASIOInt32* c,ASIOInt32* d) override{
        if(!a||!b||!c||!d)return ASE_InvalidParameter;
        *a=ASIOInt32(minimumHostFrames(rate_,encoding_));
        *b=ASIOInt32(maxHostFrames(encoding_));
        *c=*a>128?*a:128;
        *d=ASIOInt32(hostGranularity(encoding_));
#ifdef SDPCM_A0603_PREFERRED32
        if(rate_==48000)*c=*a;
        traceNegotiation(4,ASE_OK,*a,*b,*c,*d);
#endif
        return ASE_OK;
    }
    ASIOError canSampleRate(ASIOSampleRate r) override{return std::isfinite(r)&&r>=44100&&r<=48000*512&&r==double(uint32_t(r))&&hostRateCandidate(uint32_t(r),encoding_)?ASE_OK:ASE_NoClock;}
    ASIOError getSampleRate(ASIOSampleRate* r) override{if(!r)return ASE_InvalidParameter;*r=rate_;return ASE_OK;}
    ASIOError setSampleRate(ASIOSampleRate r) override{std::lock_guard l(ctl_);if(prepared_||started_)return ASE_InvalidMode;if(canSampleRate(r)!=ASE_OK)return ASE_NoClock;rate_=uint32_t(r);return ASE_OK;}
    ASIOError getClockSources(ASIOClockSource* c,ASIOInt32* n) override{if(!c||!n||*n<1)return ASE_InvalidParameter;*n=1;*c={};c->index=0;c->associatedChannel=-1;c->associatedGroup=-1;c->isCurrentSource=ASIOTrue;std::strcpy(c->name,"Internal");return ASE_OK;}
    ASIOError setClockSource(ASIOInt32 n) override{return n==0?ASE_OK:ASE_InvalidParameter;}
    ASIOError getChannelInfo(ASIOChannelInfo* c) override{if(!c||c->isInput||c->channel<0||c->channel>1)return ASE_InvalidParameter;c->isActive=prepared_?ASIOTrue:ASIOFalse;c->channelGroup=0;c->type=encoding_==Encoding::dsdLsb1?ASIOSTDSDInt8LSB1:ASIOSTInt32LSB;std::strcpy(c->name,c->channel?"Right":"Left");return ASE_OK;}
    ASIOError getSamplePosition(ASIOSamples* p,ASIOTimeStamp* t) override{if(!p||!t)return ASE_InvalidParameter;if(!active_)return ASE_SPNotAdvancing;for(int i=0;i<8;++i){auto a=pairSeq_.load(std::memory_order_acquire);if(a&1)continue;auto x=pos_.load(),y=stamp_.load();if(a==pairSeq_.load(std::memory_order_acquire)){split(*p,x);split(*t,y);return ASE_OK;}}return ASE_SPNotAdvancing;}
    ASIOError createBuffers(ASIOBufferInfo* b,ASIOInt32 n,ASIOInt32 f,ASIOCallbacks* c) override{
        std::lock_guard l(ctl_);
        auto result=[&](ASIOError error){
#ifdef SDPCM_A0603_PREFERRED32
            traceNegotiation(5,error,uint32_t(f),uint32_t(n));
#endif
            return error;
        };
        if(!initialized_||prepared_||!c||!c->bufferSwitch||f<=0||!validHostFrames(rate_,uint32_t(f),encoding_))return result(ASE_InvalidParameter);
        auto e=adapter_.prepare(b,n,f,rate_,encoding_);
        if(e!=ASE_OK)return result(e);
        cb_=*c;info_=b;frames_=uint32_t(f);prepared_=true;readyProbe_=true;
        timeInfo_=cb_.asioMessage&&cb_.bufferSwitchTimeInfo&&cb_.asioMessage(kAsioSupportsTimeInfo,0,nullptr,nullptr)==1;
        return result(ASE_OK);
    }
    ASIOError disposeBuffers() override{std::lock_guard l(ctl_);if(started_||!prepared_)return ASE_InvalidMode;auto e=adapter_.dispose();if(e!=ASE_OK)return e;for(int i=0;i<2;++i)info_[i].buffers[0]=info_[i].buffers[1]=nullptr;info_=nullptr;cb_={};prepared_=false;return ASE_OK;}
    ASIOError start() override{
        std::lock_guard l(ctl_);if(!prepared_||started_)return d3Result(1,ASE_InvalidMode);
        ResetEvent(stop_);ResetEvent(data_);failed_=false;ready_=false;latch(0,systemNs());
        captureDone_=false;
#ifdef SDPCM_A0603_LATE_CAPTURE
        if(!acquireD3())return d3Result(1,d3Error_.load()==ERROR_BUSY||d3Error_.load()==ERROR_SHARING_VIOLATION?ASE_InvalidMode:ASE_HWMalfunction);
        try{
            transport_=std::make_unique<sd::asio_win::LateCapture>();
            if(!transport_->start(++epoch_,rate_,stop_,encoding_)){transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}
        }catch(...){transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}
#else
        if(!acquireD3())return d3Result(1,d3Error_.load()==ERROR_BUSY||d3Error_.load()==ERROR_SHARING_VIOLATION?ASE_InvalidMode:ASE_HWMalfunction);
        // Non-real-time start: authenticate the independent consumer before
        // acquisition. No in-process attach required.
        try{transport_=std::make_unique<sd::asio_win::Producer>();if(!transport_->open(++epoch_,10000,encoding_)){transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}}
        catch(...){transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}
#endif
        if(WaitForSingleObject(d3Revoked_,0)!=WAIT_TIMEOUT||!adapter_.startPrefilled(epoch_,qpc())){transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}
        readyProbe_=false;active_=true;started_=true;SetEvent(data_);
        try{d3Watch_=std::thread([this]{watchD3();});supplyThread_=std::thread([this]{supply();});thread_=std::thread([this]{run();});}
        catch(...){fail();adapter_.stop(false,qpc());active_=false;captureDone_.store(true,std::memory_order_release);SetEvent(data_);if(supplyThread_.joinable())supplyThread_.join();else{Block b;while(core_.pop(b)){};}started_=false;transport_.reset();closeD3();return d3Result(1,ASE_HWMalfunction);}
        return d3Result(1,ASE_OK);
    }
    ASIOError stop() override{
        if(worker_.load()==GetCurrentThreadId())return ASE_InvalidMode;
#ifdef SDPCM_A0603_STOP_EVIDENCE
        std::lock_guard l(ctl_);
        if(!started_){
            traceNegotiation(12,ASE_OK);
            return d3Result(2,ASE_OK);
        }
        const bool wasActive=active_.load()&&!failed_.load();
        SetEvent(stop_);
        if(thread_.joinable())thread_.join();
        if(supplyThread_.joinable())supplyThread_.join();
        closeD3();started_=false;readyProbe_=!failed_.load();
        const auto result=failed_?ASE_HWMalfunction:ASE_OK;
        traceNegotiation(destructorCleanup_?13:wasActive?11:12,result,frames_);
        // A receiver holding the epoch's handle may now close the ETW session.
        transport_->signalStopResult();
        transport_.reset();
        return d3Result(2,result);
#else
        std::lock_guard l(ctl_);if(!started_)return d3Result(2,ASE_OK);SetEvent(stop_);if(thread_.joinable())thread_.join();if(supplyThread_.joinable())supplyThread_.join();transport_.reset();closeD3();started_=false;readyProbe_=!failed_.load();return d3Result(2,failed_?ASE_HWMalfunction:ASE_OK);
#endif
    }
    ASIOError controlPanel() override{return ASE_NotPresent;}
    ASIOError future(ASIOInt32 selector,void* parameters) override{
        if(selector!=kAsioCanDoIoFormat&&selector!=kAsioGetIoFormat&&selector!=kAsioSetIoFormat)
            return ASE_NotPresent;
        if(!parameters)return ASE_InvalidParameter;
        auto& requested=static_cast<ASIOIoFormat*>(parameters)->FormatType;
        std::lock_guard lock(ctl_);
        if(selector==kAsioGetIoFormat){
            requested=encoding_==Encoding::dsdLsb1?kASIODSDFormat:kASIOPCMFormat;
            return ASE_SUCCESS;
        }
        if(requested!=kASIOPCMFormat&&requested!=kASIODSDFormat){
            requested=kASIOFormatInvalid;
            return ASE_InvalidParameter;
        }
        if(selector==kAsioCanDoIoFormat)return ASE_SUCCESS;
        if(prepared_||started_)return ASE_InvalidMode;
        const auto mode=requested==kASIODSDFormat?Encoding::dsdLsb1:Encoding::pcm32le;
        if(mode!=encoding_){std::swap(rate_,alternateRate_);encoding_=mode;}
        return ASE_SUCCESS;
    }
    ASIOError outputReady() override{
        if(!active_)return readyProbe_.load()?ASE_OK:ASE_NotPresent; // no late completion is acknowledged after a run
        // A02 validates synchronous explicit completion only. Reject unknown
        // asynchronous/late generations rather than attributing them to a block.
        if(worker_.load()!=GetCurrentThreadId()||!inCallback_.load()){fail();return ASE_NotPresent;}
        if(ready_.exchange(true)||!adapter_.completeReady(qpc())){fail();return ASE_HWMalfunction;}
        SetEvent(data_);return ASE_OK;
    }
    // Optional test-only observation of P1 on the supply worker. Not a
    // prerequisite for start and cannot substitute for independent P2.
    bool observe(Observer fn,void* context) noexcept{std::lock_guard l(ctl_);if(started_)return false;observer_=fn;observerContext_=context;return true;}
    bool failed() const noexcept{return failed_.load();}
    bool wakeStats(sd::asio_wake::Stats* out) noexcept {std::lock_guard l(ctl_);if(!out||started_)return false;*out=wake_.stats();return true;}
    bool recoveryStats(sd::asio_wake::RecoveryStats* out) noexcept {std::lock_guard l(ctl_);if(!out||started_)return false;*out=recovery_;return true;}
    bool repaymentStats(sd::asio_rc3::RepaymentStats* out) noexcept {std::lock_guard l(ctl_);if(!out||started_)return false;*out=repayment_;return true;}
    bool stabilityStats(sd::asio_rc4::Stats* out) noexcept {std::lock_guard l(ctl_);if(!out||started_)return false;*out=stability_;return true;}
    bool stats(sd::asio_r3::Stats* out) noexcept {std::lock_guard l(ctl_);if(!out||started_)return false;*out=schedule_.stats();return true;}
};
class Factory final:public IClassFactory{
    std::atomic<ULONG> refs_{1};
public: Factory(){++objects;}~Factory(){--objects;}
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID i,void** p) override{if(!p)return E_POINTER;*p=nullptr;if(!IsEqualIID(i,IID_IUnknown)&&!IsEqualIID(i,IID_IClassFactory))return E_NOINTERFACE;*p=static_cast<IClassFactory*>(this);AddRef();return S_OK;}
    ULONG STDMETHODCALLTYPE AddRef() override{return ++refs_;}ULONG STDMETHODCALLTYPE Release() override{auto n=--refs_;if(!n)delete this;return n;}
    HRESULT STDMETHODCALLTYPE CreateInstance(IUnknown* outer,REFIID iid,void** p) override{if(!p)return E_POINTER;*p=nullptr;if(outer)return CLASS_E_NOAGGREGATION;auto d=new(std::nothrow) Driver;if(!d)return E_OUTOFMEMORY;void* empty=nullptr;if(!instance.compare_exchange_strong(empty,d)){d->Release();return HRESULT_FROM_WIN32(ERROR_BUSY);}auto h=d->QueryInterface(iid,p);d->Release();return h;}
    HRESULT STDMETHODCALLTYPE LockServer(BOOL b) override{if(b)++locks;else --locks;return S_OK;}
};
Driver* checked(IASIO* p){auto d=static_cast<Driver*>(instance.load());return d&&static_cast<IASIO*>(d)==p?d:nullptr;}
}
#pragma comment(linker, "/EXPORT:DllGetClassObject=SdA02GetClassObject")
#pragma comment(linker, "/EXPORT:DllCanUnloadNow=SdA02CanUnloadNow")
extern "C" HRESULT WINAPI SdA02GetClassObject(REFCLSID c,REFIID i,void** p){if(!p)return E_POINTER;*p=nullptr;if(!IsEqualCLSID(c,SDClsid))return CLASS_E_CLASSNOTAVAILABLE;auto f=new(std::nothrow) Factory;if(!f)return E_OUTOFMEMORY;auto h=f->QueryInterface(i,p);f->Release();return h;}
extern "C" HRESULT WINAPI SdA02CanUnloadNow(){return objects.load()==0&&locks.load()==0?S_OK:S_FALSE;}
// Optional P1 evidence only; independent consumer transport is mandatory.
extern "C" __declspec(dllexport) BOOL WINAPI SdA03Observe(IASIO* p,BOOL(WINAPI* fn)(const Block*,void*),void* context){auto d=checked(p);return d&&d->observe(fn,context);}
extern "C" __declspec(dllexport) BOOL WINAPI SdA03Failed(IASIO* p){auto d=checked(p);return !d||d->failed();}

extern "C" __declspec(dllexport) BOOL WINAPI SdA04R3Stats(IASIO* p,sd::asio_r3::Stats* out){auto d=checked(p);return d&&d->stats(out);}

extern "C" __declspec(dllexport) BOOL WINAPI SdA04WakeStats(IASIO* p,sd::asio_wake::Stats* out){auto d=checked(p);return d&&d->wakeStats(out);}

extern "C" __declspec(dllexport) BOOL WINAPI SdA04RecoveryStats(IASIO* p,sd::asio_wake::RecoveryStats* out){auto d=checked(p);return d&&d->recoveryStats(out);}
extern "C" __declspec(dllexport) BOOL WINAPI SdA04Rc3RepaymentStats(IASIO* p,sd::asio_rc3::RepaymentStats* out){auto d=checked(p);return d&&d->repaymentStats(out);}
extern "C" __declspec(dllexport) BOOL WINAPI SdA04Rc4StabilityStats(IASIO* p,sd::asio_rc4::Stats* out){auto d=checked(p);return d&&d->stabilityStats(out);}
