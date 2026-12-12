# STEP05·06·07 — 복구 증거 변경 경계 확인 결과
[English](U01_R2_ENDPOINT_BOUNDARY_RESULT.md)

2026-12-12 KST. [추출 구현](U01_R2_ENDPOINT_BOUNDARY_EXTRACTION_KO.md) @ c1d476392a1fa136c85b9466f03d5108bd8a1f23. 설계자가 제출한 PowerShell 콘솔 전사를 [JSON](evidence/U01_R2_S2_20261212-030647/EndpointBoundaryConsoleTranscription.json)에 의미 보존 형태로 등록한다. 현장 원본 JSON을 이 세션에서 직접 재해시한 것은 아니다. 고정 blob 확인 및 PowerShell parser 검사를 거친 명령의 정상 JSON 출력으로 manifest와 네 파일의 길이/hash 일치가 보고됐다. 장치 변경 false. 기존 시험 2 FAIL 및 RECOVERY_HOLD 유지.

| 관측 | GUID | 원본 파일 SHA256 |
|---|---|---|
| BeforeEndpoint | `690a1ba6-c779-42bb-9a53-acd1e2563c37` | `158C8462A16BF80D0D386E44A67888F2C4154C4AD659807BCED834EF2C824827` |
| AfterStagingEndpoint | `690a1ba6-c779-42bb-9a53-acd1e2563c37` | `158C8462A16BF80D0D386E44A67888F2C4154C4AD659807BCED834EF2C824827` |
| DiagnosticEndpoint | `8a392678-623c-4a1e-9385-34bd0b427eb8` | `0B3131D3044085A6E3E574E641EE34BE423D97E9B574E333ADE4B7D977E35D20` |
| RestoredEndpoint | `372faa0a-b579-472d-9701-c0b90083d497` | `E5CDAB8A034A57A561F74E524C0FB52FD64F28B126D6B4485F1100F402CB9FF5` |

staging-only 전후 동일 ID 및 동일 파일 hash. 첫 관측 변경은 AfterStagingEndpoint→DiagnosticEndpoint(후보 update 이후), 두 번째는 DiagnosticEndpoint→RestoredEndpoint(복구 update 이후). 앞선 runner의 실제 Probe 순서와 일치한다. 복구 단계만의 문제 또는 staging이 원인이라는 설명은 관측과 맞지 않는다. 단, 정확한 내부 재생성 시점·원인, intermediate ID 변화, 원래 GUID 복원 가능 여부 및 실제 앱 라우팅은 미입증. SetupAPI 명칭에 해당하는 manifest 항목 0. 원자료 보존. 본 추출은 새 실험이 아니다.

## 안전 차단 및 다음 조치
기존 [최신 복구 검사](U01_R2_MAPPED_ARM_RECOVERY_INSPECTION_RESULT_KO.md)에서 원래 GUID 부재, 현 복구 GUID 활성, 기존 rollback SYS/INF/CAT 및 새 후보 서명 신원 확인을 보고했다. 현재 제품 후보 e2a0cb67 및 서명 산출물 불변. 설치 전 ID 보존과 원래 GUID 복구를 기존 엄격 gate로 유지한다. 원래 GUID 부재 상태에서 현재 GUID를 원본으로 재정의하지 않는다. 기존 장치/레지스트리 변경, 반복 설치, 재빌드·재서명 금지. 기존 증거로 정확 GUID를 복원할 안전한 절차는 아직 확립되지 않았다.

설계 변경 없이 가능한 소스 작업은 기존 일괄 수행 권한으로 계속 가능하다. 현장 실행의 차단을 해제하려면 기존 GUID 복원 안전 경로를 입증하거나 설계자가 명시적으로 별도 복구 계약을 승인해야 한다. 대안 검토 범위는 지원되는 정상 Windows/앱 설정으로 실제 출력 라우팅과 엔드포인트 기능/토폴로지, 원래 드라이버 신원 등을 복구·검증하는 방식이다. 변경된 GUID 자체는 반드시 기록하고 원래 ID와 동일하다고 주장하지 않는다. 현 단계에서 대안 승인·구현·실행 또는 gate 완화는 수행하지 않았다. 2차 FAIL, 복구 HOLD, 3차 및 STEP08 금지 유지.
