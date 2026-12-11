# STEP05·06·07 — 공급 안정성 신규 실행기 준비 및 독립 검토 요청

[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_RUNNER_HANDOFF.md). [준비 승인](https://github.com/jjh212/SoundDevice/blob/6e195201c796042595d4826bf9db7bd580f0ef5d/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_EXECUTION_PLAN_REVIEW_KO.md).
**신규 실행기 작성 완료, 정적 대조 완료. Windows parser 및 현장 유효 signer/rollback 확인 미수행. 빌드·서명·설치·실측 HOLD.** C01/C02 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce 동결, G04 미해결, 추가 제품/시험기 변경 없음.

## 고정 신규 신원
- [장기 통합 실행기](Run_U01_R2_Stability_Long.ps1) SHA256 0E71ABD6CB5D1958BC4F797DE76F0BA6710FAD676CCF871D1F96D94B9144A6CE.
- [읽기 전용 사전 확인](Inspect_U01_R2_Stability_Preflight.ps1) SHA256 96557822DA378B9B4F8AE9F90EC1AF5DD992220B7A0065029D419539CC62BE53. 기존 signer/이미 신뢰된 후보 signer의 유효기간·private key 존재 여부·TrustedPublisher 여부, 원본 cache 경로 및 EXE/rollback 신원, 신규 실행기 hash 및 Windows parser 결과를 조회한다. 인증서/신뢰/부팅/드라이버/재생 변경 없음.
- 원본 S3 d097834df55af3cff01e701120fef2e53cd9f9be raw SHA256 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB 재계산 일치. 기존 807행과 신규 933행 비교: 원본 trial 본문 L466–733 및 matrix 원문 완전 일치(문자열 직접 대조); 기존 빌드 runner 8b558f3e L421–427, L436–438, L505–545의 기존 도구/복사/빌드/서명 로직을 재사용하고 /t:Build 및 실제 TU/link 로그 확인으로 제한. 신규 runner의 변경 구간은 입력·승인, source/package/marker, build/reuse, recovery identity, 기록 경로. 원본 runner/제품/시험기 파일 변경0.
- 원본60s BuildIdentity는 기존 실제 3차 ZIP의 Original60s_BuildIdentity.json에서 BuildRoot IntegratedBuild_20261211-212612_3f36aff0, unsigned SYS 10062BC63D953FF050AF50E95B25E6AC366FC2D8279CBE64996AE5F760E782FA, INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304 확인. 실제 cache 존재 여부는 미확인. 기존 994 manifest/44 source/3 tester map 및 EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 검증 유지.

## 실행 흐름 및 차단
Stage1: 기존 cache source44/unsigned SYS/INF 확인, 별도 clone, StreamEngine.cpp 하나만 후보 blob으로 변경, source44 재확인, tlog 존재 확인. 고정 stage marker 생성 후 /t:Build 1회. 실제 TU/link 명령 로그 및 binlog SHA, 새 SYS/INF, 기존 INF DriverVer 외 동일성, 원본 cache 재검사, 승인 signer로 SYS→Inf2Cat→CAT, catalog 검증. cache/로그 부적합 시 중단, 자동 rebuild 없음. clone 경로 의존성/실제 WDK 동작 및 compile/link 로그의 정규식 적합성은 Windows 미실행 상태로 미확인. Stage2/3: Stage1 BuildIdentity 및 직전 RunStatus의 승인 해시·승인 여부·정상45/45 제어3/3·수집 완료/복구·후보 SYS/INF/CAT/EXE 일치 확인, 동일 signer/rollback 해시 요구. 빌드/서명 없음. 각 stage 고정 marker 1회, 새 승인값으로 재실행 우회 금지. stage별 180초×4 + 보완 최대180초, 정상45/제어3, signal843s, WPR 기본 미실행. 기존 시험/판정, 안전 종료·manifest/ZIP 보존. 독립 성능 판정은 외부 승인에 의존.

## 승인·서명·복구 준비
현장에 접근할 수 없으므로 기존 signer 기록 만료(2026-12-12 03:20:06 KST) 외 현재 유효 signer 및 실제 복구 package를 확인하지 못했다. **현재 실행 가능한 승인 경로 없음.** 읽기 전용 사전 확인 도구는 검증자 승인 후 1회 현장 확인용이며 새 build/sign/install 명령 아님. 새 signer/rollback 절차를 자동 실행하지 않는다. 동일 승인 signer의 실제 private key 및 기존 TrustedPublisher, 60분 유효기간, 기존 boot/12GiB/isolated host 게이트 유지. 원본 rollback SYS/INF/CAT와 설치 신원은 별도 보존·검증. 유효한 별도 rollback은 독립 검토된 코드 동등성 증거(RollbackEquivalenceEvidence.json)의 SHA256, 실제 3개 파일 SHA 및 동일 signer/catalog 검증 필요. 본 runner는 **원본 INF byte 동일**만 허용; 다른 INF는 별도 검토 필요. re-signed SYS/CAT의 byte 동일성을 주장하지 않는다. Stage1 이전 설치는 원본 SYS/INF, 이후 복구는 승인 rollback SYS/INF를 검증. 다른 byte의 경우 REVIEWED_EQUIVALENT_ROLLBACK_FILE_AND_LIVE_ENDPOINT_CONFIRMED로 별도 표기; GUID/라우팅 복구 주장 금지. 실제 복구 동등성은 아직 미입증. 임의 trust/boot 변경, 만료 인증서 사용, 원본 덮어쓰기 금지.

실행 승인 JSON은 독립 검증자가 실제 승인 후 고정한다. 필수 필드 Review(별도 승인 문서 commit), RunnerSHA256, Stage, Candidate, ExecutionApproved=true, RollbackEquivalenceReviewed=true, SignerThumbprint, RollbackSys/Inf/Cat, RollbackEvidenceSHA256. Stage2/3 추가 FrozenBuildIdentitySHA256, PreviousStatusSHA256, PreviousStageApproved=true. JSON 자체 SHA256과 승인 commit을 호출 인자로 고정. Review는 JSON 자체 commit일 필요 없으며 자기참조 금지. 외부 승인 값은 진위 자체를 암호학적으로 증명하지 않는다. 본 제출에는 실제 승인 JSON/실행 명령 없음. Windows PowerShell parser 자체검수는 런타임 미보유로 수행하지 못했으며 사전 확인 및 runner preflight로 검사하도록 구현했다.

**요청:** 신규 실행기 diff/신원 및 읽기 전용 확인 방법 독립 검토. 유효 signer 및 복구 package 승인 없으면 build/install/실측 금지. 전체 HOLD, STEP08 대기.
