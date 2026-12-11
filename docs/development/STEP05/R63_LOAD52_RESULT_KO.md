# R6.3 결과 — Bit-perfect 3/3 PASS, 추가 CPU 부하 가설 선별 HOLD
[English](R63_LOAD52_RESULT.md) | 한국어

2026-12-11 KST. 52 frames, 48k PCM16 stereo exclusive/event, NORMAL/Pro Audio, 7 credits, 기존 부하 worker 0→1→0 각10초. 동일 R5.2 signed driver 재사용, user build1/driver build0/sign0. 유튜브 별도 출력 확인, 외부 부하 통제 미확정, DSD512 동시 미시험. 원제품 파일 및 live endpoint 복구 보고(loaded-memory attestation 아님).
Runner c547d4e966fef7391a0e951d95458811418d4e3a; driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb; tester 517c6722aa15cd9c2731ca085bd98c90263e6b01.
ZIP STEP07_R63_Load52_20261211-135444_5ba3702b.zip; 14908489 bytes; SHA256 2DDDF899CC31A829084F3195389A840C1FCCDDBE6DF5D416CB52B16558E174DB.
Manifest 1BD9DFEF70B20FE4E01BDD066DA82969850CFE23CDB2D02EB23CA0B41A416089; BuildIdentity 647412ECFD5484D7763595E72CF0916F6E780D9253404DF67D0B72951B697461; RunStatus 583C1B30FD8C8B531C69B1481504528B3D2C4B66088A06929E6A525CCCFB99ED; SourceBlobs 9125F31D1C1CE783CBB1D3CC32889EF33C06F5B2566107001643C843ED1EBD53; Trials 5C536BD41075F211A6365376A7BF903B572E6E94D82C8B6CEA692D6FA0086A3E.
Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70; tester 35E525C96967A8636B6D7E326CF155637661C8FFEC776758AB1CDEDC8870976C.

|Metric|A1 load0|B load1|A2 load0|
|---|---:|---:|---:|
|Exact frames|480064|480064|480064|
|Effective Hz|48002.7498045|47999.3395625|47995.3014793|
|Drift ms|-.572733333334|.137566666666|.978766666665|
|Phase p2p ms|1.33673333333|6.84926666667|4.6324|
|Jitter P99/max ms|.491866666667/.917766666667|.450966666667/.935766666667|.493566666667/.914166666667|
|Gaps >2T|0|0|0|
|T01 P50/P99/max ms|2.0433/2.6499/3.0351|2.1103/2.6082/3.0091|2.006/2.7095/3.3435|
|T12 P25/P50/P75/P95/P99/max ms|.0051/.0058/.0069/.022/.0384/.5323|.0062/.0348/.0451/.0733/.0994/.1962|.0293/.0638/.3455/.4303/.466/.7351|
|T02 P50/P99/max ms|2.0516/2.6651/3.2169|2.1454/2.6308/3.0159|2.1169/2.8854/3.5442|
|T12 >.3ms count|16|0|2575|
|B54|337|3809|3316|
|B55/repaid ms|0/0|620/36.2229|1219/81.9908|
|B56/added ms|0/0|45/36.2229|93/82.7887|
|B58|337|2222|2265|
|Test process CPU one core %|1.855991547|101.368260874|7.420240870|
|System busy %|6.751218003|8.635485118|3.695971546|
|Peak WS bytes|14307328|14303232|14278656|
|Max private bytes|5091328|5079040|5046272|

원자료 직접 확인: ZIP SHA256 일치, manifest 95/95 파일 크기 및 SHA256 일치(추가 manifest만). 각 P2.bin 9232 records ×52 frames, 480000 synthetic token+64 zero tail frames 전수 정확, record_seq/first_frame 및 P1/P2 QPC observation 일치. 합계 1440192/1440192. Results.txt 각 P1/P2 및 synthetic gate PASS, PCM 변형/누락/추가/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed=0, accepted=published=9232, terminal5/3, pending/inflight=0. Branch13/53=0. P1 ETL 별도 독립 디코드 미수행. T01/T02 signal-frame weighted, T12 전체 레코드, higher percentile; phase는 nominal-relative P1 signal records, clock은 9229 complete intervals. CPU는 Resources 처음/끝 차분; B는 추가 worker 포함, 커널 단독 비용 아님.

선별 판정 HOLD: B의 T12 P99 및 B58은 A2 대비 개선됐으나 A1 대비 악화. B의 >.3ms 비율 0%, A1 0.1733%, A2 27.8921%. 사전 기준(두 대조군 대비 P99/late/B58 개선) 미충족; A1 이미 저지연이라 외부 상태 교란 분리 불가. CPU 부하 증가 자체를 개선의 충분조건으로 입증하지 못함. C-state 인과/코어별 스케줄링 미확정. A1과 A2의 동일 설정에서 P99 약12.1배 차이. A1은 추가 worker 없이 T12 P50 5.8µs, P99 38.4µs 달성, 단일10초 결과이며 장기 유지 보장 아님. R5.2+NORMAL 유지, 인위적 부하/전원 설정 변경/추가 무근거 반복 시험 금지. 다음 후보는 직접 원인 관측(기존 자료 및 필요 시 스케줄링/idle/timer trace) 또는 실제 통합 요구 검증으로 제한. 제품 소스 변경 없음; 통합 승인 및 60초 부하/포맷/수명주기 미완. 원자료/바이너리 현장 보존.
