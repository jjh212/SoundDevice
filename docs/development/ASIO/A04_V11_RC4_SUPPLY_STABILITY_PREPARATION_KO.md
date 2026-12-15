# ASIO v1.1.0-rc.4 — 문제 4조건 공급 안정성 후보 구현 및 단일 실측 준비
[English](A04_V11_RC4_SUPPLY_STABILITY_PREPARATION.md) · [지시](A04_V11_RC4_SUPPLY_STABILITY_DIRECTIVE_KO.md) · [rc.3 결과](A04_V11_RC3_44100_RECOVERY_RESULT_KO.md)

2026-12-16 KST · 구현자 · 지시 8442f1be1da1c63c9cb40cdb6aadbdf32bd3af33. 공급 안정성 P03 우선, P01 및 종료 부채 회복 보존. 기존 28조건 신규 실측 없음. Windows 빌드/실측 미실시.

## 구현 및 자체검수
실제 rc.3 실행기 SHA256 210f192f9a404dc8677abe63859feb458c21dd84e487de1077be191c77e24491 및 내장 원본 NativeDriver/MeasureHost/CMakeLists, AdaptiveWake, Rc3RepaymentPolicy 로컬 해시 확인. rc.3 Review SHA256 직접 일치, libarchive에서 실제 AllCandidateSourceHashes.txt 추출하여 새 실행기 입력 목록 21/21 전량 일치 확인. 3개 기존 파일 변경(NativeDriver.cpp, measure/MeasureHost.cpp, CMakeLists.txt), 신규 Rc4WakePolicy.h 및 Rc4WakePolicyTest.cpp. 나머지 18개 입력은 현장에서 복사 및 원본 SHA 확인. 실제 R3Schedule.h 전체 원문 로컬 미확보, 현장 rc.3 입력 해시로 고정하고 수정하지 않음. AdaptiveWake.h 및 Rc3RepaymentPolicy.h 로컬 동일 바이트 확인.
정확한 실제 negotiated pair: 44100/29 preventive(계획 이후 D=0 및 D>0 확대 cap 허용), 48000/32, 88200/59, 384000/256 debtOnly(D>0 확대, D=0 기존 cap 및 clamp), 192000/128 기존 rc.2 debtOnly 보존, 그 외 baseline. 기존 R3 plan 호출, 회수 상한(T/4는 44100/29만), 안전 floor, selected, PCM/ownership/transport, timer arm/tail 코드, EWMA/hysteresis/stop 취소 경로 유지. 기존 500us 이내 요청 lead/tail, 실제 경과시간은 OS 선점 가능. 초기 wake reset 보존; 4대상 종료 시 기존 cap 복귀, debt 값은 변경하지 않음. 기존 RecoveryStats debtPlans/expandedPlans/arms/samples는 D>0 집계 유지, target은 5개 확대 정책 쌍으로 범위 확장. 별도 SdA04Rc4StabilityStats 및 StabilityStats.txt: 정책 1 debtOnly/2 preventive, D=0/D>0(계획 후 debt)별 plans, expandedPlans, first arms, applied/peak lead ticks, samples/clips, 다음 실제 entry vs selected(초기 callback 제외), late sum/max. 기존 R3/Wake/Recovery/Repayment 및 P01~06 raw 기록 유지. 공통 코드 분기 및 집계 비용 발생 가능; 비대상 바이너리/타이밍 동일 주장 아님.
GCC C++20 O2 및 Clang UBSan O1, -DNDEBUG -Wall -Wextra -Wpedantic -Werror 실제 실행 PASS 각각 32 pairs / 4 changed/28 protected / 560000 동일 비대상 estimator 관측 / 32768 rate,H selector checks(8rate×1..4096), cap/clamp/reset/deadline 산술. 기존 RecoveryWakeTest 32조합 GCC 실제 실행 PASS. 내장 5파일 base64/hash/로컬 바이트 일치. Windows PowerShell parser 및 MSVC/native runtime 미실행, 기존 실제 R3/계약/AdaptiveWake/RecoveryWake/Rc3Repayment 및 Rc4WakePolicyTest는 현장 빌드·실행. 현장 성능 개선은 아직 가설.

## 단일 실행
Run_ASIO_A04_V11_RC4_SupplyStability30.ps1 첨부로 비공개 전달, GitHub 미게시. rc.3 현장 ASIO_A04_V11_RC3_44100_RECOVERY30_20261216-000110_d5c1f813 실제 21개 입력 및 DLL/host/consumer/SDK 해시 확인, 별도 경로 복사, 소스 diff 및 신규 해시 기록, rc.1/rc.2/rc.3/Golden DLL 보호. 동일 후보 한 번 빌드·임시 등록, 44100/29→48000/32→88200/59→384000/256 각30초 PCM32LE stereo 순차, 순수120초. 안전 복구 가능한 실패 기록 후 계속, 실제 미복구시 중단, 자동 반복 없음. 기존 측정기 판정식 유지, 새 진단 존재/대상·회수 cap 확인, PCM/terminal과 실시간 P01 별도 판정. 기존 복구 및 native 7z -t7z -v400m Full/Review SHA256. 2GiB 여유 공간은 빌드/PCM/압축 확보를 위한 구현자 운영 기준이며 성능 gate 아님. 외부 부하/다른 28조건/수동 타이밍/추가 후보 없음. 실측 이후 P03, peak debt, P02~06 및 P01을 비교하여 조건별 채택 권고. 자동 Golden 승격 없음.
| Artifact | SHA256 |
|---|---|
| Runner | fc6f755ebba5740ae14f503c3b12cad41990a45a7fbd4eb08d4abe2216c27c4b |
| NativeDriver.cpp | 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22 |
| measure/MeasureHost.cpp | c1ac74afc3a251eeae7c3e8f032eef3176194069314478abb33128537ed142ff |
| CMakeLists.txt | 478d939d21ca95a590dcaa465337615e05cd3cacd7f1b1d22587a1661ec4d73a |
| Rc4WakePolicy.h | 8a3c8bf80326890463147ba98f5e850942fca0554b539e53b950b251f5b3d945 |
| Rc4WakePolicyTest.cpp | a74728a45a5b2c2b3c7f83699c2d43704fd844b6909bd74e64f2eae81ca56999 |
| R3Schedule.h unchanged (field input) | 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb |
| Rc3RepaymentPolicy.h unchanged | c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 |
| AdaptiveWake.h unchanged | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
