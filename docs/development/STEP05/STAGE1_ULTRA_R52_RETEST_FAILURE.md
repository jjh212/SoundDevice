# STEP05·06·07 — U01/C06 identical-artifact retest failure and independent review request
[한국어](STAGE1_ULTRA_R52_RETEST_FAILURE_KO.md)

2026-12-11 KST. [Handoff and retest approval](https://github.com/jjh212/SoundDevice/blob/638317961c83d53ee710188b21610cb52b6c1623/docs/development/STEP05/STAGE1_ULTRA_R52_REFINEMENT_RETEST_HANDOFF.md). [Initial failure](STAGE1_ULTRA_R52_REFINEMENT_FAILURE.md). The single authorized retest is consumed. Only the runner was changed, not product/tester.

## Actual raw self-check
Directly read submitted ZIP: console SHA256 matches, 73/73 manifest file lengths and hashes match, no extra file except manifest itself. Actual SYS/INF/CAT/tester hashes match 4/4 approved values. Actual runner SHA256 and Git blob match. Windows PowerShell 5.1.26100.10248 parser errors 0. Original ZIP verification, original manifest83/83 and source map44/44 are runner records; copied original BuildIdentity/RunStatus/manifest hashes agree with provenance. Successor did not separately read entire original ZIP. UserBuildPerformed/DriverBuildPerformed/DriverSigningPerformed=false, BinaryReused=true. Original evidence preserved. ZIP not published in public Git; retained as user-submitted evidence.

## Results
| Metric / 항목 | First / 최초 | Retest / 재시험 | R6.2 target / 목표 |
|---|---:|---:|---:|
| P1 span (s) | 38.3154921 | 39.9352021 | 60s trial |
| Exact frames (prefix) | 1839240 | 1916980 | 100% full |
| Jitter P99 (ms) | .4763667 | .4636667 | .486 |
| Jitter max (ms) | 1.0206667 | 1.2487667 | .953 |
| Absolute rate error (ppm) | 24.1303613 | 19.9798663 | 9.25 |
| Phase P-P (ms) | 3.5903667 | 6.1958667 | 4.02 |
| Gaps >2T | 0 | 1 | 0 |
| Branch 53/54/55/56/57/58 | 0/13050/4410/333/34/8247 | 0/14164/8747/686/36/9868 | observation |
| Repaid / added56 (ms) | 291.3538 | 599.5459 | observation |

Artifact: STEP07_Integrated_S1_20261211-204034_932ba37e.zip, 20158701 bytes, SHA256 74D2CDFA8468AEE0207E0E5294EA59C1529F3B891782393928B98A7820FD469D.
Runner revision 0f2c2e65ad6f74067ed76cab80b10ea91fe98efe, blob fb5e935ed1c73c29b9df45d6c4084f8975079f0e, actual SHA256 0F681CEF81527329D53DADFC2F0036EE692CCC25BE3DDD94130627B5A1A03F33.
Product/tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
SYS 936E93ED2F6B28881BD8C92E90069DCDABE49FA1047AEB1E45985434D311851C; INF A237BBAE686C38D136B97C8ACBCCF82EBD362B94F9DE657450B863F72A6E5E50; CAT 01BECD72A788A0C9DE3D06FCBB4FDDECF709F9FE4F4306BCACA8E881672E7C34; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

Only A_52 attempted; normal0/45, controls0/3, remaining44 and C06 not run, supplement0s. Exit2/INCOMPLETE_HOLD, overall HOLD, original driver/live endpoint restoration reported. Results.txt P1/P2 36865 records, 1916980 frames, modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap=0 (observed prefix only). execution_ok=0. TerminalStatus.bin directly decoded: state6/reason6, accepted=published36865/1916980, missing unknown, pending/inflight0, fault packet36865, terminal QPC291463764238. ETW lost/malformed0, BoundaryStatus events33556. Full P2 raw payload replay and independent P1 ETL decode not performed in this review. T01/T12/T02 not generated; long-duration performance HOLD.
Boundary.csv final branch30/50 packet36864, notify QPC291463764177, branch11 QPC291463764197 (10MHz, 2.0us apart). seq254693 packet/current/next=36865, slot1 invalid, status3221225533=0xC000003D. Same RUN ahead==0 rejection/ReasonSubmissionInvalid as first failure. Producer render event timeout or abort, receiver/stop_and_drain NONE. Immediate late-submission boundary reproduced; root cause and timeout/abort distinction unresolved. Max jitter, ppm, phase and >2T targets missed. Debt growth alone does not establish cause.
Designer reports same failure after stopping YouTube. YouTube playback cannot be considered a necessary condition for failure. Preflight/BeforeA operator confirmation true, chrome17/16 and webview2 6/6 remain; process presence/cumulative CPU does not prove playback or an unloaded system. Fully unloaded evidence and external-load causal exclusion not established. No retroactive Stage2 credit.

## Independent review request
No further product/tester/runner changes or execution. Preserve successful references/raw evidence/targets, lock Stage2/3, retain EOS/in-flight/C08/C09/historical raw HOLD. Verifier decides next action: analyze repeated A52 late submission and minimal response against the previously successful R6.2 route. C06 unevaluated; no integrated approval. No additional retest requested of designer.
