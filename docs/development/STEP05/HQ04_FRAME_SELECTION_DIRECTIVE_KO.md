# HQ04 수정 — 설계자 확정 5개 프레임 실부하 비교
[English](HQ04_FRAME_SELECTION_DIRECTIVE.md)

2026-12-11 KST. 설계자 확정: 480, 1200, 2400, 3600, 4800 frames. [기존 HQ04 지시](HQ04_QUALITY_STABILITY_DIRECTIVE_KO.md)의 4800 단독 시험을 대체한다. [1ms 계약 FIX](MINIMUM_PERIOD_CONTRACT_FIX_KO.md), Ultra/Low Latency FIX, Media 보류 유지. 고음질 최종 프레임 미확정.

|Frames|Nominal ms @48k|Payload B PCM16 stereo|
|---:|---:|---:|
|480|10|1920|
|1200|25|4800|
|2400|50|9600|
|3600|75|14400|
|4800|100|19200|

검증자 실행 범위: 이전 180초 장기·실부하 조건을 각 후보에 동일 적용(5회, 총 신호900초). 한 통합 실행에서 각1회, 동일 48k PCM16 stereo exclusive/event, 1ms declaration, 19200B cap/8 maximum credits/7 actual, NORMAL/worker0, 동일 합성 자극 및 별도 D2R 실제 foobar2000+oxmuseEngine DSD512 부하. 기존 지시의 실제 동시 부하 증거/중단·복구/서명 유효성 gate 유지. 무부하 대조는 실패 원인 분리 필요 시만.

소스 확인: HQ02-B PcmDelivery.cpp ObserveSyntheticSlots 허용목록 및 HQ03 PcmStep04Test.cpp explicit-frame 허용목록에 신규 4개 프레임 미포함; tester explicit duration 180초 미허용. 따라서 기존 진단 gate 보존을 위해 별도 연구 소스에서 기존 허용목록에 480/1200/2400/3600만 추가하고 5개 지정 후보의 180초 입력 허용. 기존 측정 방식/PCM/clock/ABI/1ms/cap/credit 유지. 이로 인한 최소 driver/tester 각 1회 빌드 및 driver 서명 1종만 허용(이전 4800 단독 재사용 지시의 필요한 예외). 5개 후보 동일 바이너리. FIX/원제품 변경 금지, 새 측정기 금지.

기존 전수 PCM/metadata/sequence/terminal/ETW 및 clock/scheduling/resource gate, 공급 결함0 절대. jitter P50/P95/P99/max, phase series/P-P, rate/drift/ppm, >2T, T01/T12/T02, 신뢰 가능한 CPU/memory 기록. 표본수 차이/실부하 변동 고려. 동등 품질이면 낮은 지연/비용 우선. 4800 강제 채택 금지. 원자료 재현/통합 지연/다포맷/공유/수명주기 승인 미완. 한·영 결과 및 신원/원자료/실패·복구 기록. 연구 진행 승인, 제품 최종 승인 아님.
