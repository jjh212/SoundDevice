#pragma once
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <limits>
#include <span>

namespace sd::asio_capture {
// Original SDK-independent PCM32LE acquisition core. One serialized producer;
// one consumer. Configuration/reset only with both lanes quiesced.
inline constexpr std::size_t maxFrames = 4096, slots = 16;
enum class Fault { none, ownership, order, size, clock, full, incomplete };
enum class Proof { prefill, explicitCompletion, priorHalfReleased, terminalRelease };
struct Ticket { std::uint64_t epoch{}, generation{}; unsigned half{}; };
struct Block {
    Ticket ticket{};
    Proof proof{};
    std::uint64_t firstFrame{}, qpc{};
    std::uint32_t rate{}, frames{};
    std::array<std::byte, maxFrames * 8> pcm{};
};
inline constexpr bool rateCandidate(std::uint32_t rate) noexcept {
    for (auto r : {44100u,48000u,88200u,96000u,176400u,192000u,352800u,384000u})
        if (rate == r) return true;
    return false;
}
// Rate-dependent ASIO v1.1 minimum; zero denotes an unsupported rate.
inline constexpr std::uint32_t minimumHostFrames(std::uint32_t rate) noexcept {
    return rateCandidate(rate) ? static_cast<std::uint32_t>((std::uint64_t(rate) * 32 + 24000) / 48000) : 0;
}
inline constexpr bool validHostFrames(std::uint32_t rate, std::uint32_t frames) noexcept {
    const auto minimum = minimumHostFrames(rate);
    return minimum && frames >= minimum && frames <= maxFrames;
}
// Representative test H only; actual ASIO supply S is the negotiated H.
inline constexpr std::uint32_t representativeFrames(std::uint32_t rate) noexcept {
    return static_cast<std::uint32_t>((std::uint64_t(rate) * 64 + 24000) / 48000);
}
// Exact rational offset, no repeated rounding accumulation. False on overflow.
inline bool ticksForFrames(std::uint64_t frames, std::uint32_t rate,
                           std::uint64_t frequency, std::uint64_t& ticks) noexcept {
    if (!rate || !frequency) return false;
    constexpr auto max = std::numeric_limits<std::uint64_t>::max();
    const auto whole = frames / rate, rem = frames % rate;
    if (whole > max / frequency || (rem && frequency > max / rem)) return false;
    const auto a = whole * frequency, b = rem * frequency / rate;
    if (a > max - b) return false;
    ticks = a + b;
    return true;
}
class Core {
    struct Half { bool pending{}; Ticket ticket{}; };
    std::array<Half, 2> halves_{};
    std::array<Block, slots> ring_{};
    alignas(64) std::atomic<std::uint64_t> write_{0}, read_{0};
    std::atomic<Fault> fault_{Fault::none};
    std::uint64_t epoch_{}, issued_{}, completed_{}, first_{}, lastQpc_{};
    std::uint32_t rate_{}, frames_{};
    bool active_{};
    bool fail(Fault f) noexcept {
        auto expected = Fault::none;
        fault_.compare_exchange_strong(expected, f, std::memory_order_release);
        return false;
    }
public:
    Fault fault() const noexcept { return fault_.load(std::memory_order_acquire); }
    // Caller must have joined the old producer and consumer before calling.
    bool start(std::uint64_t epoch, std::uint32_t rate, std::uint32_t frames) noexcept {
        if (active_ || write_.load() != read_.load() || epoch <= epoch_ ||
            !validHostFrames(rate, frames)) return false;
        halves_ = {}; epoch_ = epoch; rate_ = rate; frames_ = frames;
        issued_ = completed_ = first_ = lastQpc_ = 0;
        read_.store(0); write_.store(0); fault_.store(Fault::none); active_ = true;
        return true;
    }
    bool begin(unsigned half, Ticket& ticket) noexcept {
        if (!active_ || fault() != Fault::none) return false;
        if (half >= halves_.size() || halves_[half].pending || issued_ == UINT64_MAX)
            return fail(Fault::ownership);
        ticket = {epoch_, issued_++, half};
        halves_[half] = {true, ticket};
        return true;
    }
    // The adapter MUST establish actual host write completion and ownership
    // before calling. A callback invocation/return alone is not a proof.
    bool complete(Ticket t, Proof proof, std::uint64_t qpc,
                  std::span<const std::byte> left, std::span<const std::byte> right) noexcept {
        if (!active_ || fault() != Fault::none) return false;
        if (t.half >= halves_.size() || t.epoch != epoch_) return fail(Fault::ownership);
        auto& h = halves_[t.half];
        if (!h.pending || h.ticket.generation != t.generation) return fail(Fault::ownership);
        if (t.generation != completed_ || (proof == Proof::prefill && completed_ != 0))
            return fail(Fault::order);
        if (left.size() != std::size_t(frames_) * 4 || right.size() != left.size() ||
            first_ > UINT64_MAX - frames_) return fail(Fault::size);
        if (!qpc || qpc < lastQpc_) return fail(Fault::clock);
        const auto w = write_.load(std::memory_order_relaxed);
        if (w - read_.load(std::memory_order_acquire) >= slots || w == UINT64_MAX)
            return fail(Fault::full);
        auto& b = ring_[w % slots];
        b.ticket = t; b.proof = proof; b.qpc = qpc; b.rate = rate_;
        b.frames = frames_; b.firstFrame = first_;
        for (std::size_t i = 0; i < frames_; ++i) {
            std::memcpy(b.pcm.data() + i * 8, left.data() + i * 4, 4);
            std::memcpy(b.pcm.data() + i * 8 + 4, right.data() + i * 4, 4);
        }
        h.pending = false; ++completed_; first_ += frames_; lastQpc_ = qpc;
        write_.store(w + 1, std::memory_order_release);
        return true;
    }
    // Consumer only; copy actual bytes before releasing slot credit.
    bool pop(Block& out) noexcept {
        const auto r = read_.load(std::memory_order_relaxed);
        if (r == write_.load(std::memory_order_acquire)) return false;
        const auto& b = ring_[r % slots];
        out.ticket = b.ticket; out.proof = b.proof; out.firstFrame = b.firstFrame;
        out.qpc = b.qpc; out.rate = b.rate; out.frames = b.frames;
        std::memcpy(out.pcm.data(), b.pcm.data(), std::size_t(b.frames) * 8);
        read_.store(r + 1, std::memory_order_release);
        return true;
    }
    // Stop after producer quiescence. Consumer may drain accepted blocks;
    // unresolved writes remain a fault, never replaced with fabricated PCM.
    bool finish() noexcept {
        if (!active_) return false;
        active_ = false;
        if (issued_ != completed_) fail(Fault::incomplete);
        return fault() == Fault::none;
    }
};
} // namespace sd::asio_capture
