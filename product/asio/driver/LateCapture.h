#pragma once
#include "WinTransport.h"
#include <thread>

namespace sd::asio_win {
// One late capture per host epoch. The supply worker is the sole queue writer.
class LateCapture {
    Producer pipe_;
    std::thread listener_;
    HANDLE stop_{};
    Handle firstPcm_;
    std::atomic<bool> ready_{false};
    bool playbackObserved_{};
    uint64_t target_{},frames_{},records_{};
    Encoding encoding_=Encoding::pcm32le;
    ULONGLONG drainStart_{};
    bool ended_{};

    void end(Fault reason) noexcept {
        pipe_.finish(frames_,records_,reason);
        ended_=true;
    }
public:
    ~LateCapture(){join();}
    bool start(uint64_t epoch,uint32_t rate,HANDLE stop,Encoding encoding=Encoding::pcm32le){
        stop_=stop;
        encoding_=encoding;
        target_=uint64_t(rate)*30;
        firstPcm_.reset(CreateEventW(nullptr,TRUE,FALSE,nullptr));
        if(!target_||!firstPcm_)return false;
        listener_=std::thread([this,epoch]{
            try{
                HANDLE events[]={stop_,firstPcm_.get()};
                if(WaitForMultipleObjects(2,events,FALSE,INFINITE)!=WAIT_OBJECT_0+1)return;
                do {
                    if(!pipe_.listen())return;
                    if(pipe_.attach(epoch,INFINITE,1000,stop_,encoding_)){
                        ready_.store(true,std::memory_order_release);
                        return;
                    }
                    pipe_.resetUnattached();
                } while(encoding_==Encoding::dsdLsb1&&WaitForSingleObject(stop_,0)==WAIT_TIMEOUT);
            }catch(...){ /* A failed optional capture cannot stop host playback. */ }
        });
        return true;
    }
    void join() noexcept {
        if(listener_.joinable()){SetEvent(stop_);listener_.join();}
    }
    bool emit(const Record& record) noexcept {
        // Advertise the pipe only after a completed host PCM generation exists.
        if(!playbackObserved_){playbackObserved_=true;SetEvent(firstPcm_.get());}
        // Frames produced before the optional reader are outside its capture interval.
        if(!ready_.load(std::memory_order_acquire)||ended_||drainStart_)return true;
        if(!pipe_.push(record)){end(Fault::backpressure);return true;}
        frames_+=record.frames;++records_;
#ifndef SDPCM_A0603_STOP_EVIDENCE
        if(encoding_==Encoding::pcm32le&&frames_>=target_)drainStart_=GetTickCount64();
#endif
        return true;
    }
    void service() noexcept {
        if(ended_||!drainStart_)return;
        if(pipe_.drained())end(Fault::none);
        else if(!pipe_.alive()||GetTickCount64()-drainStart_>=2000)end(Fault::aborted);
    }
    void finish(bool normal) noexcept {
        join();
        if(!ready_.load(std::memory_order_acquire)||ended_)return;
        end(normal&&pipe_.awaitDrain(2000)?Fault::none:Fault::aborted);
    }
#ifdef SDPCM_A0603_STOP_EVIDENCE
    void signalStopResult() noexcept {pipe_.signalStopResult();}
    bool hasPublished() const noexcept {return records_!=0;}
#endif
};
} // namespace sd::asio_win
