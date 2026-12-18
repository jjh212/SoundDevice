#pragma once
#include <algorithm>
#include <cstdint>
#include <limits>
namespace sd::asio_wake {
using U=std::uint64_t;
struct Stats {U cap{},onThreshold{},offThreshold{},estimate{},peakEstimate{},lead{},peakLead{},firstArms{},compensatedArms{},samples{},clipped{},earlySignals{},maxExcess{},guardRearms{},tailWaits{},tailTicks{},maxTailTicks{};};
// Target selection is based on the actual negotiated pair, not a family label.
inline constexpr bool recoveryTarget(U rate,U frames) noexcept {
    return (rate==44100&&frames==29)||(rate==192000&&frames==128);
}
struct RecoveryStats {
    U target{},debtPlans{},expandedPlans{},recoveryArms{},appliedLeadTicks{},maxAppliedLead{},
      recoverySamples{},recoveryClipped{},repaymentPlans{},repaymentAtCap{},
      entries{},lateEntries{},maxEntryLate{},added{},repaid{},finalDebt{},baseCap{},expandedCap{};
};
// Predict only the first timer wake excess. Never change the R3 delivery deadline.
class AdaptiveWake {
    Stats s_{}; bool active_{};
public:
    bool init(U period,U frequency) noexcept {
        s_={};active_=false;
        if(period<8||!frequency)return false;
        s_.cap=std::min(period/2,frequency/2000); // <= half a period and <= 500 us
        s_.onThreshold=std::max<U>(1,period/8);s_.offThreshold=std::max<U>(1,period/16);
        return s_.cap<=(std::numeric_limits<U>::max()-4)/8;
    }
    // Only negotiated recovery targets call this method, after R3 selects the deadline.
    // The estimator and current lead are clamped immediately on return to baseline.
    void selectRecoveryCap(bool debt,U period,U frequency) noexcept {
        const U cap=std::min(debt?period:period/2,frequency/2000);
        if(cap==s_.cap)return;
        s_.cap=cap;
        s_.estimate=std::min(s_.estimate,cap);
        if(active_&&s_.estimate<s_.offThreshold)active_=false;
        if(!active_&&s_.estimate>=s_.onThreshold&&cap>=s_.onThreshold)active_=true;
        s_.lead=active_?s_.estimate:0;
    }
    U lead() const noexcept {return s_.lead;}
    void firstArm(U applied) noexcept {++s_.firstArms;if(applied){++s_.compensatedArms;s_.peakLead=std::max(s_.peakLead,applied);}}
    void observe(U due,U actual) noexcept {
        if(!due||!actual)return;
        ++s_.samples;if(actual<due)++s_.earlySignals;
        const U raw=actual>due?actual-due:0;s_.maxExcess=std::max(s_.maxExcess,raw);
        const U excess=std::min(raw,s_.cap);if(raw>s_.cap)++s_.clipped;
        s_.estimate=(7*s_.estimate+excess+4)/8;s_.peakEstimate=std::max(s_.peakEstimate,s_.estimate);
        if(active_&&s_.estimate<s_.offThreshold)active_=false;
        if(!active_&&s_.estimate>=s_.onThreshold&&s_.cap>=s_.onThreshold)active_=true;
        s_.lead=active_?s_.estimate:0;
    }
    void rearm() noexcept {++s_.guardRearms;}
    void tail(U ticks) noexcept {++s_.tailWaits;s_.maxTailTicks=std::max(s_.maxTailTicks,ticks);const U max=std::numeric_limits<U>::max();s_.tailTicks=ticks>max-s_.tailTicks?max:s_.tailTicks+ticks;}
    const Stats& stats() const noexcept {return s_;}
};
}
