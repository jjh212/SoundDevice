#pragma once
// SDK-independent shared-memory data plane, x64 same-ABI processes.
// OS-specific authentication, mapping handles, notification and peer death are
// separate control-plane responsibilities. No process-shared mutex or heap.
#include "AsioSupply.h"
#include <atomic>
#include <cstddef>
namespace sd::asio_supply {
constexpr std::uint64_t queueMagic=0x325053414d435044ull;
constexpr std::size_t sharedSlots=64;
static_assert(std::atomic_ref<std::uint64_t>::is_always_lock_free);
struct alignas(64) DataPage {
    std::uint64_t magic{}, layoutBytes{}, nonce{}, epoch{};
    alignas(64) std::uint64_t write{}, terminal{}, acceptedFrames{}, acceptedRecords{}, reason{};
    std::array<Record,sharedSlots> records{};
};
struct alignas(64) CreditPage {
    std::uint64_t magic{}, layoutBytes{}, nonce{}, epoch{};
    alignas(64) std::uint64_t read{};
};
static_assert(std::is_standard_layout_v<DataPage> && std::is_trivially_copyable_v<DataPage>);
static_assert(std::is_standard_layout_v<CreditPage> && std::is_trivially_copyable_v<CreditPage>);
static_assert(sizeof(Span)==32 && sizeof(Record)==32864);
static_assert(sizeof(DataPage)<=UINT32_MAX);
static_assert(offsetof(DataPage,write)%8==0 && offsetof(CreditPage,read)%8==0);
// Loads are non-writing; consumer data mapping must be read-only. Atomic refs
// require same-architecture lock-free mapped-memory support; verify on target.
inline std::uint64_t load(const std::uint64_t& v) noexcept {
    return std::atomic_ref<const std::uint64_t>(v).load(std::memory_order_acquire);
}
inline void store(std::uint64_t& v,std::uint64_t x) noexcept {
    std::atomic_ref<std::uint64_t>(v).store(x,std::memory_order_release);
}
enum class QueueResult { ok, empty, full, invalid, terminal };
class Writer {
    DataPage& d_; const CreditPage& c_;
    std::uint64_t w_{}, priorRead_{}, frames_{};
    bool ended_{};
    Encoding encoding_;
    Validator validator_{};
public:
    Writer(DataPage& d,CreditPage& c,std::uint64_t nonce,std::uint64_t epoch,
               bool lateOrigin=false,Encoding encoding=Encoding::pcm32le):d_(d),c_(c),encoding_(encoding),validator_(lateOrigin,encoding){
        // Initialize before granting mappings. Never reset a live peer's page.
        std::fill_n(reinterpret_cast<std::byte*>(&d_),sizeof d_,std::byte{});c={};d_.magic=c.magic=queueMagic;d_.layoutBytes=sizeof d_;c.layoutBytes=sizeof c;
        d_.nonce=c.nonce=nonce;d_.epoch=c.epoch=epoch;
    }
    QueueResult push(const Record& r) noexcept {
        if(ended_)return QueueResult::terminal;
        auto ack=load(c_.read);
        if(!d_.nonce||!d_.epoch||c_.magic!=queueMagic||c_.layoutBytes!=sizeof c_||c_.nonce!=d_.nonce||c_.epoch!=d_.epoch||
           ack<priorRead_||ack>w_||w_==UINT64_MAX||r.epoch!=d_.epoch||
           !validShape(r,encoding_)||frames_>UINT64_MAX-r.frames)return QueueResult::invalid;
        priorRead_=ack;
        if(w_-ack>=sharedSlots)return QueueResult::full;
        if(!validator_.accept(r))return QueueResult::invalid;
        auto& slot=d_.records[w_%sharedSlots];
        std::memcpy(&slot,&r,offsetof(Record,pcm)+payloadBytes(r));
        frames_+=r.frames;store(d_.write,++w_);return QueueResult::ok;
    }
    // Only producer calls; snapshot is immutable after terminal release.
    bool finish(std::uint64_t acceptedFrames,std::uint64_t acceptedRecords,Fault reason) noexcept {
        if(ended_||acceptedFrames<frames_||acceptedRecords<w_||
           (reason==Fault::none&&(acceptedFrames!=frames_||acceptedRecords!=w_)))return false;
        ended_=true;d_.acceptedFrames=acceptedFrames;d_.acceptedRecords=acceptedRecords;d_.reason=std::uint64_t(reason);
        store(d_.terminal,1);return true;
    }
    std::uint64_t published()const noexcept{return w_;}
    std::uint64_t frames()const noexcept{return frames_;}
};
class Reader {
    const DataPage& d_;CreditPage& c_;
    Validator validator_{};std::uint64_t r_{};
    bool valid_{},fault_{};
public:
    Reader(const DataPage& d,CreditPage& c,std::uint64_t nonce,std::uint64_t epoch,
           bool lateOrigin=false,Encoding encoding=Encoding::pcm32le):d_(d),c_(c),validator_(lateOrigin,encoding){
        valid_=nonce&&epoch&&d.magic==queueMagic&&c.magic==queueMagic&&d.layoutBytes==sizeof d&&c.layoutBytes==sizeof c&&
            d.nonce==nonce&&c.nonce==nonce&&d.epoch==epoch&&c.epoch==epoch&&!load(c.read);
    }
    bool valid()const noexcept{return valid_;}
    QueueResult pop(Record& out) noexcept {
        if(!valid_||fault_)return QueueResult::invalid;
        auto w=load(d_.write);
        if(w<r_||w-r_>sharedSlots){fault_=true;return QueueResult::invalid;}
        if(w==r_){
            if(!load(d_.terminal))return QueueResult::empty;
            // Terminal acquire orders the final write publication, recheck.
            w=load(d_.write);if(w==r_)return QueueResult::terminal;
            if(w<r_||w-r_>sharedSlots){fault_=true;return QueueResult::invalid;}
        }
        const auto& slot=d_.records[r_%sharedSlots];
        if(slot.epoch!=d_.epoch||!validator_.accept(slot)){fault_=true;return QueueResult::invalid;}
        std::memcpy(&out,&slot,offsetof(Record,pcm)+payloadBytes(slot));
        store(c_.read,++r_);return QueueResult::ok;
    }
    bool normalEnd()const noexcept {
        return valid_&&!fault_&&load(d_.terminal)==1&&load(d_.write)==r_&&d_.reason==0&&
            validator_.finish(d_.acceptedFrames,d_.acceptedRecords);
    }
#ifdef SDPCM_A0603_STOP_EVIDENCE
    bool terminalSnapshot(std::uint64_t& epoch,std::uint64_t& frames,std::uint64_t& records,
                          std::uint64_t& reason) const noexcept {
        if(!valid_||load(d_.terminal)!=1||load(d_.write)!=r_)return false;
        epoch=d_.epoch;frames=d_.acceptedFrames;records=d_.acceptedRecords;reason=d_.reason;
        return true;
    }
#endif
    std::uint64_t records()const noexcept{return r_;}
    std::uint64_t frames()const noexcept{return validator_.frames();}
};
} // namespace sd::asio_supply
