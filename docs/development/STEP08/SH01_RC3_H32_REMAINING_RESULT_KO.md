# SH01-rc.3 — 공유 H32 44.1kHz 협상 경계 및 88.2kHz 회복 실측 결과 독립 검수 요청
[English](SH01_RC3_H32_REMAINING_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/f0897e1568a5e534a6cb09f0d6b9901a53eabfe0/docs/development/STEP08/SH01_RC3_H32_REMAINING_DIRECTIVE_KO.md) · [준비](SH01_RC3_H32_REMAINING_PREPARATION_KO.md)
2026-12-16 KST · 구현자 · 현장 20261216-030114_7be102ff · 제품 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3. **2/2 finalized, 88.2/59 P01 PASS 권고, 44.1/29 FAIL negotiation.** 기존 rc.2 6조건 + rc.3 1조건의 누적 성공 증거7/8, 동일 DLL 8조건 실측 아님. Golden 및 최종 채택 자동 변경 없음.

## 실제 44.1kHz 초기화 경계
native mix/제안 동일 float32 stereo, 44100, MATCH_FORMAT=0, IsFormatSupported S_OK, min23/fundamental1/target29 legal. InitializeSharedAudioStream 0x88890016 지속. 실제 시작/종료 QPC564319849975/564320045926(19.5951ms). P1/P2 없음. ETW 원자료 B75~78 6개 이벤트 모두 초기화 범위 내(18.6626~18.6752ms). B75 request size116B/count2/blockAlign4; B76 NTSTATUS0; B77 두 MDL 각각4096B/offset3980,0; B78 각각116B/bounds1. 실제 할당 frame=116/4=29. 호출/반환/MDL 검사 성공 후 InitializeSharedAudioStream 실패. 4B/frame은 요청 float32 stereo의 8B/frame과 다르지만 이번 할당 진단은 실제 encoding/channel을 기록하지 않아 PCM16 stereo 확정 불가. 이후 ACX/엔진의 추가 검증 또는 연결 단계의 정확한 실패 원인은 미확정. 현재 H441로 복귀. H29 실제 공유 스트림 구동·S29 검증 미달. 할당 알고리즘 변경, 안전 검사 제거, 더 큰 H 대체 또는 자동 재시험 없음. 다음 독립 검증에서 후속 초기화 경계와 실제 ACX format 계약을 분리 검토 권고.

## 실제 88.2kHz 회복
실제 engine H=S59, float32 stereo, 30초 정상 관측/terminal 정상 source transition, P1/P2 44857 records/2646563 frames 전량 exact(관측2646032f, drain531f). R3 B63 확인, B67/B68 각각1 unique, B11/B13/B31=0. B55 7510건, >836hns 6386건, 최대1672hns, >1672hns 0. B53+period 적립8946846hns와 B55 회수8946846hns 일치; trace peak158770hns/잔여0 및 실제 B68/B67 일치. 실제 부채 회복 PASS. P2 endpoint span29999.778ms; P1/P2 raw endpoint rate, gap, short, jitter, drift 직접 재계산 일치. T12 P95 원자료 .0650ms(기존 집계 미기록 보완). P2 >2T -43.43%, short -74.82%, 초과 누적시간 -48.09%; 88.2 조건 rc.3 회수 정책 채택 권고, 기존 승인6조건 보존. 단일 관측 인과/재현성 확정 아님.
| Metric (88.2kHz/59f) | rc.2 | rc.3 |
|---|---:|---:|
| P1/P2 rate % | 99.992449/99.992576 | 99.999307/99.999720 |
| Internal peak/final debt ms | 16.0368/1.8148 | 15.8770/0 |
| Added/repaid debt ms | 1069.4812/1067.6664 | 894.6846/894.6846 |
| P1/P2 >2T | 541/1430 | 518/809 |
| P2 excess ms | 154.194673 | 80.042399 |
| P2 short gaps | 1783 | 449 |
| P2 max gap ms | 2.0195 | 1.9266 |
| P2 jitter P99 ms | .791666 | .740566 |
| P1/P2 endpoint drift ms | 2.265294/2.227059 | .207957/.084122 |
| T12 P99/max ms | .4426/.7670 | .2611/.6946 |
| Receiver/render CPU one-core % | 9.22757/1.457996 | 6.73846/.885214 |
| B53/B55 | 1347/13995 | 1113/7510 |
| B69/B70 | 15/0 | 3/0 |
| P01 | HOLD | PASS |

## 자체검수 및 복구
Full32414907B/Review1733168B SHA256 직접 2/2, 추출315/293 files, 116850481/8573407B. 공통293/293 직접 hash, 2 manifest182/182 크기·SHA256 및 Complete contract/row/manifest receipt 일치. P1 ETL event2 104B TraceChunk/P2 96B record+QPC 전량 직접 비교 44857 records/2646563f exact; event3 boundary 21685개(44.1 6/88.2 21679) CSV multiset 일치. P2 raw spool 관측 범위 44848개 timestamp/frame과 CSV 일치. 44개 소스 지도3변경/41동일 현장 기록, 변경3 실물 직접 SHA256 일치; 보호 소스 전체 실물 직접 비교 아님. SYS/INF/CAT 실물 및 설치 복사본 동일. Windows parser, WDK/MSVC build, signer/catalog membership, 8 mapping self-test PASS, 기존 sscanf C4996 경고1건. 0.5ms DECLARATION_MATCH actual min5215hns, 기존 min10204hns 복귀. rollback SYS/INF/CAT 실물 기존 기준 일치, 144072f 3초 기능 복구 PASS, journal 없음. 앱 route/priority 별도 미검증. T01/T02 미측정(P0 mixer correspondence 없음); T12 취득→소비 경계. 신규 6조건 재실측 없음. 추가 수정/시험/승격 없이 검증자 판정 요청.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 5924c3970121757636c5ad213101bd30837380cee3cd1553bd37f7403f059f79 |
| Builder | cfdb00ac981a3491e8aa637b8f437b41366cdfbb1537163835376bca44e8614f |
| SYS | d38781b516dbf68bb962b0b51ccdbf7b19dc716b65c9d6fad9bccf6ed9ff8096 |
| INF | 28ae7fad3dca15a42c339e171f31b1f8fb0937c889a8ab99650151170e276000 |
| CAT | 11750ea52b49e0aa1ea5cf36a1c00741bf5c1f807a81fa4d50076fc8b01c7f25 |
| Tester EXE | ac1eb72e6a082601e1b263f08c5d1b19c4573da175a8c58e04e03be7c5c9414e |
| Tester source | 022365dbfaffc672a6cfd7816f448c84d65d38b028fe3bac2313878e769dbe7d |
| StreamEngine.cpp | 91b69d10e9bda47ac56d0a3decda211568050d5069783c062597ff5fd019ee2c |
| PcmDelivery.cpp | 84310af4475cf1ab4de757a7aaea5b524c8faaa4d4d8df6378d07b9668792e3a |
| PcmDelivery.h | cbfdfed45de98f565fee9879e2d80e219091fdbd6e561ba7709b586f990f84ff |
| Full .001 | eb2a65a639a797b2aaa64cc0891c6ca082be7082c16091c3f8bba903c985774e |
| Review .001 | 280b7a40b54636600c823d0549be05d7724868e0fe4206ac85e0c3eb088944a1 |
| Derived CSV | 8e132f0af2a4939dc2803c09ec30972647e4724fd8f709be1f90fae9745416e6 |
