#pragma once
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <limits>
#include <span>

namespace sd::asio_capture {
// SDK-independent stereo acquisition core. One serialized producer;
// one consumer. Configuration/reset only with both lanes quiesced.
inline constexpr std::size_t maxFrames = 4096, slots = 16;
enum class Encoding : std::uint32_t { pcm32le = 1, dsdLsb1 = 2 };
enum class Fault { none, ownership, order, size, clock, full, incomplete };
enum class Proof { prefill, explicitCompletion, priorHalfReleased, terminalRelease };
struct Ticket { std::uint64_t epoch{}, generation{}; unsigned half{}; };
struct Block {
    Ticket ticket{};
    Proof proof{};
    std::uint64_t firstFrame{}, qpc{};
    std::uint32_t rate{}, frames{};
    std::array<std::byte, maxFrames * 8> pcm{};
    Encoding encoding = Encoding::pcm32le;
};
inline constexpr bool rateCandidate(std::uint32_t rate) noexcept {
    for (auto r : {44100u,48000u,88200u,96000u,176400u,192000u,352800u,384000u,705600u,768000u})
        if (rate == r) return true;
    return false;
}
// Rate-dependent ASIO v1.1 minimum; zero denotes an unsupported rate.
inline constexpr bool hostRateCandidate(std::uint32_t rate, Encoding encoding) noexcept {
    if (encoding == Encoding::pcm32le) return rateCandidate(rate);
    if (encoding != Encoding::dsdLsb1) return false;
    for (const auto base : {44100u, 48000u})
        for (const auto multiplier : {16u, 32u, 64u, 128u, 256u, 512u})
            if (rate == base * multiplier) return true;
    return false;
}
inline constexpr std::uint32_t hostGranularity(Encoding encoding) noexcept {
    return encoding == Encoding::dsdLsb1 ? 8 : 1;
}
inline constexpr std::uint32_t maxHostFrames(Encoding encoding) noexcept {
    return static_cast<std::uint32_t>(maxFrames) * hostGranularity(encoding);
}
inline constexpr std::size_t channelBytes(Encoding encoding, std::uint32_t frames) noexcept {
    return encoding == Encoding::dsdLsb1 ? frames / 8 : std::size_t(frames) * 4;
}
inline constexpr std::uint32_t minimumHostFrames(std::uint32_t rate,
                                                Encoding encoding = Encoding::pcm32le) noexcept {
    const auto unit = hostGranularity(encoding);
    const auto denominator = 48000u * unit;
    return hostRateCandidate(rate, encoding)
        ? static_cast<std::uint32_t>((std::uint64_t(rate) * 32 + denominator / 2) / denominator) * unit
        : 0;
}
inline constexpr bool validHostFrames(std::uint32_t rate, std::uint32_t frames,
                                      Encoding encoding = Encoding::pcm32le) noexcept {
    const auto minimum = minimumHostFrames(rate, encoding);
    return minimum && frames >= minimum && frames <= maxHostFrames(encoding) &&
           frames % hostGranularity(encoding) == 0;
}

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
    Encoding encoding_ = Encoding::pcm32le;
    bool active_{};
    bool fail(Fault f) noexcept {
        auto expected = Fault::none;
        fault_.compare_exchange_strong(expected, f, std::memory_order_release);
        return false;
    }
public:
    Fault fault() const noexcept { return fault_.load(std::memory_order_acquire); }
    // Caller must have joined the old producer and consumer before calling.
    bool start(std::uint64_t epoch, std::uint32_t rate, std::uint32_t frames,
               Encoding encoding = Encoding::pcm32le) noexcept {
        if (active_ || write_.load() != read_.load() || epoch <= epoch_ ||
            !validHostFrames(rate, frames, encoding)) return false;
        halves_ = {}; epoch_ = epoch; rate_ = rate; frames_ = frames; encoding_ = encoding;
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
        if (left.size() != channelBytes(encoding_, frames_) || right.size() != left.size() ||
            first_ > UINT64_MAX - frames_) return fail(Fault::size);
        if (!qpc || qpc < lastQpc_) return fail(Fault::clock);
        const auto w = write_.load(std::memory_order_relaxed);
        if (w - read_.load(std::memory_order_acquire) >= slots || w == UINT64_MAX)
            return fail(Fault::full);
        auto& b = ring_[w % slots];
        b.ticket = t; b.proof = proof; b.qpc = qpc; b.rate = rate_;
        b.frames = frames_; b.firstFrame = first_; b.encoding = encoding_;
        if (encoding_ == Encoding::dsdLsb1) {
            for (std::size_t i = 0; i < left.size(); ++i) {
                b.pcm[i * 2] = left[i];
                b.pcm[i * 2 + 1] = right[i];
            }
        } else {
            for (std::size_t i = 0; i < frames_; ++i) {
                std::memcpy(b.pcm.data() + i * 8, left.data() + i * 4, 4);
                std::memcpy(b.pcm.data() + i * 8 + 4, right.data() + i * 4, 4);
            }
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
        out.qpc = b.qpc; out.rate = b.rate; out.frames = b.frames; out.encoding = b.encoding;
        std::memcpy(out.pcm.data(), b.pcm.data(), channelBytes(b.encoding, b.frames) * 2);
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
