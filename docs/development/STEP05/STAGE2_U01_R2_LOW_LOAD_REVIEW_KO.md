# STEP05·06·07 — U01-R2 2차 저부하 실측 독립 검토 및 비교 판정
[English](STAGE2_U01_R2_LOW_LOAD_REVIEW.md)

[제출](https://github.com/jjh212/SoundDevice/blob/a8413a63084ec654bfca776a3afbb4b0723d6de5/docs/development/STEP05/STAGE2_U01_R2_LOW_LOAD_RESULT_KO.md), [확정 지시](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE_KO.md), [1차 독립 검증](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md).
**2차 수집 완료 확인, PCM 시험기 결과 45/45, 정상 screen44/45, 연속성 미달1건, 전체 HOLD.** 추가 반복 실험 불필요.

## 독립 확인
- 제출 HEAD a8413a63084ec654bfca776a3afbb4b0723d6de5; 02fd6504→제출은 한영 결과서2개 추가뿐. 승인17591b0a→제출 product/e02 tree 비절단 44/44 일치, 2차 실행기 blob c1d21c1611d9bb807b70174251f309c199346889 동일. 기존 연구 브랜치 동결 신원과 개발 tree 차이6개는 기존 기록 유지; 현장에서는 동결 바이너리 재사용 경로.
- 사용자 제공 실제 콘솔 붙여넣은 텍스트(1)(20261211-145326).txt 532줄 직접 검토. 승인56443527→981dbab5 연결/이전 종료·복구 검사, 이전 ZIP2개 및 marker 보존, runner SHA 검증 후 실행 명령 기록 확인. 45개 P1/P2/exact 행 직접 집계 각각55,641,739, PASS45/45; screen44/45, A52만 false. Clock 45행, gaps_over_2T 합1, B53 합0. 최종 콘솔 EXIT0, NORMAL44/45 CONTROLS3 STATE=HOLD COLLECTION=COLLECTED_REVIEW_PENDING RECOVERY=ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED, ZIP SHA256 47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534 확인.
- 분할 파일2개 Library 목록 실제 크기314572800/275206710 일치, raw materialize 양쪽 권한 거부. 따라서 ZIP/manifest991개/실제 SYS INF CAT EXE 재해시, 2차 P2 재생성 및 terminal/ETL 독립 decode 미수행. 제출서의 driver1cc792f2, tester f9db0a61, 바이너리 4개 고정 SHA 일치, parser0, build/sign false, reuse true, A52 payload exact8640060, 오류0은 구현자 원자료 검수 보고와 console 일관성 확인 수준. 실제 동일 바이너리 독립 원자료 판정 HOLD. 기존 endpoint GUID 변경/라우팅 미확인 유지.

## 수치 비교 (동일180s, 제출 숫자 산술 대조)
|frames|T02 P50/P99 1→2 ms|Jitter P99/max 1→2 ms|abs ppm 1→2|R2 2차|
|---|---|---|---|---|
|52|2.1101/2.8426→2.0946/2.7982|.483867/1.202967→.480067/1.109167|1.522792→1.812801|초과|
|72|3.0328/3.3613→3.0338/3.3716|.5009/1.0039→.5011/.9531|1.002785→.717783|충족|
|480|19.9917/20.5549→19.9972/20.5490|.5989/.9661→.5929/1.0427|.460581→1.157285|초과|
|4800|199.946/200.5258→199.9683/200.5658|.6749/.9382→.6299/1.1022|.751528→1.269040|초과|
전체 T02 P50/P99 모두 R2 이내. R2 1/4 유지(미디어→저지연), R6.2 A52 수치 5/13 이내(1차4/13), 연속성 별도 FAIL. A52 gap2.1925ms, 2T2.1666667ms 대비25.833us 초과(제출 QPC 값 기준 산술 확인, raw 미접근). 1차 3건→2차1건, A52 B53=0 및 A72 B53 1→0. A52 tester 단일코어 CPU7.7211→6.77547% 보고. 저부하 인과·통계적 유의성·아날로그 팝 결론 금지. R2 max jitter 미달 A52 +109.167us, A480 +42.7us, A4800 +102.2us 및 P99 +29.9us. 성능/연속성 목표 완화 없음.

## 후속
2차 수집 목적 달성. 제품/시험기/실행기/원자료 동결. 새 실측·빌드·재서명·부하 감시·추가 고도화 지시 없음. 구현자는 기존 원자료 중 신원·Trials/Context/Clock/Results/terminal 및 A52 trace/P2를 직접 접근 가능한 소형 기존 증거 패키지로 제공(개인 Library 루트 또는 현재 검증 대화 첨부; 공개 Git에 원자료/개인정보 금지). 새 측정 없이 기존 자료만 이용. 검증자 접근 문제로 설계자에게 현장 재작업 요구하지 않음. 3차 동일 시험 고부하 진행은 설계자 결정에 따른 별도 승인으로 진행 권고(현재 3차 잠금); 2차 PASS 위조 금지. EOS/in-flight/C08/C09, 과거 raw/driver-only/pool/MDL/leak/라우팅 잔여 HOLD 보존. 전체 HOLD. 검증자는 문서만 등록.
