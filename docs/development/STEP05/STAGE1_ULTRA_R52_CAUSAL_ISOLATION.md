# STEP05·06·07 — U01 delivery failure causal isolation and single-variable comparison proposal
[한국어](STAGE1_ULTRA_R52_CAUSAL_ISOLATION_KO.md)

2026-12-11 KST. [Verifier directive](https://github.com/jjh212/SoundDevice/blob/60d7d914da054ee1d2223c94cfab37e393d28a26/docs/development/STEP05/STAGE1_ULTRA_R52_RETEST_REVIEW.md). Prior [R6.2](R62_RECEIVER_RESULT.md), [integrated](STAGE1_FIELD_COLLECTION_RESULT.md), [first failure](STAGE1_ULTRA_R52_REFINEMENT_FAILURE.md), [retest](STAGE1_ULTRA_R52_RETEST_FAILURE.md). Document only; no runtime/build/install/sign/product/tester/runner change.

## 1. Evidence and comparison
Direct retest ZIP SHA256 74D2CDFA8468AEE0207E0E5294EA59C1529F3B891782393928B98A7820FD469D, manifest73/73 verified. P2.bin 11501880B, 36865×(8+96+208), all 1916980 frames checked against existing synthetic seed/token formula, zero errors. Full60s incomplete. No separate P1.etl decode; use P1 QPC in P2_observations.csv and Boundary/Submissions. Other three ZIPs unavailable in current container and Library title search; rely on fixed Git reports, no evidence recreation or request to designer. Four-run event-by-event comparison incomplete.
| Metric / 항목 | R6.2 NORMAL | Integrated pre-U01 | U01 first | U01 retest |
|---|---:|---:|---:|---:|
| 60s completed | yes | yes | no | no |
| Exact prefix/full frames | 2880072 | full reported | 1839240 | 1916980 |
| Jitter P99/max ms | .4858667/.9528667 | .482267/1.107267 | .4763667/1.0206667 | .4636667/1.2487667 |
| abs ppm | 9.2436875 | 14.752315 | 24.1303613 | 19.9798663 |
| Phase P-P ms | 4.0192667 | 5.976333 | 3.5903667 | 6.1958667 |
| >2T | 0 | 1 | 0 | 1 |
| Process CPU one-core % | 2.9893 | 5.771 | unavailable here | 10.7191 |
| B56 added/B55 repaid ms | 141.8895/141.8895 | unavailable here | 291.3538/291.3538 | 599.5459/599.5459 |

| Retest event / 재시험 사건 | QPC (10 MHz) | Relative to B11 (ms) |
|---|---:|---:|
| P1 packet 36863 | 291463756226 | -.7971 |
| B50 packet 36863 notification return trace | 291463756478 | -.7719 |
| Producer pre-ReleaseBuffer frame 1916980 (generation 36865) | 291463763678 | -.0519 |
| P1 packet 36864 | 291463764142 | -.0055 |
| B50 packet 36864 pre-notify detail | 291463764177 | -.0020 |
| B50 packet 36864 return trace/current=36865 | 291463764180 | -.0017 |
| B40 packet 36865: 52/52 synthetic tokens, slot_valid=0 | 291463764195 | -.0002 |
| B1 submit packet 36865 | 291463764196 | -.0001 |
| B11 packet=current=next=36865 | 291463764197 | 0 |
| P2 observed packet 36864 | 291463764304 | +.0107 |
| Producer next pre-ReleaseBuffer frame 1917032 | 291463764311 | +.0114 |


First three comparison columns are reported values (failure prefixes not full performance). Retest CPU measured from first/last Resources delta using 10MHz QPC, not kernel-only. R6.2 NORMAL was second after HIGH, integrated A52 first. Equivalent load/order not established.

## 2. Direct failure boundary
PcmStep04Test.cpp1015~1018: submit_qpc after sampleFrame, immediately before ReleaseBuffer, not its return/ACX registration. StreamEngine.cpp1058~1085 and PcmDelivery.cpp674~703 reject RUN ahead==0. Same host QPC; B50 detail is pre-notify qpcCompleted, row is trace after notify return. B40/41 physical-slot synthetic token observation is not admission evidence.
- Generation36865 PCM preparation observed complete; pre-release QPC 46.4us before previous P1, 49.9us before pre-notify. Actual B1 51.8us later, after current advanced. B40 52/52 with invalid slot. B11 correctly rejects. Does not support claim that producer buffer preparation itself occurred after deadline. Unmeasured subintervals include ReleaseBuffer return, event wake, scheduler/DPC/lock wait; do not attribute entire51.8us to API execution.
- Previous P1 interval .7916ms versus nominal1.083333ms, reducing refill slack. Accepted prefix pre-release→previous P1 minimum margin .0471ms (sequence alignment, excluding startup); failed generation .0464ms. Small margins sometimes succeeded. Max gap2.3321ms between packet31056→31057, about6.2896s before fault, not immediate causal event.
- B53=0, B54=14164, B55=8747, B56=686, B57=36, B58=9868. Reconstructed B56-B55 HNS debt max5.0401ms/final0, no B53. Within last10ms only B57 packet36864 lead .2969ms among B53~58. No B58 alone does not prove total absence of guard; no proven violation of750us floor. Debt turnover and CPU increase suggest refill-margin vulnerability, not established causation.
- terminal6/6, accepted=published36865/1916980, pending/inflight0, C06 not run. Reproduced without YouTube; closing ordinary apps is not a product solution.

## 3. Source differences and priority
Pre-U01 integrated 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7 → U01 f9db0a61f6a49137d9bf96bfddc85d07f9eae78e: three product files changed. StreamEngine.cpp/.h cached format classification (AllocateRtPackets/FreeRtPackets, two ScheduleNextPass predicates), PcmStep04Test.cpp only runNoCredit(activeCancel). For 48k16/52 actual format/period10833HNS mapped52, prior bytesPerSecond192000/208 and wake allowed predicates agree. Normal producer unchanged, C06 worker not executed. Runtime timing equivalence unproven.
Actual R5.2 driver7b933bdb447f37055ef82d9d49b01ed0c0976ecb → pre-U01 integrated: StreamEngine.cpp/.h identical blobs(65bc9dbd8e0b8dd21dae006647834a20384e57d1/b05501b05ee8c9c7bc64ed0639991cecdb9b12b7). PcmDelivery.cpp direct content comparison: cap16384→307200, output-cap assertions, diagnostic frame whitelist expansion; same 52-frame diagnostic calculation. RenderCircuit.cpp adds38 representations. Compared with R6.2 tester7d16134651997b1fe695eebdf2bb9ea446e272b0, integrated tester expands cap/formats/controls, retains normal producer. PcmClient.h unchanged; RECEIVE allocation=sizeof(Record)+caps.max_payload_bytes: 16480→307296B per credit, 7 credits115360→2151072B. Actual208B payload copy same; memory/IOCTL cost possible confounder, not established cause. Do not confuse driver files in R6.2 tester commit with actual R5.2 driver. Pre-U01 integrated completed A52 with enlarged cap, so cap alone not necessary cause.

## 4. Proposal — review required, no execution
First comparison changes only pre-U01 integrated signed driver, retaining current U01 tester. Same307200B caps/ABI v1 statically compatible with current tester927~929 strict gate. R5.2 16KiB driver directly incompatible with current tester gate; swapping R6.2 driver+tester changes two variables, not first choice. Pre-U01 signed SYS 50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5, INF AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599, CAT 5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661 (reported, actual bytes unavailable); current tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 retained in current ZIP. HOLD if prior package/manifest/build/status, actual hashes/cert validity/rollback unavailable; no rebuild/re-sign.
Only under separate verifier approval, propose one A52 48k16 stereo exclusive/event NORMAL7 credits 60s diagnostic comparison (not a change to integrated60/180/180 contract). Record actual apps/playback/endpoint/time and Resources/Context; ordinary use permitted, no false unloaded claim. Reuse artifact/preflight/recovery; no new instrumentation. Maintain12GiB/60min signer margin/isolation/identity/manifest, Stage2/3 locks and safety fault stop. Assess exact full60s/normal cleanup, late0, >2T0 and unchanged R6.2/R2 targets separately. Record margins/debt/CPU/prefix versus full run. If previous driver also fails late, U01 change not necessary; if it completes, prioritize U01 driver regression hypothesis, not causal proof from single uncontrolled run. Performance miss or missing generalization not adoption. Freeze other modes/formats/C06. No proposed guard/priority/frame/buffer/late-admission change. Safety and runner metadata/condition changes only after verifier approval.
Conclusion: root cause HOLD, direct boundary identified; insufficient raw access to justify minimal code fix. Overall HOLD, EOS/in-flight/C08/C09/historical raw HOLD. No additional designer field action requested.
