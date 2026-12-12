# STEP05·06·07 — 기능 복구 실행기 독립 검토 및 2차 저부하 계속 진행
[English](U01_R2_MAPPED_ARM_FUNCTIONAL_STAGE2_INDEPENDENT_REVIEW.md)

2026-12-12 KST. [제출](U01_R2_MAPPED_ARM_FUNCTIONAL_STAGE2_RUNNER_KO.md) @ cc684c08d5dd241edd74b51d641d3f06411d19d2. [설계자 승인 기록](U01_R2_FUNCTIONAL_RECOVERY_DESIGN_APPROVAL_KO.md) @ d321c47b0b81643f7a15942d1646e2a005b77305를 적용한다. 기존 일괄 수행 권한 및 성능 기준 유지. 소스 검토 적합; Windows 실행·복구·성능 독립 판정 대기.

## 직접 검토
기존 caa786fc 대비 실행기 1개, 한영 문서 4개만 추가. Run_R2_MappedArmFunctionalStage2.ps1 blob f1a0b50efaefe4dd4eaf04ce2dd4eb4cb7f16a61. 종전 80276790 Run_U01_R2_Stability_Stage2.ps1과 정상 시험 함수부터 수집 종료까지 266행을 대조: Ultra 유효성 불리언 이름 변경 4행 외 동일. ValidBits 매개변수 보존, A4 각180초/B39/C01 두 회/controls 세 회 및 180초 보완 상한, 기존 성능 목표 유지. 실행 종료 0은 수집 완료이며 독립 PASS 아님.
실행기는 고정 e2a0cb67 후보 ZIP/SYS/INF/CAT/source map, FF7E… 시험기, 승인 rollback 해시/DriverStore/oem104.inf 및 기존 signer/60분/12GiB/일회용 marker를 확인한다. 공개 Core Audio 조회로 세 기본 역할을 기록하고 Sound Device topology 일치를 논리 ID로 비교한다. 관련 앱 실제 물리 DAC 라우팅 및 기본 포맷/독점 상태는 운영자 관측이며 자동 독립 계측 아님. 복구 후 동일 adapter, 승인 rollback, 설정 대조 및 정상 PCM 확인을 수행한다. 기존 STEP04 시험기 소스 f3dcf2e1의 인자·Context·Results·Boundary·TerminalStatus 출력 형식을 확인했다. 정확한 기존 EXE 해시 0E39…는 현장 preflight에서 검사한다. 역사 GUID 및 이전 FAIL/HOLD 기록 불변. 비공개 policy API/registry write/강제 제거 없음. 이번 검토에서 실제 Windows parser/COM/설치·실행, 바이너리 직접 재해시, 실제 출력 및 복구 검증은 수행하지 않았다.

## 계속 수행 지시
기존 [일괄 수행 권한](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)에 따라 구현자와 설계자가 고정 실행기의 parser/해시 검사 및 모든 사전 안전조건 충족 후 2차 저부하 실측과 기능 복구를 일괄 수행한다. 추가 승인 분절, 재빌드, 재서명, 별도 복구 전용 설치 금지. 실제 앱 라우팅/포맷/독점 설정을 확인할 수 없으면 추정 입력하지 않고 안전 중단/복구 및 HOLD. 시험 1 생략, 2차 결과/원자료/복구 기록/해시 한영 일괄 제출. 과거 2차 FAIL 및 복구 HOLD 보존; 새 시험의 성능과 복구는 독립 검증 전 미승인. 모든 필수 기준 충족과 검증자 명시 승인 후 동일 바이너리로만 3차; STEP08 대기.
