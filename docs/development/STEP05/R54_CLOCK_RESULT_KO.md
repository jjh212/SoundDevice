# R5.4 결과 — 52 frames Bit-perfect PASS, 종합 성능 목표 미달
[English](R54_CLOCK_RESULT.md) | 한국어

2026-12-11 KST. 52 frames 울트라/저지연 기준, Bit-perfect 절대조건. 48k PCM16 stereo exclusive/event, 60초 1회, 7 credits/MMCSS, 별도 유튜브 출력 비통제 부하, DSD512 동시 미시험. 52만 cap3625 HNS, R5.3의 나머지 불변. 실제 빌드/시험서명/설치 및 원제품 파일/live endpoint 복구 성공 보고(loaded-memory attestation 아님), 사용자 모드 재빌드 없음, 여러 TU 재컴파일. ZIP/바이너리 현장 보존.

Runner 36ec01d471d3bfb060b368999665a2c6c133ab97; driver e1f5869da2c78bacf0e3bd56ab6ed94db3256c5b; tester c7957b34036a04395123fe29b1f2ed7ff64913f0.
ZIP STEP07_R54_Clock_20261211-132414_fd300bb2.zip, 30238173 bytes, SHA256 9B4EA2C794DBFC090DF2AF93D94E615F2E367F0898E59A894798D6C103173175.
Manifest E6E266AAEE9ECD4C6A81662966B1773E075DE5ED23A427617E19025B8171CE6C; BuildIdentity 181FD4E1379C2F2B9D0EF2C173A3B86738574FEE83311C143287579F94F9E72B; RunStatus 24995B667E456C83725005E78C6C97B5683B0533EEF4D27BF985629C055355C6; SourceBlobs DED6F4957A5A13A3487A7807277FB180CC2F2CB6F6C2071805F30D711732E27B; Trials 0C8A78666FE0A10B73E5885FC4828A15343E13C1C0AC6ADDD5D0326C96249178.
Signed SYS 56700EB53CEF1131609CF4BFE13793BBF35C8583706875170B093BC606AFBEF3; unsigned SYS 67CE4AC4A8DAB4326E07583979E10042150C21638B9865A4333DB0640F82943E; INF 4682C4DDD6FAB8953D87DA64A0642E44BBCDDAC6B820761C1A3D3925CFC351F3; CAT 15D890BBAABABAECA7916964AFE539617B1923D3A4F4240413D042EA22212AE6; tester B6A418C7F92D1E48B06F367E0B605990B132E30519594EE7E47ABB53D9406402.

|Metric|R5.2 60s|R5.3 60s|R5.4 60s|
|---|---:|---:|---:|
|Cap HNS|4000|3250|3625|
|Exact frames|2880072|2880072|2880072|
|Effective Hz|48000.3076909|47999.3011898|47999.4635903|
|Drift ms|-.3846|.8735|.6705|
|Phase p2p ms|4.9397|8.30633333333|5.76993333333|
|Jitter P99/max ms|.483866666667/1.27986666667|.488466666667/.990566666667|.480966666667/1.29756666667|
|Gaps >2T|2|0|1|
|B58|15423|10392|13485|
|T01 P50/P99/max ms|1.9964/2.6991/3.4316|1.9993/2.6693/3.4101|1.9958/2.7064/3.3938|
|T12 P50/P99/max ms|.0777/.4689/.7489|.0747/.4694/.7566|.0786/.4756/.7338|
|T02 P50/P99/max ms|2.121/2.8639/3.6639|2.1185/2.8533/3.521|2.1212/2.859/3.4305|
|Test process CPU one core %|6.70571|6.52482745865|6.81009718083|

원자료 직접 확인: manifest 64/64 크기/SHA 일치, manifest만 추가. P2.bin 55386 records, 전체 2880072 frames(2880000 synthetic token +72 zero tail) 오류0, record_seq/first_frame 연속 및 P1 QPC observation 일치. 현장 P1/P2 exact, 변형/누락/추가/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed 0, B13=0, terminal5/3, accepted=published=55386, pending/inflight=0. P1 ETL 별도 독립 디코드 미수행. T01/T02 signal-frame-weighted, T12 전 records, higher percentile, QPC10MHz. Clock.csv 55383 intervals, min/max gap .7544/2.3809ms; phase nominal-relative P1 p2p. CPU 최초/최종 Resources 차분, peak WS29413376, private max20230144 bytes, 커널 단독 비용/장기 누수 미판정. B54=24187, B55=11053/738.3448ms, B56=835/739.2239ms, B57=54 last .2705ms, B40/41=4/3.

Bit-perfect 절대조건 PASS. T01 P50≤2ms 달성. R5.3 제안 목표의 drift/phase/jitter P99/max/T12 P50/T02 P50/P99/>2T 미달. R5.4는 T02 max 개선, R5.2 클럭/위상 및 R5.3 최대 지터 대체 근거 부족. 단일 비통제 실험이므로 차이의 인과 및 재현성 미확정. 구현자 결정: cap 중간값 반복 선별 종료, R5.2/R5.3/R5.4 동결, R5.2 클럭 기준 유지. 후속은 기존 공급/소비 경계 원자료 분석 및 별도 근거가 있는 개선 요소만 검토. 기존 제품 소스 변경 없음, 통합 승인 및 실제 다포맷/부하 검증 미완.
