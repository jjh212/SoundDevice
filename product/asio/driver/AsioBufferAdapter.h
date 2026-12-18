#pragma once
// Original internal adapter; requires separately obtained SDK 2.3.5.
#include "asiosys.h"
#include "asio.h"
#include "CaptureCore.h"
#include <array>
#include <span>
#include <optional>

namespace sd::asio_capture {
// Serialized scheduler lane only. The caller must establish actual ownership
// at prefill, switch, and stop boundaries. No COM or scheduler is provided.
class BufferAdapter {
    Core& core_;
    std::array<std::array<std::array<std::byte,maxFrames*4>,2>,2> buffers_{};
    std::optional<Ticket> pending_;
    std::uint32_t rate_{}, frames_{};
    Encoding encoding_ = Encoding::pcm32le;
    bool prepared_{}, running_{}, failed_{};
    unsigned nextHalf_{};
    bool capture(Proof proof, std::uint64_t tick) noexcept {
        if (!pending_) return false;
        const auto ticket = *pending_;
        const auto n = channelBytes(encoding_, frames_);
        if (!core_.complete(ticket,proof,tick,{buffers_[0][ticket.half].data(),n},
                             {buffers_[1][ticket.half].data(),n})) return false;
        pending_.reset(); return true;
    }
public:
    explicit BufferAdapter(Core& core) noexcept : core_(core) {}
    ASIOError prepare(ASIOBufferInfo* info, ASIOInt32 count, ASIOInt32 frames, std::uint32_t rate,
                      Encoding encoding = Encoding::pcm32le) noexcept {
        if (prepared_ || running_ || !info || count != 2 || frames <= 0 ||
            !validHostFrames(rate, static_cast<std::uint32_t>(frames), encoding)) return ASE_InvalidParameter;
        if (info[0].isInput || info[1].isInput || info[0].channelNum<0 || info[0].channelNum>1 ||
            info[1].channelNum<0 || info[1].channelNum>1 || info[0].channelNum==info[1].channelNum)
            return ASE_InvalidParameter;
        frames_=std::uint32_t(frames); rate_=rate; encoding_=encoding;
        for(auto& ch:buffers_) for(auto& half:ch) half.fill(std::byte{});
        for(int c=0;c<2;++c) for(int h=0;h<2;++h)
            info[c].buffers[h]=buffers_[std::size_t(info[c].channelNum)][h].data();
        prepared_=true; return ASE_OK;
    }
    // Only call when actual prefill ownership has been established by host contract.
    bool startPrefilled(std::uint64_t epoch,std::uint64_t tick) noexcept {
        if(!prepared_ || running_ || !core_.start(epoch,rate_,frames_,encoding_)) return false;
        running_=true; failed_=false; nextHalf_=0; Ticket t;
        if(!core_.begin(1,t)) return false;
        pending_=t; return capture(Proof::prefill,tick);
    }
    // Explicit-completion-only candidate. A deadline is a contractual handoff
    // for a compliant standard double-buffer host, not proof of actual writes.
    // Without a qualified ready signal do not read the pending half.
    bool beforeSwitch(unsigned next,std::uint64_t tick) noexcept {
        if(!running_ || failed_) return false;
        if(next!=nextHalf_ || (pending_ && pending_->half==next)) {failed_=true; return false;}
        if(pending_ || !tick) {failed_=true; return false;}
        Ticket t;
        if(!core_.begin(next,t)) {failed_=true; return false;}
        pending_=t; nextHalf_^=1; return true;
    }
    // Only on the same callback lane after an explicit completed-generation signal.
    bool completeReady(std::uint64_t tick) noexcept {
        if (!running_ || failed_ || !pending_ || !capture(Proof::explicitCompletion,tick)) { failed_=true; return false; }
        return true;
    }
    // Async association remains unsupported; driver must explicitly qualify the signal.
    ASIOError outputReady() const noexcept { return ASE_NotPresent; }
    bool stop(bool terminalOwnershipConfirmed,std::uint64_t tick) noexcept {
        if(!running_) return false;
        (void)terminalOwnershipConfirmed; (void)tick;
        const bool tailOk=!failed_ && !pending_;
        running_=false; const bool coreOk=core_.finish(); pending_.reset(); return tailOk&&coreOk;
    }
    ASIOError dispose() noexcept {
        if(running_ || !prepared_) return ASE_InvalidMode;
        prepared_=false; return ASE_OK;
    }
};
}
