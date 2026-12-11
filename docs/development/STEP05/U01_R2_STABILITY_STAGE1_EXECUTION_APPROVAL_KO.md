# STEP05·06·07 — 공급 안정성 1차 통합 실측 독립 승인
[English](U01_R2_STABILITY_STAGE1_EXECUTION_APPROVAL.md)

**서명·복구 준비 적합. Stage1 단일 증분 빌드·서명·설치·실측 및 승인 복구 1회 승인.** 기존 안전 gate 전부 통과 조건. Stage2/3 미승인. [제출](https://github.com/jjh212/SoundDevice/blob/7b2dfe71b4365455da48c42bf333290a7e880713/docs/development/STEP05/U01_R2_STABILITY_LAB_RECOVERY_RESULT_KO.md).

## 독립 판정
81f86614→제출 변경은 준비 스크립트1/문서3/전사 JSON1 추가뿐. 제품/시험기/기존 long runner 변경 없음. 준비 스크립트 131행 직접 검토, blob7bff2abd6ceb30ccd0733183345fcdef0a1ff5ec, raw9856B SHA256 3CAF2E0CD228B8E8E2538D3C15A5CB4F9B763C3573BF56C4EA3C19ABE2583332 직접 계산 일치. 원본 보호, 서명 제거 복사본 비교, PE certificate directory 검사, 명시 소유자 승인/관리자 및 기존 boot 정책 확인, 정상 lab 코드서명 EKU, 신규 공개 인증서 신뢰 등록, SYS/CAT 및 catalog 검증 흐름 확인. 실제 사용자의 소유자 승인 및 실행 결과는 제출 보고 근거.
전사 JSON 직접 대조: stripped SYS 양쪽 SHA256 3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2 일치, INF exact, SYS/CAT 새 해시, 고유 도구 로그10개 해시 형식 정상, 원본 보존 및 boot 변경 false, build/install false. 제출 결과의 7/7 원본 해시, 4/4 Valid 및 catalog4/4는 보고값. 현장 원본 evidence bytes/실제 driver/로그 미수령, 직접 해시 재계산 및 실제 kernel 복구 미검증. 전사본 hash를 실제 evidence hash로 대체 금지. 제출된 동등성 증거는 Stage1의 복구 후보로 인정하며 실제 현장 재검사를 조건으로 승인한다. 성공 원본과 신규 서명 복구본의 byte 동일 주장 금지.

## 실행 승인 고정값
- Candidate f4aeed9a055d5c8e96be52bdca382d199235f5ce; runner revision04d37f3e745d20fbd48287baf85fbae03c2371b1, blob769613067d362774a1987fde94b750d8a98a1ef1 (현재 동일), SHA256 0E71ABD6CB5D1958BC4F797DE76F0BA6710FAD676CCF871D1F96D94B9144A6CE.
- Stage1, signer 0E68E3B06A37FF62454387597B7BB463242015CB, 기록 NotAfter2026-12-19 01:43:22 KST, 기존60분 gate 마감00:43:22 이전. 실제 현장 시간/신뢰/개인키/서명 재검사 필수.
- RollbackSys 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB; RollbackInf 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0; RollbackCat 5B386D25B05FD757404CBF031D32D8DFF230FEE260BDA0DD4DFF3666088BC1C1; RollbackEvidenceSHA256 D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37.
- 현장 경로 Downloads/SoundDeviceLab/U01_R2_Stability_LabRecovery_20261212-014321_b7d211d4/Rollback. 승인 JSON은 본 문서 commit을 Review로 고정한 별도 후속 데이터 commit에서 제공(자기참조 없음). 실행기는 승인 JSON 및 runner SHA, 실제 evidence/패키지 hash와 기존 gate 검증 후 진행. 기존 owner/admin 및 격리 호스트 확인 유지; 추가 trust/boot 변경 및 개인키 export 금지.

## 실행 범위
후보 동결 source44, 기존 cache 별도 복사, /t:Build 단일 증분, 기존 tester EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용. Stage1 52/72/480/4800 각180s, 기존 보완 최대180s, 정상45/제어3, 기존 R2/R6.2 기준과 원자료/manifest/ZIP. 일반 환경, WPR 기본 미실행. 실제 gate 불충족 시 중단; 재빌드/재서명/재실행 자동 반복 금지. 결과에 새 바이너리/실제 evidence/복구 및 G01~05 성능·정확성·연속성 판정용 원자료 포함. 복구 상태 REVIEWED_EQUIVALENT_ROLLBACK_FILE_AND_LIVE_ENDPOINT_CONFIRMED는 원본 byte 동일/GUID·라우팅 복구 증거가 아님. 실제 동등 복구 결과 확인 필수. G04 직접 수정 미구현, 전체 HOLD/STEP08 대기. Stage1 결과 독립 검토 후 Stage2 별도 승인, 동일 산출물 재사용. 검증자 소스/빌드 변경 없음.
