# E74-E01-48 — 48-frame comparison experiment plan
English | [한국어](E01_48_PLAN_KO.md)

2026-12-10 KST. Additional designer directive authorizes E01-only 48-frame comparison. Preserve [74-frame FAIL](E01_RESULT.md) and prior [R05 48-frame FAIL](../../E01_E02/20261210/REPORT.md). Baseline ec04a28da6a0ad3bf47a352f6d4db0f43d4f18ca. Do not replace the 74-frame failure in the candidate comparison. E03–E07 installation/implementation on hold; no E02 change.

## Objective and hypothesis
E01 original UpdatePosition integer-ms DMA advancement explains observed 48/96-frame acquisition. Test whether PCM accuracy improves when 48 frames (1ms) aligns with the actual DMA unit. Prior R05 48-frame failure remains relevant; do not presume pass.

## Conditions and procedure
Reuse [74-frame plan](E01_PLAN.md) and [runner](scripts/Run_E01_74.ps1). Requested/allocated 48 frames, 48kHz PCM16 stereo WASAPI exclusive event-driven, P0→P1, existing 1ms contract. Confirm same E01 package and installed file SHA256 48B3DAF4F25A38D379ABAB3A712B647BAE55243574C186E2C1489A7A1CEBA60C. Balanced and same idle host; Optimal overlay not independently confirmed. Three 10s trials, then one 60s only if all pass; stop on first nonpass. No PCM submission if allocation differs from 48. Maximum nominal stimulus 90s; estimated extra setup/user-mode build/analysis 1–2 minutes (not measured). Preserve existing exactness and provisional clock gates, PCM/ETL/CSV/hash preservation, exclusion of failed T01 from comparison. Same stimulus algorithm and frame-dependent seed rule (seed itself differs from 74). Temporary measurement setting only with explicit approval switch; reload E01 only and verify restoration afterward. Missing/1 without approval yields HOLD. Automatic recovery cannot be guaranteed on fault/forced termination. No driver modification/reinstallation/contract/power/security changes.

[Runner](scripts/Run_E01_48.ps1). Download pinned commit in administrator PowerShell and execute; add -ApproveTemporaryE01MeasurementSetting only to approve temporary setting. Separate PCM_E01_48_<timestamp> folder. Runtime and independent review pending.
