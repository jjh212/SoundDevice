# STEP05·06·07 — U01-R2 1차 장기 통합 시험(180초/180초) 지시 및 실행 승인
[English](STAGE1_ULTRA_R52_R2_LONG_DIRECTIVE.md)

2026-12-11 KST. 설계자 결정: “1차 실험을 길게”, “각 60초 -> 각 3분, 최대 60초 -> 최대 3분”. 2·3차 부하 단계로 전환하지 않는다. [직전 실측 검토](STAGE1_ULTRA_R52_R2_FIELD_REVIEW_KO.md) @ d9044e691a61f8d6d83886a284db9bfb047e77f2 및 [실측 결과](https://github.com/jjh212/SoundDevice/blob/957aa2247747bcef716d94d02c8812da38873dd6/docs/development/STEP05/STAGE1_ULTRA_R52_R2_FIELD_RESULT_KO.md). 현행 U01-R2 후보/시험기/측정기/목표 보존. 장기 증거 수집 승인이지 최종 채택/통합 승인 아님.

## 시험 구성
기존 full runner 8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd Run_Integrated_U01_R2.ps1 실제 durationPlan Stage1=60, supplement cap240. 이번 최대3분 지시는 보완 전체 wall-clock 상한180초로 해석 적용(기존 실제 상한240초였음을 명시). 1차 장기 시험에만 해당; 기존 2·3차 범위/시간/보완240 및 잠금 유지.
A52/72/480/4800 48k16 stereo exclusive/event 각180초, 총720초. B39×3초 + C01 2×3초 + 기존 제어3종(C05/C06_IDLE/C07, NO_CREDIT, ACTIVE_CANCEL), 전체 보완 최대180초, 123초 정상 보완 신호 포함. 정상45개/제어3개. 기본+보완 정상 신호843초, 시험 구성 상한900초(15분), 설치/안전정리/복구/압축 등 별도; 실제 소요시간 보장 아님. 이전 보완141.17초 보고,180초 가능성 근거이나 실제 미확정. 보완 마감 이후 신규 시험 금지, 안전 종료 우선, 미완료 HOLD. 기존 60초 결과를 보존하고 장기 결과와 별도 비교. 기존 R6.2/R2 목표 및 무결성/연속성/late0/>2T0/terminal/cleanup 유지, 180초 span과 60초 span 차이 명시. B3초를 장기 성능 PASS로 격상 금지. 기존 tester configure는 48k16 mapped 180초 지원 정적 확인; 신규 tester 개발 금지.

## 실행 승인 범위
동일 signed package/tester 재사용하여 1차 장기 통합 1회. 제품/시험기 변경 및 재빌드/재서명 금지. driver source1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. 보존 ZIP STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip 보고 SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB. 실제 원자료는 검증자 접근 제한으로 미확보, 실행 전 보존본/manifest/BuildIdentity/RunStatus/source map/실제 hash 확인 필수.
|산출물|SHA256 (보고값, 실제 확인 필수)|
|---|---|
|signed SYS|7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E|
|INF|9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304|
|CAT|C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D|
|tester|FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041|
기존 full runner 및 이전 same-artifact reuse 검증 경로 재사용, Stage1 전용 최소 수정: duration180, 보완180 관련 모든 gate/metadata 동기화, 기존 R2 binary 재사용 분기, 신규 승인/실제 identity/provenance/build flags 기록, 기존 사용환경 증거/목표/보호/복구/manifest/단계 잠금 유지. 소진된 기존 승인으로 실행 금지. Windows parser 자체검수 및 고정 runner SHA/diff 제출 후 승인 범위 내 사용자+구현자 실행. 범위 외 변경 시 독립 재검토. 기존 격리/12GiB/60분 signer 여유(설치 직전 포함)/실제 cert/catalog/trust/복구 조건 유지; 장기 시험 저장 공간 확인. 보고 signer 만료2026-12-12 03:20:06 KST 실제 확인; 안전조건/동일 산출물 불충족 시 HOLD 및 blocker 보고, 보안/서명 우회 금지.

일반 실사용 허용(YouTube/Chrome/ChatGPT/Explorer), 실제 앱/재생/출력 endpoint/시간/Resources/Context 기록, 무부하/통제부하 허위 주장 금지. 52/72/480/4800,1ms,40표현/32매핑,7credits NORMAL 유지. A52 first, 안전한 성능/협상 미달 기록 후 계속, fault/unsafe/identity/cleanup/deadline 중단·복구. 모든 ID, raw/manifest, actual restore, 60s/180s 성능/지터/clock/CPU/branch/debt/margin 비교 제출. 180초 시험 결과로 설계자 판단, 임의 목표 완화 금지. EOS/in-flight/C08/C09/과거 raw HOLD, Stage2/3 잠금/전체 HOLD 유지. 1회 이후 추가 수정/실험 금지. 검증자 제품/runner 변경 및 현장 실행 없음.
