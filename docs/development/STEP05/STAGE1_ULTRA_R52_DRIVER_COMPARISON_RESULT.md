# STEP05·06·07 — U01 single-driver comparison result and independent review request
[한국어](STAGE1_ULTRA_R52_DRIVER_COMPARISON_RESULT_KO.md)

2026-12-11 KST. [Approval](https://github.com/jjh212/SoundDevice/blob/6fd1216cac5eb0eae8d92c8e55df84ee43a01e96/docs/development/STEP05/STAGE1_ULTRA_R52_CAUSAL_ISOLATION_REVIEW.md), [isolation](STAGE1_ULTRA_R52_CAUSAL_ISOLATION.md). Single approved A52 60s trial consumed. Full PCM PASS, continuity FAIL, integrated HOLD. No further execution/change.

## Identity and self-check
ZIP STEP07_U01_A52_Comparison_20261211-210627_4fe63837.zip, 31558852B, SHA256 1953B4F86F505B39E1A87132096DDF221A87B3268AD865749EF97C0D2CBDD5C9.
Runner b844f81a76ec5fddcb9dfa0103f2e19aba83aba3, blob e4e51811b67d863b3989e3dfd3e2ff073a590491, SHA256 493125191B5FE4D3322F82B43B3EED3852E88EF792E980ED050E8684EDFD7599.
Driver source 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7; SYS 50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5; INF AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599; CAT 5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661. Tester source f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

Direct submitted ZIP SHA256 and 84/84 manifest lengths/hashes verified, no extra file except manifest. Actual SYS/INF/CAT/tester/runner5/5 match, runner Git blob recomputed. Parser0 Windows PS5.1.26100.10248, build/sign0, binary reuse true. Original driver/tester ZIP verification, manifest1014/83 and source maps44/44 are field provenance; copied original build/status/manifest/source map hashes directly matched. Did not separately read both entire original ZIPs. Signature/catalog/trust/install/restore field reported; original driver file/live endpoint restoration reported (not loaded-memory attestation). Single-use approval marker present. No independent P1 ETL decode. Large raw retained in user submission, not published to Git.

## Measurements
| Metric | R6.2 NORMAL | Pre-U01 original | U01 failure 1 | U01 failure 2 | Pre-U01 driver + U01 tester |
|---|---:|---:|---:|---:|---:|
| Full 60s PCM | yes | yes | no | no | yes |
| Exact frames | 2880072 | full | 1839240 | 1916980 | 2880072 |
| T01 P50/P99/max ms | 2.0375/2.6525/3.4762 | 2.0378/2.7099/3.3464 | unavailable | unavailable | 1.9937/2.6625/3.5129 |
| T12 P50/P99/max ms | .0355/.4503/.7576 | .0400/.5139/.7426 | unavailable | unavailable | .0884/.4629/.7514 |
| T02 P50/P99/max ms | 2.0832/2.7738/3.5080 | 2.0896/2.7988/3.3840 | unavailable | unavailable | 2.1202/2.8311/3.6198 |
| Jitter P99/max ms | .4858667/.9528667 | .482267/1.107267 | .4763667/1.0206667 | .4636667/1.2487667 | .4756667/1.2684667 |
| Absolute ppm | 9.2436875 | 14.752315 | 24.1303613 | 19.9798663 | 3.4234215 |
| Phase P-P ms | 4.0192667 | 5.976333 | 3.5903667 | 6.1958667 | 4.2368333 |
| >2T | 0 | 1 | 0 | 1 | 2 |
| B11 late | 0 | 0 | 1 | 1 | 0 |
| Process CPU one core % | 2.9893 | 5.771 | unavailable here | 10.7191 | 7.9540 |

R6.2/pre-U01 original/first failure from prior reports; retest/comparison from submitted evidence. Prefix/full run comparison limited. A52 48k16 stereo exclusive/event NORMAL7 credits, requested10833HNS, minimum10204, declared10000. Trial 21:06:54.644–21:07:56.069 KST. Field P1/P2 55386 records/2880072 frames exact, errors0, execution_ok1, ETW lost/malformed0. P2.bin17280432B=55386×312, seed2762450592 existing synthetic formula directly checked all 2880000 signal+72 zero tail frames, zero errors. Selected header/observation fields(version/header/session/seq/first_frame/P1/P2 QPC/freq/packet/flags/frames/payload/rate/channels/bit depth/align/encoding/mask/reserved0)55386/55386 match. Terminal104B decoded state5/reason3, accepted=published55386/2880072, first_missing Unknown, missing0, pending/inflight0, terminal QPC307235891873, fault packet Unknown. Boundary events43932, malformed/lost0, B11/B13/B53=0. B54=21560, B55=7887/518.3959ms repaid, B56=594/518.5162ms added, B57=54/last lead .26ms, B58=13815. Reconstructed B56-B55 debt max3.3277ms/final.1203ms, not independent internal state attestation.

Clock55383 intervals, signal span2879916 frames/59998.4554ms, nominal59998.25ms, drift+.2054ms, effective47999.8356758Hz, min/max gap .7568/2.3518ms. Adjacent P1 observation >2T: packet9819→9820 2.1700ms (10.6365246s from first P1), packet21141→21142 2.3518ms (22.9037532s); no PCM loss. R6.2 exceeded T01 P99/max, T12 P50/P99, T02 P50/P99/max, max jitter, phase, continuity. R2 exceeded max jitter and continuity. Resources first/last process CPU one core7.9540%, peak WS31485952B, max private22323200B, not kernel-only.

## Causal isolation conclusion
Same U01 tester with previous whole signed driver package completed60s, late0. Observed startup-excluded generation i pre-ReleaseBuffer→P1(i-1) minimum margin .2325ms vs U01 retest .0471ms (failed generation .0464ms), median .9387 vs .7554ms, QPC10MHz. Not actual callback admission or ReleaseBuffer return delay. Supports improved refill margin, but single uncontrolled run cannot prove classifier line/scheduler/load causation. Prior driver still exceeds2T and performance targets; not adoption. Prioritize comparing U01 StreamEngine cached classification and same 48k16/52 RT path while preserving 40 representations/32 mappings and protection. Further implementation/testing requires verifier approval.
Preflight/BeforeA/AfterA each Chrome18, WebView2 6, audiodg1, Explorer1. Operator usage note omitted; actual playback/external routing unreported. Ordinary use allowed; no unloaded/controlled load/game proof.

## Status
Exit0 means collection finished(COLLECTED_REVIEW_PENDING), PCM tester exit1 with clock continuity failure, Normal0/1, 53 out-of-scope HOLD, supplement0s, C06 and Stage2/3 not run. Overall HOLD, EOS/in-flight/C08/C09/historical raw HOLD. No further product/tester/runner changes. Approval consumed; request independent review and next decision. No additional designer field action.
