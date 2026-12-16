#pragma once

namespace sdpcm_adaptive {
struct Statistics {
    unsigned long long limitedPlans = 0;
    unsigned long long fallbackPlans = 0;
};

// An absent or unsafe observation delegates to the fixed policy.
class SupplyControl {
    unsigned qualified_ = 0;
    Statistics statistics_{};

public:
    void reset() noexcept {
        qualified_ = 0;
        statistics_ = {};
    }

    unsigned plan(bool qualified) noexcept {
        if (!qualified) {
            qualified_ = 0;
            ++statistics_.fallbackPlans;
            return 1;
        }
        if (qualified_ < 4) ++qualified_;
        if (qualified_ == 4) return 1;
        ++statistics_.limitedPlans;
        return 2;
    }

    const Statistics& statistics() const noexcept { return statistics_; }
};
}
