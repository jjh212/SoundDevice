# STEP05·06·07 — 기존 측정·분석 기능 재사용 대응표 및 구현 범위 통제
[English](STAGE1_MEASUREMENT_REUSE_MATRIX.md)

2026-12-11 KST. 검증자 직접 대조: [HQ04 기존 측정기](https://github.com/jjh212/SoundDevice/blob/8d6f91a1c6815b6471c8703247e6ca892c1bafe7/product/e02/tools/PcmStep04Test.cpp), [현재 연구 측정기](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/tools/PcmStep04Test.cpp), [기존 E02 공통 분석](../../../experiments/common/SdLabTest_Common.cpp), [R6.2 결과](R62_RECEIVER_RESULT_KO.md), [HQ04 결과](HQ04_RATIONAL_FRAMES_RESULT_KO.md), [STEP04 실행기](../STEP04/Run_STEP04_Field.ps1), [R5.2 실행기](Run_R52_Clock.ps1), [R6.2 실행기](Run_R62_Receiver.ps1). c68f4df→23cb2db 3 commits, 측정기 단일 파일 +392/-6. 새 제품/드라이버 전체 재작성 증거 없음. 기존 보고서에서 산출값은 확인했으나 HQ04/R6.2 외부 분석 원코드 전체는 확인 못함. 중복 가능성은 구분하여 판정.

|기능|기존 직접 확인 근거|현재 변경/필요 범위|지시|
|---|---|---|---|
|취득/전달|E02/STEP04 StreamEngine, PcmDelivery, PcmClient.h|기존 정상 경로|보존; 재구현 금지|
|기준신호|HQ04 sampleFrame 108~|다포맷 토큰 이미 지원|재사용|
|P1 ETL|HQ04 loadP1 192~, SaveData.cpp 기존 chunk|cap 확장|기존 디코드/재조립 재사용|
|P2 및 QPC|PcmClient.h IOCP/record|기존 ABI|재사용|
|정확성/metadata/sequence|HQ04 compare 310~425|format/mask 및 EOS 실제 경계|기존 전수 비교 유지; 신규 비교기 금지|
|협상/포맷|HQ04 open/IsFormatSupported/Initialize/GetBufferSize|40표현/32매핑 및 actual cap|최소 확장만|
|T01|E02 common analyze 141~151 matched-frame weighting; HQ04 P0/P1 원자료 및 실측|현재 writeDelayMetrics 762~|기존 분석 원코드 확보 우선; E02 PCM16/ETL 경계를 그대로 이식 금지; 동일 실제 QPC/가중치 유지|
|T12/T02|HQ04 compare 325~ P2_observations.csv; R6.2/HQ04 결과의 실제 QPC 분포|현재 writeDelayMetrics|기존 분석 재사용 우선; 동일 원자료에서 검산|
|Percentile|E02 stats 82~83 ceil(p*(n-1)); HQ04/R6.2 결과 higher, T01/T02 signal weighted, T12 all records|현재 delayQuantile 751~ weighted higher|기존 산출 규칙 보존; 필요 시 기존 분석의 최소 공통화. jitter 기존 index 정의와 higher 차이 검토, 임의 변경 금지|
|지터/클럭/drift/ppm|HQ04 Clock.csv 및 R5.2/R6.2 runner|현재 clockGate, phase 추가|기존 계측 유지; >2T0/MEASURED gate만 연결|
|위상 P-P|R6.2/HQ04 보고서 P1 relative nominal P-P|현재 minPhase/maxPhase 1095~|기존 분석 함수 확보 우선; 동일 정의·tail 제외·표본 구간 검산|
|CPU/메모리|HQ04 Resources.csv, 기존 resource counters|cap/회수 관측|기존 측정 재사용; 실제 누락 항목만|
|Branch13|기존 Boundary 및 Run_R62_Receiver.ps1|정상 gate 연결|기록 재사용, 정상 fault0 확인; 무발생=원인종결 아님|
|정상 STOP/재개|PcmClient.h status/stop/drain 및 기존 compare|새 epoch/반복 시나리오|기존 소비자 및 runner 조합|
|제어/EOS/의도적 오류|PcmClient.h 기존 IOCTL/OVERLAPPED/CancelIoEx; 공개 계약|현재 ControlRequest/ControlSession 335~433 및 runIdleControls/runNoCredit|기존 기능으로 가능한 경로 우선; malformed request/credit starvation 등 정상 API가 의도적으로 차단하는 시험만 최소 직접 호출 허용. 중복 ownership 구현 필요성·안전성 명시. 실제 ACX EOS 별도 실증; 가짜 EOS 금지|
|빌드/서명/설치/복구|Run_STEP04_Field.ps1, Run_R52_Clock.ps1, Run_R62_Receiver.ps1|단일 산출물/60·180·180/240초 runner|기존 신원/안전/캐시/manifest 절차 재사용; 필요한 orchestration만|
|독립 증거|기존 ETL/P2/QPC/CSV/manifest/ZIP|전수 대응표/독립 재현|동일 원자료 재사용, 재생성 목적 재시험 금지|

## 구현자 지시
기존 성공 기능에 대한 신규 작성/재작성은 일단 보류하고 위 표에 대해 실제 경로/SHA/함수, 재사용 방식, 신규 부분의 필수 이유와 변경 줄 범위를 제출. 모든 업무 중단/이미 구현 삭제 명령 아님. 기존 후보 보존. 기존 분석이 실행 스크립트/외부 분석으로 이미 존재하면 그대로 호출하는 방안 우선. 찾을 수 없는 경우 탐색 근거와 기존 원자료를 제시하고 동일 결과 산출에 필요한 최소 코드만 검토; 현재 신규 통계 함수가 불필요하다고 확정한 상태는 아님. 기존 보존된 ZIP 접근 HOLD를 재실험으로 바꾸지 않음. 통계 구현 방식 차이는 기존 원자료로 비교, 추가 현장 시험 불필요. 실제 측정 경계/가중치/quantile/표본 집합 및 성능 기준 변경 금지. 40표현/32매핑/4모드 FIX/1ms/60·180·180/240초 및 F-01~05 유지. 실제 미충족 기능만 구현 및 통합 runner 완결. 완성 소스/runner 검토 후 현장 실행 판단. 결과 제출→검증자 분석·브리핑→설계자 채택/종료. 제품 소스 변경 없음.
