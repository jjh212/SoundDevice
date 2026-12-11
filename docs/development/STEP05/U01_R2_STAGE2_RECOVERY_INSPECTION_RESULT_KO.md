# STEP05·06·07 — 2차 사전 읽기 전용 복구 검사 결과
[English](U01_R2_STAGE2_RECOVERY_INSPECTION_RESULT.md) | 한국어

2026-12-12 02:46:29 KST. [계속 지시](U01_R2_SUPPLY_STABILITY_REFINEMENT_CANDIDATE_REVIEW_KO.md), [2차 필수 관문](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md), [신규 구현자 인수](U01_R2_STAGE2_CONTINUATION_INTAKE_KO.md) 유지. 사용자 현장 콘솔 전사본의 JSON을 직접 파싱함. 현장 파일 원본을 직접 재해시한 것은 아님. 새 PCM 실측, 설치, 빌드 없음.

## 실제 검사 결과
- 검사기 blob 6eeb480b37b873a18f30a9def9ff09bc84954500, 사용자 보고 SHA256 497DB6DA2424A7B7A7BBFF96079CDA7DEF800AD343E47B3B099CFE3542BCD7ED; 2차 초안 blob e724e4b3dddac8a7fba72b0e6e5985c22e40f7a1, 사용자 보고 SHA256 9D968CBDE56281243D9E3677788D12D5EED5E25368BE87DCE336BE978E9D91B7. 양쪽 Blob 검사 통과 및 Windows Parser 오류 0 보고. 최초 실행은 PowerShell execution policy 차단으로 검사 미실행, 이후 프로세스 한정 옵션으로 기존 검사기 실행 성공. 영구 실행 정책 변경 보고 없음.
- RecoveryInspection.json SHA256 보고값 8234C55EA4DE3119D1569E7DBCCEED6203EBA451267DA4FDE334ADF3815856C3. LowLoadStatusSHA256 15D6138388029B7ED82B4A1B5E7AE6814CCAD8B248D32F02E9B67C6C5761112F 일치. Error=null, DeviceOrTrustChanged=false.
- ROOT/MEDIA/0002, oem73.inf, Running, LiveEndpointVerified=true; 유일한 endpoint 확인 보고. 기존 SYS 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E 및 INF 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0 일치. 현재 파일·토폴로지 확인과 loaded-memory/기존 실제 앱 routing의 확인은 구별.
- RollbackPackageVerified=true: 기존 검사기의 신규 signer/60분 여유/trust, 파일 hash 및 /pa/catalog checks 통과 보고. 별도 kernel policy 검증/새 설치 및 복구 실행은 아님.
- 콘솔 StorePackages 43개 직접 집계, 정확한 신규 rollback 0개, 기존 INF와 동일 해시 1개. 기존 패키지의 DriverStore SYS/INF/CAT 모두 원본과 일치(CAT 9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325). 실패 후보 SYS 0EAB05CC5544E884120704E7FC6FC79975B0445FA3406A4BA06ED6D2CFF1A3E6도 store에 있으나 현재 설치 파일과 다름.
- SetupAPI_SelectedSections.txt 2 sections, SHA256 보고값 4148FCEE45D1F27BFEF677875FC7932A9F2F47860DDFB5771BD8C7D05EC8B5E7. 본문 미수령. 기존 검사기는 run 이름만 선택하므로 실제 rollback 선택 section 포함 여부 미확정.

## 다음 결정
기존 설치 파일 및 endpoint 확인 성공은 인정하되, 신규 서명 rollback 패키지의 실제 설치 선택 가능성과 안전한 복구 경로는 HOLD. 기존 동일 INF가 store에 존재하고 신규 rollback은 exact match 0이라는 사실만으로 SetupAPI 선택 이유를 확정하지 않는다. 이미 저장된 두 section을 읽어 실제 선택 및 package import 로그를 확인한다. 필요하면 해당 기존 로그의 실제 rollback section만 읽기 전용으로 확인한다. 신규 복구 설치/강제 삭제/boot·trust 변경/만료 signer 우회 금지. 승인되지 않은 INF 변경이나 복구 gate 완화 없음. 독립 검증자의 안전 복구 경로 승인 및 실제 2차 승인 JSON 전 build/install/PCM 실측 금지. 후보 59e20316c12804b7e0e7493292f246f359afcd5c 및 시험기 변경 0. 원시 Stage1/HOLD 보존, 1차 SKIPPED_BY_DESIGNER, 2차 HOLD, 3차 금지, STEP08 대기.
