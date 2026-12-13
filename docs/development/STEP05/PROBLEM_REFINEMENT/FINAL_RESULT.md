# STEP05–07 — All-mode 68f final 180-second continuous supply results and independent review
[한국어](FINAL_RESULT_KO.md)

2026-12-13 KST. Verifier report on designer-submitted evidence. [Final authorized directive](P01_FINAL_68F_180S_DIRECTIVE.md) · [30s selection](P01_PERIOD_SELECTION_30S_RESULT.md). Former 32-case cumulative-P template retained in preceding commit history.

**Final 68f supply-performance test PASS (P01 8/8). PCM 100% exact, zero supply failures, eight ×180s = 24 minutes. All P02–P06 measured. Retain all-mode 68f and original P01 design. No further individual P refinement or repeated supply-performance test required.** Acceptance is limited to authorized final test scope, not a full re-audit of other STEP06 formats/STEP07 mandatory lifecycle and load evidence or STEP08 app compatibility.

## Identity and evidence
- Product source 1cc792f2c234e2e0985143571127f1b17b3d6677. Actual raw ZIP SYS/INF/CAT SHA256 verified: 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450 / 0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B / 30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E.
- Runner eb600f35986927460492d555e127cb5f2b6a7074, blob 8bddb1afb9e3a800986176a5d5e5b6328f285bd5 per log. Tester fe6860492e00ef737db92b62dddaf9e7464a5ac3, blob 6e619f0c698257fa8d2c01fe15661a55d71399da directly verified from raw source, actual EXE SHA256 C27A3D7C2482EF9862DFCFA0AB88A6CD5C0844FEFFF00D421413D868A47110D8 verified. Git comparison to previous 30s tester: 68f/180s admission added in configure; identical before configure and from const GUID G1 onward. Measurement/PCM verdict logic unchanged.
- Run 20261213-165056_6d436e2c, one epoch, eight unique sessions/attempt_001; PCM16 stereo integer exclusive/event; NORMAL/Pro Audio/7, internal load0, external load record only. i9-10900K 10C/20T, Balanced, OS build26300, declared10000hns, reported minimum10204hns. R3_ONE_SHOT all, R52Observed false. Negotiated frames match 8/8. Actual external app activity and environmental equivalence unverified.
- Raw P01_Final68f180_20261213-165056_6d436e2c.zip 2117527621B; six parts 419430400B×5 +20375815B; restored stored ZIP from offset32; SHA256 0CC50D6DD6446C01A6ECA41F2F874370ADDE9E18C157E8340D742567F9A5D2F6 verified. 295 entries; manifest 294/294 sizes/SHA256/read CRC match. Review SHA256 CBD4802871278B1CB2BBC207A02CFABD1A8964838CFBC4DA53F1550F425553C7 verified; 252 entries, all 251 common entries byte-identical. Large raw evidence retained at D:/SoundDeviceLab and designer upload, not in Git.
- Eight Results/Context/ExecutionErrors/BoundaryStatus/TerminalStatus checked. P1/P2 1,017,301 records each; 248,670,000 signal +2,183 tail = 248,672,183 matched frames. Zero alteration/loss/insertion/metadata/sequence/duplicate/order/gap/signal/tail/ETW loss/malformed/pending/inflight errors; terminal state5/reason3 8/8; B11/B13/B31=0. Full P1 ETL and payload independently re-decoding not performed; exactness uses authorized tester verdict. Six exit0, two exit1 (192/384k CLOCK_GATE_ONLY_CONFIRMED); independent P01 verdict 8/8, FINAL68_EXIT=0.
- Recovery 144072/144072 exact, terminal5/3, SELF_RECOVERY PASS; DefaultRoles/DeviceFormat/ConsoleMultimedia/CommunicationsRole match recorded. Actual app routing/exclusive priority and loaded-memory attestation not verified.

## P01–P04
| Hz | Frames | Exact frames incl. tail | P01 | Signed ppm | Phase P-P ms | P1 >2T | Jitter P99/max ms |
|---:|---:|---:|---|---:|---:|---:|---|
|44100|62|7938108|PASS|-0.899494|2.060546|0|0.587004/1.291004|
|48000|68|8640080|PASS|-2.424103|1.954167|0|0.601833/1.139833|
|88200|125|15876125|PASS|1.564273|2.038499|0|0.597034/1.175766|
|96000|136|17280160|PASS|-1.550205|2.417367|0|0.601667/1.196333|
|176400|250|31752250|PASS|-0.396856|2.142528|0|0.602166/1.328666|
|192000|272|34560320|PASS|-2.139656|2.153733|1|0.526933/1.491933|
|352800|500|63504500|PASS|-0.468523|1.830121|0|0.496934/1.126166|
|384000|544|69120640|PASS|-1.093533|2.603300|1|0.493067/2.001933|

