# ASIO v1.1.0-rc.2 — Two H32 recovery cells: field result and independent review request
[한국어](A04_V11_RC2_H32_RECOVERY_RESULT_KO.md) · [Directive](A04_V11_RC2_H32_RECOVERY_DIRECTIVE.md) · [Preparation](A04_V11_RC2_H32_RECOVERY_PREPARATION.md) · [rc.1](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-15 KST · Implementer · field ASIO_A04_V11_RC2_H32_RECOVERY30_20261215-234347_1ddb32e5. 192k/128 recovered real-time supply and ended with zero debt. 44.1k/29 greatly improved peak and final debt but retained 0.8201ms at end, recovery objective incomplete (HOLD). PCM exact/normal terminal/negotiation 2/2 PASS. No new numerical acceptance gate. Request independent assessment, not overall rc.2 adoption. Preserve ASIO v1.0.0 Golden and 30 successful rc.1 cells; no automatic further trial.

## Evidence and functional checks
Full 104865349B/Review 2095365B SHA256 directly matched. Complete libarchive extraction Full60/Review57 files, internal manifest59/59 sizes and SHA256 matched; common56/56 including manifest identical, separate ReviewScope. Compared all four PCM files in 500000-frame chunks, logical total 7085067 frames/90651 records/60.0191149s, against deterministic uint32(frame*2654435761) XOR left/right 0x62ed149b/0x93bde741; P1/P2 exact, no separate P0 raw. P0/P1/P2/span generation/seq/half/offset/frame/proof/epoch/QPC/flags cross-check matched. Both actual H=S, PCM32LE stereo type18, product/callback fault0, stop/child0, normal terminal. Both actual getter, Hmin-1 and 4097 rejection, Hmin/Hmin+1/4096 acceptance, prepared-state rate change rejection. MSVC configure/build and four unit tests exit0 (40/48/40/32 cases). i9-10900K 20 logical, Windows NT10.0.26300.0, Balanced, no imposed load/background uncontrolled. All 18 rc.1 source before/after hashes identical; 14 protected candidate sources field-recorded, all five embedded candidate sources directly rehashed locally. Private diff rehashed and change-file scope checked (four modified AdaptiveWake/NativeDriver/MeasureHost/CMakeLists plus new RecoveryWakeTest). R3Schedule.h field hash a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b preserved. Candidate/rc.1/Golden DLL before/after matches and registration cleanup field-recorded. Actual binaries not submitted, no direct binary rehash. No new field tests for other 30 cells.

## P01–06 comparison
T=actual H/Fs; steady fit/phase/jitter/latency excluding prefill; all gap >2T; sampled CPU/20 logical. T02 is acquisition/delivery boundary latency, not physical DAC latency. Separate detailed two-row derived CSV.
| Metric | 44.1k/29 rc.1 → rc.2 | 192k/128 rc.1 → rc.2 |
|---|---:|---:|
| P1 observed Hz | 43962.644709→44097.858086 | 191877.091416→191999.774557 |
| P1 ratio % | 99.688537→99.995143 | 99.935985→99.999883 |
| Added debt ms | 1343.8885→579.1783 | 172.8522→77.1601 |
| Repaid ms | 1250.6102→578.3582 | 154.0150→77.1601 |
| Peak/end debt ms | 104.4865/93.2783→2.2923/0.8201 | 57.1384/18.8372→1.9283/0 |
| P1/P2 end phase ms | 93.4480/93.4726→1.4577/1.4310 | 19.2078/19.2005→.0352/.0609 |
| P1/P2 >2T | 218/228→188/247 | 135/136→91/99 |
| P2 >2T excess ms | 27.789854→28.281792 | 15.004367→8.709100 |
| P2 short gaps <T/2 | 707→1733 | 63→213 |
| P2 jitter P99 ms | .599440→.657124 | .401955→.397733 |
| T02 P99/max ms | .0710/.4509→.128263/1.4474 | .0415/.6690→.0514/.6776 |
| Combined CPU % (20 logical) | .372352→.632554 | .385342→.434797 |
| Host/consumer max WS MiB | 31.406/24.738→31.410/24.734 | 75.797/69.293→75.785/69.293 |

| rc.2 diagnostics | 44.1k/29 | 192k/128 |
|---|---:|---:|
| Frames / records | 1323531 / 45639 | 5761536 / 45012 |
| Actual seconds | 30.0122732 | 30.0068417 |
| Debt-active/expanded plans | 9237/9237 | 1183/1183 |
| Recovery arms / samples | 6830/6830 | 955/955 |
| Recovery clipped | 3083 | 282 |
| Peak applied lead µs | 486.7 | 458.5 |
| Repayment at T/8 cap / repayment plans | 6320/7739 | 828/1026 |
| Overdue / temporary extensions | 1155/4268 | 170/2081 |
| Tail elapsed ms | 2316.2253 | 1674.688 |
| PCM exact / terminal | PASS / PASS | PASS / PASS |
| Implementer recovery assessment | INCOMPLETE / HOLD | PASS |

## Technical assessment
44.1k: added debt decreased 56.90%, peak 97.81%, final 99.12%. Recovery fraction 578.3582/579.1783=99.8584%. P2 >2T, short gap, jitter, delivery tail and CPU regressions. End phase ~1.46ms distinct from .8201ms debt. 192k: added debt decreased 55.36%, peak 96.63%, zero final debt, improved P2 >2T and P99 jitter, increased short gap/T02/CPU costs. Actual expanded lead exceeded base cap (328.7/333.3us); accounting added=repaid+final. Many repayments reach T/8 but this does not establish that the cap caused the failure. Single observations, no definitive OS cause or universal superiority. Preserve 192k success and 44.1k improvement evidence, request reviewer decision. Do not combine 30 rc.1 cells and rc.2 as a single DLL 32-cell field result. No automatic retest/new candidate/Golden promotion.
| Artifact | SHA256 |
|---|---|
| Runner | 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 |
| Candidate DLL (field) | 085a44e533b9472de4815a18906b22890957f70e41863f665620266bb8e1675b |
| MeasureHost.exe (field) | 08a52d79fd3094f1c8bb35caf7d22b803aac396c48ecdebc1e1a9de56c150587 |
| MeasureConsumer.exe (field) | 24042ff3b521233d82e23452ae851f3b29c012d61fb7dfa81e0b52d8b07b0221 |
| Private diff | be6f97a4d5960ee4122293068cddfac347baddb890843f956f737ae449f0edc2 |
| Full .001 | ab6c463f52ee217eea8b1aa6a350afabe263708b9ca6cbe36cff1626b832cf35 |
| Review .001 | 1bf5392be489d9767004765e8b123c592c8aa9a3b5e6198fa9c7ed362a223f2b |
| Derived P01–06 CSV | 8aae1734f59ff8a5960c49f2383b67e9de64887ee5aaae67034c489d7601ddcc |
