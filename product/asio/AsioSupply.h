#pragma once
// Original SDK-independent ASIO supply schema. Not WASAPI ABI v1.
#include "CaptureCore.h"
#include <algorithm>
#include <type_traits>
namespace sd::asio_supply {
using asio_capture::Block;
constexpr std::uint32_t version=1, sourceAsio=1, stereoPcm32LE=1;
constexpr std::size_t maxSupply=544, maxSpans=19, queueSlots=16;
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
constexpr std::uint32_t shortTail=1;
enum class Fault : std::uint32_t { none, invalid, sequence, backpressure, aborted };
// One worker, emit returns true ONLY after record is accepted by bounded transport.
// On failed emit the exact accepted prefix is retained; no overwrite/retry/reorder.
class Reblock {
    Record r_{};
    std::uint64_t nextGen_{}, received_{}, published_{}, lastQpc_{}, nextSeq_{};
    std::uint32_t size_{};
    Fault fault_{};
    bool active_{};
    bool fail(Fault f) noexcept { if(fault_==Fault::none)fault_=f; return false; }
    template<class Emit> bool flush(Emit& emit, bool tail) {
        if(!r_.frames)return true;
        if(nextSeq_==UINT64_MAX || published_>UINT64_MAX-r_.frames)return fail(Fault::invalid);
        r_.seq=nextSeq_; r_.firstFrame=published_; r_.flags=tail?shortTail:0;
        std::fill(r_.spans.begin()+r_.spanCount,r_.spans.end(),Span{});
        std::fill(r_.pcm.begin()+std::size_t(r_.frames)*8,r_.pcm.end(),std::byte{});
        if(!emit(r_))return fail(Fault::backpressure);
        published_+=r_.frames; ++nextSeq_; r_.frames=r_.spanCount=r_.flags=0;
        return true;
    }
public:
    bool start(std::uint64_t epoch,std::uint32_t rate,std::uint32_t h,std::uint64_t frequency) noexcept {
        if(active_||!epoch||epoch<=r_.epoch||!frequency||!asio_capture::rateCandidate(rate)||h<32||h>asio_capture::maxFrames)return false;
        r_={};r_.epoch=epoch;r_.rate=rate;r_.hostFrames=h;r_.frequency=frequency;
        size_=asio_capture::supplyFrames(rate);nextGen_=received_=published_=lastQpc_=nextSeq_=0;fault_=Fault::none;active_=true;return true;
    }
    template<class Emit> bool push(const Block& b,Emit&& emit) {
        if(!active_||fault_!=Fault::none)return false;
        if(b.ticket.epoch!=r_.epoch||b.rate!=r_.rate||b.frames!=r_.hostFrames||!b.qpc||b.ticket.half>1||
            unsigned(b.proof)>unsigned(asio_capture::Proof::terminalRelease)||received_>UINT64_MAX-b.frames)return fail(Fault::invalid);
        if(b.ticket.generation!=nextGen_||b.firstFrame!=received_||b.qpc<lastQpc_||nextGen_==UINT64_MAX)return fail(Fault::sequence);
        ++nextGen_; received_+=b.frames;lastQpc_=b.qpc;
        for(std::uint32_t off=0;off<b.frames;){
            auto n=std::min(size_-r_.frames,b.frames-off);
            if(!n||r_.spanCount>=maxSpans)return fail(Fault::invalid);
            r_.spans[r_.spanCount++]={b.ticket.generation,b.qpc,off,n,b.frames,std::uint32_t(b.proof)};
            std::memcpy(r_.pcm.data()+std::size_t(r_.frames)*8,b.pcm.data()+std::size_t(off)*8,std::size_t(n)*8);
            r_.frames+=n;off+=n;
            if(r_.frames==size_&&!flush(emit,false))return false;
        }
        return true;
    }
    template<class Emit> bool finish(bool normal,Emit&& emit) {
        if(!active_)return false;
        active_=false;
        if(!normal)return fail(Fault::aborted);
        if(fault_!=Fault::none)return false;
        if(!flush(emit,true))return false;
        return received_==published_;
    }
    Fault fault() const noexcept{return fault_;}
    std::uint64_t received() const noexcept{return received_;}
    std::uint64_t published() const noexcept{return published_;}
    std::uint64_t records() const noexcept{return nextSeq_;}
};
// Reader validates entire sequence and span provenance, separately from PCM comparison.
class Validator {
    std::uint64_t epoch_{},frequency_{},seq_{},frame_{},lastQpc_{},lastGen_{};
    std::uint32_t rate_{},host_{},nextOffset_{};
    bool tail_{},started_{};
public:
    bool accept(const Record& r) noexcept {
        if(tail_||r.schema!=version||r.source!=sourceAsio||r.encoding!=stereoPcm32LE||!r.epoch||!r.frequency||
           !asio_capture::rateCandidate(r.rate)||r.hostFrames<32||r.hostFrames>asio_capture::maxFrames||
           !r.frames||r.frames>asio_capture::supplyFrames(r.rate)||!r.spanCount||r.spanCount>maxSpans||r.flags>shortTail||
           ((r.flags==shortTail)!=(r.frames<asio_capture::supplyFrames(r.rate)))||
           r.seq!=seq_||r.firstFrame!=frame_||frame_>UINT64_MAX-r.frames||seq_==UINT64_MAX)return false;
        if(started_&&(r.epoch!=epoch_||r.frequency!=frequency_||r.rate!=rate_||r.hostFrames!=host_))return false;
        auto gen=lastGen_,q=lastQpc_;auto offset=nextOffset_;std::uint32_t sum=0;
        for(std::uint32_t i=0;i<r.spanCount;++i){const auto& s=r.spans[i];
            if(s.hostFrames!=r.hostFrames||s.generation!=gen||s.hostOffset!=offset||!s.p1Qpc||s.p1Qpc<q||
               (offset&&s.p1Qpc!=q)||!s.frames||s.frames>r.hostFrames-offset||s.frames>r.frames-sum||
               s.proof>unsigned(asio_capture::Proof::terminalRelease))return false;
            offset+=s.frames;sum+=s.frames;q=s.p1Qpc;
            if(offset==r.hostFrames){if(gen==UINT64_MAX)return false;++gen;offset=0;}
        }
        if(sum!=r.frames||(r.flags==shortTail&&offset))return false;
        epoch_=r.epoch;frequency_=r.frequency;rate_=r.rate;host_=r.hostFrames;started_=true;
        ++seq_;frame_+=r.frames;lastQpc_=q;lastGen_=gen;nextOffset_=offset;tail_=r.flags==shortTail;return true;
    }
    bool finish(std::uint64_t frames,std::uint64_t records) const noexcept {
        return started_&&!nextOffset_&&frames==frame_&&records==seq_;
    }
    std::uint64_t frames() const noexcept{return frame_;}
};
} // namespace sd::asio_supply
