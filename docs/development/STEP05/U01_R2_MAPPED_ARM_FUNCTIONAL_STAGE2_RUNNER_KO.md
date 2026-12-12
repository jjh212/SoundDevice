# STEP05·06·07 — 승인된 기능 복구 및 기존 서명 후보 2차 실행기 구현
[English](U01_R2_MAPPED_ARM_FUNCTIONAL_STAGE2_RUNNER.md)

2026-12-12 KST. [설계자 승인](U01_R2_FUNCTIONAL_RECOVERY_DESIGN_APPROVAL_KO.md) @ d321c47b0b81643f7a15942d1646e2a005b77305. 기존 일괄 권한 유지. [실행기](Run_R2_MappedArmFunctionalStage2.ps1)는 종전 80276790의 2차 시험 본문을 재사용한다. 후보 e2a0cb67 및 기존 서명 ZIP/44개 source map, 기존 시험기 및 승인 rollback 패키지/증거 hash를 고정한다. 기존 staging된 oem104.inf를 재검증하고 다시 staging하지 않는다. 빌드, 서명, 인증서/신뢰 변경, STEP03/08 또는 제품 변경 없음. 시험 1 생략, 3차 금지.

기본 출력 세 역할은 공개 IMMDeviceEnumerator 조회로 기록하고 Sound Device 자체는 동일 topology와 논리 ID로 비교하며 실제 GUID를 별도 기록한다. 시험 전 및 복구 후 앱 실제 별도 DAC 라우팅, 기본 포맷 및 독점 설정은 설계자의 Windows UI 관측을 기록한다(자동 독립 측정 아님). 후보 설치 직후 외부 DAC 라우팅 재확인. 기존 기능 복구 승인 범위에서 정확 rollback hash/바인딩/서비스/토폴로지·설정 대조 및 기존 시험기 3초 48k16 72f PCM 전수 일치/연속성/정상 종료를 복구 단계에 포함한다. 복구 확인 결과는 독립 검증 대기이며 역사 GUID 복원 주장이 아니다. 필수 증거 미확인 시 HOLD. 기존 60분/12GiB/격리/권한/일회용 marker 유지. 비공개 설정 API/레지스트리 쓰기/강제 제거 금지.

기존 A4 각180초 및 B39/C01/controls 본문·성능 한도 유지. ValidBits 매개변수를 덮는 Ultra 유효성 불리언을 별도 이름으로 수정했다. 원래 실패 결과 불변. 실제 Windows parser·COM 조회·설치·실측은 미수행이며 현재 연결에서 Windows 실행은 불가하다. 첫 현장 명령은 parser 및 고정 hash 검사를 포함한다. 실측 결과/복구 증거 일괄 제출 전 독립 PASS 또는 완료 주장 금지.
