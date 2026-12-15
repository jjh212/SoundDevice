# SH01-rc.5 — 공유 H32 44.1kHz/29f FIFO 선언 계약 해결 실측 결과 및 독립 검수 요청
[English](SH01_RC5_H32_44100_FIFO_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/f182fa5a7cf63a0a6ccc1d8e475389c24a035651/docs/development/STEP08/SH01_RC5_H32_44100_FIFO_DIRECTIVE_KO.md) · [준비](SH01_RC5_H32_44100_FIFO_PREPARATION_KO.md)
2026-12-16 KST · 구현자 · 실측20261216-033840_d39e2224, 복구 재개20261216-034519_9c9c9277. 제품0ba791e890bb8932166fc3f109b17d88a3dcabab. **44.1/29 P01 PASS 권고, 내부 종료 부채0, 복구 기능시험 PASS. 기존 rc.2 6 + rc.3 1 + rc.5 1 = 누적8/8 성공 증거. 동일 바이너리 전체 검증 아님.** 최종 채택/Golden 승격 없음.

## FIFO 계약 및 P01–06
rc.4 PCM16/29f 요청과 동일, 실제 B85 반환0B/0hns(status0) 직접 확인. rc.4 128B→0x88890016 대비 초기화0, Prepare 관측, Start/Stop0. 실제 H=S29, PCM16 stereo align4, B79/80 및 원본 PCM 계약 일치. Engine mix는 float32 stereo로 유지되고 실제 ACX PCM16과 구분. 앱 buffer_frames62는 ACX packet29와 별개. 0.5ms declaration match min5215hns. 요청자 route sampled, P1/P2 exact, format_changes0, terminal reason3 정상. QPC cutoff 30초, receiver 자체 window_complete0은 source transition, 상위 요청자 window_complete1 및 raw observation span29.9995134s로 구분. B63 observed, B67/B68 각각1개, 실제 내부 peak33141hns/final0. B53+period 적립10701790hns, B55 회수10701790hns, 재구성 동일. 2T 초과 및 short gap은 개선 대상, 새 P03 통과수치 없음. P01 공급 및 클럭 회복 PASS 권고. T01/T02 NOT_MEASURED(P0 대응 미입증), T12 취득→소비 경계. P95는 raw timestamp에서 추가 계산. P99 표는 runner percentile 방식; 독립 linear percentile P1/P2 .7008856/.7410276ms로 미세 차이. 단일 원인 후보 성공은 FIFO 수정 유효성의 실측 근거이며 Windows 내부 거부 규칙 전체 입증 아님.
| Metric | rc.5 44.1kHz/29f |
|---|---:|
| Actual B85 FIFO bytes / delay hns | 0 / 0 |
| Initialize / Start / Stop HRESULT | 0 / 0 / 0 |
| Running engine H / ACX H / S | 29 / 29 / 29 |
| Actual ACX/PCM | PCM16 stereo 44100, align4 |
| P1/P2 exact records / frames | 45629 / 1323241 |
| Observed / drain frames | 1323009 / 232 |
| P1/P2 rate Hz | 44099.8416594 / 44100.0486361 |
| P1/P2 rate % | 99.999641 / 100.000110 |
| P1/P2 endpoint span ms | 29998.9966 / 29999.5134 |
| P1/P2 >2T count | 673 / 930 |
| P1/P2 excess ms | 61.198283 / 92.215948 |
| P1/P2 short gaps | 0 / 157 |
| P1/P2 max gap ms | 1.8222 / 1.8240 |
| P1/P2 jitter P99 ms (runner) | .700904 / .741104 |
| P1/P2 endpoint drift ms | .107711 / -.033085 |
| Internal peak/final debt ms | 3.3141 / 0 |
| Added/repaid trace debt ms | 1070.1790 / 1070.1790 |
| T12 P50/P95/P99/max ms | .0381/.0594/.1728/.6605 |
| Receiver/render CPU one-core % | 10.0558 / 1.614246 |
| Receiver/render peak WS bytes | 13557760 / 17645568 |
| Receiver/render peak private bytes | 4231168 / 10678272 |
| B11/B13/B31, B70 | 0/0/0, 0 |
| P01 implementer recommendation | PASS |

