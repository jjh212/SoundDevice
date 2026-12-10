# Product development defect, failure and interruption register

English | [한국어](ISSUES_KO.md)

Preserve initial findings and append remediation/rechecks. Distinguish development defects, measured FAIL and evidence-insufficient HOLD.

| ID | Step | Defect / observation | Status | Required action |
|---|---|---|---|---|
| D-STEP01-01 | STEP 01 | Actual successful patch and E02 package absent from Git; development basis intake incomplete | OPEN / HOLD | Obtain existing original patch/package and establish actual E02 development basis identity; no retest |
| D-STEP01-02 | STEP 01 | 23 original R20 measurement files not received/registered; hashes/transcripts only | OPEN / HOLD | Preserve/register existing originals and verify hashes; no new experiments for missing raw data |

Evidence: [STEP 01 independent review 01](STEP01/REVIEW.md) · [Implementer intake blocker](../E02_STEP01_INTAKE.md). No new product performance trial has occurred, so no new performance FAIL is recorded. Track development basis intake separately from raw data preservation; do not delete or close unresolved defects.

## Historical research failures and interruptions
- [R21 64-frame FAIL](../../experiments/E01_E02/20261210/R21_RESULT.md) — preserve failure, refinement closed.
- [E03 field interruption](../../experiments/E03/20261210/FIELD_ATTEMPT_151128.md) — historical HOLD, PCM unmeasured.
- [Research closure](../../research/R003_E02_64_CLOSURE.md) — E03–E07 on hold, do not resume old research.

Link subsequent defects and remediation to actual observations, artifacts, reviewer verdicts and pinned commits. Never conceal failures or overwrite initial failures with later retest success.
