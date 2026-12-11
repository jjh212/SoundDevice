# STEP05·06·07 — 구현자 재사용 대응 및 변경범위 제출
[English](STAGE1_MEASUREMENT_REUSE_RESPONSE.md)

2026-12-11 KST. [검증자 재사용 지시](STAGE1_MEASUREMENT_REUSE_MATRIX_KO.md)에 따른 소스 직접 대조. 후보 23cb2db62b1b3050189684434ecc3b778bc15911 보존. 이번 작업은 검토 문서만 등록하며 코드 수정/삭제, 빌드, 현장 실행을 하지 않는다.

## 실제 경로 및 신원
모든 경로는 jjh212/SoundDevice 기준. 아래 짧은 별칭은 정확한 소스 및 blob을 지칭한다.
- H: [HQ04 기존 PcmStep04Test.cpp](https://github.com/jjh212/SoundDevice/blob/8d6f91a1c6815b6471c8703247e6ca892c1bafe7/product/e02/tools/PcmStep04Test.cpp), blob 2c02f2d51847c05f137d25daed55129dc0ae0bfd.
- N: [현재 PcmStep04Test.cpp](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/tools/PcmStep04Test.cpp), blob 36b32f0aba02e39ea24608073a56e5b3ce2910d2.
- E: [experiments/common/SdLabTest_Common.cpp](../../../experiments/common/SdLabTest_Common.cpp), blob 8b4e559cacd12172f71c41e67040060ad2e89852.
- C: [product/e02/consumer/PcmClient.h](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/consumer/PcmClient.h), blob 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed.
- S: [SaveData.cpp](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/audio/Acx/Samples/Common/SaveData.cpp), blob b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93.
- R: [Run_HQ04_RationalFrames.ps1](https://github.com/jjh212/SoundDevice/blob/37fc13e596cae752efaa8b1546295fb0ac8142ff/docs/development/STEP05/Run_HQ04_RationalFrames.ps1), blob 0be732b9c0a8b810766822dafa85cd85760d6c55.
- [Run_R52_Clock.ps1](Run_R52_Clock.ps1) blob b010c9fcd8367dd0f7bd4171487caaf51be86cf7, [Run_R62_Receiver.ps1](Run_R62_Receiver.ps1) blob 4acaffaf4eaec82723d2d750a22d024ae134cd16, [Run_STEP04_Field.ps1](../STEP04/Run_STEP04_Field.ps1) blob 9a1e39d88fbc47ccf162c5b73fe39cede3b38edb.
- 후보 StreamEngine.cpp blob 65bc9dbd8e0b8dd21dae006647834a20384e57d1 및 Device.cpp 3bb580dbe5bd34df10be5646dadb0342dda017b7, PcmDelivery.cpp 1e69408a54a8de1737e81fa6a2af5d819466e0c2, RenderCircuit.cpp 24722af2360a963fc6c381d4d3b8b623994c078c는 앞선 중간 검토 범위이며 변경하지 않는다.

## 대응표 (줄번호는 상기 blob 기준)
|기능|기존 함수/줄|현재 및 향후 범위|판정|
|---|---|---|---|
|취득/전달|StreamEngine, PcmDelivery, C|기존 R5.2/HQ04 경로|보존|
|기준신호|H108 sampleFrame|N132 동일 native token|재사용|
|ETL|H192 loadP1, S70–90 chunk|N216 loadP1, cap 검사만 확장|재사용|
|P2/정확성|C101–165 validate/deliver, C224 pump; H310 compare|N641 compare, 기존 ABI와 전수 비교|재사용|
|협상|H121 open|N64–100 configure,145–154 open,40표현/32매핑/cap 및 metadata 검증|필요 확장 유지|
|T01|E88–172 analyze; 141–151 실제 매칭 frame 가중 지연|N750–808 WeightedDelay/delayQuantile/writeDelayMetrics,1074 호출|보류: 기존 후처리 원본 우선; E는 48k16 구 ETL·marker 경계이므로 통째 이식 금지|
|T12/T02|H310 compare/P2_observations.csv, Submissions.csv; R6.2/HQ04 실제 결과|N762–808 실제 QPC 결합|후처리 원본 미확보; 신규 코드 유지 필요성 미확정. 검산 전 채택 금지|
|Percentile|E82–83 Stats/stats (ceil(p*(n-1)))|N750–761 weighted higher 구현|중복 제거 우선. 기존 stats 함수 재사용 또는 기존 후처리 직접 호출을 우선 검토. 확장 불가피 시 가중 rank 동등성 기존 원자료로 검산|
|지터/클럭|H670–706; R416–433|N1076–1116 기존 Clock.csv 및 >2T0/MEASURED gate 연결|기존 산출 및 index 규칙 유지, gate만 필요|
|위상|R6.2/HQ04 보고의 full signal P1 relative nominal P-P|N1079,1095–1096,1113–1114 추가|후처리 원본 미확보, 별도 신규 계산 채택 보류|
|CPU/메모리|H 기존 Resources.csv|N887–900,1035 기존 카운터|재사용, cap 비용 실제 관측만|
|Branch13|R6.2 runner 231–237 및 Boundary|N1075,1123–1124 exit gate|필요 연결, 무발생만으로 기존 결함 종결 금지|
|정상 종료/재개|C166 destructor,186 status,196 prepare,210 arm,224 pump,252 stopAndDrain; H compare|기존 runner의 신규 process/session 반복|그대로 재사용, 신규 정상 STOP 구현 금지|
|idle control|C65 control,84 post,166 cancel/drain,186 status|N338–520 ControlRequest/ControlSession/runIdleControls|보류/축소 검토: 정상 status/STOP/ownership 재작성 불필요. 잘못된 version/length/session,8/9 credit,정확 취소만 C 정상 API로 생성 불가한 최소 직접 호출. N 중복 부분 재사용 가능성 검토|
|credit 고갈|C123 deliver 자동 repost, C prepare 1 credit headroom|N524–638 runNoCredit: 의도적 repost 중단, 실제 두 RECEIVE 후 부족 유발 및 prefix 비교|시험 시나리오 필요, 독립 decoder/비교 중복은 최소화; 기존 loadP1/sampleFrame 재사용. 정상 compare의 exactNormal을 fault PASS로 완화 금지|
|EOS/active cancel/power|기존 제품 실제 state machine 및 공개 계약|기존 도구로 가능한 실제 제출/경계 탐색|미충족 HOLD, 신규 EOS/KS 도구 구현 미착수|
|빌드/서명/복구|R, R5.2/R6.2/STEP04 runner|R의 기존 source blob 검증/cache 복사/compile/sign/identity/recovery/manifest 재사용|단계/240초/판정 연결만 최소 변경, 미완|
|독립 증거|기존 ETL/P2.bin/CSV/manifest|기존 원자료 재현|접근 HOLD, 재생성 재실험 금지|

## 기존 분석 탐색 및 검산 제한
제품 HEAD c3f3c7a8b7b83d3f6f0f841f435e5ddad932f660의 비절단 재귀 tree에서 분석 관련 .py/.ipynb/analysis/timing/metrics/common 소스 목록 확인; E 및 [Analyze_E02_Existing_Traces.ps1](../../../experiments/E01_E02/20261210/scripts/Analyze_E02_Existing_Traces.ps1) blob 6c9d1c3148123ca5207062ba2e90124892dac9cb 확인. 후자는 기존49-frame 구 ETL/고정 48k16/10초 packet 오류 진단이며 현재 T12/T02/phase 분석기로 직접 호출 불가. R 및 R52/R62는 Clock.csv/Boundary를 읽어 trial을 집계하지만 T01/T12/T02와 phase percentile 후처리 원본을 포함하지 않는다. [R62 결과](R62_RECEIVER_RESULT_KO.md) blob 631a68b98716316ef1a58cf04fea871fcab51b28 32행, [HQ04 결과](HQ04_RATIONAL_FRAMES_RESULT_KO.md) blob 2b81fc97617815a4fa6620ef9670386a427d522e 26행에서 signal-frame/packet 가중, T12 전체 record, higher, full-signal P1 phase 정의 확인. 접근 가능한 과거 대화/파일 제목·내용 탐색에서도 동일 후처리의 저장 원본 및 실제 ZIP bytes 미확보. 전 저장소/모든 역사 branch에 원본이 없다고 단정하지 않음. 기존 원자료의 독립 재현 및 신규 함수 동등성은 미검증. E의 구 경계/marker와 현재 ABI를 혼용하지 않음. HQ04 기존 jitter index min(n-1,floor(p*n))과 E higher ceil(p*(n-1))는 그대로 구분·보존, 기존 raw로 확인 전 변경 금지. 과거 산출값과 비교 가능한 P0 submit/ P1 acquisition/ P2 IOCP 관측, frame 가중치, full-signal clock 표본 및 tail 규칙 유지. 새 현장 시험으로 검산 대체 금지.

## 제출 및 다음 조치
1. 기존 성공 소스 및 40표현/32매핑/1ms/4모드/60·180·180/240초 FIX 유지.
2. 신규 통계·중복 ownership 코드 채택 보류. 기존 분석 원본 확보 우선; 불가 시 E의 stats 및 기존 원자료 재사용하는 최소 범위를 독립 검토. normal control는 C 활용 가능한 부분부터 축소; fault 전용 직접 호출의 필요성만 남기고 검토. 이는 변경 제안이며 현재 코드 삭제/수정 아님.
3. 검증자 확인 후 승인 범위만 수정하고 diff 및 기존 원자료 동등성 증거 제출. EOS 등 미충족 필수 검증 및 runner 완결 후 현장 승인 판단. 기존 후보와 제품 코드 모두 이번 작업에서 변경하지 않음.