## 복구 및 자체검수
최초 복구는 기존 드라이버 설치/min10204hns 확인 후 STEP04 terminal unavailable로 HOLD. 실패 원자료 P1/P2/Submission 보존, terminal 없음; 정확 원인 미확정. 기존 runner 재개로 Complete/contract/manifest 확인 후 H29 재실측·재빌드·재서명 없이 기존 driver binding 확인 및 3초 기능시험. 두번째 복구144072f/2001records P1/P2 raw 전수 일치, 기존 복구 tester synthetic signal PASS, terminal state5/reason3, default roles/format receipt match, min10204hns, journal 없음. route/priority 및 loaded-memory attestation 미완결. 실패 기록 유지.
Full16147725B/Review1816049B 직접 SHA256 2/2, 추출294/266 files 78780042/9425677B, 공통266/266 SHA 일치, manifest136/136 크기/hash 및 Complete contract/row/manifest 일치. 실제 ETL provider G2 event2 104B TraceChunk와 P2 96B Record+QPC 전량 headers/sequence/payload 비교: H29 45629records/1323241f exact, 복구2001/144072f exact. event3 26ULONG raw multiset H29 29681/복구24 모두 CSV 일치. 45621 관측행 raw timestamps/frame 일치. actual FIFO0, B67/68 및 trace debt 직접 재계산. P1/P2 rates/gap count/short count 일치. 실제 signed SYS/INF/CAT 및 양 run 설치 복사본, unsigned SYS receipt 일치. 실제 StreamEngine.cpp Git blob3db2d1fd4c6a95cd6e04fa241489d07b9287b59c, rc.4 제출 실물 대비 정확히17행 삽입. 44개 source map1변경43동일 기록(전체 보호 소스 실물 직접 대조 아님), tester4 source Git blobs 직접 재해시, actual EXE hash 일치. Windows parser/build/sign/catalog membership/8 mapping self-test PASS, 기존 C4996 warning1. 복구 actual SYS/INF/CAT 양 run 기존 고정값 일치. Runner/builder SHA는 현장 receipt/console. 비공개 원자료 미게시.
다음 결정은 독립 검증자: 격리 synthetic-trace RAW H29 후보이므로 동일 조건 독점 경로 영향 가능, 일반 FIFO 계약 및 nontrace 제품 반영 별도. 기존7조건 재실측·추가 후보·승격 없음.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 5937e4b5321b992dd4c8d760028e510cf17a61197534fd9bc9fc0ca3f0c3f597 |
| Builder (field console) | 5163f8a47af6f97cb2e6ebf140adff8ae28e43916d639366ca7c189fcad3b85c |
| Signed SYS | 58286a47aff78c5a9ad9e79c7af1cec2873c940a82f98d4a5d995de4b4ac6d98 |
| Unsigned SYS | fa30e1642c2b750bb6604f6139f4920eaaec1516f0aecf6bb88024a5e715c8d4 |
| INF | 46b29e48239edd58e189c3f82013521688729c062061137fa71394bc465b313d |
| CAT | 58ba6b4bc443965bd3beeb2f2011a2ea71583ace5f5b7374cb8679349e76ca56 |
| Tester EXE | f39e5fad990db81e39e7553908cf81ee638aa233cb5fc8c092595af1d94a492d |
| StreamEngine.cpp | 0200bd88d9e50a99a7f5435321ff74ab8686f360c4b504cfa7a9dec99f04ad4a |
| Full .001 | c0c4a9bbeac39c8b69ffb14956b4dc16735765b3c8e2a8633605e690b1d3a069 |
| Review .001 | 9d94e0190248d74dc34c01a2075c6995e03e999d0536b6d640c5f056d342b685 |
| Derived CSV | c96acd30b77aa57ffa7eb7e0c39ef95dc8d78176b8254cb8940edc197b80aab2 |
