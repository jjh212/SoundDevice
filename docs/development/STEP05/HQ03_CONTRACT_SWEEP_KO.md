# HQ03 수정 — 1~100ms 계약조건 전수 탐색
[English](HQ03_CONTRACT_SWEEP.md)

설계자 승인 2026-12-11: 4800 frames의 명목 주기 100ms까지 1/2/4/8/16/32/64/100ms를 비교한다. 기존 1/10/50ms 계획을 대체한다. 4800 frames, 48k PCM16 stereo exclusive/event, 요청 주기100ms, Payload19200B, 최대8/실제7 credits, NORMAL/worker0, 동일 공통 측정기, 후보별60초(총480초 신호). 1ms는 HQ02-B 서명 패키지 그대로 재사용; 나머지 7종은 Device.cpp의 선언값 3개 및 주석만 변경. 기존 HQ03 공통 측정기 527cad1efd600765e598b2d3415afbcb01a4c608 재사용 소스, 1회 빌드. 44개 캐시 소스 blob 대조, 독립 복제 빌드/서명 7회, 전 패키지 준비 및 신원 검증 후 1→2→4→8→16→32→64→100ms 실행. 서명 만료 여유30분 유지, 원제품 복구 및 파일/live endpoint 검증. 실제 Windows 빌드/실행 미검증.

|ms|HNS|Source SHA|Device.cpp blob|
|---:|---:|---|---|
|1|10000|685165646f13aa9c183a16daf8805594ee697f46|3bb580dbe5bd34df10be5646dadb0342dda017b7|
|2|20000|06f37ae4fc426b15e56c51d89795f595e79390f9|028f14370cfa804c65ce233765b5342c576236bd|
|4|40000|edefaeff82f4767d834ad02db038ddb26408f187|af4d40be96eae5e94d46520f105a768658dc3152|
|8|80000|cb889b0d06f53d28870a8cc063a704d7088b6fdf|c9755d16d40bf126f0aa2e56cea5104352f59d38|
|16|160000|e319aa0e5a5830baff6143cf1f426975466e1147|d6913a58869daef24fc5a0d80c04895b705c1729|
|32|320000|f5597253e30ea640b8f7566ecf3c10546cfd1a95|ad65efd0d4f9f70b08156e3b73ec4f0a06aeebc8|
|64|640000|7e0674afa627b3b61d3ec0fcacff535392b89bfa|0ccd5c2b069ffd0d3d4fe4659f4c44eb6172b3bf|
|100|1000000|e0938d587c8ca9873b5a42237d464671cb348987|eb241f9e8604969773a5175a3877c7d4cea683f7|

GetDevicePeriod minimum/default 및 HRESULT, 정확한 4800 협상, P0/P1/P2 합성 PCM 및 metadata/sequence, terminal, ETW, clock, scheduling/resource gate 유지. 실효 보고값과 선언값을 구분한다. 100ms는 명목 주기와 동일한 경계조건이다. 협상 실패/필수 gate 실패 시 중단, 그때까지의 실측·실패 근거·복구 결과를 ZIP으로 보존하며 실패 후보를 품질 PASS로 간주하지 않는다. 이후 후보 미실행이면 명시한다. 품질 비교: 지터 P50/P99/max, phase P-P, drift/ppm, >2T, CPU/memory/T01/T12/T02. 실제 thread wake 미계측, 단일 순차 시험 및 외부 부하/진단 영향 한계. 4800과 상향 계약 모두 최종 확정 아님; 개선 후보 180초 및 실제 DSD512 동시 부하 검증 후 결정. 울트라·저지연 FIX 불변, 미디어 보류. 기존 10/50ms 후보는 연구 이력 보존, 실행 금지. 기존 보안/전원/PCM 처리/clock/ABI 불변.
