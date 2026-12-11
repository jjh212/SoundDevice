# STEP05·06·07 — U01-R2 2차 실사용 부하 실측 승인 요청
[English](STAGE2_U01_R2_LOAD_REQUEST.md)

2026-12-11 KST. 설계자 결정: “오케이 2차로 넘어가자.”, “진행”. [직전 독립 검토](https://github.com/jjh212/SoundDevice/blob/02148c9689787949d7630b8f17df051cc2678893/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md). **2차 증거 수집 착수 승인 요청이며 1차 PASS, 최종 채택, Stage2 실행 승인 자체가 아니다.** 기존 Stage2/3 잠금은 독립 승인 전 유지한다.

## 목적과 동결
동일 후보의 실제 유튜브 재생+웹 브라우징 부하 하 무결성/연속성/지연/지터/클럭/자원 비용을 확인한다. 기존 1차 연속성 초과 A52 2건/B05 1건, R2 장기 수치1/4, R6.2 수치4/13, 전체 HOLD 그대로. 1차 재시험·제품 고도화·목표 완화 없음.
- Driver source 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- 재사용 대상 signed SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E, INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304, CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D, tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 기존 보존본 manifest/build/status/실제 바이트/서명 및 source map 확인. 재빌드·재서명·보안 우회 금지.
- 기존 장기 ZIP SHA256 AA9F1A04A42E9355236A25C10C50A81E06BD1B11D0E175CB68DF2B1BD0CC6D7A, [결과](STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md), [증거](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_KO.md). 60초 자료 별도 보존.

## 시험 범위 및 승인 요청
기존 2차 계획(1차 장기용 변경과 구별): A52/72/480/4800 각180초, 48k16 stereo exclusive/event NORMAL7 credits, B39×3초 및 C01 2×3초, 기존 제어3종, 보완 wall-clock240초 상한. 정상45/제어3, 843초 정상 신호. 원래 60/180/180 및 40표현/32매핑 계약과 기존 R6.2/R2, exact100%, late0, >2T0, cleanup 유지. 실제 부하가 모든 관련 구간에 적용된 증거를 확보하고 시작/종료 UTC, 재생 지속 및 실제 출력 경로, 웹 활동/Resources/Context를 기록. 프로세스 존재/사용자 문구만으로 부하 입증 금지; 구체 증거 수집 방식·범위 및 기존 isolated-host/endpoint 보호와의 양립 여부는 검증자가 확정. 외부 재생 신호를 합성 기준신호 시험 endpoint에 섞지 않도록 기존 격리 계약 보존; 실제 사용조건은 검증 승인에 따름. 안전한 성능 미달 기록 후 계속, fault/unsafe/identity/cleanup/deadline 중단·복구. 실제 부하 증거 불충족 시 HOLD. 기존 12GiB, signer60분 여유(설치 직전 포함), trust/catalog/rollback 확인. 보고된 인증서 만료 2026-12-12 03:20:06 KST; 실제 확인 실패 시 HOLD, 신규 인증서/서명 변경 별도 승인 없이 금지.

현행 runner는 1차 전용이며 Stage2 lock 및 Stage1 PASS prerequisite 존재. 설계자 진행 결정에 따른 **HOLD 후보 2차 한정 증거 수집** 경로와 범위, 실제 부하 입증, 고정 원본 신원, 180초 비교 기준을 검증자가 승인해야 한다. Stage1 PASS/IntegratedApproval을 위조하지 않는다. D-U01-R2-META-01 변수 충돌의 최소 보고 수정(별도 변수, Context→baseline provenance) 허용 여부 및 원본 adapter/file/live endpoint 복구와 endpoint GUID 변경에 따른 라우팅 복구 검증 방법도 검토 요청. 기존 원자료 변경 금지. 새 측정기 및 추가 최적화 없음.
승인 전 구현/runner 변경/실행 없음. 승인 시에만 고정 runner SHA/diff 및 Windows parser 검사 후 1회 실행. Stage3 잠금 유지. EOS/in-flight/C08/C09/과거 raw/미검증 payload/driver-only/pool/MDL/leak/라우팅 복구 OPEN/HOLD 유지.
