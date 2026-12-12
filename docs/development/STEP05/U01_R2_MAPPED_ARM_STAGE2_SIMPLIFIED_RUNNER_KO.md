# STEP05·06·07 — 저부하 장치 설정 입력 절차 제거
[English](U01_R2_MAPPED_ARM_STAGE2_SIMPLIFIED_RUNNER.md)

2026-12-12 KST. 설계자 지시: YouTube는 취득 대상이 아니라 외부 저부하용이며 장치 설정 입력 절차를 생략한다. [이전 독립 검토](U01_R2_MAPPED_ARM_FUNCTIONAL_STAGE2_INDEPENDENT_REVIEW_KO.md) @ 2bf4c8783f971f4a0a9a2cd5728bab9905fab651. 후보 e2a0cb67 및 서명 패키지, 기존 rollback/시험기, 기존 45 normal/3 control, A4 각180초, 보완 최대180초, 성능 기준과 안전조건 불변. 기존 실행기 cc684c08의 정상 시험 함수부터 수집 종료까지 동일 확인.

브라우저명, 외부 DAC명, 포맷, 독점 허용 및 우선순위 직접 입력 삭제. 후보 설치 직후 외부 DAC명 재입력 삭제. YouTube와 웹서핑은 기존 설계자 선언 저부하로 기록하며 취득 PCM은 기존 합성 신호다. 기본 출력 세 역할과 Sound Device의 PKEY_AudioEngine_DeviceFormat(공개 property store, VT_BLOB, [Microsoft](https://learn.microsoft.com/en-us/windows/win32/coreaudio/pkey-audioengine-deviceformat))은 자동 조회·대조한다. 실제 독점 취득은 기존 시험기로 검증한다. 앱별 실제 라우팅 및 독점 우선순위 설정은 독립 확인되지 않았음을 명시하고 복구를 완전 PASS로 주장하지 않는다. 조회 실패/불일치 HOLD. 정책/registry write 없음. 유일한 입력은 원래 STEP04 시험기의 격리 요구에 따른 복구 PCM 3초 확인 직전 외부 음원 일시정지 후 Enter이며 장치 설정 입력은 아니다. 복구 확인 후 YouTube 재개 가능. 전체 기능 복구 합격은 독립 검증 대상.

고정 실행기 [Run_R2_MappedArmFunctionalStage2.ps1](Run_R2_MappedArmFunctionalStage2.ps1). 제품 변경/재빌드/재서명/신규 실측 없음. Windows parser 및 공개 COM 조회 현장 미검증. 기존 실행기가 설치 전 중단됐다는 것은 아직 직접 확인하지 않았으며 재실행 전 기존 프로세스 종료 및 일회용 marker/현재 신원 관문을 유지한다. 이전 시험 FAIL/HOLD 보존, 3차 금지. 중간 승인 요청 아님.
