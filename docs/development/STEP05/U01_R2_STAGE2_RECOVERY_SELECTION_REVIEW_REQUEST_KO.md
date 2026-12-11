# STEP05·06·07 — 복구 패키지 선택 원인 확인 및 2차 계속 고도화 검수 요청
[English](U01_R2_STAGE2_RECOVERY_SELECTION_REVIEW_REQUEST.md) | 한국어

2026-12-12 KST. [독립 계속 지시](U01_R2_SUPPLY_STABILITY_REFINEMENT_CANDIDATE_REVIEW_KO.md), [2차 필수 관문](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md), [신규 구현자 인수](U01_R2_STAGE2_CONTINUATION_INTAKE_KO.md), [읽기 전용 복구 검사](U01_R2_STAGE2_RECOVERY_INSPECTION_RESULT_KO.md) 유지. 목적은 저부하 무손실·최저지연 공급 안정성 확보. 1차 생략, 2차 HOLD, 3차 금지, STEP08 대기.

## 실제 선택 근거
사용자가 기존 SetupAPI_SelectedSections.txt의 Get-Content 콘솔 전사본을 제출. 첨부 24079 bytes의 실제 두 section을 직접 읽음. 원본 SetupAPI 파일 SHA256 4148FCEE45D1F27BFEF677875FC7932A9F2F47860DDFB5771BD8C7D05EC8B5E7는 이전 현장 보고값이며 전사본은 그 원본 파일의 독립 재해시가 아님. 개인정보 포함 원문은 공개하지 않음.
- 01:48:47.972–01:48:49.021: Diagnostic INF 12/12/2026,1.48.35.910. 0x800b0109 검증 경로 경고 후 Authenticode trusted publisher 결과 0xe0000241, package policy/import validation 성공, 신규 DriverStore package audiocodec.inf_amd64_95868ecbca4e4157 및 oem103.inf 등록. AudioCodec 서비스 image path 해당 package로 변경, ROOT/MEDIA/0002 restart verified, section SUCCESS.
- 02:04:04.784–02:04:05.303: Rollback INF 12/10/2026,22.12.19.852 선택 및 force install 요청. SetupAPI 명시: Driver package ...audiocodec.inf_amd64_eadd8372ed93b238... is already imported; Driver package already imported as 'oem73.inf'. 실제 기존 package configure, 서비스 image path 기존 package로 변경, oem73.inf 구성, ROOT/MEDIA/0002 restart verified, section SUCCESS.
- 이후 읽기 전용 검사에서 원본 SYS/INF/CAT 설치/Store 신원 및 live endpoint 확인, 신규 rollback exact store count0과 일치. **기존 package 재사용이 실제 복구 신원 차이의 직접 원인.** Windows의 내부 package 동일성 판정 알고리즘 전체나 INF 일치만이 유일한 결정 조건이라고 단정하지 않는다. 원본 복귀 확인은 이전 원시 RECOVERY_HOLD를 수정하지 않으며 실제 loaded-memory bytes 및 이전 앱 라우팅 입증 아님. 기존 signer 만료 상태에서 신규 재설치 안전성을 추정하지 않는다.

## 최소 수정 제안 — 독립 승인 요청, 아직 미구현/미실행
동일 INF의 재서명만으로 별도 DriverStore 신원 확보 실패가 입증되었다. [기존 준비기](Prepare_U01_R2_Stability_LabRecovery.ps1) blob 7bff2abd6ceb30ccd0733183345fcdef0a1ff5ec 및 [기존 승인](U01_R2_INTEGRATED_SUPPLY_STABILITY_SIGNING_RECOVERY_REVIEW_KO.md)은 INF byte exact를 요구하므로 다음 방안은 기존 승인 범위 밖의 명시 검토 요청이다.
1. 이전 검사에서 유효성이 확인된 동일 신규 lab signer 및 신규 signed rollback SYS (423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB)를 그대로 재사용. 원본/이전 복구 package는 보존. 별도 복사본에서 유일한 DriverVer 변경만 허용하는 준비 후보 제안. 실제 DriverStore 버전과 충돌하지 않는 신원을 선택하고 나머지 INF 바이트가 동일함을 증명. 신규 CAT 생성/기존 signer 서명, SYS byte exact, stripped SYS equivalence 및 원본/신규 INF 차이·catalog membership·서명·60분 여유를 별도 증거로 고정. 신규 인증서/boot/trust 변경/제품 빌드 없음. 실제 DriverVer 값은 기존 INF/스토어 자료 확인 전 임의 확정하지 않음.
2. 독립 승인 후에만 해당 복구 후보를 기존 안전 절차로 staging-only 확인(장치 연결/업데이트 없이 실제 DriverStore exact SYS/INF/CAT 및 published INF 고정, 현재 adapter/endpoint/기존 설치 신원 불변 확인). staging은 상태 변경이므로 본 문서로 실행 승인하지 않음. 별도 recovery-only 반복 설치 시험을 요청하지 않음. 실제 rollback 선택/재시작 검증은 승인된 2차 실행의 기존 복구 단계에서 수행하며 사전 staging이 이를 보장하지는 않음.
3. 기존 Stage2 draft의 INF exact gate (restoreInf vs oldInfHash 및 candidate INF DriverVer-only 비교)와 고정 RecoveryInspection/approval/rollback evidence를 검증자 승인 계약에 맞추어 최소 수정할 필요. 원본 INF hash 및 사전 설치 identity 검증, 기존 모든 60분/12GiB/격리·서명·manifest/44행 source map·EXE·single execution marker·45/45 정상/3 controls·4×180초+보완≤180초 및 strict exact rollback/endpoint gate 유지. 실제 rollback 기대 SYS/INF/CAT/published INF는 신규 고정 신원으로만 확인. 구버전으로 돌아와도 자동 PASS 금지. 원본 Stage1/HOLD/marker 불변. Stage3 금지 유지.
4. 다른 안전하고 입증 가능한 기존 복구 수단이 있으면 검증자가 비교 판단. 현재 safe recovery selection 승인 및 최종 runner 수정/승인 JSON은 미완. 제품 소스 후보 59e20316c12804b7e0e7493292f246f359afcd5c 유지; G01~05+B12/B25의 원인·공급 성능 미해결은 [인수 기록](U01_R2_STAGE2_CONTINUATION_INTAKE_KO.md) 그대로. 구문 검사0 및 이전 EXE hash 보고값 유지. 현 단계의 검수 요청은 복구 준비 계약의 최소 개정과 원인분리·2차 전용 실행 연결에 관한 것이며 성능 또는 2차 실행 승인 요청 아님.

제품 변경0, 추가 빌드0, 설치0, PCM 실측0. 승인 없이 만료 signer 재설치, 강제 제거, INF 변경, staging, boot/trust 변경 금지.
