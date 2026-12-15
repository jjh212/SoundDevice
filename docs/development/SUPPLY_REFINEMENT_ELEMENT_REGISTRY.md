# Supply refinement element registry — initial inventory
[한국어](SUPPLY_REFINEMENT_ELEMENT_REGISTRY_KO.md) · [Roadmap](TRANSIT_ADAPTIVE_RESEARCH_ROADMAP.md)

2026-12-16 designer decision. Record individual and combined refinements as elements. IDs below are provisional management labels, not actual control API or approved intensity ranges. Reuse success/failure history without duplicate tests.

| ID | Element | Managed aspect | Evidence |
|---|---|---|---|
| E01 | Supply frames | Actual H and negotiation | H32 success, prior H64/128/256 evidence |
| E02 | Clock recovery | T/x policy | R3 T/8, 88200/59 T/4, selected ASIO policies |
| E03 | Advance wake | Enablement and cap | R5.2/R3 |
| E04 | Debt-based wake expansion | Condition and intensity | ASIO selections, SH02 384000/256 adopted; restore other seven |
| E05 | Preventive wake | Condition and intensity | ASIO rc.4 44100/29 adopted, rc.5/6 rejected evidence |
| E06 | Timer delay estimation | Estimation policy | Existing EWMA; new adjustment unverified |
| E07 | Bounded refill wait | Safe wait control | R3 one-defer, real generation protection |
| E08 | Supply spacing | Control within safe range | R3 floor/guard; mandatory safety immutable |
| E09 | P2 delivery stability | Later verified elements | SH02-R2 boundary isolation in progress |

H=S, lossless continuity, actual packet ownership, safety and lifecycle protection are immutable constraints, not optional tuning elements. Correct device contracts such as FIFO declaration are not arbitrary intensity controls.
Record each element/combination's objective, condition, setting identity/range, P01–06 effect, side effects, dependencies/conflicts, fallback, actual source/measurement evidence and adoption/hold/rejection history. Preserve failures without automatically executing unverified combinations. Reuse [ASIO policies](ASIO/A04_V11_REFINEMENT_CLOSURE.md), [shared policies](STEP08/SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE.md), [R3 exclusive freeze](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE.md). New adaptive control/connection contracts are follow-up research goals; detailed control design is outside this record.
