# P02 — Clock and phase refinement directive
[한국어](P02_DIRECTIVE_KO.md) | English

Status: **ISSUED — after independent P01 PASS**. [Overall directive](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) and constitution govern. Inherited product 1cc792f2c234e2e0985143571127f1b17b3d6677, dedicated tester SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Authorized after independent P01 PASS.

## Objective and implementation
Preserve R5.2 EWMA/750us protection/T/8 repayment; separate instantaneous delay, debt, drift and phase. B54 extension is not debt. No failed clamp.

## Reuse P01 measurements and scope
Direct comparison of all 32 P01 raw Clock.csv against P02 criteria: 13/32 misses (U 5, L 0, M 3, HQ 5), abs ppm misses 12, phase P-P misses 2 (one overlap). Reuse [existing metrics](P01_TURN01_FINAL_METRICS.csv) and P01 evidence. U 88.2k/176.4k abs ppm about 34.94/34.45, several HQ ppm misses; U44.1k phase4.8439ms. Distinguish phase, average rate error and 30s endpoint effects; minimally change evidenced recovery/debt cause. No target/measurement formula/tester priority changes. Preserve zero interruption; no separate P03–P06 modifications. Reuse frozen tester without rebuild. Under the designer-defined P Series contract, prescribe no separate load condition. Do not require external app execution/playback. Record actual environment only; no additional 180s gate.

## Test and acceptance
Full 30s TURN (four modes×eight rates, 32 combinations, 16min). Same binary, existing tester/frame mapping/conditions. PCM100%, mandatory safety/normal termination/recovery. Cumulative checks: **P01 + P02**.
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination
- P02: abs ppm/phase P-P: U ≤9.25/4.02ms, L ≤20/6ms, M/HQ ≤5/2ms
Later P metrics recorded only. Freeze on 32/32 PASS. No extra 180s gate. On failure correct target and repeat TURN. 

## Submission
Record actual changes/experiments/verification request in [result](P02_RESULT.md), register in GitHub and deliver title/pinned link to verifier. No follow-up directive before request. No unnecessary expansion or duplicate verification.
