# ASIO A04 — C03 최소 안전 기한 회복 실측 및 비교 후보 동결
[English](A04_C03_RECOVERY_FIELD_RESULT.md)

2026-12-14 KST · 구현자 · 기준 8d78af3d146486e402371e1df918b13016b55011 · [C03 준비](A04_C03_RECOVERY_PREPARATION_KO.md) · [C02 결과](A04_C02_R3_FIELD_RESULT_KO.md) · [C01 결과](A04_C01_FIELD_RESULT_KO.md).
P01 PASS. H32/64/68 최종 비교용으로 C03 알고리즘 선정 및 변경 금지. 최종 제품 채택·A04 완료 승인 아님. C02/C05/A02/A03-C03/WASAPI 성공본 보존. S68/rate mapping, ABI/schema, PCM/ownership/IPC 유지. 이번 검수 중 제품 변경 없음.

## 증거
ASIO_A04_C03_20261214-174458_c525152d.7z.001~003, 141501845B, 3/3 SHA256 일치. libarchive 추출 1dir/28files(4 empty)/163857083B. 보존 소스 C03 6/6, C02 6/6, C01 4/4, C05 13/13 실제 재해시 일치(총29), runner b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70. 바이너리 원본 미제출, 해시 실행 기록만 확인. C02 host/C01 consumer 재사용 신원 일치. SDK 제한 소스/바이너리/원자료 비공개. Windows10.0.26300.0, VS18/MSVC19.51.36260.0/SDK10.0.28000.0, i9-10900K 10C20T, Balanced, 추가 외부 부하 지정 없음/배경 미통제. 17:44:58.1937731~17:48:12.9561240 KST. configure/build/R3ScheduleTest/H68 exit0, 오류0/경고13(7 C4324/4 C4996/2 LNK4104), 40 synthetic schedule PASS. 임시 등록 정리 확인 기록, 레지스트리 직접 조회 아님.

## 원자료 전수 검증
48k PCM32LE stereo actual H=S68, sample type18, min32/max4096/preferred128/granularity1, createBuffers0, logical latency68, QPF10MHz, host PID11656/consumer19588, stop0/child0/normal terminal1/fault0/write map denied1. 127066 P0/P1/P2 records 및 spans 전수 generation/half/position/frame/seq/epoch/proof/QPC 대응 검사, 8640488f=69123904B 각 P1/P2에 대해 기존 token reference 전수 비교(500000f chunk), 오류0/변형/누락/중복/역순/비정상 중단0. 정상 180.0092176초, short tail 없음. 기존 분석 코드와 동일 P01~06 정의: steady prefill/short tail 제외 127064 gaps, all 127065 gaps, >2T 및 max all, jitter abs(gap-T), fitted cadence/phase, T12/T02 span-frame weighted, prefill 제외, T01 prefill16.4498ms, CPU QPC difference/20 logical, 182 valid samples each. R3 통계 post-join 집계, 패킷별 부채 trace 없음. P1 steady min .7219ms, prefill gap .1784ms 제외. C03 최대 P2 gap7.6209ms의 해당 P1 gap1.5271ms, 이전/현재 P2-P1 .0097/6.1035ms. P2-only >2T15건(C01 15/C02 8); consumer/worker/OS 분리 불가. 최대 gap 이후 직전 phase ±.1ms 복귀는 3.7372ms/7 intervals, 단일 최대 사건의 관측이며 전반 회복 분포 아님.

## 판단 및 후속
C02 대비 peak debt -51.5%, cumulative repayment -43.2%, repayment count -40.9%, CPU -19.3%; P1 >2T4→1, P1 <T/2 0 유지, P1 max gap3.0721→2.8626ms, end phase .781867→.222567ms. 반면 P2 >2T12→16, excess12.2732→20.802267ms, max6.5203→7.6209ms, P99 jitter .645047→.652833ms 악화. C01 대비 P2 excess/short bursts/max/T02 max 개선이나 P99 및 CPU 열세. P2 심한 지연 자체를 해결한 것은 아님. C03은 제어 가능한 P1 시간축과 안전 간격, 부채 부담의 종합 개선을 근거로 설계자 요청 H32/64/68 비교용 동결 후보로 선정. C02의 P2 안정성 장점 및 C01의 P99/CPU 장점 인정, 배경 미통제/단일 표본이므로 일반적 우위나 원인 확정 아님. 다음 동일 C03 DLL/기존 host/consumer, 48k H32/64/68 S68 각각180초. 이미 있는 C03 H68 유효 결과는 보존하고 설계자가 명시한 3후보 동등 조건 시험에 포함. H72 신규 제외. 후속 rate/format/lifecycle/load, A05/A06, 권한 및 라이선스 OPEN. P01만 성능 gate. 더 이상의 무근거 스케줄러 반복 변경 없음.

