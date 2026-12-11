# STEP05·06·07 — U01/C06 동일 산출물 재시험 실패 및 독립 검토 요청
[English](STAGE1_ULTRA_R52_RETEST_FAILURE.md)

2026-12-11 KST. [인수·재시험 승인](https://github.com/jjh212/SoundDevice/blob/638317961c83d53ee710188b21610cb52b6c1623/docs/development/STEP05/STAGE1_ULTRA_R52_REFINEMENT_RETEST_HANDOFF_KO.md). [최초 실패](STAGE1_ULTRA_R52_REFINEMENT_FAILURE_KO.md). 승인된 재시험 1회 소진. 제품/시험기 변경 없이 runner만 수정.

## 실제 원자료 자체검수
제출 ZIP 직접 읽기: 콘솔 SHA256 일치, 73/73 manifest 파일 크기 및 해시 일치, manifest 자체 외 추가 없음. SYS/INF/CAT/tester 실제 해시 4/4 승인값 일치. runner 실제 SHA256 및 Git blob 일치. Windows PowerShell 5.1.26100.10248 parser 오류0. 원본 ZIP 해시 확인 및 원본 manifest83/83·source map44/44는 실행기 기록, 복사된 원본 BuildIdentity/RunStatus/manifest 해시는 provenance와 일치. 원본 ZIP 전체를 후임이 별도로 읽은 것은 아님. UserBuildPerformed/DriverBuildPerformed/DriverSigningPerformed=false, BinaryReused=true. 원본 자료 보존. ZIP 자체는 공개 Git에 미등록; 사용자 제출 원자료로 보존.

## 결과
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

A_52만 시도, 정상0/45, 제어0/3, 나머지44 및 C06 미실행, 보완0초. Exit2/INCOMPLETE_HOLD, 전체 HOLD, 원본 driver/live endpoint 복구 보고. Results.txt P1/P2 36865 records, 1916980 frames, modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap=0 (관측 prefix만). execution_ok=0. TerminalStatus.bin 직접 decode state6/reason6, accepted=published36865/1916980, missing unknown, pending/inflight0, fault packet36865, terminal QPC291463764238. ETW lost/malformed0, BoundaryStatus events33556. P2 원본 payload 전수 재대조 및 P1 ETL 독립 decode는 본 검토에서 미수행. T01/T12/T02 미생성, 장기 성능 HOLD.
Boundary.csv 마지막 branch30/50 packet36864, notify QPC291463764177, branch11 QPC291463764197 (10MHz, 2.0us 차). seq254693 packet/current/next=36865, slot1 invalid, status3221225533=0xC000003D. 최초와 동일 RUN ahead==0 거부/ReasonSubmissionInvalid. producer render event timeout or abort, receiver/stop_and_drain NONE. 늦은 제출 직접 경계 재현, 근본 원인 및 timeout/abort 구분 미확정. Max jitter, ppm, phase, >2T 목표 미달. debt 지표 증가만으로 원인 확정 금지.
설계자 유튜브 중단 후 동일 실패 보고. YouTube 재생은 실패의 필수 조건으로 볼 수 없음. Preflight/BeforeA operator confirmation true, chrome17/16 및 webview2 6/6 잔존; 프로세스 존재/누적 CPU는 실제 재생 또는 무부하 입증 아님. 무부하 완전 입증 및 외부 부하 인과 배제 불가. Stage2 소급 인정 금지.

## 독립 검토 요청
제품/시험기/runner 추가 수정 및 추가 실행 금지. 기존 성공본/원자료/목표 보존, Stage2/3 잠금, EOS/in-flight/C08/C09/과거 raw HOLD 유지. 다음 판단은 검증자: 반복된 A52 late submission의 원인 분석 및 기존 R6.2 성공 경로 대비 최소 대응 검토. C06 미평가, 전체 통합 승인 아님. 설계자 추가 재시험 요청 없음.
