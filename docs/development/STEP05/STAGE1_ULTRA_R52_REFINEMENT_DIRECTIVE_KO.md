# STEP05·06·07 — 울트라 R5.2 일반화 및 기존 성공 성능 달성 고도화 지시서
[English](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE.md)

## 목적함수
설계자 2026-12-11 결정: **48kHz 기준 52 Frames와 비례 매핑을 보존하고 모든 지원 PCM 표현에서 기존 16bit/48kHz 울트라 성공 측정치 수준을 달성한다.** 단순 PCM 일치/협상/연속성 회복으로 고도화 완료를 선언하지 않는다. 저지연·미디어·고음질 기존 정상 구현 보존. [1차 독립 검토](STAGE1_FIELD_COLLECTION_REVIEW_KO.md) @ 5c02e7cf2852380bcdd393453e8cad23480c8047, [실측 제출](STAGE1_FIELD_COLLECTION_RESULT_KO.md) @ e89ae6f17e03a02aa4c73c9d4f3d1433514cf14e. 연구 제품/tester 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7, 실측 runner 328624d1e6ae041f04bc3368060633b8246ceffa. 기존 성공 및 실측 후보/R5.2 FIX 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 동결 보존, 연구 브랜치 후속 커밋 최소 수정. 역할별 헌법 준수.

