#pragma once
#include <algorithm>
#include <cstdint>
namespace sd::asio_rc3 {
using U=std::uint64_t;
struct RepaymentStats {U repaymentCap{},aboveCapSlackPlans{},aboveCapSlackTicks{},maxAboveCapSlack{},aboveOldCapPlans{},aboveOldCapTicks{};};
constexpr bool quarterTarget(U rate,U frames) noexcept {return rate==44100&&frames==29;}
constexpr U cap(U period,bool quarter) noexcept {return quarter?period/4:period/8;}
// Only called by the quarter-target branch of the original non-overdue repayment expression.
constexpr U limit(U period,U debt,U slack,U* aboveCap=nullptr) noexcept {
    const U available=std::min(debt,slack), ceiling=cap(period,true);
    if(aboveCap)*aboveCap=available>ceiling?available-ceiling:0;
    return std::min(ceiling,available);
}
}
