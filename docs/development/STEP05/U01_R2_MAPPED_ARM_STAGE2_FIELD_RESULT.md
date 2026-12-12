# STEP05–07 — MappedArm low-load Test 2 field result and independent review request
[한국어](U01_R2_MAPPED_ARM_STAGE2_FIELD_RESULT_KO.md)

2026-12-12 KST. **Test 2 FAIL; collection complete, independent review pending; Test 3 and STEP08 prohibited.** Designer manages external low load (YouTube/browser, separate X34P output); only synthetic PCM captured. [Runner change](U01_R2_MAPPED_ARM_STAGE2_SIMPLIFIED_RUNNER.md) @ 1d0abfe2d455ef59e3ecd1202433abd5ce11508c. Designer approval d321c47b and autonomy c2e596286 retained.

## Artifact identity
Reconstructed original ZIP from two volumes, 591294222 bytes and field SHA256 F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061 match. 1014 ZIP entries, all 1013 manifest-listed lengths and SHA256 match. [Artifact index](evidence/U01_R2_MappedArm_S2_20261212-161212/ArtifactIndex.csv). Raw archive may contain private host paths; preserve original separately for reviewer, do not publish full raw archive in Git. Candidate e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7; signed SYS 24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8, INF 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018, CAT 64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. RunStatus reused driver/tester, no build/sign. Exit 0 means collection completion, not performance PASS.

## Result
A4 at 180s each, B39 and two C01 restarts: 45/45 collected, PCM and integrity gates 45/45, continuity 44/45 (A52 fails), controls 3/3, supplemental 140.7753128/180s. Direct independent P2 ABI and deterministic token/zero-tail comparison: 358971 records, 55641739/55641739 frames exact (55426500 signal +215239 tail); separate recovery 2001 records/144072 exact frames. Full P1/P2 equality is the existing tester's ETL comparison; no independent P1 ETL decode in this analysis. All 45 ValidBits entries retain numeric format. 3s screens are not long-run performance passes.

| Frames | P99/max jitter ms | >2T | ppm | Phase p-p ms | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms |
|---:|---|---:|---:|---:|---|---|---|
|52|.486167/1.145767|3|-.417227|5.1173|2.0172/2.6844/3.3791|.0395/.4649/.8114|2.0897/2.8251/3.8120|
|72|.501500/1.013200|0|-1.113341|1.8726|3.0004/3.3441/4.4699|.0392/.2642/.5456|3.0327/3.4395/4.5619|
|480|.562600/1.083600|0|.551142|1.1350|19.9372/20.4253/21.0765|.0450/.3355/.9080|19.9904/20.4944/21.3138|
|4800|.677700/.854800|0|1.765984|.9262|199.8522/200.3939/200.6346|.0804/.4588/.9983|199.9461/200.5219/200.8526|

[Derived long-run table](evidence/U01_R2_MappedArm_S2_20261212-161212/LongTrialSummary.csv). All four PerformanceProposal=PROPOSAL_EXCEEDED. Ultra R6.2 T01 P99, all T12, T02 P99/max, jitter P99/max, phase and continuity exceed goals. A72 T01 max 4.4699>4.1 and jitter max 1.0132>1.0; A480 jitter max 1.0836>1.0; A4800 P99 .6777>.6. A52 2T=2.1666667ms: three P1 QPC intervals from P2 observations, ending seq 90720 2.2093ms,107748 2.2250ms,116283 2.2291ms. B56 added 967.1536ms, B55 repaid 966.9345ms, difference .2191ms, final drift .0751ms. R5.2 accumulated-clock recovery preserved, instantaneous supply delays unresolved. Compared with separate 1cc792f2 selected timing A72 .5011/.9531, A480 .5929/1.0427, A4800 .6299/1.1022, mixed P99/max improvement/regression; overall advantage of general render arm correction not established. B25 max 1.1887ms, B12 effective 88196Hz, short observations only. High-load B31 unresolved. No new experiment or source change.

## Functional recovery
Rollback update successful; approved SYS/INF/CAT, binding oem104.inf and same-adapter topology gates verified. Historical GUID 690a1ba6… → pretest 372faa0a… → candidate 42047a14… → restored/final 4190cc45…. All three default role IDs and Sound Device default DeviceFormat bytes (44.1kHz/16bit/stereo) match before/after. Existing STEP04 tester 0E39… 3s 72f PCM 144072 frames exact, terminal 5/3. No historical GUID restoration; actual app route and exclusive-priority setting unverified. Core recovery evidence collected, not full functional recovery PASS. RunStatus=FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING. Do not intervene in designer load management.

## Independent review request
Recognize accuracy evidence and partial performance; Test 2 FAIL due to continuity/jitter/Ultra goals. Request independent recovery disposition. Preserve prior FAIL/HOLD. Do not treat existing candidate as passing or repeat it. Evidence-led review of A52 instantaneous delay and other-mode jitter remains needed. No Test 3 authorization or STEP08 advance.
