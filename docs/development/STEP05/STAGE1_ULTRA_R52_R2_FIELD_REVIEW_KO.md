# STEP05·06·07 — U01-R2 1차 통합 실측 독립 검토 및 설계자 브리핑
[English](STAGE1_ULTRA_R52_R2_FIELD_REVIEW.md)

2026-12-11 KST. [실측 제출](https://github.com/jjh212/SoundDevice/blob/957aa2247747bcef716d94d02c8812da38873dd6/docs/development/STEP05/STAGE1_ULTRA_R52_R2_FIELD_RESULT_KO.md), [실측 승인](STAGE1_ULTRA_R52_R2_REVIEW_KO.md) @ 20fe91aa554c7564d757d2dc39cc5b0525cef2e5. 승인 1회 소진. 정상 screen45/45 및 제어3/3 성공 보고, R6.2 목표 일부 미달, 전체 HOLD. 채택/다음 부하 단계 승인 아님.

## 독립 확인 및 증거 수준
후보 driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, runner8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd Run_Integrated_U01_R2.ps1 blob3e30cde755f2ba042be1cce9540fad08fd8e0e32. 후보/runner/보고 tree product44/44 동일, runner diagnostic map44/44 실제 tree 대조 일치. source/tester/approval, R6.2/R2 배열, ordinary-use metadata,60분 signer gate 및 Stage2/3 잠금 확인.
ZIP STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip 380663693B Library 이름/크기 확인, raw materialization 권한 경로 실패. 보고 SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB, manifest994/994, artifact5/5, parser0, driver build/sign/install 및 tester reuse/복구 성공은 구현자 보고. 이번 ZIP/manifest/P2/terminal/ETL 독립 replay 미수행. 과거 직접 첨부 U01 재시험 ZIP과 혼동 금지. 실제 playback/output route 미보고; 일반 실사용, 무부하/통제부하/게임 실증 아님.

## 기능
보고상 A4×60s, B39×3s, C01 2×3s, 제어3종 실행; signal363s, supplement141.1709203/240s, Exit0 COLLECTED_REVIEW_PENDING. 정상45/45 integrity/continuity/cleanup, tester exit0, B11/B13/B53/>2T0.155002 records/32601751 frames/205232988 P2 bytes, terminal5/2 또는5/3, accepted=published, missing/pending/inflight0. 구현자 별도 payload 전수 재생성 비교는 A52(2880072 frames)만; 나머지44 현장 gate/terminal/manifest 대조. 160개 전체 실측 아님. 이전 실패6개 B 단기 회복.
제어3/3: idle15 checks PASS, no-credit 의도적6/4 exact prefix3/2, missing480 at960; active queued cancel RUN2,error995/0B,pending2→1, accepted/published1/4800 유지, 이후 no-credit6/4 accepted3/14400 published2/9600, missing4800 at9600, pending/inflight0. C06 queued cancel 의도 충족 보고, in-flight 증거 아님. EOS/in-flight/C08/C09/과거 raw HOLD.

## 성능 (보고값, ms/ppm)
|Frames|T01 P50/P99/MAX|T12 P50/P99/MAX|T02 P50/P99/MAX|Jitter P99/MAX|abs ppm|phase PP|R2|
|---|---|---|---|---|---:|---:|---|
|52|1.9827/2.6743/3.3207|.0958/.4645/.7614|2.1221/2.8407/3.5628|.476167/.945567|2.181726|4.099633|WITHIN|
|72|2.9902/3.3353/3.9122|.0398/.1697/.7712|3.0317/3.4209/3.9804|.5013/.8988|3.786747|1.2469|WITHIN|
|480|19.9344/20.4357/20.9125|.0455/.3283/.5789|19.9928/20.515/21.0121|.5682/1.3674|7.639665|1.431|EXCEEDED|
|4800|199.8645/200.5073/200.6775|.0665/.4472/.6749|199.9519/200.5529/200.7437|.756/.8686|2.447418|.9498|EXCEEDED|
A52 R6.2 13개 수치 중5 충족/8 초과. 설계자 질문에 따라 절대/상대 초과량 정리: T01P99 +14.3us/0.54%, T12P50 +59.8us/166.1%, P99 +13.5us/2.99%, MAX +3.4us/0.45%, T02P50 +32.1us/1.54%, P99 +60.7us/2.18%, MAX +52.8us/1.50%, PhasePP +79.6us/1.98%. 절대 차이는 모두 0.08ms 미만. T12 중앙값은 상대 차이가 크므로 모두 계측오차라고 단정 금지; 측정 반복 변동성/불확도 미정량. 기존 R6.2 abs ppm9.2436875→2.181726 약76.4% 감소, jitter P99 .485867→.476167, max .952867→.945567. A52 이전 U01 38/39s late 중단 대비 60s 완료, late0, >2T0; min pre-release margin .0471→.2083ms, prior-driver .2325ms. 서로 다른 span/조건, 인과 확정 불가. CPU8.39535% vs R6.2 2.9893%, tester 전체, kernel-only 아님. A72 R2 충족. A480 max jitter1.3674>1(+36.74%), abs ppm7.639665>5(+52.79%); A4800 T01P99 200.5073>200.5(+7.3us), jitter P99 .756>.6(+26%). 미디어/고음질 일부 초과는 울트라의 미세한 시간차와 구분. 단일 run으로 실제 제품 회귀 확정 불가. B39+C01 단기 정상, Ultra B10 모두 abs ppm 기준 초과(B05 max jitter 추가 R2 초과); 3s 관측으로 장기 성능 확정 금지.

## 권고
U01-R2 후보/시험기/실측 결과 동결 보존 권고. 52/72/480/4800, 비례 mapping,1ms/40표현/32매핑, 일반 실사용, 기존 R6.2/R2 목표 유지. R6.2 엄격 목표 미달을 PASS로 변경하거나 측정오차를 입증했다고 주장하지 않는다. 울트라 미세 차이만을 줄이기 위한 무근거 추가 고도화/프레임 탐색/반복 1차 실측은 권고하지 않는다. 설계자 판단으로 동일 산출물의 기존 부하 시험 증거 수집을 우선 고려; 진행 선택 시 별도 제한 승인, 실제 부하 및 안전/identity/복구, 기존 목표/미해결 항목 유지. 이번 문서는 결과 검토 및 권고이며 추가 구현/빌드/서명/설치/시험 승인 없음. EOS/in-flight/C08/C09/과거 raw 및 전체 HOLD, Stage2/3 잠금 유지. 검증자 제품/runner 변경 없음.
