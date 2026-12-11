# STEP05·06·07 — 2차 저부하 독립 검증 및 클럭 회복 중심 계속 고도화 지시
[English](U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW.md)

2026-12-12 KST. [정정 제출](U01_R2_STAGE2_AUTONOMOUS_FIELD_RESULT_KO.md) @ 9069907cb205a5261b9f8d5e72ea973fc7a2ddd8. **원본 무결성 PASS, 공급 안정성 FAIL, 복구 HOLD, 3차 금지.** [일괄 수행 지시](U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)의 권한과 기준 유지; 중간 승인 부활 금지.

## 직접 독립 확인
첨부 .001 314572800B SHA256 C22B61DB4C6B93418B19349A70373F74085F65B86B80EDBC2757BD3245516CE0, .002 280986247B SHA256 B712B4AF96ADEEE5DDEC36C3E54642BCB2F874E7B4DCAE29C2F4E729F261FDE4 직접 계산 일치. 결합 7z에서 ZIP 복원 595558829B SHA256 7A7344AE9F0CB792A2DE9BE28065D213D4EF055CF971359B32F95F904ED0520E 일치. ZIP 1018 entries, manifest 99074B SHA256 E58E4EBE9C54FF9DE8DDECCA57147323FB0173B98FB16D9027C3948B5204394A, 전체 1017/1017 길이/hash 일치, manifest 자체 외 추가0. 초기 인덱스 오류 HOLD 해소.
45개 Results.txt 직접 합산 matched 55641739 frames, 보고 error counters0. A52 P2.bin 166155 records (312B stride), uint32 token seed2762450592, 8640000 signal 및60 zero tail 전수 직접 비교 오류0. 나머지44 payload 및 P1 ETL 독립 재디코드 미수행. 45 P2_observations.csv에서 정상 signal full packet P1 간격 직접 재계산: A52만 >2T 5건, 직전 record_seq 17247/51541/139151/140831/164373, gap 2.3369/2.3619/2.2723/2.4152/2.3582ms. A52 47692.02542983Hz, drift1162.3496ms, max jitter1.3318667ms. A72 max1.0148ms, A480 .9253ms, A4800 1.0106ms; B12 85777.83236551Hz gap0, B25 192002.84306361Hz gap0 max .8555ms. 원본 Trials/Clock/DelayMetrics의 보고 P99와 목표 유지(독립 percentile 방식 차이 가능). B56 added5770.323-B55 repaid4607.8261=1162.4969ms, drift와 .1473ms 차이; 이는 원본 집계 확인이며 ETL 이벤트 독립 재산출 아님. ValidBits A52 CSV1, Context16 재현. RunStatus exit2/RECOVERY_HOLD/DRIVER_FILE_RESTORED_ENDPOINT_HOLD. Before GUID690a…→Restored372f…, 원래 endpoint/routing 복원 미입증. 기존 signer 및 tester 재사용, 실제 파일 hashes manifest 일치. 현장 현재 상태/loaded memory 별도 미검증.

## 기술 판단 및 계속 수행
53215489의 실제 diff는 bbb0b60b 대비 floorWait clamp 추가: 예약을 처리 floor 뒤로 밀어 R5.2 wake lead가 보정할 수 있는 범위를 제한. 750us 실제 처리 보호와 조기 예약을 구분해야 한다. A52 및 여러 Ultra에서 심각한 clock debt 누적/공급률 회귀. 원인 전체 확정 아님. B58=0 자체 성공 지표 아님.
1. 실패 clamp만 우선 선별 제거하여 bbb0b60b의 R5.2 조기 예약 및 callback guard 복원; B25 deadline arm 보정은 제한적 개선 후보로 보존. 기존 1cc792f2/R5.2 및 모든 실패 후보 동결. 원복만으로 성공 선언 금지.
2. 핵심 방향: nominal deadline, 실제 wake excess, notify-return floor, 안전한 debt repayment를 분리하여 분석. 기존 P1 관측/제출/branch 집계로 gap 전후 및 debt 누적 원인 구분; 예약 오차와 실제 OS dispatch/notify/lock 지연을 혼동하지 말고 실제 근거가 있는 최소 hot-path 개선을 하나의 후보로 묶는다. 보호 제거, 임의 floor/lead/debt/timeout 튜닝, 프레임 증가, 신규 측정기, 목표 완화 금지. A4800 jitter 별도 분석, B31 고부하 원인은 미해결. 개선 가능 근거 없으면 그 한계 명시, 동일 실패 반복 금지.
3. 기존 R6.2 A52 T02 P99<=2.78ms, jitter P99/max<=.486/.953ms, abs ppm<=9.25, phase<=4.02ms, >2T0, PCM100%, 나머지 전체 기존 R2/R6.2 기준 유지. 정상 공급률과 안전한 recovery 모두 필수. 동일 signer/기존 측정기/일괄 권한 재사용. endpoint GUID 회귀는 기존 증거로 안전 복구 방법 검토; 정책/권한 변경, 강제 삭제, gate 완화 금지. 안전 확보 불가 시 현장 설치 중단하되 소스 고도화 계속.
4. 구현자 자율 고도화·자체검수·빌드·안전 준비·2차 실측 결과 일괄 제출. 1차 생략, 2차 FAIL/HOLD, 독립 합격 전 3차 금지, STEP08 대기. 검증자는 문서만 등록.

## 제출 실험설계 판정
[실험설계](U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN_KO.md) @ 1052b8a7ac79ff1445212b2e7efc498372c80165: 적합, 계속 수행. E01/E03 방향 승인, E02는 신규 구체 가설로 인정한다. 불변값 사전 계산은 누적 절대 deadline 정수식·수명주기·포맷·fallback 동등성 입증 조건이며 성능 개선을 보장하지 않는다. E04/E05는 실제 근거가 있을 때만 수정한다. 별도 계획서/중간 승인/원복 전용 실험 없이 단일 후보로 진행한다. 본 판단은 실험설계 적합이지 제품 합격 또는 추가 안전 권한 부여가 아니다.
