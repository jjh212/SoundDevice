# ASIO A04 — C01 48kHz 180-second host-buffer comparison field result
[한국어](A04_C01_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 9872671f8c20761374d02e9b22872eefb055b761 · [Plan](A04_C01_FIELD_PREPARATION.md) · [Approval](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md).
C01 H64/68/72 P01 PASS, H32 FAIL. A04 ongoing, not stage approval request. Select H68 as representative for subsequent rate verification, not forced app H or change of S policy. C05 product/schema v1/control v2, A02/C03 and WASAPI product/e02/SYS/ABI v1 preserved. No product change during review.

## Evidence and environment
Submitted ASIO_A04_C01_20261214-170217_7ce53bde.7z.001–007, 424931605B, all seven sha256sum -c pass. Concatenated archive SHA256 56aae80474b5495d59f2dab5cd06af38713241f33f3bacbfc002ad52c0a4889a. libarchive read all 56 files/4 dirs/505437426B. Direct rehash four retained measurement sources and thirteen C05 sources matches; runner 715c3704acb724372c6922354badec56cfc0e5ea953a4f1d319b50db9034c76e matches. Six frozen binary and two measurement EXE hashes are reported field identities, not direct binary rehash. SDK Context hash matches previous record. Keep originals private; no public SDK/integration source/binaries/raw PCM.
Windows x64 10.0.26300.0, VS18/MSVC19.51.36260.0/SDK10.0.28000.0, i9-10900K 10C/20T, 16649052 KiB visible memory, Balanced. No imposed external load (background unmeasured). QPF10MHz. Configure/build exit0, 14 C4324 warnings, zero errors. H32/64/68/72 in order, 17:02:17–17:11:42 KST, registry cleanup reported not independently reinspected. Context Result=False reflects failed H32. Every H actual createBuffers=0, rate48000, S68, ASIOSTInt32LSB=18, stereo, min32/max4096/preferred128/granularity1, logical latency H. Actual callback H and P1/P2 size/format consistent. Separate consumer PID and data write mapping denied for each.

## Evidence review and measurement
Compared all P1/P2 PCM in 500000-frame chunks against uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741; observed prefixes exact, zero modified frames. Checked P0 generation/position/half, P1 generation/firstFrame/frames/proof/timing, P2 sequence/epoch/firstFrame/flags and all span correspondence to actual P1 generation/offset/frames/QPC/proof, continuity and no time reversal. H32 missing36f/288B, abnormal terminal. Other three actually ran 180s, stop0/child exit0/normal terminal/all generated frames exact, tails36/0/8f. No forced 180*rate reference.
P02 phase=(QPC-QPC0)/10000-(frame-frame0)/48 ms, least-squares frame vs QPC slope, software cadence not physical DAC clock. P1 steady excludes prefill; P2 steady excludes records with prefill and short tail. P03/04 all/steady gaps separated, strict >2T using respective H/48000 and S/48000; table >2T and max use all (steady counts identical), percentiles/jitter use steady. Jitter=abs(gap-T), NumPy linear percentiles. Observed first return within ±0.1ms of pre-largest-gap phase (not gate): H64 11.0743ms/14 records, H68 .1327ms/5, H72 15.7737ms/16. Cause of 8ms outliers not directly traced. H72 7160 steady gaps <S/2, 112945 two-span records/14120 one-span, H68 all one-span, H64 127063 two-span/one one-span. T01 actual P1-P0 write-complete, T12 actual P2 minus span P1, T02 P2 minus span P0, T12/T02 frame-weighted by repeated span frames; exclude prefill, T01 prefill separately 18.4645/15.9841/14.6350/15.5363ms. Residence=max contributing P1 QPC minus span P1 (reblock wait proxy, not measured worker entry). CPU actual process kernel+user increments divided by QPC interval and 20; valid samples per process7/182/182/182, includes instrumentation. No PCM/CSV writes during acquisition, identical allocation; not standalone product cost. Existing WASAPI boundaries/load not equivalent, no numerical superiority claim.

## Cause, selection and remaining work
H32 callback_fault=0/product_fault=1/stop=-999/child=1, last accepted and generated8295 blocks, last P1 gap1.4752ms, final callback phase +1.371033ms relative first >2H=1.333333ms. Strong inference consistent with C05 run() absolute deadline protection (next-block lateness>=period; origin before first callback); exact fail call unknown because internal reason unrecorded. Unflushed 36f residue consistent with abnormal terminal. Reject H32 current candidate, no minimum-frame contest/unnecessary rerun.
H72 best P1/P2 >2T counts 0/11 vs H68 1/16. H68 P2 jitter p99 .573333ms vs H72 1.416467ms, span wait0/T02 p99 .0822ms and CPU .085934%; superior overall uniformity/recovery/latency/resources. Select H68 representative, retain H72 valid compatibility candidate, H64 valid but inferior. H68 retains >2T and 8ms maximum gap. No additional P02–06 gate. Next seven rates using representative H=S(rate), actual negotiation/format/lifecycle/load checks; reuse 48k result. C05 exposes PCM32LE only in source; other sample types field verification OPEN. Actual app A05, cross API A06, other-user/remote ACL and signature/distribution OPEN. No full A04 completion claim.

## Metrics and identities
| H | seconds | P1 blocks | P1 frames | P2 frames | P2 records | spans | tail | P01 |
|---:|---:|---:|---:|---:|---:|---:|---:|---|
|32|5.5416558|8295|265440|265404|3903|11709|0|FAIL|
|64|180.0045601|135005|8640320|8640320|127064|254127|36|PASS|
|68|180.0083439|127066|8640488|8640488|127066|127066|0|PASS|
|72|180.0066273|120005|8640360|8640360|127065|240010|8|PASS|

| H | P1 gaps all / steady | P2 gaps all / steady | P1 >2T | P2 >2T | P1 gap max ms | P2 gap max ms |
|---:|---:|---:|---:|---:|---:|---:|
|32|8294 / 8293|3902 / 3901|478|2|1.7545|3.1392|
|64|135004 / 135003|127063 / 127061|1|1454|2.7454|10.1678|
|68|127065 / 127064|127065 / 127064|1|16|2.9278|8.4350|
|72|120004 / 120003|127064 / 127061|0|11|2.7202|8.3388|

| H | P1 gap p50/p95/p99 ms | P2 gap p50/p95/p99 ms | P1 absolute jitter p50/p95/p99 ms | P2 absolute jitter p50/p95/p99 ms | P2 gaps < S/2 (steady) |
|---:|---|---|---|---|---:|
|32|.6568/1.34404/1.505532|1.3466/2.0781/2.5283|.169233/.677373/.838865|.182867/.700333/1.119433|42|
|64|1.2196/1.75519/1.984198|1.2858/2.4308/2.84894|.238733/.461727/.700967|.294167/1.055133/1.432273|1218|
|68|1.5373/1.6978/1.948737|1.5349/1.7002/1.9501|.182633/.418767/.564633|.184433/.420267/.573333|252|
|72|1.5484/1.7291/1.9502|1.5466/1.7218/1.9467|.111/.47349/.5203|.198233/1.414267/1.416467|7160|

| H | P1 fitted Hz / ppm | P1 end phase ms | P1 max abs phase ms | P2 fitted Hz / ppm | P2 end phase ms | P2 max abs phase ms |
|---:|---|---:|---:|---|---:|---:|
|32|47999.667864 / -6.919501|1.372233|1.372233|47999.506326 / -10.284871|-.747467|1.417367|
|64|47999.993948 / -.126079|.457400|1.824333|47999.991410 / -.178967|-.606033|8.014167|
|68|47999.952999 / -.979193|.901267|1.989367|47999.942437 / -1.199232|.934367|7.798400|
|72|47999.948602 / -1.070801|.633000|1.859300|47999.935364 / -1.346583|.386167|7.630133|

| H | T01 p50/p95/p99/max ms | T12 p50/p95/p99/max ms | T02 p50/p95/p99/max ms | reblock span residence p50/p95/p99/max ms |
|---:|---|---|---|---|
|32|.0001/.0006/.0009/.0183|.7086/1.5742/1.9401/2.8288|.7091/1.5744/1.9402/2.8290|.6545/1.5545/1.9182/2.3043|
|64|.0005/.0008/.0010/.0837|.2928/1.7448/1.9400/10.2368|.2932/1.7452/1.9402/10.2376|.0009/1.6870/1.8966/2.7454|
|68|.0001/.0006/.0009/.1258|.0096/.0686/.0816/7.5043|.0097/.0691/.0822/7.5047|0/0/0/0|
|72|.0001/.0006/.0009/.0781|.0689/1.7347/1.8627/8.3503|.0694/1.7353/1.8632/8.3506|0/1.6692/1.8206/2.7202|

| H | host CPU s | consumer CPU s | host CPU % all logical | consumer CPU % all logical | host WS max MiB | consumer WS max MiB | host private max MiB | consumer private max MiB |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|32|.171875|.046875|.155076|.042293|106.504|96.273|98.355|91.699|
|64|6.265625|1.562500|.174041|.043402|105.848|95.730|98.301|91.637|
|68|2.421875|.671875|.067271|.018662|105.844|95.734|98.293|91.637|
|72|3.625000|.687500|.100691|.019097|105.859|95.734|98.301|91.641|

| 7z volume | SHA256 |
|---|---|
|001|4fc6f73fe93181ff3521f60becc5cc13d092e17293e5ccfcf98baca9c91c0a8a|
|002|f7a9ef04ebe9bcd3a7be9b36769a811752bfe4b937a890a2863a387e7d8b51de|
|003|f42bbc97d139778b27d98d2256fea3e1c702bd86487337824c452731f100c2ed|
|004|ab444cc772f3495667b751801873b35ddba7a89f7e038de0935b9f8e19aa7b36|
|005|de05ee3853e5914b1eff2149744eab6d11bd3d072829aaba99c780c292bfdcf9|
|006|18d259da65e712e63fd7567ad8abb1c0ab5a40bb3b1d680d57b08a7bfb5c8e16|
|007|02f32a023b4ee22f247f341b9734ea772f3136935e7dc7f6f7a8a9230cf5c40e|

| Evidence | SHA256 |
|---|---|
| Context.txt |5a0ec120bd00a02547107c3358cb151e97863f35069e56c10a2dcbd7b4e4c457|
| Matrix.csv |5b40c2e9bece6c4c357d21f7b07e78c61b50050a8b3f7dd8b7461c2fb1b4b42f|
| FrozenC05Hashes.txt |305f7634b896cc28cae7552ef7e3e344ed7703d4c77e0843e0c16a72a41b9051|
| SourceHashes.txt |032cc1796e98858763a7b6f9eff77394116ab3d7399026727e71eaee4df357a9|
| BinaryHashes.txt |e899bbc8caefa737e73452a1b68770cd3f04a90b39b1739d6316bf61bf12e85c|
| MeasureHost.exe (reported) |1057bcb55ce588a5c2a1331bfe5f89d75cb29e4e1735887de77e2951e0bb54df|
| MeasureConsumer.exe (reported) |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
