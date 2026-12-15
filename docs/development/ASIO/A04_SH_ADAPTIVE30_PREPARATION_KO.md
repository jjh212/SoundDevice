# ASIO A04 — R5.2·R3 적응형 공급 단일 후보 구현 및 4조건 30초 실측 준비
[English](A04_SH_ADAPTIVE30_PREPARATION.md)

2026-12-15 KST · 구현자 · [최신 지시](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE_KO.md) · 기준 9696a73bdb91ba3f60338c9f5d2fb6eb054a5112. [C03 direct 실측](A04_SH30_RESULT_KO.md) · [기존 최종 30초 참고](A04_SH_FINAL_REVIEW_REQUEST_KO.md).

## 원본 및 가설
실제 보유 C03 direct private-source 15개 SHA256을 기존 현장 AllDirectSourceHashes와 직접 대조하여 일치. 기존 두 실행기 SHA256 일치. WASAPI P01 1cc792f2의 StreamEngine.cpp R5.2는 wake due 대비 초과의 EWMA(7/8+1/8), 최초 예약 학습 및 guard 재예약 제외, R3 floor/회수 보존 확인. ASIO 실제 NativeDriver.cpp는 selected까지 상대 waitable timer 반복 예약, R3 entered에서 기한 확인; lead 없음. 기존 direct 4조건 P1.csv의 prefill 제외 연속 gap 분석: H32 T=.666667ms, 평균 signed gap-T +.0217748ms, 양의 편차 조건 평균 .312587ms, T/8 초과 비율31.885%; H64/128/256은 평균 signed gap-T +.0000166/.0000189/.0001224ms, 양의 편차 조건 평균 .268172/.287093/.217879ms. 이는 실제 wake due→entry 자체가 아니며 OS 원인 단정 불가. 기존 H32 final debt948.9614ms, 회수1088.4936ms; 발생 억제 가설. 기존 R3Schedule.h byte 동일(절대 유리수 시간축, completion guard T/2 및 기존 650us 조건, T/8 회수, minimum-safe overdue 재예약 유지).

## 단일 후보
AdaptiveWake.h: 세션 시작 0, 첫 timer 예약의 QPC predictedDue 대비 실제 signal 반환 후 QPC excess=max(0,actual-due), timer arm overhead 포함. EWMA (7*estimate+clipped excess+4)/8, clip/lead cap=min(floor(T/2),500us) QPC tick. 활성 estimate>=floor(T/8), 비활성 estimate<floor(T/16), 최소1tick; cap이 활성 문턱 미달이면 비활성. 500us cap은 기존 양의 gap 편차와 회수 여유를 고려한 공학적 후보 상한(측정된 최적값 아님), WASAPI 750us floor 및 400us estimator cap 그대로 이식하지 않음. 48k H32/64/128/256 cap333.3/500/500/500us, 활성 문턱83.3/166.6/333.3/666.6us. H256은 cap<문턱으로 선행 예약 비활성, 저부하 성공 범위 보호. H64/128도 관측값에 따라 적응. 이전 선택된 deadline은 그대로, 첫 timer만 lead 차감. 조기 반환 시 해당 예약 lead 범위 내 취소 가능한 QPC tail wait(YieldProcessor, 32회당 stop/fault 검사), 범위 밖이면 원래 selected까지 재예약. tail wait 시작 시 남은 시간은 cap 이내, preemption으로 실제 경과가 길어질 수 있음. 조기 공급 금지, R3 entered 기존 확인 유지. 초기 prefill/첫 직접 callback, stop/error, guard 재예약 및 tail wait는 estimator 학습 제외. EWMA는 timer signal 표본만, 실제 early signal은 excess0. CPU 사용 증가 가능성 포함 평가. 전원/우선순위/타이머 해상도/ownership 및 PCM/IPC 변경 없음.

제품 변경 NativeDriver.cpp의 예약 loop, stats export(SdA04WakeStats) 및 AdaptiveWake.h 추가. 기존 SdA04R3Stats ABI/값 정의 변경 없음. 측정기 MeasureHost.cpp의 새 export read 후 WakeStats.txt(17 카운터/상한 및 QPF), 기존 P0/P1/P2와 QPC/CPU/PCM 측정 유지. steady P1 rate/ratio 추가, 콘솔 PCM_EXACT_NORMAL_TERMINAL 및 realtime=REVIEW_REQUIRED로 생성분 무손실과 최종 실시간 합격 분리. 기존 consumer 소스 byte 동일. CMake test target 추가. 총 기존3 수정/신규2, private source diff 및 정확한 hash는 runner/현장 증거에 포함, GitHub에는 기록만 공개. S=H schema2/control3, WASAPI 기존 계약 보존.

## 자체검수 및 실행
GCC C++20 O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 O1 동일 경고 + ASan/UBSan 모두 실제 후보 SDK 비의존 테스트 exit0: EWMA 초기값/clipping/hysteresis/학습제외/reset, 8rate×5H=40 synthetic deadline cases (160000회), no early entry 및 R3 안전 기한/회수 조건. 기존 R3ScheduleTest 40 synthetic schedules 및 DirectSupplyTest 80조합/5555000f/8080 record 두 toolchain PASS. 실제 Windows timer wake 개선/CPU/성능/빌드 및 PowerShell parser 미확인. 가설이지 채택 아님.

Run_ASIO_A04_SH_Adaptive30.ps1: 기존 15소스/3바이너리/SDK2헤더 identity 확인, 별도 경로 5개 변경/신규 파일 및 diff 해시 확인, 제품/측정기/3 unit target 단일 build, 등록 한 번, 48k PCM32LE stereo 32/64/128/256 H=S 각30초(120초). 성능 실패 기록 후 안전 종료 조건에서 계속, 추가 후보/부하/장기/rate 시험 없음. 실제 PCM/정상 terminal exit와 최종 P01 시간축 판정 분리. WakeStats 누락 기록, 기존 DLL 전후 해시 확인, 기존 child job/stop/cleanup/실패 자료 보존 및 native 7z -v400m full/review/manifest. 별도 재생 조작 없음. Windows 실행 전 실제 DLL 신원 미확정. 통합 결과 후 기존 direct 4조건 비교 및 64 후속 참고 별도 구분하여 검증 요청. A05 보류.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_SH_Adaptive30.ps1 |917ed1b14f9c3e6af028827404d4eb3192cfa2e5ccc8941c5c72e833a49602ad|
| CandidateDiff.txt |d44da2e62af00be97b5069a16c288de48477dfa922e8151073c3c26353d8c076|
| AdaptiveWake.h |1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e|
| AdaptiveWakeTest.cpp |0a02218d3e506247c512b0e74636524805f416895430fc6f96007b5b9f9f2332|
| NativeDriver.cpp |f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a|
| measure/MeasureHost.cpp |c7553945caa28a1ab4ded9a0cf3fae2e737de8fb26cfb85caa7b5ee0048c6f61|
| CMakeLists.txt |f4c3aeab42b4da7e1d3061298e8374582ac9a5410274c7e9b5395addea961e2c|
| Unchanged R3Schedule.h |a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b|
| Unchanged measure/MeasureConsumer.cpp |b98592d812e0bab16ca1cd380ca4ad482702b7553d712262d5ae5fa7e22c648b|
| Preserved direct C03 DLL (field identity) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
