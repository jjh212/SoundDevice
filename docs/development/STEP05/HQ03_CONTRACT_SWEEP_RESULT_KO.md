# HQ03-R1 결과 — 1~100ms 계약 8/8 PCM PASS
[English](HQ03_CONTRACT_SWEEP_RESULT.md)

2026-12-11 KST. Runner 726490e3cd1feae3c16d35d50a65caa1580f9720, common tester source 527cad1efd600765e598b2d3415afbcb01a4c608. ZIP STEP07_HQ03_ContractSweep_20261211-154219_210067b3.zip, 188801341 bytes, SHA256 072E4B6801B77668B21399F9CF35703CE7FFC7DF6A320FD59D035C9194639358. FileHashes.csv 13A22E081CC9B5FB33F68630A0EF4931253853446DFE57EBA3FA1827C99090E5, 350/350 matched, manifest only extra. RunStatus C22C385A6E9969FB7C0A98864D4320A1BE421309FE7E6FD69B9B6BB4BFA056C4; Trials C2D48DB920112BD032EF9FC52F13ED26337848B9900E393B60687F2C694B26F3; Packages C6FA618FF34CDD14175756FE76D61DBAA1954C8BA010E635FCA0523D70C18D7F; Context 45F7B44B4CED82B5AD6207BC55E8D46E8ACBB6A71AE51B8319159FFF7FC4C03B; tester exe CEE2F63679E877D70BE07AD8FE6BC2C3D609A848B876FC9240134240D3D777CF.

[실험계획 및 수정](https://github.com/jjh212/SoundDevice/blob/726490e3cd1feae3c16d35d50a65caa1580f9720/docs/development/STEP05/HQ03_CONTRACT_SWEEP_R1_KO.md). 4800 frames/48k PCM16 stereo exclusive/event, 19200B payload, NORMAL/7 credits/worker0, 각60초. 공통 측정기 build1, 신규 driver build/sign7/7, 8/8 exact negotiation 및 PCM gate, 원제품 file/live endpoint 복구 보고. 각601 records, 2884800 frames(2880000 signal+4800 zero tail), P2.bin 독립 token 전수 23078400/23078400 exact, seq/first frame 및 P1/P2 QPC CSV 일치. 모든 modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW loss/malformed/P0 mismatch/status missing/pending/inflight0. Clock MEASURED 및 >2T0, B13/53/54/55/56/57/58=0 field report. P1 ETL 독립 decode 미수행. 1ms 기준 signed package 재사용, 계약 후보 선언 변경만. QPC10MHz, full signal600 packets/599 intervals, phase P-P는 P1 nominal relative range. T01/T02 signal packets equal4800 weighted, T12 all601, higher percentiles. CPU sampled cumulative process CPU delta one-core equivalent, 0은 sampled counter 증가 없음이지 실제 CPU 사용0 증거 아님. CPU 신뢰성 낮아 후보 선택 기준 사용 보류. 실제 thread wake 미계측. 6자리 표기는 물리 ns 정확도 아님.

|Declaration ms|Reported min/default ms|Effective Hz|Drift ms|ppm|P50/P99/max jitter ms|Phase P-P ms|
|---:|---|---:|---:|---:|---|---:|
|1|1.0204/10|48000.1110654|-.138600|2.31386178129|.173800/.642800/.913600|.968900|
|2|2.0181/10|47999.9100102|.112300|-1.874787804|.166700/.661400/.938500|.992100|
|4|3/10|48000.4469891|-.557800|9.31227369594|.159700/.622600/.763500|.855100|
|8|3/10|48000.3705404|-.462400|7.71959214574|.156700/.662000/.802800|.845200|
|16|3/16.0091|48000.2924893|-.365000|6.09352627934|.154800/.587000/.635000|.895600|
|32|3/32.0181|48000.1569020|-.195800|3.26879198709|.174300/.729900/.843900|.905800|
|64|3/64.0136|47999.7978239|.252300|-4.21200229239|.180200/.747900/.877500|.968200|
|100|3/100|47999.7725820|.283800|-4.73787404665|.190400/.657500/.805100|.879000|

|Declaration ms|T01 P50/P99/max ms|T12 P50/P99/max ms|T02 P50/P99/max ms|Tester CPU% one-core|System busy%|Peak WS B|Max observed private B|
|---:|---|---|---|---:|---:|---:|---:|
|1|199.852100/200.500700/200.739600|.068200/.281500/.479500|199.937800/200.551000/200.794000|0|5.558583|22937600|14290944|
|2|199.859800/200.437200/200.581100|.069300/.485400/.936500|199.965000/200.630300/200.953700|0|5.945630|22933504|14282752|
|4|199.866100/200.473200/200.719500|.063200/.460900/.501800|199.957900/200.537400/200.759200|1.634880|5.700457|22933504|14278656|
|8|199.898100/200.459900/200.556100|.053100/.180100/.633100|199.950600/200.515300/200.625300|.726701|6.019984|22974464|14282752|
|16|199.868800/200.395500/200.727500|.079800/.210900/.505900|199.947400/200.631400/200.825400|.934334|5.594632|22970368|14295040|
|32|199.868100/200.492000/200.747600|.077400/.421700/.491200|199.943600/200.620400/200.804200|0|5.289996|22921216|14303232|
|64|199.877300/200.556300/200.720900|.061200/.195900/.483600|199.951800/200.624600/200.784900|0|6.041967|22921216|14307328|
|100|199.882900/200.497900/200.706400|.069700/.405600/.460000|199.960500/200.630900/200.779300|.025954|6.093953|22958080|14286848|

Windows reported min 1.0204→2.0181→3ms(4~100ms 모두), default10ms(1~8ms)→16.0091/32.0181/64.0136/100ms. 선언값을 실제 하한으로 해석 금지. 이 host/format/API 조건 결과이며 Windows 일반 규칙 단정 금지. 16ms 지터 P50/P99/max 최고, 8ms phase 최저, 2ms abs drift/ppm 최저. 16ms P99/max는 HQ03 1ms 대비8.68/30.49% 감소; HQ02-B 1ms prior .5878/.6595 대비 차이는 .0008/.0245ms이고 phase/clock은 이전1ms가 더 좋음(.7828ms/.801335ppm). 따라서 선언 상향의 재현 가능한 종합 개선 미확정. 고지연에서 더 큰 계약이 일관되게 유리하다는 가설 미지지. 16ms 우선 지터 후보, 1ms 기준 유지, 8/2ms 보조 후보. 180초 비교는 1ms/16ms만 우선(구현자 제안, 미승인), 역순/반복 및 실제 DSD512 부하 확인 후 선택. 동일 frame의 실제 default 변경은 shared/exclusive compatibility 추가 고려. Ultra/Low Latency FIX 불변, Media 보류. 4800/contract 최종 승인 없음. 원자료/패키지 현장 보존, 재빌드 필요 없음(기존 서명 유효성/신원/복구 조건 충족 시). 실제 DSD512 동시 검증 미수행.
