# ASIO v1.1.0-rc.6 — 두 조건 예방적 400us 상한 구현 및 단일 실측 준비
[English](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_PREPARATION.md) · [지시](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [rc.5 결과](A04_V11_RC5_PREVENTIVE_WAKE_RESULT_KO.md)

2026-12-16 KST · 구현자 · 지시 b092524db3a25c7dc5dff616acef291e85a1ae5b. 48000/32 및 88200/59 예방적 상한만 500→400us, P01 및 P03 우선. Windows 빌드/실측 미실시. 기존 30조건 정책 및 이전 후보 보존, 기존 승인된 채택 기준과 신규 후보의 실측 여부 구분.

## 실제 구현
rc.5 실행기 SHA256 1ea8f0833bd86c1a215814c60ba063f46dfd5d4438c3a9a49b60d19599e38c7d, Review SHA256 fe4be4e5b1659199165f352bc9f5c88d33c36530d0c063a3b4b9a5c67ac7386b 직접 확인. 기존 추출된 AllCandidateSourceHashes.txt 23개 입력과 실행기 입력 일치, 실제 내장 원본 7개 직접 재해시 일치. 변경 4파일: AdaptiveWake.h에 expandedCeiling 선택 인자 추가(기본값 기존 동작), Rc4WakePolicy.h 정확한 두 대상 및 min(T,QPF/2500) 계산, NativeDriver.cpp 실행 시작 시 ceiling 계산 후 기존 selectRecoveryCap에 전달/기존 진단 expandedCap 값 정합, Rc4WakePolicyTest.cpp 검수 갱신. 비변경19 입력 보호. init 및 stop 시 기존 base cap 유지, 확대 시에만 추가 ceiling 적용. EWMA/clip/estimate/lead 기존 알고리즘, selected/실제 완료/안전 floor/타이머 arm 및 tail/PCM/transport/ABI/정상 종료 경로 유지. T/8 회수(833/836 ticks @10MHz), base3333/3344ticks, expanded4000ticks, 실제 lead는 추정기 결정. 기존 44100/29 preventive500us+T/4, 384000/256 및 192000/128 debtOnly500us+T/8, 나머지27 baseline. R3Schedule.h 전체 원문 로컬 미확보, 현장 입력 해시 고정 및 불변 복사. Rc3RepaymentPolicy.h 및 MeasureHost/CMakeLists 불변. 공통 cap 인자 추가에 따른 실제 타이밍 동일성 주장 없음.
## 실제 자체검수
GCC C++20 O2 및 Clang C++20 UBSan O1 각각 -Wall -Wextra -Wpedantic -Werror, -DNDEBUG 정책 테스트 실행 PASS: 32pairs, 정확히2변경/30보호, 600000 비대상 Stats 일치, 32768 selector 검사 및 4 QPF(1MHz/3579545/10MHz/24MHz) 131072 cap 검사, 즉시 estimate/lead clamp, clipping, reset, deadline/tail 산술. 별도 로컬 원본 rc.5 AdaptiveWake와 네임스페이스만 분리한 독립 비교 GCC/Clang UBSan 각각 600000 full-stat 관측 일치(guard/tail 포함). 기존 RecoveryWakeTest32 GCC PASS. 4개 내장 파일 해시 및 바이트 대조 완료. PowerShell parser, MSVC 빌드 및 실제 런타임 미검증; 기존 6개 기능검사는 현장 수행.
## 단일 실행
Run_ASIO_A04_V11_RC6_BoundedPreventiveWake30.ps1 비공개 첨부, GitHub 미게시. rc.5 실제 ASIO_A04_V11_RC5_PREVENTIVE_WAKE30_20261216-002926_b8c2baf3 23입력 및 DLL/host/consumer/SDK 확인, 별도 경로 복사, 변경분/해시, 19개 보호 및 rc.1~5/Golden DLL 전후 확인. 같은 후보 DLL 한 번 빌드/임시 등록, 48000/32→88200/59 각각30초 PCM32LE stereo, 총60초. 기존 측정기 및 진단을 재사용하고 실제 expanded/base cap 및 최대 lead와 T/8 cap을 runner에서 기능 검수. 성능 판정식 변경 없음, 실제 P01 및 P02~06 비교는 현장 원자료 판정. 기존 2GiB 운영 여유 유지. 안전 복구 가능한 실패 후 다음 조건 진행, 기존 복구 및 native7z -t7z -v400m Full/Review SHA256. 외부 부하/수동 타이밍/기존30조건 재실측/자동 반복/추가 후보/자동 채택 없음. 400us 절충 효과는 아직 가설.
| Artifact | SHA256 |
|---|---|
| Runner | 4ef8e87b64bac1edd9d1cedc79a33c910b1227cfdfbb97e51f0effe7e7c94f0c |
| AdaptiveWake.h | 663af17541bece0ab2abb486f185f4209f1e563690d25fe293a14979dc6d84fc |
| NativeDriver.cpp | d106a0dddf0a10ed1d64a7f9c29f8cd0ed4a78f5607f0f4db149466e53cc77ea |
| Rc4WakePolicy.h | 72f2a6fc28cf8ca3169effdc8c84fc16800d5a64eabbef586e5f0e16685f30cc |
| Rc4WakePolicyTest.cpp | 36e422ffaf12581b8a69d6cee6459431511d3a9eeb065c94dde97ab66b9f25a4 |
| R3Schedule.h unchanged (field input) | 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb |
| Rc3RepaymentPolicy.h unchanged | c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 |
