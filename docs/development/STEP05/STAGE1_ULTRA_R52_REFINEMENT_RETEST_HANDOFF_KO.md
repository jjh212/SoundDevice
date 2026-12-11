# STEP05·06·07 — U01/C06 실패 독립 검토 및 후임 구현자 인수·동일 산출물 재시험 승인
[English](STAGE1_ULTRA_R52_REFINEMENT_RETEST_HANDOFF.md)

2026-12-11 KST. 설계자 구현자 교체 결정. 전임 업무 종료, 추가 수정/실행 금지. 후임은 본 문서에서 이어받는다.
- [실패 보고](https://github.com/jjh212/SoundDevice/blob/a9842eac8ad92911ee386e39e7463ee843a5589b/docs/development/STEP05/STAGE1_ULTRA_R52_REFINEMENT_FAILURE_KO.md)
- [고도화 지시](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md), [독립 사전승인](STAGE1_ULTRA_R52_REFINEMENT_REVIEW_KO.md) @ 51a0c333ff33b902065b7917cfc503d26b62be4c (실행 1회 소진).
- 연구 branch codex/e02-unified-four-mode-load @ 6b03449369357f2b77fe5f5b418cf4c1b65aab15; product/tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; runner blob 9e60c6b344728fc9cfddf8911ac7b06f2e06dfd0. 직접 tree 대조 source/runner/사전검토 fc0725dbb2c2169a4dd204060da290e3aeaefb8c product44/44 동일. 제품/시험기 기존 변경 그대로 보존.

## 실패 독립 판단
ZIP STEP07_Integrated_S1_20261211-202153_fdd762a6.zip 19515679B, 보고 SHA256 283342E7CAD7E07C37FAED9A091C287F1758C0F49E97CB5A3DFD971ED57AA0EE, manifest83/83 보고. Library 목록 같은 이름/크기 확인, raw-byte materialization 권한 경로 실패. 독립 ZIP/manifest/P2/ETL replay 미수행; 제출 보고 수치와 소스 대조의 검토이며 실제 raw 독립 PASS 아님.
- A52 단독 시도, P1 span38.3154921s, 35370 records/1839240 frames exact prefix 보고, 전체60s 미완. terminal6/6, accepted=published, pending/inflight0, fault packet35370, branch11 STATUS_DATA_LATE_ERROR, branch13/53=0. PcmDelivery.cpp683~709 실제 RUN ahead==0 거부와 부합. 이는 직접 실패 경계이지 늦어진 근본 원인 확정이 아님. notify 이후0.4us라는 보고만으로 원인 확정 금지. producer timeout or abort 구분 미확정. 정상 cleanup 미충족 후 중단 적합, normal0/45, 나머지44 및 control0/3 미실행, C06 미평가. Exit2/HOLD, 원본 파일/live endpoint 복구 보고.
- 보고된 prefix jitterP99 .4763667 / max1.0206667ms, abs ppm24.13036, phase3.5903667ms, >2T0. R6.2 목표 .486/.953,9.25,4.02 대비 max 및 ppm 미달. T01/T12/T02 미생성,60s 성능 HOLD. YouTube가 켜진 조건은 설계자 보고상 무부하 조건 미충족, 실제 재생/출력/인과 미확정. Stage2로 소급 인정 금지. 기존48k16 분류 동일성은 runtime 원인 배제 아님.

## 후임 첫 작업 — 동일 산출물 1회 재시험
검증자 결정: **추가 제품/시험기 수정 없이, 무부하 조건을 충족한 동일 바이너리 1차 통합 재시험 1회 승인.** 현재 Stage1 runner는 rebuild/sign 경로이므로 그대로 다시 실행 금지. 기존 Stage2/3 재사용 경로의 CopyExactPackage/PackageVerify/identity/rollback을 활용하여 Stage1 전용 최소 재사용 분기만 구현. 실패한 이전 결과를 PASS로 바꾸거나 Stage2/3 frozen gate 우회 금지. 재시험 source/runner/실행 자료 연결 및 승인 SHA 고정, 기존 원본 자료 보존. 기존 ZIP 또는 보존된 run 폴더의 실제 package/tester/BuildIdentity/RunStatus/manifest를 대조해 출처와 실제 해시를 확인하고, 새로운 run 폴더에 정확히 복사. 원본 실패 run은 수정 금지.
|산출물|확정 SHA256 (보고값, 실행 전 실제 대조 필수)|
|---|---|
|SYS|936E93ED2F6B28881BD8C92E90069DCDABE49FA1047AEB1E45985434D311851C|
|INF|A237BBAE686C38D136B97C8ACBCCF82EBD362B94F9DE657450B863F72A6E5E50|
|CAT|01BECD72A788A0C9DE3D06FCBB4FDDECF709F9FE4F4306BCACA8E881672E7C34|
|tester|FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041|
|이전 runner|D2BB496239917B6E0C02F19021D56DCF1DFB75626E1327CA282535CD45B2E6F5|
기존 source map44/44, rollback 원본 identity 및 live endpoint, signer/trust/격리/12GiB/60분 여유 유지. 서명 만료 보고 2026-12-12 03:20:06 KST; 실제 certificate와 현재 시각으로 확인, gate 미충족 HOLD(안전 여유 삭제·재서명·보안 변경 금지). 재시험 RunStatus는 build/sign 0, binary reused true, 실제 새로운 runner hash/승인/이전 artifact provenance 기록. 동일 package/tester 확보 불가 또는 preflight 불충족이면 실행하지 말고 구체 blocker만 제출. 재빌드 임의 수행 금지. 최소 runner 변경 및 Windows parser 자체검수, 고정 SHA 제출 후 승인 범위 내 사용자+후임이 실행; 추가 제품/목표/안전 변경 시 검증자 재검토.

YouTube/외부 재생·게임·웹 활동 중단, 기존 무부하 baseline 및 시간 증거 확보. A4×60s, B39×3s, C01×2×3s, 제어3종, 보완240s 상한 유지. Frames52/72/480/4800/비례 mapping/1ms/40표현/32매핑, R6.2/R2 목표 동일. 안전한 성능 미달은 기록 후 계속, fault/unsafe/identity/cleanup/deadline stop 및 복구 우선. prefix와 전체 exact 구별. 결과 및 모든 ID/원자료/manifest/기준 대비/branch53~58 및 실제 실패 경계 일괄 제출. 성공/실패에 관계없이 1회 후 추가 실험 또는 수정 금지, 검증자 판단. 2/3 잠금, EOS/in-flight/C08/C09/과거 raw HOLD, 전체 HOLD 유지. 기존 성공본·연구 보존, 설계자 재승인 요구 없이 검증자에게 결과 전달. 검증자는 코드/현장 실행 변경 없음.
