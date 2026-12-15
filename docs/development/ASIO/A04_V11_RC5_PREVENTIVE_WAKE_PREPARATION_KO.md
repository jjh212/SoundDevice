# ASIO v1.1.0-rc.5 — 두 조건 예방적 선행 예약 구현 및 단일 실측 준비
[English](A04_V11_RC5_PREVENTIVE_WAKE_PREPARATION.md) · [지시](A04_V11_RC5_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [rc.4 결과](A04_V11_RC4_SUPPLY_STABILITY_RESULT_KO.md)

2026-12-16 KST · 구현자 · 지시 3c70f7cbc11c343d1ef2b39cf4713add389f3ec8. 48000/32, 88200/59만 debtOnly→preventive. P01 및 공급 안정성 우선. rc.4 채택 승인 44100/29·384000/256, rc.2 192000/128, 그 외 27조건 보존. 기존 30조건 신규 실측 없음. Windows 빌드/실측 미실시.

## 구현 및 실제 검수
rc.4 실행기 SHA256 fc6f755ebba5740ae14f503c3b12cad41990a45a7fbd4eb08d4abe2216c27c4b 및 Review SHA256 74cfd29c26ef25f05836f734340484db7db148115499e413944dced2c522f7a5 직접 대조. 이전 추출된 실제 AllCandidateSourceHashes.txt 23개 입력을 실행기 목록과 전량 일치 확인, 로컬 실제 7개 원본(NativeDriver/MeasureHost/CMakeLists/AdaptiveWake/Rc3RepaymentPolicy/Rc4WakePolicy/Rc4WakePolicyTest) 해시 일치. 제품 변경은 Rc4WakePolicy.h policy의 한 줄, 두 정확한 rate,H를 preventive 분기에 추가. target/expand/Stats 및 NativeDriver/MeasureHost/CMakeLists 불변. 기존 진단과 실행 경로 그대로. 신규 파일 없음, 변경 2개(정책 및 기존 정책 테스트), 21개 보호 입력. 실제 R3Schedule.h 전체 원문 미확보, 현장 해시 고정 복사 및 불변 확인 예정. T/8 유지(10MHz QPF에서 833/836ticks), base3333/3344→expanded5000ticks 허용. 실제 lead는 기존 EWMA/hysteresis에 의존, 고정 lead 아님. 기존 selected/안전 floor/회수/PCM 및 timer/callback 경로 변경 없음.
GCC C++20 O2 및 Clang C++20 O2 UBSan, -DNDEBUG -Wall -Wextra -Wpedantic -Werror 실제 실행 각각 PASS: 32쌍, 2변경/30보호, 30쌍×20000 동일 관측(600000, 전체 AdaptiveWake Stats 비교), 32768 선택자 조합, cap/clamp/reset/deadline 산술. rc.4 실제 정책과 expand 조건을 독립 테스트 참조로 보존, 두 대상의 D=0 확대 및 비대상·D>0 선택 동등성 검사. 내장 2파일 해시/바이트 일치. 비대상 런타임 타이밍 동일성 주장 없음. Windows PowerShell parser 및 MSVC/실측 미실시; 기존 6개 기능검사는 현장 실행.
## 단일 실행
Run_ASIO_A04_V11_RC5_PreventiveWake30.ps1 비공개 첨부 전달, GitHub 미게시. rc.4 실제 경로 ASIO_A04_V11_RC4_SUPPLY_STABILITY30_20261216-001646_a843c489 23개 입력 및 DLL/host/consumer/SDK 확인, 별도 경로 복사 및 실제 diff/hash, 21개 보호, rc.1~4/Golden 보존. 동일 후보 DLL 한 번 빌드/임시 등록, 48000/32→88200/59 각30초 PCM32LE stereo, 총60초, 기존 측정기 그대로. runner 진단 policy2 확인과 회수 cap T/8 확인을 분리(예방적 확대와 T/4 회수 혼동 방지). 안전 복구 가능한 실패 기록 후 계속, 자동 반복 없음. 기존 정리 및 native 7z -t7z -v400m Full/Review SHA256. rc.4 기존 2GiB 운영 여유 조건 유지. 다른 30조건/외부 부하/수동 타이밍/추가 후보 없음. 실측 후 rc.1 성공 기준 및 rc.4 미채택 경과와 P01~06 비교, 자동 채택/승격 없음.
| Artifact | SHA256 |
|---|---|
| Runner | 1ea8f0833bd86c1a215814c60ba063f46dfd5d4438c3a9a49b60d19599e38c7d |
| Rc4WakePolicy.h | 2598c9097820e365d1a3907a422020816866617c202ecff0f0568f935bea3f09 |
| Rc4WakePolicyTest.cpp | 3700fc18d6640db22668bcebf417eb009e9a337439ba30f43e5d6d0d3ec32d1a |
| NativeDriver.cpp unchanged | 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22 |
| MeasureHost.cpp unchanged | c1ac74afc3a251eeae7c3e8f032eef3176194069314478abb33128537ed142ff |
| R3Schedule.h unchanged (field input) | 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb |
| AdaptiveWake.h unchanged | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
| Rc3RepaymentPolicy.h unchanged | c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 |
