#pragma once

#include "../audio/Acx/Samples/Shared/PcmContract.h"
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <stdexcept>

namespace dsdpcm::sdk {
struct Distribution {
    std::uint64_t count{};
    double minimumMs{};
    double maximumMs{};
    double meanMs{};

    void add(double milliseconds) {
        if (count == 0) {
            minimumMs = maximumMs = milliseconds;
        } else {
            minimumMs = std::min(minimumMs, milliseconds);
            maximumMs = std::max(maximumMs, milliseconds);
        }
        ++count;
        meanMs += (milliseconds - meanMs) / static_cast<double>(count);
    }
};

struct BoundaryStatistics {
    Distribution interval;
    Distribution absoluteJitter;
    std::uint64_t gapsOverTwoPeriods{};
    double rateErrorPpm{};
};

// Use one instance per session. The P2 timestamp is the client's completion time,
// even if the packet handler is called later to preserve record order.
class StreamStatistics {
    struct Boundary {
        BoundaryStatistics statistics;
        std::uint64_t firstQpc{};
        std::uint64_t previousQpc{};

        void observe(std::uint64_t qpc, double ticksToMs, double nominalMs,
                     std::uint64_t spanFrames, std::uint32_t rate) {
            const double intervalMs = static_cast<double>(qpc - previousQpc) * ticksToMs;
            statistics.interval.add(intervalMs);
            statistics.absoluteJitter.add(std::abs(intervalMs - nominalMs));
            if (intervalMs > 2 * nominalMs) ++statistics.gapsOverTwoPeriods;
            if (qpc > firstQpc) {
                const double elapsedMs = static_cast<double>(qpc - firstQpc) * ticksToMs;
                statistics.rateErrorPpm =
                    (1000 * static_cast<double>(spanFrames) / elapsedMs / rate - 1) * 1e6;
            }
            previousQpc = qpc;
        }
    };

    Boundary p1_;
    Boundary p2_;
    Distribution delivery_;
    sdpcm::Record first_{};
    sdpcm::Record previous_{};
    std::uint64_t reorderedP2_{};

public:
    // Zero-frame EOS ends the session without contributing a timing sample.
    void observe(const sdpcm::Record& record, std::uint64_t p2Qpc) {
        if (record.frame_count == 0 && (record.flags & sdpcm::Eos)) return;
        if (!record.frame_count || !record.sample_rate_hz || !record.qpc_frequency ||
            !record.p1_qpc || p2Qpc < record.p1_qpc)
            throw std::invalid_argument("invalid PCM timing record");

        const double ticksToMs = 1000.0 / static_cast<double>(record.qpc_frequency);
        if (delivery_.count == 0) {
            first_ = record;
            p1_.firstQpc = p1_.previousQpc = record.p1_qpc;
            p2_.firstQpc = p2_.previousQpc = p2Qpc;
        } else {
            if (record.session_id != first_.session_id ||
                record.qpc_frequency != first_.qpc_frequency ||
                record.sample_rate_hz != first_.sample_rate_hz ||
                record.record_seq <= previous_.record_seq ||
                record.record_seq - previous_.record_seq != 1 ||
                record.first_frame < previous_.first_frame ||
                record.first_frame - previous_.first_frame != previous_.frame_count ||
                record.p1_qpc <= p1_.previousQpc)
                throw std::invalid_argument("discontinuous PCM timing record");

            const double nominalMs = 1000.0 * previous_.frame_count / record.sample_rate_hz;
            const auto spanFrames = record.first_frame - first_.first_frame;
            p1_.observe(record.p1_qpc, ticksToMs, nominalMs, spanFrames, record.sample_rate_hz);
            // IOCP may deliver a later sequence before an earlier one. Measure
            // delivery for both, but omit P2 intervals across reordered times.
            if (p2Qpc > p2_.previousQpc) {
                p2_.observe(p2Qpc, ticksToMs, nominalMs, spanFrames, record.sample_rate_hz);
            } else {
                ++reorderedP2_;
                p2_.previousQpc = p2Qpc;
            }
        }
        delivery_.add(static_cast<double>(p2Qpc - record.p1_qpc) * ticksToMs);
        previous_ = record;
    }

    const Distribution& delivery() const { return delivery_; }
    const BoundaryStatistics& p1() const { return p1_.statistics; }
    const BoundaryStatistics& p2() const { return p2_.statistics; }
    std::uint64_t reorderedP2Intervals() const { return reorderedP2_; }
};
}
