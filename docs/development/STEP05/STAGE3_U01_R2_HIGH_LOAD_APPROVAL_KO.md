# STEP05·06·07 — U01-R2 3차 고부하 실측 독립 검증 및 실행 승인
[English](STAGE3_U01_R2_HIGH_LOAD_APPROVAL.md)

**독립 정적 검증 PASS. 3차 고부하 실측 1회 실행 승인.**
[확정 지시](https://github.com/jjh212/SoundDevice/blob/45f6c12956e32f011337b61c1ded92a2f3c0893e/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_DIRECTIVE_KO.md), [제출](STAGE3_U01_R2_HIGH_LOAD_HANDOFF_KO.md) @ dd150db28f2b5e57653cf0d8994ad9fc65681fc5.

## 독립 검증
- 45f6c129→제출 변경은 3차 실행기 및 한영 제출서 3개 추가뿐. 2차 승인17591b0a→제출 product/e02 전체44/44 Git blob 동일(비절단 tree). 기존 2차 실행기 blob c1d21c1611d9bb807b70174251f309c199346889 보존.
- 2차/3차 전체 실행기 각807줄(마지막 빈 줄 포함) 직접 대조, 793줄 일치, 14줄씩 교체. 단계/승인/기록/marker 변경과 기존 비활성 비교분기 false 고정뿐. 시험 본문, 바이너리 확보 및 해시 검사, 측정기 호출, 판정, 복구 로직 동일. 별도 부하 기능 없음.
- [3차 고정 실행기](https://github.com/jjh212/SoundDevice/blob/dd150db28f2b5e57653cf0d8994ad9fc65681fc5/docs/development/STEP05/Run_Integrated_U01_R2_Long_S3.ps1) blob d097834df55af3cff01e701120fef2e53cd9f9be, Git 원본 base64 bytes 직접 SHA256 계산, 63929B / 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB.
- 기존 원본 ZIP STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip 및 동일 SYS/INF/CAT/EXE 재사용. 시험기 EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 제품·시험기 소스 수정0, 재빌드·재서명 금지. 실제 현장 바이너리 신원/Windows parser/서명 유효성은 기존 실행 전 검사에서 확인. 보고된 signer 만료 2026-12-12 03:20:06 KST, 동일 만료일이면 02:20:06 KST부터 기존 60분 여유 gate 실패. 임의 보안 우회 금지.

## 실행 지시
설계자는 foobar2000 DSD512를 실제 재생한다. **foobar2000은 오로지 고부하용이며 소리 캡처 대상이 아니다.** 기존 시험기 합성 기준신호만 취득한다. 1·2차와 동일한 A4 각180초/보완 최대180초, 정상45/제어3, 동일 측정·목표·판정. 별도 부하 감시·입증·제어·분석 또는 추가 실험 없음.
고정 실행기 -Stage 3 -IndependentReview 본 승인 등록 커밋 SHA -ReviewedRunnerSHA256 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB 및 기존 격리·복구/업데이트 확인 인수 사용. 별도 3차 marker, 1·2차 marker/결과 보존. 기존 preflight 통과 시 추가 승인 요청 없이 1회 실행. 실패 시 기존 안전 중단/복구. 결과 및 원자료와 1·2·3차 비교 제출. 이전 성능 미달 및 전체 HOLD 보존, 최종 통합 판정은 3차 결과 검증 후. 검증자는 문서만 등록.
