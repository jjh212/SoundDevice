# STEP05–07 — Supply timeline reanalysis and restoration of baseline source
[한국어](U01_R2_SUPPLY_REOPTIMIZATION_BOUNDARY_RESULT_KO.md)

2026-12-12 KST. [Independent reoptimization directive](U01_R2_MAPPED_ARM_STAGE2_INDEPENDENT_FIELD_REVIEW.md) @ 376d5e252c45c3207f7a7993791fbe7b278c881a. Freeze failed candidate e2a0cb67 and original evidence. Do not intervene in designer load management.

## New offline evidence
Read A4 Boundary.csv, P2_observations.csv and DelayObservations.csv from the existing original ZIP F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061. QPC 10MHz, full-frame flags=0 P1 within signal. [Derived windows](evidence/U01_R2_MappedArm_S2_20261212-161212/ReoptimizationTimingWindows.csv), [phase and debt](evidence/U01_R2_MappedArm_S2_20261212-161212/ReoptimizationPhaseDebt.csv). No new field run.

| A52 following seq | Gap ms | P0 minus previous P1 ms | T12 ms | B54 after following P1 ms | B54 extension ms |
|---:|---:|---:|---:|---:|---:|
|90720|2.2093|-.4665|.0781|.0517|.5998|
|107748|2.2250|-.9306|.0374|.0074|.6290|
|116283|2.2291|-1.1039|.4790|.0424|.6279|

Observed cumulative B56 minus B55 debt is zero at both P1 boundaries of all three gaps, with no B58 or B53–57 inside. P0 precedes ReleaseBuffer and does not establish slot registration. Under baseline ScheduleNextPass low-frame semantics and assuming complete trace, the subsequent B54 marker less than 750us after P1 constrains safeDeadline to notify return +750us. Subtracting the nominal packet interval from the following nominal deadline yields conditional bounds: current P1 is late .8814–.9331, .9549–.9623, .9188–.9612ms; preceding P1 is early .1928–.2445, .1793–.1867, .1845–.2269ms, respectively (QPC rounding ~.0001ms, not direct arm/expiry). The .0426/.0583/.0624ms excess over 2T combines a preceding early completion and following late completion. Consistent with separate R6.4 10s evidence (100 of 105 long gaps without B58, median due→expiry 1.0923ms, expiry→P1 .0008ms), but actual arm/expiry absent for these three cases.

A52 P1 phase relative to first P1 and nominal timeline: max 4.231333ms seq82892, min -.885967ms seq148703, p-p 5.1173ms. Observed cumulative debt peaks 3.9654ms seq82877; at phase max 3.9233ms, at min zero. This is trace branch summation, not independent in-memory measurement. Subtracting observed debt gives residual p-p 2.1037ms for decomposition only, not achieved performance. Phase max has consecutive B54 extensions and some B58; three >2T intervals have no debt. Treat objectives separately. T12>.451ms on 3782 full-signal A52 records, only one of three >2T gaps. T12 remains a distinct boundary issue.

Non-Ultra A72 max gap 2.5132ms seq118077: T01 4.4699ms/T12 .0920ms; next-generation B53 occurs .0417ms after P1, not a cause of completed gap. A480 seq12225/12226 11.0832/8.9164ms (sum 19.9996ms), no compensation branches: adjacent positive and negative phase return. A4800 max gap 100.8548ms seq1220, T12 .0701ms, no compensation branches. A4800 P99 .6777ms failure and max improvement are distinct goals. Relative arm correction did not establish consistent benefit. Existing high-load B31 evidence cannot separate absent producer callback from lock wait; unconditional wait or acceptance of unregistered/stale PCM prohibited.

## Baseline and next candidate
Compared all 44 product/e02 blobs between 1cc792f2 and failed candidate: only StreamEngine.cpp/h differ. Restore exactly those two baseline blobs in new work branch, preserve other 42 and verify 44/44 baseline identity. Prior failed-candidate branch, signed package and raw evidence unchanged. This is **not adoption of a new candidate or a direction to repeat baseline field tests.** Preserve non-Ultra arm correction as a hypothesis on failed-candidate branch.

Long-run direct arm/expiry observations are absent, and imposing a new early-processing restriction has unknown impact on R5.2 debt recovery and re-arms. Do not claim observed debt subtraction as achieved improvement or repeat failed clamp. Preserve guard/lead/timeout/resolution/1ms/ABI/40 representations/32 mappings/protection. Evidence-supported integrated modification is not yet established; no build, signing, installation or field measurement. Restrict next technical evaluation to a correction that satisfies existing R6.4 arm/expiry distribution, combined early/late completion and debt constraints. No speculative source changes. Prior Test 2 FAIL and Test 3/STEP08 prohibition remain. Existing autonomy remains; no separate approval request.
