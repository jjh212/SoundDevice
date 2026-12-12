# P02 — Clock and phase refinement directive
[한국어](P02_DIRECTIVE_KO.md) | English

Status: **UNISSUED DRAFT — issue after verification request**. [Overall directive](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) and constitution govern. Record preceding adopted SHA at issuance; draft is not authorization.

## Objective and implementation
Preserve R5.2 EWMA/750us protection/T/8 repayment; separate instantaneous delay, debt, drift and phase. B54 extension is not debt. No failed clamp.

## Test and acceptance
Full 30s TURN (four modes×eight rates, 32 combinations, 16min). Same binary, existing tester/frame mapping/conditions. PCM100%, mandatory safety/normal termination/recovery. Cumulative checks: **P01 + P02**.
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination
- P02: abs ppm/phase P-P: U ≤9.25/4.02ms, L ≤20/6ms, M/HQ ≤5/2ms
Later P metrics recorded only. Freeze on 32/32 PASS. No extra 180s gate. On failure correct target and repeat TURN. 

## Submission
Record actual changes/experiments/verification request in [result](P02_RESULT.md), register in GitHub and deliver title/pinned link to verifier. No follow-up directive before request. No unnecessary expansion or duplicate verification.
