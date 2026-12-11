# STEP05·06·07 — U01-R2 1차 장기 통합 실측 독립 검토 및 증거 보완 지시
[English](STAGE1_ULTRA_R52_R2_LONG_REVIEW.md)

2026-12-11 KST. [장기 제출](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md), [장기 승인](STAGE1_ULTRA_R52_R2_LONG_DIRECTIVE_KO.md) @ ed68d74d0ef59f3337b3c94df6bd1e2fddbd6f7e. **정적 신원 PASS, 실측 보고 검토 완료, 독립 raw HOLD, 연속성 기준 미달 보고, 전체 HOLD.** 1회 승인 소진 보고; 재실행 불승인.

## 독립 확인과 제한
실제 검토 시작 HEAD product dc6b8614aca699c26e7efcee2751030633b551f7, research 67f3d5046c7d6d5426ad2bfca07e6963aa62b61a. Git recursive tree(비절단) product/e02 44개: driver 1cc792f2c234e2e0985143571127f1b17b3d6677 / runner 5c88d9926d3e34f20dfd7761648fd9168cee5504 / 제출 67f3d504 모두44/44 동일. 제출 source map의 DriverCandidate 및 TesterSource(f9db0a61f6a49137d9bf96bfddc85d07f9eae78e) 각44/44 실제 tree 일치. 실제 runner blob601a423c2aa9c4e97604a31200c0b7a944729a1d에서 180s A4, 보완180, 1회 marker, 60분 signer gate, reuse/build/sign false 기록, Stage2/3 잠금 확인. 이는 정적 확인이며 현장 안전/바이너리/marker 검증 아님. 라이브러리 .7z.001 314572800B/.002 277454709B 확인, raw materialization 양쪽 권한 경로 실패. ZIP 592027283B/SHA256 AA9F1A04A42E9355236A25C10C50A81E06BD1B11D0E175CB68DF2B1BD0CC6D7A, manifest994/994, binary reuse, 실제 restore, parser0, actual signer 및 원자료 decode는 구현자 보고이며 검증자 독립 확인 아님. A52 P2 전수 비교 보고, 나머지44는 tester/terminal/manifest; 독립 P1 ETL decode 없음. 일반 실사용, 실제 playback/route 미보고.

## 성능과 기능 판정(제출 숫자 독립 산술 대조, raw 미검증)
45/45 PCM, 43/45 정상 screen, 3/3 제어, 843s 수집/660s screen pass, 보완145.6422622/180s, 358971 records/55641739 frames, cleanup45/45, B11/B13=0 보고. A52/B05 continuity false/exit1, 2T 초과 총3; A72 B53=1은 별도 관측(정상 screen pass라고 recovery0으로 해석 금지). 수집 Exit0 != 제품 PASS. deliberate fault6/4 정상시험과 구별. in-flight/EOS 증거 아님.
|frames|T02 P50/P99/MAX 60→180ms|jitter P99/MAX 60→180ms|abs ppm 60→180|R2 180|
|---|---|---|---|---|
|52|2.1221/2.8407/3.5628→2.1101/2.8426/3.79|.476167/.945567→.483867/1.202967|2.181726→1.522792|EXCEEDED|
|72|3.0317/3.4209/3.9804→3.0328/3.3613/4.1714|.5013/.8988→.5009/1.0039|3.786747→1.002785|EXCEEDED|
|480|19.9928/20.515/21.0121→19.9917/20.5549/21.3536|.5682/1.3674→.5989/.9661|7.639665→.460581|WITHIN|
|4800|199.9519/200.5529/200.7437→199.946/200.5258/200.9723|.756/.8686→.6749/.9382|2.447418→.751528|EXCEEDED|
T02 P50 delta -12/+1.1/-1.1/-5.9us; P99 all within R2 4/4/21/201ms. All four ppm within R2; R2 numeric 1/4 modes, A72 max jitter +3.9us, A4800 jitter P99 +74.9us, A52 max jitter +202.967us. A52 R6.2 numeric 4/13 within (T01 P50/MAX, jitter P99, ppm), 9 exceeded; continuity separately failed. PhasePP 4.099633→5.994467ms. A52 CPU one-core tester 8.39535→7.7211%, min margin .2083→.1596ms, debt reconstructed max3.1836→5.2006ms, final0. Different span/load; no causal or measurement-error conclusion. B05 short 3s not long approval.
2T exceedance calculated from reported gaps: A52 packets22359→22360 2.1762ms (+9.533us over 2T),33735→33736 2.2863ms (+119.633us); B05 896→897 2.2211ms (+44.229us over 2T,48/44.1k). Small absolute exceedances still continuity failures under fixed contract; no PCM loss/analog pop proof and no inference of permanent regression. Preserve thresholds.

## Confirmed metadata defect D-U01-R2-META-01
Actual long runner lines467,478,541,623–639,665: [int]$valid format parameter used in invocation and Context gate before reused as boolean (coerced 0/1); CSV ValidBits then wrong. Old runner blob3e30cde755f2ba042be1cce9540fad08fd8e0e32 lines624,780,822 same defect. Reported 11 Ultra rows in each affected scope require original Context comparison; raw count not independently confirmed. Does not establish incorrect actual negotiated format. Later regression baseline checks using ValidBits would be invalid unless resolved (long runner lines647, locked stage). Do not edit original CSV; separate evidence map. Future runner correction limited to distinct variable and baseline provenance mapping, separately reviewed before any authorized later execution.

## 구현자 전달 지시
기존 R2 후보/시험기/runner/원자료/목표 동결. 기존 장기 실행에서 추가 원자료 접근 가능한 검증 패키지(기존 ZIP SHA, manifest and relevant entries, actual identity/reuse/marker/restore, Trials/Context/Clock/DelayMetrics/terminal and A52/B05 adjacent P1 QPC + relevant Boundary/observations, A72 B53 evidence, full PCM verification provenance including remaining 44 evidence boundaries)를 확보해 검증자가 직접 읽을 수 있는 경로로 제출; 개인/보호자료 공개 금지. 별도 원본 보존형 11 Ultra Context→CSV format mapping, A52/B05 3건과 A72 B53의 기존 trace/source 근거 분석만 수행; 원인 미확정이면 명시. 제품/시험기/runner 수정·신규 측정·재실행·빌드·서명·설치 금지. 설계자 추가 현장 작업 요구 없음. 기존 R5.2/R6.2 및 R2 목표 유지. 목적함수에 직접 필요한 후속 판단만; 재실험/무한 최적화 권고하지 않음. 장기 보고의 연속성 미달 때문에 Stage2/3 진입 승인하지 않음. 최종 채택/고도화 종료는 설계자 판단, 범위 내 독립 승인 별도. EOS C02/03/04, C06 in-flight, C08/C09, 과거 raw 및 driver-only/pool/MDL/leak 근거 OPEN/HOLD 유지. 전체 HOLD. 검증자 소스 변경/현장 실행 없음.
