# ASIO development schedule — T02 catch-up and integrated T03 resumption
[한국어](SCHEDULE_KO.md)

[Overall directive](IMPLEMENTATION_DIRECTIVE.md). Inherit WASAPI T01/T02 normal-delivery PASS; T03–T08 deferred. Product/approval SHAs in overall directive. New ASIO catch-up schedule; retain existing ten STEP IDs.
| Order | Directive | Objective/completion | Provisional work estimate | Status |
|---|---|---|---:|---|
| A01 | [Technical/contract design](A01.md) | SDK rights, native path, format/buffer/ABI/ownership design | 1–2h | Initial research/design authorized |
| A02 | [ASIO driver](A02.md) | x64 registration/load/callback/output acquisition | 2–4h | Pending |
| A03 | [Lossless delivery](A03.md) | P1/P2 100%, independent consumer contract/lifecycle | 2–4h | Pending |
| A04 | [Performance/format/stability](A04.md) | Actual negotiation/68f mapping, supported formats/eight-rate 180s as applicable, P01–06 | 2–4h | Pending |
| A05 | [A-T01/A-T02 catch-up](A05.md) | Two actual ASIO paths each 180s PASS | 1–2h | Pending |
| A06 | [Integrated T03–T08](A06.md) | Original WASAPI tests plus ASIO counterparts/cross-path verification | Estimate after A05 | Pending |
| Existing STEP09–10 | Existing distribution directives, amend as needed | Integrated install/run/remove/release | Re-estimate existing schedule separately | Pending |

A01–A05 provisional work 8–16h (verifier planning estimate, not measured/approved budget/completion guarantee). License response/approval, field host setup, actual defects, integrated testing are separate variables. Do not automatically add to or replace prior 12h WASAPI budget. Re-estimate time/cost after A01. Pure observation: A04 24 min if eight rates supported; A05 6 min; original T03–T08 6×180s=18 min WASAPI observation; ASIO counterpart/cross-path additional based on actual support; reuse valid overlapping data. License/host purchase costs undetermined; no unauthorized purchase.
No enforced implementer time allocation. After A01 design approval progress by independent step approval, no redundant approvals. T03 resumes after A05 independent PASS. Regression only for affected existing functions. Resolve mandatory integrated and existing OPEN items before final distribution.
