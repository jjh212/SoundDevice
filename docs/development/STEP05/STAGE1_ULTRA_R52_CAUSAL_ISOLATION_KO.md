# STEP05·06·07 — U01 공급 중단 원인분리 및 단일 변수 비교안
[English](STAGE1_ULTRA_R52_CAUSAL_ISOLATION.md)

2026-12-11 KST. [검증 지시](https://github.com/jjh212/SoundDevice/blob/60d7d914da054ee1d2223c94cfab37e393d28a26/docs/development/STEP05/STAGE1_ULTRA_R52_RETEST_REVIEW_KO.md). 기존 결과 [R6.2](R62_RECEIVER_RESULT_KO.md), [직전 통합](STAGE1_FIELD_COLLECTION_RESULT_KO.md), [최초 실패](STAGE1_ULTRA_R52_REFINEMENT_FAILURE_KO.md), [재시험](STAGE1_ULTRA_R52_RETEST_FAILURE_KO.md). 원인분리 문서만 제출; 실측/빌드/설치/서명/제품·시험기·runner 수정 없음.

## 1. 증거 및 비교
현재 첨부 재시험 ZIP 실제 SHA256 74D2CDFA8468AEE0207E0E5294EA59C1529F3B891782393928B98A7820FD469D, manifest73/73 직접 확인. P2.bin 11501880B, 36865×(8+96+208), 기존 synthetic seed/token 수식으로 1916980 frame 전수 재대조 오류0. 전체60s 미완. P1.etl 별도 decode 미수행; P2_observations.csv의 P1 QPC 및 Boundary/Submissions 사용. 다른 3개 ZIP은 현재 컨테이너 및 Library 제목 검색에서 확보 불가; 해당 고정 Git 보고서에 의존, 원자료 재생성/사용자 재요구 없음. 따라서 4개 run의 event-by-event 비교 완결 아님.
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


표 첫 3열은 기존 보고값(최초 및 재시험 prefix는 전체 성능 아님); 재시험 CPU는 실제 Resources 최초/최종 차분, 10MHz QPC, kernel-only 아님. R6.2는 HIGH 이후 두 번째 NORMAL trial, 나머지 통합은 첫 A52. 동등 부하/실행 순서 보장 없음.

## 2. 직접 실패 경계
PcmStep04Test.cpp1015~1018: submit_qpc는 sampleFrame 후 ReleaseBuffer 호출 **직전**, 반환/ACX 등록 시각 아님. StreamEngine.cpp1058~1085와 PcmDelivery.cpp674~703: RUN ahead==0 거부. 위 시간축은 동일 host QPC이며 B50 detail은 notify 직전 qpcCompleted, B50 row 자체는 notify 반환 후 trace. B40/41은 진단용 물리 슬롯 토큰 비교이지 등록/수용 증거 아님.
- generation36865의 PCM 작성은 관측상 완료, pre-release QPC는 직전 P1보다 46.4us 앞, pre-notify보다49.9us 앞. 실제 B1은 그 QPC보다51.8us 늦고 current 전진 뒤. B40 52/52와 invalid slot 동시 관측. B11은 보호계약대로 오류 반환. 즉 producer의 buffer 작성 자체가 deadline 뒤였다는 해석은 지지되지 않음. ReleaseBuffer~ACX 콜백/lock 구간의 어느 지점에서 시간이 소요됐는지는 미계측(ReleaseBuffer return, 이벤트 wake, 스케줄러/DPC/lock wait 각각 미분리). 51.8us 전체를 API 실행시간으로 단정 금지.
- 직전 P1 간격 .7916ms, 명목1.083333ms보다 짧고 다음 공급 여유가 감소. 재시험 전체 수용 prefix의 pre-release→직전 P1 margin(동일 순서 합치, startup 제외) 최소 .0471ms, P1 기준 실패 generation margin .0464ms. 정상 등록이 작은 여유에서도 성공했으나 이번은 실패. 전체 max gap2.3321ms는 packet31056→31057, fault 약6.2896s 이전; 즉 >2T 단일 사건이 즉시 fault를 일으켰다고 볼 수 없음.
- B53=0, B54=14164, B55=8747, B56=686, B57=36, B58=9868. B56-B55 HNS 누적 최대5.0401ms/최종0, branch53 없음. 실패 직전10ms B53~58 중 B57 packet36864 lead .2969ms만 기록. B58 부재는 그 자체로 guard 미동작 전체 증거 아님; 실제 750us floor 위반 단정 불가. 부채 증가/회수 빈도와 CPU 상승은 취약한 refill margin 후보이지 인과 확정 아님.
- terminal6/6, accepted=published36865/1916980, pending/inflight0, C06 미실행. 유튜브 없음에도 재현. 일반 앱 종료를 해결책으로 삼지 않음.

## 3. 소스 차이 및 우선순위
직전 통합 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7 → U01 f9db0a61f6a49137d9bf96bfddc85d07f9eae78e: 제품 변경 3개. StreamEngine.cpp/.h cached format classification(AllocateRtPackets/FreeRtPackets, ScheduleNextPass 두 조건), PcmStep04Test.cpp runNoCredit(activeCancel)만. 48k16/52 실제 format/period10833HNS, mapped52, 기존 bytesPerSecond192000/208 및 wake 허용 논리 일치. Normal producer/C06 worker 미실행 경로 동일. 런타임 타이밍 동일성 미입증.
R5.2 실제 driver7b933bdb447f37055ef82d9d49b01ed0c0976ecb → 직전 통합: StreamEngine.cpp/.h blob 동일(65bc9dbd8e0b8dd21dae006647834a20384e57d1/b05501b05ee8c9c7bc64ed0639991cecdb9b12b7). PcmDelivery.cpp 직접 내용 비교: cap16384→307200, 출력 상한 assert, 진단 frame whitelist 확대; 52 frame 진단 계산 동일. RenderCircuit.cpp 추가38표현. R6.2 tester7d16134651997b1fe695eebdf2bb9ea446e272b0 대비 통합 tester cap/포맷/control 확장, 정상 생산 루프 보존. PcmClient.h 동일, RECEIVE allocation=sizeof(Record)+caps.max_payload_bytes: 16480→307296B per credit, 7 credits115360→2151072B. payload208B 실제 copy 동일; 메모리/IOCTL 비용 차이는 가능한 교란, 원인 확정 금지. R6.2 tester 커밋의 driver 파일을 실제 R5.2 driver로 혼동하지 않음. 직전 통합은 확대 cap 상태로 A52 완료했으므로 cap 단독 필수 원인 아님.

## 4. 제안 — 승인 요청, 실행 금지
첫 비교는 직전 통합 signed driver만 교체, 현재 U01 tester 동일 유지. 이유: 직전 통합 driver는 307200B caps/ABI v1 동일, current tester927~929 cap 엄격 gate와 정적 호환. R5.2 16KiB driver는 current tester gate 불일치로 직접 교차 실행 불가; R6.2 driver+tester 세트 교체는 두 변수 변경이라 우선 제외. 직전 signed driver SYS 50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5, INF AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599, CAT 5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661 (기존 보고, 실제 bytes 미확보); current tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 현재 ZIP tester 보존 확인. 이전 package/manifest/build/status 확보·해시/실제 cert 유효기간 및 rollback 확인 실패 시 HOLD, 재빌드/재서명 금지.
검증자 별도 승인 시에만 A52 48k16 stereo exclusive/event NORMAL7 credits, 60초 1회 진단 비교 제안(기존 통합 60/180/180 계약 자체 변경 아님). 실제 앱/재생/endpoint/시간 및 Resources/Context 관측; 실사용 허용, 무부하 주장 금지. 기존 동일 artifact 재사용과 preflight/복구 활용, 새 계측 없음. 12GiB/60min signer margin/격리/identity/manifest 유지, 2/3 잠금, 안전 fault 중단. 후보 60s exact/normal cleanup, late0, >2T0 및 기존 R6.2/R2 목표 별도 평가. margin/branch debt/CPU/prefix와 전체 기록. 이전 driver에서도 late 재현이면 U01 변경이 필수 원인 아님; 완료하면 U01 driver 회귀 가설 우선이나 단일 비통제 run으로 인과 확정 불가. 성능 미달 또는 이전 일반화 미적용은 채택 승인 아님. 다른 포맷/모드/C06 동결 유지. 추가 guard/priority/frame/buffer/late admission 수정 제안 없음. 안전·서명·실행기 metadata/조건 수정은 검증 승인 이후만.
현재 결론: 근본 원인 HOLD, 직접 경계 확인; 원자료 접근 한계 때문에 최소 코드 수정 정당화 안 됨. 전체 HOLD, EOS/in-flight/C08/C09/과거 raw HOLD. 설계자 추가 현장 작업 요구 없음.
