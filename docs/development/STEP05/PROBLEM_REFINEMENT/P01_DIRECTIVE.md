# P01 — Supply interruption refinement directive
[한국어](P01_DIRECTIVE_KO.md) | English

Status: **ISSUED — initial directive**. [Overall directive](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) and constitution govern. Baseline product 1cc792f2.

## Objective and implementation
Distinguish producer wake/ReleaseBuffer, SetRenderPacket entry, registration/gLock and generation transition in the high-load B31 failure; change only the evidenced boundary. Consider C-S3-02 only with proven exact in-flight race and safety. No C-S3-01 unconditional waiting or stale/unregistered slot consumption.

## Test and acceptance
Full 30s TURN (four modes×eight rates, 32 combinations, 16min). Same binary, existing tester/frame mapping/conditions. PCM100%, mandatory safety/normal termination/recovery. Cumulative checks: **P01**.
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination
Later P metrics recorded only. Freeze on 32/32 PASS. No extra 180s gate. On failure correct target and repeat TURN. 

## Submission
Record actual changes/experiments/verification request in [result](P01_RESULT.md), register in GitHub and deliver title/pinned link to verifier. No follow-up directive before request. No unnecessary expansion or duplicate verification.
