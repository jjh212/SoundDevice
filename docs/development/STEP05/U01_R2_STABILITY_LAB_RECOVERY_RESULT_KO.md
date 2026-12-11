# STEP05·06·07 — 신규 lab 서명 및 복구 패키지 준비 결과 / Stage1 독립 실행 승인 요청
[English](U01_R2_STABILITY_LAB_RECOVERY_RESULT.md)

[독립 준비 승인](https://github.com/jjh212/SoundDevice/blob/81f86614980d2123cec600e9893cf4e692f5a2c5/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_SIGNING_RECOVERY_REVIEW_KO.md). 사용자 명시 승인 후 실제 host 준비 실행 완료. **준비 실행 결과 PASS 보고, 실제 Stage1 build/install/실측 승인 요청.** 2026-12-12 01:43:24 KST. 제품 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce 및 기존 시험기/long runner 불변.

## 근거와 신원
- 한정 확인(01:40:14 KST) EXE 및 두 원본 rollback 세트 7/7 hash 일치, 4/4 SYS/CAT 서명 Valid, 4/4 catalog membership exit0, manifest 대상4행 일치. 전체 ZIP/manifest 재해시 미수행(OriginalDirectory).
- 실제 준비 runner 2b7345c1ffe4ca64a3aeef01f6a3a71ead39e9cb, Prepare_U01_R2_Stability_LabRecovery.ps1 SHA256 3CAF2E0CD228B8E8E2538D3C15A5CB4F9B763C3573BF56C4EA3C19ABE2583332. 사용자 호출의 hash/parser gate 통과, 결과 BEGIN/END 및 prompt 복귀 확인. 별도 새 runner 실행/빌드 없음.
- 사용자가 전달한 JSON 필드 [전사본](evidence/U01_R2_Stability_LabRecovery_Console_Transcription.json). **전사본은 현장 원본 evidence 파일 자체가 아님.** 현장 RollbackEquivalenceEvidence.json SHA256 보고값 D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37; 파일 raw bytes 및 log 10개 raw 미수령, 독립 직접 해시 재계산 미수행. 원본 evidence는 현장 실행기에서 실제 재해시해야 함.
- 경로: 사용자 Downloads/SoundDeviceLab/U01_R2_Stability_LabRecovery_20261212-014321_b7d211d4/Rollback. 개인 계정 절대경로 제외.

| 항목 | 원본 | 별도 신규 서명 rollback |
|---|---|---|
| SYS | 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E | 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB |
| INF | 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0 | 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0 |
| CAT | 9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325 | 5B386D25B05FD757404CBF031D32D8DFF230FEE260BDA0DD4DFF3666088BC1C1 |
| 서명 제거 비교 SYS | 3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2 | 3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2 |

서명 제거 비교본 exact, INF byte exact, 원본 보존 true. 새 SYS/CAT는 원본과 다른 해시; 원본 복구 bytes 동일 주장 금지. SignTool /pa SYS/CAT 및 catalog SYS/INF 성공 보고, actual kernel 수용/설치/복구 미입증. 신규 signer 0E68E3B06A37FF62454387597B7BB463242015CB, NotBefore 2026-12-12 01:33:22 KST, NotAfter 2026-12-19 01:43:22 KST, Root/TrustedPublisher true, nonexportable 요청 true(실제 key export 시험 없음), 공개 CER SHA F65F60AF5AE47F31783032B8A3BF1F9A5ECE2EB79F85F2CCCEFD6A5172330821. 60분 gate 마감 엄밀히 2026-12-19 00:43:22 KST 이전. 현장 재검사 필수. 소유자 승인 범위 내 신뢰 등록 수행, 기존 boot 정책 변경 false. 제품 build/install false, RecoveryRuntimeVerified false.

## Stage1 승인 요청
기존 고정 long runner revision 04d37f3e745d20fbd48287baf85fbae03c2371b1, SHA256 0E71ABD6CB5D1958BC4F797DE76F0BA6710FAD676CCF871D1F96D94B9144A6CE, Windows parser0 기록 유지. 독립 검증자가 다음 값으로 실제 Stage1 승인 JSON 작성 및 고정 여부 결정:
Candidate=f4aeed9a055d5c8e96be52bdca382d199235f5ce, RunnerSHA256 위 값, Stage=1, SignerThumbprint=0E68E3B06A37FF62454387597B7BB463242015CB, RollbackSys/Inf/Cat 위 신규 값, RollbackEvidenceSHA256=D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37. Review는 별도 승인 문서 commit, ExecutionApproved 및 RollbackEquivalenceReviewed는 검증자가 실제 승인 시에만 true 설정. 본 보고서 자체는 승인 JSON 아님. 동일 signer의 단일 증분 build, 기존 EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용, 1차 기존 45 normal/3 controls, 180s×4 및 보완 최대180s. 원래 설치 SYS/INF 신원 유지 및 별도 승인 rollback 검증, 기존 모든 안전 gate 유지. Stage2/3 별도 승인 후 동일 바이너리. 제품/시험기/runner 변경0. G04 미해결 및 전체 HOLD/STEP08 대기.
