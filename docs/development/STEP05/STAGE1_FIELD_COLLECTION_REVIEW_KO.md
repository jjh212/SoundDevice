# STEP05·06·07 — 1차 제한 실측 독립 검토 및 설계자 브리핑
[English](STAGE1_FIELD_COLLECTION_REVIEW.md)

2026-12-11 KST. [제출 보고](https://github.com/jjh212/SoundDevice/blob/e89ae6f17e03a02aa4c73c9d4f3d1433514cf14e/docs/development/STEP05/STAGE1_FIELD_COLLECTION_RESULT_KO.md), [실행기](https://github.com/jjh212/SoundDevice/blob/328624d1e6ae041f04bc3368060633b8246ceffa/docs/development/STEP05/Run_Integrated_60_180_180.ps1) blob 989b29efdf2fd17524ba22913dd188a6c0aafbc6, source/tester 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7. 직전 승인 연구 18944c56bccd691977ca93ff7f54dd7bc594ea30 및 실제 source와 runner tree product/e02 각44/44 동일, source map44/44 일치. Stage1 only gate 및 Stage2/3 잠금, 전체 HOLD 확인.
 
## 증거 수준 및 판정
제출 ZIP STEP07_Integrated_S1_20261211-194121_cdeded6c.zip 378602534B, 보고 SHA256 D9DBA1A166ADEE10616A40467528EB470A8A4B18F09870D5B6A4E2A9C2064767. Library 목록에서 같은 이름/크기 확인했으나 raw-byte materialization 권한 경로 실패. 독립 ZIP hash/manifest/P2 token/ETL/P1 replay 미수행; 보고된 수치를 실제 원자료 독립 PASS로 격상하지 않는다. 사용자 재실험 요구 없음. 구현자 보고: normal45/45 실행, integrity/cleanup45/45, B39 협상/PCM39/39, continuity33/39, normal screen38/45, C01 2/2, control2/3, branch13=0, supplement161.601/240s, 복구 확인, Exit2/INCOMPLETE_HOLD. P2 32601751 frames/189112780 bytes exact reported. 무부하 독립 확인 HOLD.

## 성능 및 설계자 판단
A4 48k16 60s: 52 T02 P50/P99/max2.0896/2.7988/3.3840ms, T12P99 .5139, jitterP99/max .482267/1.107267, ppm14.752315, phase5.976333, >2T1: 연속성 FAIL, T12P99/max jitter 목표 미달. 72 T02 3.0306/3.1837/3.7862, T12P99 .0998, jitter .5011/.6698, ppm-.780019, phase.9705, >2T0: 사전 비교 기준 충족. 480 T02 19.9874/20.4297/20.7691, T12P99 .0947, jitter .4644/.7836, ppm1.670281, phase.9615, >2T0: 사전 비교 기준 충족. 4800 T02 199.9591/200.4491/200.8299, T12P99 .1874, jitter .5576/.6805, ppm5.834759, phase.8682, >2T0: ppm5 목표 초과, 나머지 충족. HQ ppm은 단일60s 관측이며 180s 이전 관측과 기간 차이; 목표 완화/프레임 변경 금지. 저지연/미디어 보존 권고, 채택은 설계자 결정. CPU/WS/private는 시험 프로세스 전체, HQ CPU0 미관측, driver-only 및 pool/MDL/leak 미검증.

B Ultra 10개 중 B01/B20/B24/B28/B32/B35 6개 연속성 실패(다른 모드 B29개는 정상 screen). 실제 Hz 대비 부족률 각각5.5815/6.7385/7.7774/7.2288/4.2007/7.3987%. 모두 포맷 협상 및 PCM 자체는 보고상 성공, 실시간 공급률 FAIL. 동일 rate 176.4k16/float 모두 실패; 44.1k16 실패 vs float32 B05 단기 screen 통과. 48k24 B06 단기 screen 통과, 48k16 A52 장기 연속성 실패. 비트심도 자체를 원인으로 확정 불가; 3s vs60s 차이 및 모드별 표현 배치로 완전 교차 비교 아님. 384k Ultra416 협상 성공이 정상 속도 성공 아님; HQ 384k32 int/float cap307200 단기 지원 증거.
 
## 권고 (설계자 채택 전 구현/현장 시험 추가 승인 아님)
1. Ultra 기존52/48k 및 비례 frames 유지, R5.2 특화 진입 조건(bytesPerSecond192000, packet208/196/192 및 packet192 예외)을 실제 negotiated rate/frame/period 기반으로 일반화하는 최소 변경 우선 검토. 기존 750us guard/400us cap/EWMA/1/8 debt 유지, 기존48k16 동작 및 타 모드 불변 검증. branch53 증가와 느린 clock은 원인 가설, 근본 원인 미확정. A52 자체도 실패하므로 일반화만으로 해결 보장 없음. 실제 재현·회귀 데이터 보고 후 추가 최적화 판단. frames 증가/새 탐색 금지, 공유48k 정책 아직 미채택.
2. C06 active queued cancel 시험 실패는 tester524~610에서 Start 후 first.complete 및 cancel/status/기록을 마친 뒤 producer event loop 진입함을 확인. 실제 packet1 미등록 보고와 부합하나 독립 raw 확인 전 근본 원인 및 제품 결함 여부 미확정. 기존 정상 producer 흐름 보존, 취소 관측 분리의 최소 tester 수정 권고, 정확한 request ownership/zero aborted/terminal/prefix 검증 유지. no-credit 및 idle 성공 증거 재사용. 
3. 저지연/미디어/고음질 및 나머지 정상 포맷 불필요한 재연구 금지. Ultra 문제 및 tester 수정이 채택되면 영향 범위 중심 검증 계획을 기존 측정기 활용하여 제출, 최종 동결 전에 필요한 회귀 증거 확보. Stage2/3 HOLD, C02~04 actual EOS/in-flight/C08/C09 및 과거 raw HOLD/OPEN 유지. 기존 시험계약·설계 변경 없음. 본 검토는 설계자 채택/고도화 결정을 위한 보고이며 다음 부하 단계 승인 아님. 검증자 코드 변경 없음.
