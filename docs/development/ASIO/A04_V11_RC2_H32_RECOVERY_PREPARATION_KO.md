# ASIO v1.1.0-rc.2 — H32 실패 2조건 회복 후보 구현 및 단일 실측 준비
[English](A04_V11_RC2_H32_RECOVERY_PREPARATION.md) · [지시](A04_V11_RC2_H32_RECOVERY_DIRECTIVE_KO.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-15 KST · 구현자 · 지시 47d94dbfb6cb0c5b80694a9f5aeb25c6eecbe7e3. rc.1 실제 실패 44100/29 및 192000/128만 대상. rc.1의 나머지 30조건과 ASIO v1.0.0 Golden 보존. 실측/채택 미실시.

## 구현
rc.1 실제 실행기 내장 NativeDriver.cpp, MeasureHost.cpp, CMakeLists.txt 및 기존 AdaptiveWake.h의 바이트를 현장 rc.1 source manifest와 SHA256 직접 대조. R3Schedule.h는 현장 입력 해시 유지. NativeDriver::run에서 negotiated (rate,H) 정확한 두 쌍만 분기, 기존 schedule.plan 직후 실제 debt>0이면 EWMA 및 lead cap을 min(T,500us)로, debt=0이면 min(T/2,500us)로 복귀(estimate/lead 즉시 clamp). T=floor(H*QPF/Fs). QPF 10MHz에서 44100/29 base3287→5000ticks, 192000/128 base3333→5000ticks. 기존 EWMA, 활성/비활성, 최초 arm 학습/guard 제외, stop/fault, selected 기한, 실제 완료 ceil(T/2), R3 T/8 회수 및 debt/extension 구분, rational nominal, PCM/transport/ABI/supply/adapter/negotiation 유지. 기존 tail wait 경로만 사용, 요청 잔여 <=lead<=500us, OS 선점으로 실제 경과시간 초과 가능. non-target은 기존 estimator 메서드 그대로, 공통 루프에 분기 확인 추가되므로 DLL 바이너리 또는 실행 타이밍 동일성 주장 아님. 새 독립 진단 export SdA04RecoveryStats 및 MeasureHost 기록, 기존 Stats ABI 그대로. debtPlans/expandedPlans, 실제 첫 arm 적용 lead/clip, 실제 회수 발생 및 회수량 T/8 도달 횟수(상한이 원인이라는 증명 아님), entry-selected 지연, 회수/잔여 및 added=final+repaid 회계 기록. hot-path 파일 기록 없음. 변경 4개 기존 파일 및 신규 RecoveryWakeTest.cpp, 다른 rc.1 입력 14개는 동일 해시 확인 계획.

## 자체검수
GCC C++20 O2 및 Clang O1 UBSan -Wall -Wextra -Wpedantic -Werror Release: 32 negotiated pairs에서 대상 정확히 2개, cap/lead clamp, reset, bounded arm/tail 산술 PASS. 별도 로컬 rc.1 AdaptiveWake 원본과 비대상 30쌍 각 20000회 동일 관측 스트림 비교, 17개 stats 전량 600000/600000 일치. ASan 실행은 환경 shadow-memory 할당 제한으로 불가; ASan PASS 주장 없음. 기존 R3ScheduleTest/AdaptiveWakeTest/RateAdaptiveContractTest 및 신규 RecoveryWakeTest는 Windows 실행기에서 빌드·실행. Windows PowerShell parser/MSVC/실측 미실시. 공급률 또는 회수 개선은 아직 가설이며 실제 현장 증거로 판정.

## 실행
Run_ASIO_A04_V11_RC2_H32_Recovery30.ps1 첨부 전달, 비공개 소스 내장으로 공개 GitHub 미게시. rc.1 현장 디렉터리 ASIO_A04_V11_RC1_MATRIX30_20261215-230039_5cc99edf의 18개 source 및 DLL/host/consumer 해시 확인, 원본과 다른 새 경로로 복사·수정, SDK 기존 해시 확인, 원본 Golden DLL 전후 확인. 실제 rc.1 원본 보호 확인, private diff 및 전 파일 해시 기록. 한 번 빌드/임시 등록, 독립 fresh host 44100/29 및 192000/128 각30초 순차, 안전한 성능 실패는 기록하고 계속, 미복구시 중단. 추가 부하·수동 조작·다른 조건 실측·자동 반복 없음. 기존 P01~06 원자료 및 RecoveryStats.txt 수집. 기존 PCM/terminal PASS와 realtime 판정을 구분, 회복 판정은 제출 증거로 수행. native 7z -t7z -v400m Full/Review 및 SHA256, 정상 등록 정리. 최소 여유 공간 1GiB. 필드 명령은 실행기 hash 및 PowerShell parser 검사 포함. 성공 30조건을 새 DLL 실측으로 합산 표기하지 않음.
| Artifact | SHA256 |
|---|---|
| Runner | 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 |
| AdaptiveWake.h | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
| NativeDriver.cpp | c19e0e26f261c1ea02c041deebbad25858a1a0bc5fe83d8a1c3951f5f4793f5e |
| measure/MeasureHost.cpp | 3a228a85d862268713aa05aac83438bd98388d16872683f4c5f8a6540ddfd3af |
| RecoveryWakeTest.cpp | 9cf1f8ed023e79054666f72cd065da7f6859a28850b5155c08f7109e849a7839 |
| CMakeLists.txt | ce201b0b83eb807b7470dc671d3c8c67e83664097fa33645d7228671ba2ac6e6 |
| Unchanged R3Schedule.h | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
