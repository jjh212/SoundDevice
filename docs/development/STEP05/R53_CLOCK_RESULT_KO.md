# R5.3 결과 — 52 frames Bit-perfect PASS, 성능 혼재
[English](R53_CLOCK_RESULT.md) | 한국어

2026-12-11 KST. 설계자 확정 울트라/저지연 기준 52 frames 및 Bit-perfect 절대조건. 48k PCM16 stereo exclusive/event, 60초 1회, 기존 7 credits/MMCSS, 별도 유튜브 출력, 비통제 부하, DSD512 동시 미시험. R5.2 기반 52에서만 cap 3250HNS 적용. 실제 빌드/시험서명/설치 및 원제품 파일/live endpoint 복구 성공 보고(loaded-memory attestation 아님), 사용자 모드 재빌드 없음, 공통/드라이버 여러 TU 재컴파일. ZIP/바이너리 현장 보존, 공개 미등록.

Runner 13df7e3a5e7d0bd7c65ec8bf41a4459e894749c6; driver 714dfe34ebc2a107b104d5e77ef39ef8c23cc6e1; tester c7957b34036a04395123fe29b1f2ed7ff64913f0.
ZIP STEP07_R53_Clock_20261211-131617_6dd67436.zip, 30161670 bytes, SHA256 294DA3A04E62AC6317368B22AFE70D1FD11E3E289A503D222D8350D5CEC43ED9.
Manifest 080231D53242C2E0FE51524FC4B71843F61B45C6FC63B35471DBB19D6CFB5955; BuildIdentity 233893A90AA1BA874021B8787E89B0510F9558ABDEBFD605D5F5945F8ACB2AB0; RunStatus D0F8EF15A0DFF521BEB45FBA75F6A0EBBE78990A2106047E2FEEA1CDD05A4FE8; SourceBlobs C5404C98FD24DFA328EE4B162D1310D225451659198F0411BADC6D0C81D785BC; Trials 28240D47E518C0082BDFA1F5159B1DBBF67674AD2C8E9EB054EEBF3CC3F2335C.
Signed SYS 90B77F0F2BDB20E921B7323A430D1C2B184B3E01C22911FF83F9D198A45429D5; unsigned SYS F52787B8FBF587B9E932C54F6E9598BD60724518F6A93FC7A4421FA8605911E3; INF 50D29B7340BF3BA8B07A8A9BD93C037DB17D2CC8A6FAF9824645B2F275D502B2; CAT A24AEBE2E281A35F02CF1A79CEEE5DE7E2C16DE2DC21064529953D15BF8805D7; tester B6A418C7F92D1E48B06F367E0B605990B132E30519594EE7E47ABB53D9406402.

|Metric|R5.1 60s|R5.2 60s|R5.3 60s|
|---|---:|---:|---:|
|Cap HNS|2500|4000|3250|
|Exact frames|2880072|2880072|2880072|
|Effective Hz|47991.8440281|48000.3076909|47999.3011898|
|Drift ms|10.1964|-.3846|.8735|
|Phase p2p ms|71.6575|4.9397|8.30633333333|
|Jitter P99/max ms|.449466666667/1.03416666667|.483866666667/1.27986666667|.488466666667/.990566666667|
|Gaps >2T|0|2|0|
|B58|3676|15423|10392|
|T01 P50/P99/max ms|2.0093/2.7514/3.479|1.9964/2.6991/3.4316|1.9993/2.6693/3.4101|
|T12 P50/P99/max ms|.0617/.4695/.7846|.0777/.4689/.7489|.0747/.4694/.7566|
|T02 P50/P99/max ms|2.1065/2.8623/3.5737|2.121/2.8639/3.6639|2.1185/2.8533/3.521|

원자료 직접 확인: manifest 64/64 크기/SHA 일치, manifest만 추가. P2.bin 55386 records, 전체 2880072 frames(2880000 synthetic token + 72 zero tail) 전수 일치, record_seq/first_frame 연속, P1 QPC observation 일치. 현장 P1/P2 exact 보고, 변형/누락/추가/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed=0, B13=0, B40/41=3/3, terminal5/3, accepted=published=55386, pending/inflight=0. P1 ETL 별도 독립 디코드 미수행. T01/T02 signal-frame-weighted 및 T12 전체 records, percentile higher(이전 R5.2 방식 동일), QPC 10MHz. Phase nominal-relative P1 p2p over signal records. Clock.csv 55383 intervals, min/max gap .7543/2.0739ms. CPU one-core normalized test process 6.52482745865% (R5.2 6.70571%), peak WS 29401088, private max 20230144 bytes, 장기 누수 및 커널 단독 비용 미판정. B54=25371, B55=10974/715.9983ms, B56=805/716.7276ms, B57=54 last .2684ms.

R5.3 절대 PCM gate 통과. 지터 max≤1ms 및 >2T=0 목표 달성, R5.2 대비 최대 지연 개선. 그러나 abs drift .8735ms 및 phase8.3063ms는 제안 목표 .5/4ms 미달, jitter P99 .4885ms도 .45ms 미달. R5.2와 R5.3 모두 동결, 단일 비통제 run으로 우열 확정 금지. R5.2 클럭 기준 유지, R5.3 최대 지터 후보 보존, 제품 소스 미변경. 향후 후보는 동등 조건 비교 및 원인 분석에 기반, 무근거 조정/프레임 하향 금지. 모드별 최종 설정 및 통합 승인 미완. 
