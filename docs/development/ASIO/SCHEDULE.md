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

## ASIO objective correction — 2026-12-14
Apply the final correction in the [device/rhythm-game contract](RHYTHM_GAME_CONTRACT.md). Compatibility expansion is the objective; preserve the existing 68f delivery baseline and P01. Minimum-buffer competition at 32/64f is outside mandatory current development. Do not treat the 32f user synchronization report as PCM/clock fault evidence. Verify actual supported host buffers only as needed. Preserve T02 handover and T03 resumption after A05.

## A02 independent review and A03 start — 2026-12-14
Apply the latest verdict and detailed execution rules in [A02 C04-R1 independent review and A03 authorization](A02_C04_R1_INDEPENDENT_REVIEW.md). A02 reference-host acquisition function pass recognized within submitted evidence; A03 authorized. Inherit A01 design PASS and confirmed D1–D3. Retain A04 32/64/68/72f comparison. Full P01/general host/release unverified. This supersedes prior schedule status.

## Latest decision 2026-12-15
[A04 closure and A05 integrated execution](A04_CLOSE_A05_SINGLE_RUN_DIRECTIVE.md). Recognize A04 objective within submitted evidence, cancel further load tests, authorize A05. Single integrated execution from next command. 32/32 real-time FAIL, 64/128/256/4096 normal delivery PASS (30s), functional regression PASS. Track unverified final evidence. Retain A05 actual-path completion criteria and A06/T03 sequence.