Recomputed signed ppm, phase P-P, >2T and jitter MAX using p1_qpc of complete signal packets in raw P2_observations.csv, matching 8/8. Existing clock metric boundary is P1. P99 from original tester. Former reference abs ppm20 8/8, phase2ms 2/8, >2T0 6/8; former P04 U/L joint 0/8 each. Reference targets are not gates.

## P05–P06
| Hz | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms | Tester CPU ms / one-core % | Peak WS / private bytes |
|---:|---|---|---|---|---|
|44100|2.6959/3.3228/4.3329|.0392/.4510/.7763|2.7786/3.4800/4.3717|8828.125/4.901414|60387328/51372032|
|48000|2.7139/3.3815/4.0766|.0518/.4537/.7572|2.8001/3.5219/4.1642|10296.875/5.716604|63070208/54018048|
|88200|2.7204/3.3577/4.0158|.0516/.4511/.8139|2.8081/3.5047/4.3542|10515.625/5.838043|92057600/83038208|
|96000|2.7102/3.3770/4.5115|.0524/.4533/.7701|2.7985/3.5217/4.5856|10968.75/6.089865|97640448/88657920|
|176400|2.7131/3.3768/4.5842|.0520/.4529/.8754|2.8006/3.5180/4.6275|9640.625/5.352456|155529216/146685952|
|192000|2.7942/3.2730/4.5943|.0350/.1979/.8755|2.8471/3.3475/4.6448|4859.375/2.698083|166768640/157917184|
|352800|2.9153/3.2287/4.1009|.0324/.0900/.8347|2.9493/3.2642/4.1186|4046.875/2.246760|282271744/273948672|
|384000|2.8923/3.2000/4.9164|.0372/.0888/.7529|2.9297/3.2387/4.9575|3968.75/2.203513|305037312/296480768|

CPU and memory are instrumentation process metrics, not driver-only. Peak working set 290.906MiB/private282.746MiB; includes evidence retention and does not establish leak or actual consumer burden. T01 max4.9164ms, T02 max4.9575ms; distinguish nominal period1.416667ms from measured latency.

## Comparison with 30s selection
| Metric (worst per-rate unless sum) | 30s | 180s |
|---|---:|---:|
| P01 |8/8|8/8|
| abs ppm |13.5185|2.424103|
| phase P-P ms |2.8561|2.6033|
| P1 >2T sum |0|2|
| jitter P99 ms |.583496|.602166|
| jitter max ms |1.184466|2.001933|
| T01 P50/P99/max ms |2.7551/3.3236/4.7060|2.9153/3.3815/4.9164|
| T12 P50/P99/max ms |.0688/.4505/.7901|.0524/.4537/.8755|
| T02 P50/P99/max ms |2.8445/3.4853/4.8715|2.9493/3.5219/4.9575|
| Tester CPU one-core % |7.883619|6.089865|
| Peak WS bytes |61947904|305037312|
| Peak private bytes |52879360|296480768|

Sixfold observation duration and unproven environment equivalence prevent attributing changes in maxima or ppm to algorithm improvement/regression. P01 preserved, small P99 latency changes. Branch53/54/55 totals 69/53083/690, repaid106.8646ms, Branch56/57/58=0.

## P1/P2 interval and recovery — distinguish boundaries
| Hz | Boundary | Frame | Time from first packet s | Gap ms | Excess over 2T ms | Recovery ms |
|---:|---|---:|---:|---:|---:|---:|
|192000|P1|18220464|94.8996732|2.9086|.075266667|45.2374|
|384000|P1|49358208|128.5392317|3.4186|.585266667|17.6835|
|44100|P2|6538892|148.2756104|2.8713|.059508617|217.8377|
|192000|P2|18220464|94.8996913|2.9509|.117566667|60.7693|
|384000|P2|49358208|128.5392327|3.4205|.587166667|17.6530|

P1 two events match original GapEvents. Supplementary p2_qpc calculation finds three P2 events (additional 44.1k event). Same complete signal packets, actual T=frames/rate, >2T. Recovery is first subsequent phase at or below pre-gap phase; P2 is independent supplementary analysis, not a change to original P03 verdict. P2 worst abs ppm3.322285, phase P-P2.6378ms, max jitter2.003833ms. All recovered; zero PCM errors or supply failures. Actual downstream audible interruption not tested.

## Final verdict
Authorized final supply test P01 PASS 8/8, P02–P06 measured. Retain adopted 68f/original P01 and use 180s measurements as STEP08 performance reference. This result is PCM16 stereo exclusive/event, not a guarantee across other formats, apps or loads. Reuse valid existing evidence of other mandatory STEP06/07 contracts; this report does not independently re-audit all of it. Recommend recording step completion against existing approved evidence and proceeding to STEP08 compatibility plus real-use performance validation. No new product code changes or separate experiment directive.
