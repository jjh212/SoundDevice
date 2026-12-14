# ASIO A04 — C03 minimum-safe recovery field result and comparison candidate freeze
[한국어](A04_C03_RECOVERY_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 8d78af3d146486e402371e1df918b13016b55011 · [Preparation](A04_C03_RECOVERY_PREPARATION.md) · [C02](A04_C02_R3_FIELD_RESULT.md) · [C01](A04_C01_FIELD_RESULT.md).
P01 PASS. Select and freeze C03 for final H32/64/68 comparison, not final product adoption or A04 approval. Preserve C02/C05/A02/A03-C03/WASAPI successes. S68/rate mapping, ABI/schema, PCM/ownership/IPC unchanged. No product change during review.

## Evidence
ASIO_A04_C03_20261214-174458_c525152d.7z.001–003, 141501845B, all three SHA256 match. libarchive extracted 1dir/28files(4 empty)/163857083B. Directly rehashed retained C03 6/6, C02 6/6, C01 4/4, C05 13/13 sources (29 total); runner b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70. No original binary submission; reported identities only. Reused C02 host/C01 consumer identities match. SDK restricted sources/binaries/raw data private. Windows10.0.26300.0, VS18/MSVC19.51.36260.0/SDK10.0.28000.0, i9-10900K 10C20T, Balanced, no imposed load/background uncontrolled. 17:44:58.1937731–17:48:12.9561240 KST. Configure/build/R3ScheduleTest/H68 exit0, zero errors/13 warnings (7 C4324/4 C4996/2 LNK4104), 40 synthetic schedules PASS. Registration cleanup reported, no independent registry inspection.

## Full raw verification
48k stereo PCM32LE actual H=S68, sample type18, min32/max4096/preferred128/granularity1, createBuffers0, logical latency68, QPF10MHz, host PID11656/consumer19588, stop0/child0/normal terminal1/fault0/write map denied1. Verified all 127066 P0/P1/P2 records and spans generation/half/position/frame/seq/epoch/proof/QPC correspondence. Each P1/P2 8640488f=69123904B fully compared to original token reference in 500000f chunks, zero errors/modified/missing/duplicate/reordered frames/abnormal interruption. Actual180.0092176s, no short tail. Same analysis and definitions P01–06: steady excludes prefill/short tail, 127064 gaps, all127065, >2T and max all, jitter abs(gap-T), fitted cadence/phase, frame-weighted T12/T02 excluding prefill, T01 prefill16.4498ms, CPU QPC difference/20 logical, 182 valid samples each. R3 post-join aggregate, no per-packet debt trace. P1 steady min .7219ms, prefill gap .1784ms excluded. C03 max P2 gap7.6209ms corresponds to P1 gap1.5271ms, previous/current P2-P1 .0097/6.1035ms. P2-only >2T15 (C01 15/C02 8), no isolation of consumer/worker/OS. Return to pre-gap phase within ±.1ms after largest gap 3.7372ms/7 intervals, observation of one largest event, not full recovery distribution.

## Decision and next work
Compared with C02, peak debt -51.5%, cumulative repayment -43.2%, repayment count -40.9%, CPU -19.3%; P1 >2T4→1, <T/2 stays0, max gap3.0721→2.8626ms, end phase .781867→.222567ms. Conversely P2 >2T12→16, excess12.2732→20.802267ms, max6.5203→7.6209ms, p99 jitter .645047→.652833ms regress. Compared with C01, improved P2 excess/short bursts/max/T02 max, worse p99 and CPU. Severe P2 delay not solved. Select C03 as frozen comparison candidate for designer-requested H32/64/68 based on controllable P1 cadence, spacing and debt burden overall. Acknowledge C02 P2 stability and C01 p99/CPU advantages; uncontrolled background/single trials preclude generalized superiority/causal certainty. Next same C03 DLL and host/consumer 48k H32/64/68 S68 each180s. Retain valid existing C03 H68 evidence and include H68 in designer-requested same-condition three-candidate comparison. No new H72. Further rate/format/lifecycle/load, A05/A06, access and licensing OPEN. P01 sole performance gate. No further unsupported scheduler iteration.

## Metrics and identities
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
