# P05 — Acquisition and delivery latency refinement directive
[한국어](P05_DIRECTIVE_KO.md) | English

Status: **UNISSUED DRAFT — issue after verification request**. [Overall directive](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) and constitution govern. Record preceding adopted SHA at issuance; draft is not authorization.

## Objective and implementation
Separate T01 acquisition, T12 PcmPublish/completion/IOCP/receiver scheduling and T02 total. Change actual bottleneck only. Do not conflate WDF completion with receiver observation or disguise tester priority changes as improvement.

## Test and acceptance
Full 30s TURN (four modes×eight rates, 32 combinations, 16min). Same binary, existing tester/frame mapping/conditions. PCM100%, mandatory safety/normal termination/recovery. Cumulative checks: **P01 + P02 + P03 + P04 + P05**.
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination
- P02: abs ppm ≤20 for all modes. Regular phase P-P: U ≤4.02ms, L ≤6ms, M/HQ ≤2ms.
- P03: Adjacent P1 intervals >2T: 0
- P04: Jitter P99/max: U ≤.486/.953ms, L/M/HQ ≤.6/1.0ms
- P05: T01/T12/T02 P50/P99/max: fixed mode targets in overall directive §4
Later P metrics recorded only. Freeze on 32/32 PASS. No extra 180s gate. On failure correct target and repeat TURN. 

## Submission
Record actual changes/experiments/verification request in [result](P05_RESULT.md), register in GitHub and deliver title/pinned link to verifier. No follow-up directive before request. No unnecessary expansion or duplicate verification.
