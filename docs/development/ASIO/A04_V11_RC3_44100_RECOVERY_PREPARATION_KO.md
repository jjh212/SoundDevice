# ASIO v1.1.0-rc.3 — 44.1kHz 29f 단독 T/4 회수 후보 및 실측 준비
[English](A04_V11_RC3_44100_RECOVERY_PREPARATION.md) · [지시](A04_V11_RC3_44100_RECOVERY_DIRECTIVE_KO.md) · [rc.2 결과](A04_V11_RC2_H32_RECOVERY_RESULT_KO.md)

2026-12-15 KST · 구현자 · 지시 46ea9246b843401eb07fe4981054535b26e4845c. 대상 44100/29 한 조건. 기존 31조건 및 Golden 보호. Windows 빌드 및 실측 미실시.

## 구현 및 제한
rc.2 실행기 SHA256 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 및 로컬 NativeDriver/AdaptiveWake/MeasureHost/CMakeLists 실제 해시를 현장 manifest와 대조했다. 새 helper quarterTarget(rate,H) 정확히 44100/29, cap=floor(T/4) 대상, 비대상 floor(T/8). 기존 실제 R3 원본 헤더는 현장에만 있으며 로컬 원문 미확보. 따라서 별도 경로에 원본 SHA256 확인 후 유일한 plan 및 T/8·debt·안전 여유의 세 피연산자 min 회수식이 확인된 경우에만 변환한다. 기존 비대상 식을 그대로 보존하고 대상만 min(T/4,debt,slack), 원래 회수 위치/overdue/extension/selected/안전 floor/정상 시간축/PCM 계약 변경 없음. 예상 소스 형식 불일치 시 원문을 private evidence로 보존하고 빌드·등록 전 종료한다. 실제 R3 패치 결과 hash/diff는 현장 생성이며 아직 검증되지 않았다. 192k/128의 rc.2 adaptive 정책과 T/8 보존; AdaptiveWake.h 전체 바이트 동일. 기존 Stats 레이아웃 보존, 신규 private SdA04Rc3RepaymentStats 및 RepaymentStats.txt에서 실제 적용 cap, cap 초과 회수 가능량, 이전 T/8 초과 실제 회수량 기록. 기존 repaymentAtCap 의미는 실제 적용 cap 도달 횟수. 다른 기존 측정 식/판정 unchanged. 공통 분기 비용이 생기므로 비대상 바이너리/실측 타이밍 동일성 주장하지 않는다.

## 로컬 자체검수
GCC C++20 O2, Clang C++20 UBSan, -Wall -Wextra -Wpedantic -Werror: helper 32 negotiated pairs / 정확히 1 target / 49 debt-slack 조합 PASS. 기존 RecoveryWakeTest 32조합 GCC PASS. 내장 5파일 SHA256 전량 대조. 실제 R3 헤더와 연결되는 schedule 단위검사(32조합, default/explicit T/8, overdue, 안전 간격, T/4 실회수/회계)는 Windows 실행기에서 기존 R3ScheduleTest, RateAdaptiveContractTest, AdaptiveWakeTest, RecoveryWakeTest와 함께 빌드·실행; 로컬 실제 R3 통과 또는 PowerShell parser 통과 주장 없음. 원본 헤더 형식에 따라 필드 변환 실패 가능.

## 단일 실행
Run_ASIO_A04_V11_RC3_44100_Recovery30.ps1 첨부 전달, 비공개 코드 내장으로 GitHub 미게시. rc.2 현장 경로 ASIO_A04_V11_RC2_H32_RECOVERY30_20261215-234347_1ddb32e5, 실제 source19개/rc.2 DLL/host/consumer/SDK 신원 확인 및 복사. 기존 rc.1/Golden DLL 해시 전후 확인. 별도 후보 1회 빌드/임시 등록, 44100/29 PCM32LE stereo 30초 한 번, 기존 시험기 원자료 및 R3/Recovery/Wake/Repayment 진단, 정상 복구, native 7z -t7z -v400m Full/Review SHA256. 변경 예정 기존 4파일(R3Schedule.h/NativeDriver.cpp/MeasureHost.cpp/CMakeLists.txt) 및 신규 2파일; 기존 15개 입력 불변 확인. 원본 소스/diff는 비공개. 외부 부하/추가 조건/자동 재시험 없음. PCM/terminal과 정상 시간축 P01 구분, 최종 판정은 실측 후.
| Artifact | SHA256 |
|---|---|
| Runner | 210f192f9a404dc8677abe63859feb458c21dd84e487de1077be191c77e24491 |
| NativeDriver.cpp | e8fdd442fc52d8a1dfc627b4441d8aad6b0546f4ebee2e57c24af42a15f96b7b |
| measure/MeasureHost.cpp | a20f97350a14024d588201000195af83cfa00e6e4bb949756fa207323e77e0a9 |
| CMakeLists.txt | 8c5256068d52ca9ea60ba40739f012b2af6e4f5b22b222f0b672985138984d2f |
| Rc3RepaymentPolicy.h | c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 |
| Rc3RepaymentTest.cpp | 93bb613a11445c6fe364b864b69bfb13f661f1ab66485f9da731e80ff110f368 |
| Unchanged AdaptiveWake.h | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
| Original R3Schedule.h (field input) | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