## 목표 — R6.2 NORMAL 성공 성능
근거 [R6.2 결과](https://github.com/jjh212/SoundDevice/blob/5c02e7cf2852380bcdd393453e8cad23480c8047/docs/development/STEP05/R62_RECEIVER_RESULT_KO.md): 52 frames, 48k16 stereo exclusive/event, NORMAL, 7 credits, R5.2 driver, 60초, >2T0. 기존 실측의 올림 목표(단위 ms/ppm, 낮을수록 우수):
|항목|기존 성공값|고도화 목표 상한|
|---|---:|---:|
|T01 P50/P99/MAX|2.0375/2.6525/3.4762|2.04/2.66/3.48|
|T12 P50/P99/MAX|.0355/.4503/.7576|.036/.451/.758|
|T02 P50/P99/MAX|2.0832/2.7738/3.5080|2.09/2.78/3.51|
|Jitter P99/MAX|.485866666667/.952866666667|.486/.953|
|Abs rate error ppm|9.2436875 (48000.443697Hz)|9.25|
|Phase P-P|4.01926666667|4.02|
|>2T|0|0|
|PCM exact|100%|100%|
실시간 nominal 공급률 및 drift는 동일 관측 span 기준 검토, 기존 60초 drift -.5546ms 참고(주파수와 연동, 독립 보정 금지). 실제 무결성/연속성/안전은 필수, 성능값은 설계자 지시의 고도화 목표이며 단일 기존 관측치의 재현성은 미확정. 모든 Ultra rate/representation에 동일 시간/ppm 기준 적용. 비교 조건/관측 길이/percentile 정의 차이 기록. B3초 screen으로 장기 성능 PASS 금지. 목표 미달도 기록하며 안전한 종료 시 다음 시험 진행; 임의 완화 또는 측정 정의 변경 금지. 기존 R2/F04 기준도 함께 기록; 두 기준 혼동 금지. CPU/메모리 기존 동등 조건 비용 비교(기존 tester one-core 2.9893%, WS29433856B/private20262912B 참고, driver-only 아님); 절대 수치 임의 확정 금지.

## U01 — R5.2 적용 조건 일반화
- StreamEngine.cpp ScheduleNextPass의 lowFrameCandidate(bytesPerSecond==192000 및 packetBytes208/196/192), wake lead의 packet192 예외를 실제 협상된 sample rate/blockAlign/frames/period 기반으로 해석하여 일반화. Ultra 확정 mapping 44.1/48/88.2/96/176.4/192/352.8/384kHz = 48/52/96/104/191/208/382/416. 16/24 packed/24-in-32/32 int/Float32 동일 시간 계약. 기존48k16 52/49/48 관측 동작(48의 wake 예외 포함) 및 비울트라 경로 보존. 49/48 연구 재개 또는 다른 rate로 실험 예외 확대 금지. 실제 format/align/packet 유효성, 정수 overflow/rounding, reset/lifecycle 확인. 필요시 초기화에서 안전 계산; RT allocation/I/O/wait/추가 copy 금지.
- 기존 750us notify floor, wake excess cap400us, EWMA1/8, debt repayment 최대1/8T, callback floor 우선 그대로 재사용. branch53 증가/느린 clock은 원인 가설, 근본 원인 미확정. 기존 A52도 실패했으므로 일반화만으로 해결 보장 없음. branch53/54/55/56/57/58 및 debt/clock 증거로 확인. 추가 파라미터 변경이 필요하면 실측 원인과 최소 대안 보고, 무근거 sweep 금지. frame 증가/재탐색 및 공유48k 강제 금지.
- 실제 40 native 표현에 대한 Ultra mapping 및 비울트라32 매핑 조건의 정적 검증(32는 전체 rate-mode mapping 중 Ultra 포함), 기존 legacy 예외와 비울트라 경로 보존. 기존 진단과 기존 측정기 활용. 새로운 계측 개발 금지.

## C06 — 시험기 최소 수정
기존 runNoCredit(activeCancel) Start 후 first.complete/status/cancel 및 기록으로 정상 producer event loop 진입이 지연되는 문제 후보 수정. 기존 정상 공급 event/packet 흐름 재사용, 취소 관측을 분리하여 PCM 제출 방해 방지. 실제 RUNNING queued request 단일 정확 취소, ERROR_OPERATION_ABORTED/0 byte, 정상 prefix 및 의도한 no-credit terminal6/4, pending/inflight0, 실제 P1/P2 일치 증거 유지. 제품 취소 결함 단정/제품 경로 변경 금지. in-flight race 증거로 격상 금지. 기존 idle/no-credit 검증 재사용.

## 검증 및 인수
- 기존 1차 통합 실행기/측정기 재사용, 변경 driver/tester identity 및 실행기 source map 갱신, 기존 안전 preflight/복구/manifest/실제 무부하 증거 유지. 4모드 52/72/480/4800,1ms,40표현/32매핑,60/180/180 및 보완240초 유지.
- 기존 1차 A4(각60초), B39(각3초), C01 및 승인된 control의 한 번 통합 확인 범위를 상한으로 사용하여 변경 후 무결성/연속성 및 정상 모드 회귀 확인. 특히 A52, B01/B20/B24/B28/B32/B35 6 실패, B05/B06/B12/B16 정상 Ultra 보존, C06 active cancel. 짧은 B 시험은 협상/무결성/연속성 및 성능 관측; 60초 기준 목표의 장기 달성으로 판정 금지. 추가 장기 검증은 기존 결과와 필요성에 따라 별도 독립 판단, 예산/범위 확대 및 반복 빌드 임의 수행 금지. 성능 미달로 안전한 후속 시험 중단 금지.
- 저지연72/미디어480 보존, 고음질4800 기존 ppm 목표 미달은 비교 관측 유지(임의 최적화/목표 완화 금지). 실제 EOS/in-flight/C08/C09 및 과거 raw HOLD 유지, 2/3 잠금. 본 문서는 구현 승인이지 현장 실행 잠금 해제/다음 단계 승인 아님. 구현자 최소 수정과 자체검수, fixed SHA/diff/목표 대응 및 통합 실행 준비 제출 → 검증자 사전 확인 후 사용자+구현자 현장 실행 → 검증자 분석/설계자 브리핑 및 채택. 중간 문서 반복 금지. 이전 ZIP의 독립 raw 접근 제한은 유지, 재실험으로 과거 원자료 대체 금지. 검증자 제품 코드 변경 없음.
