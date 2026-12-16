#include "AdaptiveSupplyPolicy.h"

#include <cstdlib>
#include <iostream>

static void check(bool condition) {
    if (!condition) std::abort();
}

int main() {
    sdpcm_adaptive::SupplyControl control;
    check(control.plan(false) == 1);
    for (unsigned epoch = 0; epoch < 1000; ++epoch) {
        control.reset();
        for (unsigned generation = 1; generation <= 10; ++generation) {
            const auto factor = control.plan(true);
            check(factor == (generation < 4 ? 2u : 1u));
            for (const unsigned baseline : {4u, 8u}) {
                for (unsigned period = 0; period < 18; ++period) {
                    check(period / (baseline * factor) == (period / baseline) / factor);
                    check(period / (baseline * factor) <= period / baseline);
                }
            }
        }
        check(control.statistics().limitedPlans == 3);
        check(control.statistics().fallbackPlans == 0);
        check(control.plan(false) == 1);
        check(control.statistics().fallbackPlans == 1);
        check(control.plan(true) == 2);
        check(control.plan(true) == 2);
        check(control.plan(false) == 1);
        check(control.plan(true) == 2);
    }
    std::cout << "PASS: 1000 epoch resets, warm-up, fallback and fixed-cap bounds\n";
}