## 수치 및 신원
| Metric | C01 H68 | C02 H68 | C03 H68 |
|---|---:|---:|---:|
| Actual acquisition s |180.0083439|180.0049716|180.0092176|
| P1/P2 frames each |8640488|8640284|8640488|
| P01 |PASS|PASS|PASS|
| P1 >2T |1|4|1|
| P2 >2T |16|12|16|
| P1 excess sum ms |.094467|.556367|.029267|
| P2 excess sum ms |38.023867|12.273200|20.802267|
| P1 steady gap <T/2 |205|0|0|
| P2 steady gap <T/2 |252|41|78|
| P1 gap p50/p95/p99/max ms |1.5373/1.6978/1.948737/2.9278|1.5080/1.8435/2.048340/3.0721|1.5094/1.8539/2.053137/2.8626|
| P2 gap p50/p95/p99/max ms |1.5349/1.7002/1.9501/8.4350|1.5068/1.8444/2.055340/6.5203|1.5083/1.8564/2.062437/7.6209|
| P1 abs jitter p50/p95/p99/max ms |.182633/.418767/.564633/1.511133|.240433/.463733/.634633/1.655433|.226667/.474233/.639170/1.445933|
| P2 abs jitter p50/p95/p99/max ms |.184433/.420267/.573333/7.018333|.240133/.471733/.645047/5.103633|.226733/.482333/.652833/6.204233|
| P1 fitted Hz/ppm |47999.952999/-.979193|47999.983541/-.342893|48000.019429/.404781|
| P2 fitted Hz/ppm |47999.942437/-1.199232|47999.981982/-.375378|48000.021074/.439038|
| P1 end/max abs phase ms |.901267/1.989367|.781867/3.628867|.222567/2.406933|
| P2 end/max abs phase ms |.934367/7.798400|.787467/5.844733|.229167/6.440300|
| P2 max-gap phase recovery ms/intervals |.1327/5|51.4651/40|3.7372/7|
| T01 p50/p95/p99/max ms |.0001/.0006/.0009/.1258|.0002/.0009/.0012/.1087|.0002/.0008/.0010/.0973|
| T12 p50/p95/p99/max ms |.0096/.0686/.0816/7.5043|.0176/.0723/.0985/5.4304|.0138/.0698/.0981/6.1035|
| T02 p50/p95/p99/max ms |.0097/.0691/.0822/7.5047|.0179/.0731/.0994/5.4312|.0140/.0706/.0988/6.1043|
| Reblock residence proxy ms |0|0|0|
| Host CPU s |2.421875|4.453125|3.531250|
| Consumer CPU s |.671875|.968750|.843750|
| Host/consumer CPU % all logical |.067271/.018662|.123695/.026909|.098085/.023436|
| Combined CPU % |.085934|.150603|.121522|
| Host sampled WS/private max MiB |105.84375/98.29297|106.53906/98.35938|105.88672/98.30469|
| Consumer sampled WS/private max MiB |95.73438/91.63672|95.76172/91.62891|95.76172/91.64063|

| R3 post-join counter | C02 | C03 |
|---|---:|---:|
| planned/entries |127062/127062|127065/127065|
| overdue |211|221|
| extensions |18509|18434|
| repayments |2357|1392|
| repaid ticks |3334669|1892699|
| peak debt ticks |33046|16015|
| end debt ticks |0|0|
| max wake late ticks |21510|21168|
| QPF |10000000|10000000|

| Evidence | SHA256 |
|---|---|
| .001 |5b67fb956b9454b3ca255c95afd9d83c5d6c38299f2c376c7585b00c1b918d07|
| .002 |b7ca71715fcabfc4dbe0b097ff361eec22cded991482c785bd96c50c6dec8d8d|
| .003 |a72492bff2b677d47f842c2263cca783f7fd831debc5838c19ca64741f713e32|
| Concatenated archive |63b38b32e6bed5bbc406b4da6267baf6e000d51960739a61b0fe95fdd6af0f84|
| Context.txt |6b42660bff15e25cab0c1bf9ac6402d84370bdc7a64bc566bfe39390425d1a04|
| Matrix.csv |f39f772b544ea61bbb8598f76d78728964470306fa3a0d21cf955a5fa0d55b1a|
| SourceHashes.txt |d0cc5858eae1591b77cdb10837f39fb9fa1181c7ff7601d56e25bfa2a7f03bfd|
| BinaryHashes.txt |668124046cc5dadedd147e0f98544ac49131e878ec60e5ca4acf1bb0592d2ee5|
| FrozenC01Hashes.txt |038702592195abac03f76681137a20b04c87e3603f45a39f753e4ea6bc406f0d|
| FrozenC02Hashes.txt |d2bc622bb1eca986b1c24b55a4722c64a6eb0f4e9d30da2ff67bef131315aa90|
| FrozenC05Hashes.txt |305f7634b896cc28cae7552ef7e3e344ed7703d4c77e0843e0c16a72a41b9051|
| R3Stats.txt |6ced42ee8974742709fe5f257ed6cfd9aea85453f754733e96e2db5008f72d1a|
| P1.pcm/P2.pcm |4cbd295c375bfac1c1a18b68bfe7dd8872ee6df8d0fc16914b939021e88283f9|
| P1.csv |01b979f08e37489286fd5f751055fc1440ae7bf6f76522dcfafeda3f17edacda|
| P2.csv |ad237fd0f8682b8838cc1ace1b9263dc738a6c6856bae00708f557936bbe5de4|
| C03 DLL (reported) |453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8|
| Reused C02 MeasureHost.exe (reported) |dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97|
| Reused C01 MeasureConsumer.exe (reported) |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
| R3ScheduleTest.exe (reported) |af6692e59bb945bf760aa0460c24f743a31e80f15a6a226467a1f4c1b11f47bc|
