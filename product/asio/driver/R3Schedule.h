#include "Rc3RepaymentPolicy.h"
#pragma once
#include <algorithm>
#include <cstdint>
#include <limits>
namespace sd::asio_r3 {
using U=std::uint64_t;
struct Stats {U planned{},overdue{},extensions{},repayments{},repaid{},peakDebt{},debt{},maxWakeLate{},entries{};};
inline bool add(U a,U b,U& out) noexcept {if(a>std::numeric_limits<U>::max()-b)return false;out=a+b;return true;}
// R3-style reservation in QPC ticks. No frame number or PCM ownership is changed.
class Schedule {
    U period_{},floor_{}; Stats stats_{};
public:
    bool init(U period,U half,U min650us) noexcept {
        period_=period;floor_=std::max(half,min650us);stats_={};return period_>=8&&floor_&&floor_<=period_;
    }
    bool plan(U nominal,U now,U completion,U& target, bool rc3Quarter=false, std::uint64_t* rc3AboveCap=nullptr) noexcept {
        if(!period_||!nominal||!now||!completion||completion>now)return false;
        U base{},earliest{},future{};
        if(!add(nominal,stats_.debt,base)||!add(completion,floor_,earliest)||!add(now,1,future))return false;
        if(base<=now){
            // C03: retain the actual completion-spacing guard, but do not
            // reserve an additional whole period after an overdue deadline.
            // Only the minimum safe future target becomes new debt.
            target=std::max(earliest,future);
            if(!add(stats_.debt,target-base,stats_.debt))return false;
            ++stats_.overdue;stats_.peakDebt=std::max(stats_.peakDebt,stats_.debt);
        }else{
            const auto safe=std::max(earliest,future);target=base;
            if(safe>base){target=safe;++stats_.extensions;}
            else if(stats_.debt){const auto n=(rc3Quarter ? sd::asio_rc3::limit(period_, stats_.debt, base-safe, rc3AboveCap) : std::min({period_/8,stats_.debt,base-safe}));
                if(n){target-=n;stats_.debt-=n;++stats_.repayments;if(!add(stats_.repaid,n,stats_.repaid))return false;}}
        }
        ++stats_.planned;return target>now&&target>=earliest&&target>=nominal;
    }
    bool entered(U actual,U target) noexcept {if(!actual||actual<target)return false;++stats_.entries;stats_.maxWakeLate=std::max(stats_.maxWakeLate,actual-target);return true;}
    const Stats& stats() const noexcept {return stats_;}
};
}
