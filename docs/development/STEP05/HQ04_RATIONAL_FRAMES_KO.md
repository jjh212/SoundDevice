# HQ04 — 유리수배율 프레임 탐색 (설계자 수정)
[English](HQ04_RATIONAL_FRAMES.md)

2026-12-11 KST 설계자 지시: “480, 1200, 2400, 3600, 4800 이렇게 가보자. 유리수배율 되도록”. 48k PCM16 stereo에서 10/25/50/75/100ms 명목 주기. 1ms 선언 FIX(10000 HNS) 유지. 4800 탐색 상한 유지. 모든 후보 동일 19200B payload/8 maximum,7 actual credits, NORMAL/worker0, exclusive/event, 180초 각1회(직전 장시간 비교 제안 유지; 구현자 기간 선택, 총900초 신호). 동일 외부 YouTube 별도 출력 조건. DSD512 실제 부하는 프레임 후보 압축 후 별도 검증, 이번 미수행. 이전 [HQ04 독립 지시](https://github.com/jjh212/SoundDevice/blob/7843c678e500a6e5cc65ecc40083bbcd680c352c/docs/development/STEP05/HQ04_QUALITY_STABILITY_DIRECTIVE_KO.md)는 4800 단독 재사용/실부하 검증 범위였으며, 새 설계자 프레임 지시로 연구 범위 수정이 필요하다. 이번 그리드의 독립 승인 미확인, 검증자 별도 확인. 최종 승인 아님.
Source 8d6f91a1c6815b6471c8703247e6ca892c1bafe7 (parent HQ03 tester source 527cad1efd600765e598b2d3415afbcb01a4c608); cache base 685165646f13aa9c183a16daf8805594ee697f46. 기존 PcmDelivery synthetic slot allowlist 480/1200/2400/3600 추가, PcmStep04Test 요청 allowlist 및 신규5 후보의180초 허용만 추가. 기존 HQ03 GetDevicePeriod 기능 유지. Device.cpp 1ms, StreamEngine, PCM copy, ABI, Payload, Credits 및 기존 FIX 불변. 새로운 측정기/clock 알고리즘 없음. 44개 cache blob 대조, HQ02-B 대비2파일 변경, 기존 성공 HQ02-B 캐시 복제, driver/tester 각1 build, 서명 패키지1개로 전체 비교. Windows 실제 build/협상 미검증. 기존 signer30분 여유/원제품 복구 gate 유지.

|Frames|Period ms|Packets/s|Payload B|Nominal signal packets/180s|Expected T02 ms|
|---:|---:|---:|---:|---:|---:|
|480|10|100|1920|18000|20|
|1200|25|40|4800|7200|50|
|2400|50|20|9600|3600|100|
|3600|75|13.333333|14400|2400|150|
|4800|100|10|19200|1800|200|

모든 후보 8640000 signal frames 정확히 나누어 떨어짐; zero tail/terminal은 별도, 실제 packet/지연 실측. 첫 mandatory gate 실패 중단/근거 보존/원제품 복구. PCM/metadata/sequence/terminal/ETW/clock/priority/resource 및 GetDevicePeriod 기록. 지터 P50/P95/P99/max, phase P-P 및 장기 추세, rate/drift/ppm, >2T, T01/T12/T02, 신뢰 가능한 CPU/memory. 표본수 차이 때문에 max 단독 비교 금지, 단일 순차/외부 부하 한계. 디지털 무결성 ≠ DAC 물리 jitter/noise. 실제 wake 미계측. 품질 우위 재현/실부하/독립 승인 후 최종 선택. 미디어 보류 및 Ultra/Low Latency FIX 유지. 기존 통합 지연 기준 초과는 임의 승인 금지.
