# STEP04 — 실제 컴파일 결함 수정 지시
[English](BUILD_FIX.md) | 한국어

2026-12-10. 제품 519c78c05c3fd7150df8f7b303c9487e4e9e4275. 현장 실행 195236_19ffd2e3. ZIP SHA256 A5D96005538FD8F7BDB7BC5C2BDF46D539A93BCAEC9F20AC1B277605F4405BAF, 내부 manifest 15/15 일치. SOURCE_RESTORED=43, SOURCE_VERIFIED=44/44, SourceBlobs.csv 44개. D-STEP04-04 해당 현장 소스 복원 성공; 원래 추출 결함 재사용 가능한 절차 수정은 별도 유지. SYNTHETIC_BUILD exit 1, MSBuild 6.72초, 경고 30 오류 8. UpdateAttempted=false, Recovery=NOT_NEEDED. 설치·측정 미진입.

## 목적함수
실제 Release x64 최소 시험 빌드의 확인된 컴파일 결함만 해소. 기존 제품 기능·공개 ABI·PCM 비교 및 명칭 보존.

- D-STEP04-05: SamplesCommon VC 14.51.36231 vcruntime.h/stdint.h와 WDK 10.0.28000.0 km/crt/crtdefs.h 충돌. C4083/C4005 및 C2220 6건. 신규 PcmContract.h의 stdint.h 포함 경로 등 실제 원인 확인 및 커널/사용자 헤더 호환 수정. 전역 /WX 해제, 경고 무시, SDK/VC 설치 파일 수정 금지.
- D-STEP04-06: StreamEngine.cpp 717/720 C2065 KSDATAFORMAT_SUBTYPE_IEEE_FLOAT / WAVE_FORMAT_IEEE_FLOAT 미선언. 올바른 WDK 선언/포맷 식별 방법 적용. FLOAT 기능 삭제, PCM 강제 고정, ABI 변경 금지.

기존 성공 E02 환경 활용. 수정된 소스와 스크립트 SHA 고정, 변경 범위와 자체검수 제출. 이미 다운로드한 소스/중간 산출물은 신원 검증 하에 재사용 가능한 범위에서 활용. 실제 빌드/설치/실행은 설계자 및 검증자가 담당하므로 구현자는 임의 현장 실행 금지. 다음 단계 및 기존 HOLD 유지. 검증자 제품 소스 수정 0건.
