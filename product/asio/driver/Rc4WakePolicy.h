#pragma once
#include <cstdint>
namespace sd::asio_rc4 {
using U=std::uint64_t;
enum class Policy : U { baseline=0, debtOnly=1, preventive=2 };
inline constexpr bool target(U rate,U h) noexcept {
    return (rate==44100&&h==29)||(rate==384000&&h==256);
}
inline constexpr Policy policy(U rate,U h) noexcept {
    if(rate==44100&&h==29)return Policy::preventive;
    if(target(rate,h)||(rate==192000&&h==128))return Policy::debtOnly;
    return Policy::baseline;
}
inline constexpr bool expand(Policy p,bool debt) noexcept {
    return p==Policy::preventive||(p==Policy::debtOnly&&debt);
}
struct Bucket {
    U plans{},expandedPlans{},firstArms{},appliedLeadTicks{},maxAppliedLead{},
      samples{},clipped{},entries{},lateEntries{},maxEntryLate{},entryLateTicks{};
};
struct Stats { U target{},policy{},baseCap{},expandedCap{}; Bucket zeroDebt{},positiveDebt{}; };
}
