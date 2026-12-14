# ASIO A04 — C02 R3 clock recovery 180-second field result
[한국어](A04_C02_R3_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 4bba20faf41cd4378f1a7c8fbb92606ec4ab2a6a · [Preparation](A04_C02_R3_PREPARATION.md) · [C01](A04_C01_FIELD_RESULT.md).
P01 PASS, R3 operation observed, mixed performance gains/regressions. Provisionally select C02 for subsequent rate trials prioritizing supply stability, not final adoption or A04 approval. Preserve C05 original and A02/C03/WASAPI SYS/ABI v1. No product changes during evidence review.

## Identity and evidence
ASIO_A04_C02_20261214-173052_318b24a4.7z.001–003, 141428496B total, all three SHA256 match submitted manifest. Concatenated archive fully extracted with libarchive: 1dir/27files (4 empty)/163855499B. Directly rehashed retained C02 6/6, C01 4/4, C05 13/13 sources. Runner 63626791756024cf221b594c6d05a62d0b162a32810fa1922a736a0448d53066 matches. Binaries not submitted, reported identities only; C01 consumer reuse hash matches. SDK/restricted integration source/binaries/raw PCM remain private. Windows 10.0.26300.0, VS18/MSVC19.51.36260.0/SDK10.0.28000.0, i9-10900K 10C/20T, Balanced, no imposed load/background uncontrolled. 17:30:52.1125671–17:34:08.6031433 KST. Configure/build/R3ScheduleTest/H68 exit0, zero errors, 20 warnings (14 C4324/4 C4996/2 LNK4104), 40 synthetic schedules PASS. Registration cleanup reported, no independent registry reinspection.

## P01 and metrics
48kHz stereo PCM32LE, actual H68/S68/sample type18, min32/max4096/preferred128/granularity1, createBuffers0, logical latency68, QPF10MHz, host PID8864/consumer16824, stop0/child0/normal terminal1/data write map denied1/fault0. Verified all 127063 P0 generations/P1 blocks/P2 records/spans for continuity, half/position/frame/seq/epoch/proof/QPC correspondence and order. All 8640284f=69122272B at each P1/P2 compared in 500000f chunks with reference token uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741, zero differences, P1/P2 exact, zero modified/missing/duplicate/reordered frames or abnormal interruption. 180.0049716s normal, no short tail. Reused C01 analysis: actual frame counts, steady percentile excluding P1/P2 prefill/short tails, all-gap >2T and maxima, abs(gap-T), least-squares cadence, phase relative first steady, frame-weighted span latencies excluding prefill, actual CPU QPC differences /20 logical, 182 valid samples each. P1/P2 indexed >2T overlap C01 1/16, C02 4/12; P2-only 15→8, not isolation of worker/consumer cause. P1 steady minimum gap .7347ms vs .0008ms, <T/2 205→0; prefill→first .1493ms excluded from steady. T01 prefill 16.1463 vs14.635ms. P2 largest-gap phase recovery C01 .1327ms/5 subsequent intervals, C02 51.4651ms/40 (elapsed after record following max gap, within prior phase ±.1ms, not additional gate). R3 counters reported post-join aggregates, no per-packet debt trace. Final zero debt does not mean zero instantaneous phase/jitter.

## Decision
P2 >2T 16→12 (-25%), excess duration 38.023867→12.273200ms (-67.7%), steady <T/2 252→41 (-83.7%), max8.435→6.5203ms (-22.7%), T02 max7.5047→5.4312ms (-27.6%). P1 >2T1→4, max absolute phase1.989367→3.628867ms; recovery after largest P2 gap slower. P2 jitter p99 .573333→.645047ms (+12.5%), T02 p99 .0822→.0994ms (+20.9%), CPU .085934→.150603% (+.064669 percentage points; instrumented processes). Fitted ppm improved, not guaranteed cadence. C02 reported overdue211, repayments2357, peak3.3046ms/end0. Reduced severe gaps and bursts alongside worse p99/CPU/recovery time. Single observations, uncontrolled background and changed host instrumentation limit causal attribution/general-host claims. P01 sole performance gate, no separate P02–06 numeric gates. Provisionally select C02 for seven subsequent rates representative H=S(rate) prioritizing severe P2 gap/burst reduction, final freeze after multi-rate and lifecycle evidence. Retain C01 48k result and fallback C05, no unnecessary repeats. Actual apps A05, cross-ownership A06, other-user/remote ACL, format/load/licensing/distribution OPEN. Remaining trials required before A04 full review.

## Metrics and identities
| Metric | C01 H68 (C05) | C02 R3 H68 |
|---|---:|---:|
| Acquisition s |180.0083439|180.0049716|
| P1/P2 frames each |8640488|8640284|
| P1 blocks/P2 records/spans each |127066|127063|
| P1/P2 steady gaps each |127064|127061|
| P01 |PASS|PASS|
| P1 >2T |1|4|
| P2 >2T |16|12|
| P1 sum excess over 2T ms |.094467|.556367|
| P2 sum excess over 2T ms |38.023867|12.273200|
| P1 steady gap <T/2 |205|0|
| P2 steady gap <T/2 |252|41|
| P1 gap p50/p95/p99/max ms |1.5373/1.6978/1.948737/2.9278|1.5080/1.8435/2.048340/3.0721|
| P2 gap p50/p95/p99/max ms |1.5349/1.7002/1.9501/8.4350|1.5068/1.8444/2.055340/6.5203|
| P1 absolute jitter p50/p95/p99/max ms |.182633/.418767/.564633/1.511133|.240433/.463733/.634633/1.655433|
| P2 absolute jitter p50/p95/p99/max ms |.184433/.420267/.573333/7.018333|.240133/.471733/.645047/5.103633|
| P1 fitted Hz / ppm |47999.952999/-.979193|47999.983541/-.342893|
| P2 fitted Hz / ppm |47999.942437/-1.199232|47999.981982/-.375378|
| P1 end / max absolute phase ms |.901267/1.989367|.781867/3.628867|
| P2 end / max absolute phase ms |.934367/7.798400|.787467/5.844733|
| P2 largest gap recovery to prior phase ±.1ms, elapsed / subsequent intervals |.1327ms/5|51.4651ms/40|
| T01 p50/p95/p99/max ms |.0001/.0006/.0009/.1258|.0002/.0009/.0012/.1087|
| T12 p50/p95/p99/max ms |.0096/.0686/.0816/7.5043|.0176/.0723/.0985/5.4304|
| T02 p50/p95/p99/max ms |.0097/.0691/.0822/7.5047|.0179/.0731/.0994/5.4312|
| Reblock residence proxy ms |0|0|
| Host CPU s |2.421875|4.453125|
| Consumer CPU s |.671875|.968750|
| Host CPU % all 20 logical |.067271|.123695|
| Consumer CPU % all 20 logical |.018662|.026909|
| Combined CPU % |.085934|.150603|
| Host WS/private sampled max MiB |105.84375/98.29297|106.53906/98.35938|
| Consumer WS/private sampled max MiB |95.73438/91.63672|95.76172/91.62891|

| R3 post-join counter | C02 |
|---|---:|
| planned/entries |127062/127062|
| overdue |211|
| extensions |18509|
| repayments |2357|
| repaid ticks / ms |3334669 / 333.4669|
| peak debt ticks / ms |33046 / 3.3046|
| end debt ticks / ms |0 / 0|
| max wake late ticks / ms |21510 / 2.1510|
| QPF |10000000|

| Evidence | SHA256 |
|---|---|
| .001 |e8e2a775e2ab5079ff46b6aa79c9033045019891ff6ae2d3e0a6fcbf21a50fca|
| .002 |79fb4227fb14aa6b805eab494dc9e0dc37efc80ce676af201e06b0fe099669c1|
| .003 |423e370f45c4e3c5745854d783420e1d08602ff5a858c3016a59a9b7fedea06e|
| Concatenated archive |aa55ca4770edb9cd28489107cf964f3da519cbf9af2a98c324fad96d6fe9ae1c|
| Context.txt |2ed6d71ca87926cecd1c7895236f69e26c984c82a873c05c0b6daf464469a261|
| Matrix.csv |ff14bf7c2f4e2f9c0249c7c697ea71f2484d6b7328fabada8551790e79cf28b5|
| SourceHashes.txt |c3bab6db6912819bd9bf05242213733dd09644138b5114c5ea3ed771abf39c74|
| BinaryHashes.txt |2055b5bc2def119d41285f681666608163050042cfdd10a06e4bf4d675979cb3|
| FrozenC01Hashes.txt |038702592195abac03f76681137a20b04c87e3603f45a39f753e4ea6bc406f0d|
| FrozenC05Hashes.txt |305f7634b896cc28cae7552ef7e3e344ed7703d4c77e0843e0c16a72a41b9051|
| R3Stats.txt |4cf0b90132b8cd88926bec6ffb79dfbbdc665e5ebcc94a452f20a76e40a0f572|
| P1.pcm/P2.pcm (identical) |51befa4a06b2a38e2e2eca519e48525c2a4e35ed89e83290d04a178e27bda9e2|
| P1.csv |aaf456e5e4c87ab54bd2429c6123a9d40500ce392a793e00184b9b5d90dbcafd|
| P2.csv |87fac3afb7965b581b24fe27cbbc3c9410b64fd07106496b3d061b4701985c47|
| SoundDeviceAsio.dll (reported) |870db04ced6973134354b31cc23fb62bb60d987e68b05163c54735f04db469bb|
| MeasureHost.exe (reported) |dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97|
| MeasureConsumer.exe (reported, C01 reused) |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
| R3ScheduleTest.exe (reported) |f65bcf4b10f6424e158ac96b6df54d56016f0e4a696305e7c264bbf39be9c3e3|
