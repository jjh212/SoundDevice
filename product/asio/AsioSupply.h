#pragma once
// Original SDK-independent ASIO supply schema. Not WASAPI ABI v1.
#include "CaptureCore.h"
#include <algorithm>
#include <type_traits>
namespace sd::asio_supply {
using asio_capture::Block;
constexpr std::uint32_t version=2, sourceAsio=1, stereoPcm32LE=1;
constexpr std::size_t maxSupply=asio_capture::maxFrames, maxSpans=1, queueSlots=16;
struct Span {
    std::uint64_t generation{}, p1Qpc{};
    std::uint32_t hostOffset{}, frames{}, hostFrames{}, proof{};
};
struct Record {
    std::uint32_t schema=version, source=sourceAsio, encoding=stereoPcm32LE, rate{};
    std::uint64_t epoch{}, seq{}, firstFrame{}, frequency{};
    std::uint32_t frames{}, spanCount{}, hostFrames{}, flags{};
    std::array<Span,maxSpans> spans{};
    std::array<std::byte,maxSupply*8> pcm{};
};
static_assert(std::is_standard_layout_v<Record> && std::is_trivially_copyable_v<Record>);
enum class Fault : std::uint32_t { none, invalid, sequence, backpressure, aborted };
// One worker, emit returns true ONLY after record is accepted by bounded transport.
// On failed emit the exact accepted prefix is retained; no overwrite/retry/reorder.
class DirectSupply {
    Record r_{};
    std::uint64_t nextGen_{}, received_{}, published_{}, lastQpc_{}, nextSeq_{};
    Fault fault_{};
    bool active_{};
    bool fail(Fault f) noexcept { if(fault_==Fault::none)fault_=f; return false; }
public:
    bool start(std::uint64_t epoch,std::uint32_t rate,std::uint32_t h,std::uint64_t frequency) noexcept {
        if(active_||!epoch||epoch<=r_.epoch||!frequency||!asio_capture::rateCandidate(rate)||h<32||h>maxSupply)return false;
        r_={};r_.epoch=epoch;r_.rate=rate;r_.hostFrames=h;r_.frequency=frequency;
        nextGen_=received_=published_=lastQpc_=nextSeq_=0;fault_=Fault::none;active_=true;return true;
    }
    template<class Emit> bool push(const Block& b,Emit&& emit) {
        if(!active_||fault_!=Fault::none)return false;
        if(b.ticket.epoch!=r_.epoch||b.rate!=r_.rate||b.frames!=r_.hostFrames||!b.qpc||b.ticket.half>1||
           unsigned(b.proof)>unsigned(asio_capture::Proof::terminalRelease)||received_>UINT64_MAX-b.frames)return fail(Fault::invalid);
        if(b.ticket.generation!=nextGen_||b.firstFrame!=received_||b.qpc<lastQpc_||nextGen_==UINT64_MAX)return fail(Fault::sequence);
        ++nextGen_;received_+=b.frames;lastQpc_=b.qpc;
        r_.seq=nextSeq_;r_.firstFrame=published_;r_.frames=b.frames;r_.spanCount=1;r_.flags=0;
        r_.spans[0]={b.ticket.generation,b.qpc,0,b.frames,b.frames,std::uint32_t(b.proof)};
        std::memcpy(r_.pcm.data(),b.pcm.data(),std::size_t(b.frames)*8);
        if(!emit(r_))return fail(Fault::backpressure);
        published_+=b.frames;++nextSeq_;return true;
    }
    template<class Emit> bool finish(bool normal,Emit&&) {
        if(!active_)return false;
        active_=false;
        if(!normal)return fail(Fault::aborted);
        return fault_==Fault::none&&received_==published_;
    }
    Fault fault() const noexcept{return fault_;}
    std::uint64_t received() const noexcept{return received_;}
    std::uint64_t published() const noexcept{return published_;}
    std::uint64_t records() const noexcept{return nextSeq_;}
};
inline bool validShape(const Record& r) noexcept {
    if(r.schema!=version||r.source!=sourceAsio||r.encoding!=stereoPcm32LE||!r.epoch||!r.frequency||
       !asio_capture::rateCandidate(r.rate)||r.hostFrames<32||r.hostFrames>maxSupply||r.frames!=r.hostFrames||r.spanCount!=1||r.flags!=0)return false;
    const auto& s=r.spans[0];
    return s.generation==r.seq&&s.hostOffset==0&&s.frames==r.frames&&s.hostFrames==r.hostFrames&&s.p1Qpc!=0&&
        s.proof<=unsigned(asio_capture::Proof::terminalRelease);
}
// Validate one completed host generation per record. No carry or short tail.
class Validator {
    std::uint64_t epoch_{},frequency_{},seq_{},frame_{},lastQpc_{};
    std::uint32_t rate_{},host_{};
    bool started_{};
public:
    bool accept(const Record& r) noexcept {
        if(!validShape(r)||r.seq!=seq_||r.firstFrame!=frame_||frame_>UINT64_MAX-r.frames||seq_==UINT64_MAX||r.spans[0].p1Qpc<lastQpc_)return false;
        if(started_&&(r.epoch!=epoch_||r.frequency!=frequency_||r.rate!=rate_||r.hostFrames!=host_))return false;
        epoch_=r.epoch;frequency_=r.frequency;rate_=r.rate;host_=r.hostFrames;started_=true;
        ++seq_;frame_+=r.frames;lastQpc_=r.spans[0].p1Qpc;return true;
    }
    bool finish(std::uint64_t frames,std::uint64_t records) const noexcept {
        return started_&&frames==frame_&&records==seq_;
    }
    std::uint64_t frames() const noexcept{return frame_;}
};
} // namespace sd::asio_supply
