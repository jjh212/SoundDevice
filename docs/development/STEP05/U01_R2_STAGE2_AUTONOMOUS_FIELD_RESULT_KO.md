# STEP05·06·07 — 2차 저부하 통합 실측 실패 기록 및 산출물 등록
[English](U01_R2_STAGE2_AUTONOMOUS_FIELD_RESULT.md) | 한국어

2026-12-12 KST. 목적함수: 기존 PCM 무손실·최저지연 성능 보존 및 공급 안정성 확보. [일괄 수행 지시](U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md). 1차 생략, 2차 FAIL/HOLD, 3차 금지, STEP08 대기. 본 기록은 실패 실험 보존이며 중간 승인 요청이 아니다. 설계자 지시: 실험·결과·산출물은 반드시 Git에 등록·기록한다.

## 실험 및 원본 신원
- 제품 후보 [532154898b0440741345ec999798a68a61e8526c](https://github.com/jjh212/SoundDevice/commit/532154898b0440741345ec999798a68a61e8526c), runner [8027679058725e0f7f40a2f04109562b6a4726e2](https://github.com/jjh212/SoundDevice/blob/8027679058725e0f7f40a2f04109562b6a4726e2/docs/development/STEP05/Run_U01_R2_Stability_Stage2.ps1), blob d9f778b2c80984141b3b11c621978251568136d4. 기존 59e20316c12804b7e0e7493292f246f359afcd5c 및 B25 단독 bbb0b60bc1d60e93c238fde41edabfee7b4367fa 보존. 기존 R5.2 floor 이전의 의도적 wake 제한 및 B25 C02 추가 적용.
- 원본 STEP07_U01_R2_Stability_S2_20261212-030647_8211bdaa.zip, 595558829 bytes, SHA256 7A7344AE9F0CB792A2DE9BE28065D213D4EF055CF971359B32F95F904ED0520E (복원본 직접 재해시/현장값 일치). 분할 원본 두 개의 정확한 크기/해시 및 주요 산출물 실제 재해시 [ArtifactIndex.csv](evidence/U01_R2_S2_20261212-030647/ArtifactIndex.csv). ZIP 항목 1018, FileHashes.csv 제외 1017/1017 크기 및 SHA256 직접 일치, 미등록0. 원본 manifest SHA256 E58E4EBE9C54FF9DE8DDECCA57147323FB0173B98FB16D9027C3948B5204394A.
- 현장 Windows parser 0, 기존 tester EXE 재사용, driver 증분 빌드 및 동일 기존 7일 signer 서명 성공 보고. 4모드 각 180초, B39+C01 2회 각3초, 제어3, 보완 142.3477027초≤180초. 외부 저부하는 설계자 선언 기준; 실제 부하량 독립 입증 아님. 전체 계획843초, 통과 signal663초.
- [TrialSummary.csv](evidence/U01_R2_S2_20261212-030647/TrialSummary.csv)는 원본 Trials.csv 45행의 선정 지표 전사(일부 표시 자릿수 정리), 원본 대체 아님. 45/45 PCM 정확성 보고, P1/P2/matched 각각 55,641,739 frames. Results.txt 45개 직접 합산: modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap records/P0 errors/ETW lost/malformed 모두0. 실제 P1 ETL 및 P2 payload의 독립 재디코드는 이번 기록에서 하지 않음.

## 성능 판정
정상 screen 44/45, 제어3/3. A52 실패. A72/A4800의 장기 성능 목표도 미달, A480 within. 44/45를 장기 성능 합격으로 사용하지 않는다.
|case|이전→이번 T02 P99 ms|이전→이번 jitter P99 ms|이전→이번 jitter max ms|>2T|
|---|---|---|---|---|
|A52|2.8253→2.9095|.484167→.491967|1.277467→1.331867|1→5|
|A72|3.2324→3.2252|.5011→.5006|.9700→1.0148|0→0|
|A480|20.5021→20.5368|.5621→.5909|.9701→.9253|0→0|
|A4800|200.5602→200.6914|.6403→.7741|.9549→1.0106|0→0|
|B05|2.8893→2.9443|.509365→.509365|.963465→.803765|0→0|
|B12|2.8340→2.9584|.520865→.542365|1.219965→.739665|2→0|
|B25|3.6120→3.6482|.5642→.5281|2.3536→.8555|1→0|

A52 phase p-p 8.956033→1173.9099ms, effective 47692.0254298Hz (-6416.13687855ppm), drift1162.3496ms. B56 added 5770.323ms - B55 repaid 4607.8261ms = 1162.4969ms, drift와 0.1473ms 차이; B56=6475, B54=92584, B58=0. 강한 clock debt 상관. 신규 floor clamp 후 관측된 심각한 회귀. B01/B05/B12/B16/B20/B24/B28/B32/B35도 -1.96~ -3.72% 주파수 오류. B12 gap0은 공급률 악화로 성공 아님. B25는 3초 screen gap0/192002.843064Hz; 제한적 개선 증거, 장기·인과 확정 아님. B31(고부하 generation branch) 해결 입증 없음. 동일 실패 후보 반복 금지. 기존 보호 및 정확성 보존, floor clamp 원복 후보 우선 검토; 아직 수정하지 않음. A4800 지터 악화 별도 미해결.

## 안전 복구
기존 signer 0E68E3B06A37FF62454387597B7BB463242015CB 재사용, 신규 발급0. 기존 signed rollback SYS 그대로, INF DriverVer 12/10/2026,22.12.19.852→12/10/2026,0.0.0.1, 신규 CAT. 현장 byte-exact 역치환/stripped SYS 동등성 기록 유지. staging-only oem104.inf, 기존 binding 및 endpoint 불변 확인. 실제 복구 최종 설치 SYS/INF hash 정확 일치, oem104.inf, ROOT/MEDIA/0002, service Running, 동일 friendly name의 live endpoint 확인. 그러나 endpoint ID 불일치 (690a…→372f…); 앱 라우팅 및 원래 endpoint 복원 미입증. 원시 exit2, STATE=HOLD, COLLECTION=RECOVERY_HOLD, RECOVERY=DRIVER_FILE_RESTORED_ENDPOINT_HOLD 불변. 이전 동일-INF 패키지 선택 실패는 해소됐으나 endpoint 회귀 미해결. 현 설치 상태는 현장 종료 기록이지 현재 실시간 재검사 아님. 보호/복구 gate 완화 금지.
## 보존 및 다음
원본 ZIP/분할본 및 내부 파일은 사용자 현장과 제출 파일에 보존. Git에는 결과·실험 식별·산출물 해시 인덱스·45행 파생 요약 등록. 현재 연결에서 대용량 원본 ZIP/ETL 및 실제 바이너리 파일을 release/LFS로 전송하는 기능 없음; Git에 원본 바이트를 올렸다고 주장하지 않는다. 원본 archive 및 전체 manifest의 SHA256으로 산출물 신원을 고정. 후속 실험도 각 원본/소스/runner/바이너리/로그/결과의 식별자와 해시 및 실패를 보존하고 동일 기록과 연결한다. 3차 금지, 2차 불합격 후보 재실행 금지. 신규 실험/빌드/설치 없음.

## 정정 — 분할 원본 인덱스 (2026-12-12)
검증자 지적에 따라 현재 제출본 직접 재검사. 최초 등록 .001 크기 302956544 및 SHA256 504F7C1CA97A95EDB73EB8FAAFA21F996FDABD320B627736302D4A1A2EE41760는 구현자 등록 오류. 현재 실제 .001 314572800 bytes, SHA256 C22B61DB4C6B93418B19349A70373F74085F65B86B80EDBC2757BD3245516CE0. .002 280986247 bytes 및 기존 SHA256 B712B4AF96ADEEE5DDEC36C3E54642BCB2F874E7B4DCAE29C2F4E729F261FDE4 일치. 두 분할본은 보존 결합 7z의 각 구간과 일치(총 595559047 bytes). 복원 ZIP SHA256 기존값과 일치; manifest 1017/1017 크기·해시 재검증 일치, manifest만 추가. 인덱스의 manifest 크기도 99074 bytes로 보완. 이전 등록 커밋 보존, 이 정정은 원본/성능/복구 판정을 변경하지 않음. 검증자의 독립 복원 및 판정은 별도.
