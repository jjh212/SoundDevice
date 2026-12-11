# R6.1 결과 — 52 frames 수신 우선순위 비교
[English](R61_RECEIVER_RESULT.md) | 한국어

2026-12-11 KST. 설계자 기준 52 frames, Bit-perfect 절대조건. 48k PCM16 stereo exclusive/event, NORMAL→HIGH 각60초, 동일 R5.2 signed driver 및 동일 R6.1 tester, 7 credits/MMCSS Pro Audio, 별도 유튜브 출력·비통제 부하, DSD512 동시 미시험. user build 1회, driver build/sign 없음, 원제품 파일/live endpoint 복구 보고(loaded-memory attestation 아님).
Runner 45d5eb09c337d42382bcb8819ad522837b266d65; driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb (R5.2); tester 7d16134651997b1fe695eebdf2bb9ea446e272b0.
ZIP STEP07_R61_Receiver_20261211-133324_7ca50d09.zip, 58543982 bytes, SHA256 07FA9E71F1DD71FEFBAEE2C2B92BAD9009A7FDE4AE10A5E749FD8DC43583FF53.
Manifest 88C076BBB47776522D7F6A674A4EBDE310A48399ED0F7FAECE0049179B0ED568; BuildIdentity 8E3C425478C23E48B348573FA6027FF67C2F8EC49EC5ACD036066C6933BD1A59; RunStatus 50B8362A5B18912C3C36C4167BF338D65F146767D955D1B75334B5E2300367FD; SourceBlobs DF065871B2802924E8B1D427D151D2EF80B26BA06E74D65C9271160496048EDB; Trials 8BC07671266B9EDBFD15B3B85BFBDCC985F5FB0A431F03326630A3144ED4771D.
Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70; INF 96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95; CAT BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43; tester 9557BFB65ECCD7644B32D3CD8836401953B22A39467851F0048F8AECBB98BE4F.

|Metric|NORMAL|HIGH|
|---|---:|---:|
|Exact frames|2880072|2880072|
|Effective Hz|47999.0535111|48000.155205|
|Drift ms|1.1831|-.1940|
|Phase p2p ms|4.44263333333|14.3243|
|Jitter P99/max ms|.485266666667/.972866666667|.478666666667/.961666666667|
|Gaps >2T|0|0|
|B54|21384|10616|
|B55 / repaid ms|8309 / 556.5535|3708 / 249.3534|
|B56 / added ms|635 / 558.0807|293 / 249.3534|
|B58|14614|7379|
|T01 P50/P99/max ms|1.9965/2.6837/3.5666|2.0281/2.6329/3.2985|
|T12 P25/P50/P75/P95/P99/max ms|.0349/.0762/.3712/.4331/.4662/.7384|.0300/.0371/.0702/.4197/.5047/.7658|
|T02 P50/P99/max ms|2.1209/2.8559/3.6287|2.0864/2.7747/3.3958|
|T12 >.3ms count|18008|7769|
|CPU one core test process %|6.94032048|3.48291563|
|Peak WS bytes|29401088|29429760|
|Max private bytes|20221952|20262912|
|Max debt B56−B55 ms|3.4618|13.4235|
|Final debt ms|1.5272|0|


독립 원자료 재확인: manifest 78/78 크기/SHA 일치 및 manifest만 추가. 각 P2.bin 55386 records(2880000 token+72 zero tail frames) 전수 일치, record_seq/first_frame 연속, P1/P2 QPC observation 일치. 총 5760144/5760144. 현장 P1/P2/synthetic gate PASS, 변형/누락/추가/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed=0, B13=0, B40/41=3/3 각각, terminal5/3, accepted=published=55386, pending/inflight=0. P1 ETL 별도 독립 디코드 미수행. T01/T02 frame weighted (signal frames), T12 전 records, higher percentile. Phase P-P = 명목 P1 대비 위상오차 범위 (first_frame<2880000). Clock.csv는 완전 packet interval 55383 사용(부분 tail 제외), phase 분석의 범위와 다름. CPU 최초/최종 Resources 차분, 커널 단독 비용/장기누수 미판정.

HIGH T12 P50 51.3% 감소, P75 .3712→.0702ms, >.3ms 32.51→14.03%, T02 P50/P99 개선. T12 P99 .5047ms 및 phase P-P 악화. HIGH 부채 분석: B55/56 HNS value flags+eos_bytes*2^32, 누적 B56−B55. 첫 P1 기준 HIGH 최대 부채 13.4235ms at 47.3549886s, phase max13.5200667ms at47.3573534s, 부채0 at47.634055s(회수 약279ms). 전체 B55 cap1354 HNS 도달 336/3708, 회수 후 debt>4ms 구간22/347(6.34%). 단순 회수 상한 확대 근거 부족; 일시 부채 누적과 위상 최대점의 시간적 일치, 외부 스케줄링 원인 미확정. NORMAL 부채 max3.4618ms, end1.5272ms. HIGH 35~50초 구간 변동 증가, 끝까지 누적되는 clock drift 아님.

구현자 판단: R5.2+HIGH 유력 후보이나 1회 순차 A/B는 시간/외부 부하 교란. 재현성 확인용 역순 HIGH→NORMAL 비교 60초씩 1회, 동일 driver/tester 바이너리 재사용(no build/sign), 별도 출력에서 동일 영상 연속 재생, 의도적 탭 전환/탐색 없이 조건 변동 최소화. 외부 부하 통제 보장 아님. 기존 제품 소스 변경 없음. 신규 cap/회수값 조정 미수행. ZIP/바이너리 공개 미등록. 통합 단계 승인 미완.
