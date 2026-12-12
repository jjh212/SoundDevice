# STEP05·06·07 — 기존 복구 증거의 엔드포인트 변경 경계 추출
[English](U01_R2_ENDPOINT_BOUNDARY_EXTRACTION.md)

2026-12-12 KST. 기존 [일괄 수행 지시](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md) 및 [최신 복구 검사](U01_R2_MAPPED_ARM_RECOVERY_INSPECTION_RESULT_KO.md)에 따른 작업이다. 제품 기준 1cc792f2, 후보 e2a0cb67, 현장 설치 HOLD 유지.

기존 실패 runner 8027679058725e0f7f40a2f04109562b6a4726e2의 Probe 호출 순서를 직접 대조했다. BeforeEndpoint → AfterStagingEndpoint → DiagnosticEndpoint → RestoredEndpoint. 각 JSON은 기존 시험기로 확인한 endpoint ID를 기록한다. staging-only 전후 비교, 후보 devcon update 이후, rollback update 이후의 관측 경계를 분리할 수 있다. 현재 Git에 원본 JSON 전체가 없으며 현재 대화에서 원본 archive 접근도 확보되지 않았다.

[Export_R2_ArchivedEndpointBoundary.ps1](Export_R2_ArchivedEndpointBoundary.ps1)은 기존 Windows 결과 폴더의 고정 manifest SHA256과 네 파일의 길이/SHA256을 확인하고 ID 변화 및 최초 관측 구간, manifest 내 SetupAPI 항목을 출력한다. 신규 계측기나 현장 재시험이 아니며 live endpoint/레지스트리/장치/드라이버/설정/신뢰를 접근하거나 변경하지 않는다. 관리자 권한 불필요. 실제 Windows 실행 및 결과 수신은 아직 미수행. 관측 구간은 직접 인과나 원래 라우팅 복구 입증이 아니다. 원자료가 누락되면 중단한다. 기존 정확한 GUID gate와 제품/서명 패키지 불변. 시험 2 FAIL, 복구 HOLD, 시험 3 및 STEP08 금지 유지.

기존 원자료의 추가 검토 준비 기록이며 독립 검증 승인 요청이 아니다.
