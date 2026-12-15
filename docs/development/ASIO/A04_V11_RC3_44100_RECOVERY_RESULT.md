# ASIO v1.1.0-rc.3 — 44.1kHz 29f T/4 field recovery and independent review request
[한국어](A04_V11_RC3_44100_RECOVERY_RESULT_KO.md) · [Directive](A04_V11_RC3_44100_RECOVERY_DIRECTIVE.md) · [Preparation](A04_V11_RC3_44100_RECOVERY_PREPARATION.md) · [rc.2](A04_V11_RC2_H32_RECOVERY_RESULT.md)

2026-12-16 KST · Implementer · field ASIO_A04_V11_RC3_44100_RECOVERY30_20261216-000110_d5c1f813. **44.1kHz 29f P01 PASS (implementer): PCM exact/normal terminal, real-time supply recovery, zero final debt.** Cumulative success evidence 32/32 across rc.1 30 cells, rc.2 192k/128 and rc.3 44100/29; not a single DLL 32-cell field run. Other 31 cells not rerun. Retain Golden v1.0.0 pending independent assessment and designer decision.

## Evidence and functional checks
Direct SHA256 matches Full 11686567B and Review 1114339B. Complete libarchive extraction Full50/30324156B, Review49/9152435B, internal manifest49/49 sizes and hashes, common48/48 identical. Actual 30.0047219s, 1323241f/45629 records. Both PCM files compared in full to deterministic uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741, exact; no separate P0 raw. Cross-checked P0/P1/P2/span generation/seq/frame/half/offset/proof/epoch/QPC/exact flags. Actual rate44100/H=S29/PCM32LE stereo type18, product/callback fault0, stop/child0, terminal/normal1. Getter min29/max4096/preferred128/granularity1; Hmin-1/4097 rejected -998, Hmin/Hmin+1/4096 accepted/disposed, prepared rate change rejected -997. PowerShell syntax check, MSVC configure/build exit0; R3ScheduleTest40, RateAdaptiveContractTest48/142536f, AdaptiveWakeTest40, RecoveryWakeTest32, actual R3-connected Rc3RepaymentTest32/49, all exit0. Balanced, NT10.0.26300.0, 20 logical, no imposed load/background uncontrolled.

Direct private diff inspection: R3Schedule.h plan adds default-false branch and optional diagnostic; target min(T/4,D,base-safe), unchanged non-target min(T/8,D,base-safe). Preserve actual overdue/extension/safety/timebase. NativeDriver exact negotiated 44100/29 only quarterTarget; rc.2 AdaptiveWake header unchanged. Four existing modified, two new, other15 field hashes unchanged. All 19 rc.2 source before/after records identical. Five local embedded sources and runner directly rehashed. rc.1/rc.2/Golden DLL preservation, candidate before/after and registry cleanup field-recorded. Binary originals and complete R3 header not submitted, so their identities rely on field hash/diff rather than direct whole-file rehash. Non-target preservation is source/functional evidence, not proof of identical runtime timing with common branch overhead.

## P01–06 comparison
T=H/Fs; steady fit/phase/jitter/latency excluding prefill; all gap >2T, sampled CPU QPC/20 logical. T02 measures acquisition/delivery, not physical DAC latency. Detailed derived CSV separately provided.
| Metric | rc.1 | rc.2 | rc.3 |
|---|---:|---:|---:|
| P1 rate Hz | 43962.644709 | 44097.858086 | 44099.343246 |
| P1 ratio % | 99.688537 | 99.995143 | 99.998511 |
| Added debt ms | 1343.8885 | 579.1783 | 929.0107 |
| Repaid ms | 1250.6102 | 578.3582 | 929.0107 |
| Peak debt ms | 104.4865 | 2.2923 | 2.5381 |
| Final debt ms | 93.2783 | .8201 | 0 |
| P1/P2 end phase ms | 93.4480/93.4726 | 1.4577/1.4310 | .4468/.5114 |
| P1/P2 >2T | 218/228 | 188/247 | 259/326 |
| P2 >2T excess ms | 27.789854 | 28.281792 | 36.947166 |
| P2 max gap ms | 2.0877 | 2.2358 | 2.7770 |
| P2 short gaps <T/2 | 707 | 1733 | 2510 |
| P2 jitter P99 ms | .599440 | .657124 | .657496 |
| T02 P99/max ms | .0710/.4509 | .128263/1.4474 | .164346/1.7558 |
| Combined CPU % | .372352 | .632554 | .689996 |
| Host/consumer max WS MiB | 31.406/24.738 | 31.410/24.734 | 31.406/24.742 |
| P01 | FAIL | HOLD | PASS (implementer) |

## Effective repayment and assessment
Actual QPF10MHz, T floor6575ticks, cap1643ticks(164.3us), prior821ticks(82.1us). 7150 repayments, 4193 cap hits; 5632 actual repayments exceeded old cap, 401.8484ms incremental above old cap. Available min(D,slack) above new cap on4191 plans/492.0980ms (not actual additional repayment). Overdue1828/extensions4822, debtActive/expanded9019/9019, recovery arms/samples5509/5509, clip3496, max applied lead456.7us, tail elapsed2756.9056ms. Added=repaid+final=929.0107ms, final debt0. Recovery objective met, real-time supply recovered; residual phase .4468ms is distinct from debt0. Compared to rc.2, added/peak debt, P1/P2 >2T, P2 short gaps/jitter/T02 tail/CPU regressions. Single observation demonstrates recovery objective, not universal performance improvement or unique causal proof. No new numerical P02–06 acceptance gates. Request independent assessment of integrated candidate, no automatic Golden promotion/new candidate/retest. Private raw/diff not published.
| Artifact | SHA256 |
|---|---|
| Runner | 210f192f9a404dc8677abe63859feb458c21dd84e487de1077be191c77e24491 |
| Candidate DLL (field) | e3f6f19f64abd44c6fc774952c4a5249b4cd664fbd55fc7261b974e6391c7362 |
| MeasureHost.exe (field) | 474ba7c4d622ec755876a740bed3046e4b4d4823822bb619aeb601fbfff594fe |
| MeasureConsumer.exe (field) | 0e2708ca7c9503fb0bb94d75060bf8ea76e3f78639adbb85f28740e454e97ffb |
| R3Schedule.h patched (field) | 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb |
| Private diff | 2d31684b8b618442d43b78f361d969427a2972cc69720e4907f52aaafa76afd2 |
| Full .001 | b8595e911b75c8a3a3f903f95fb4fd8c8c95f0b1519916218e842fb6d063b4c7 |
| Review .001 | f437c8a118d53adcba6d70f5b877a0973b8f175d7019a90069ab6c2ea6d528b1 |
| Derived P01–06 CSV | 4718af608b62a8038d5948f43152c1178122b723f478b13aa0d07c70a7a10ea3 |
