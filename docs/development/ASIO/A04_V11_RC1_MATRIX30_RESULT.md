# ASIO v1.1.0-rc.1 — 32-cell measurement result and independent review request
[한국어](A04_V11_RC1_MATRIX30_RESULT_KO.md) · [Directive](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE.md) · [Preparation](A04_V11_RC1_MATRIX30_PREPARATION.md)

2026-12-15 KST · Implementer · public candidate 27b2419ad937dab9d1fa4150f29a2a7d2ed081c6. Field run ASIO_A04_V11_RC1_MATRIX30_20261215-230039_5cc99edf. **Negotiation 32/32, PCM exact/normal terminal 32/32, P01 including real-time supply 30/32 PASS (implementer verdict). Hold overall rc.1 adoption; retain Golden v1.0.0.** No automatic new candidate or retest.

## 1. Evidence and functional checks
All six Full and one Review volume hashes directly matched. Complete libarchive extraction: Full 445 files/2,790,449,922B, Review 382/136,998,073B. Internal manifest 444/444 sizes and SHA256 matched; 381/381 common files including manifest identical. All 32 actual rate/H/S/PCM32LE stereo/channel2/type18 matched. Eight getters min29/32/59/64/118/128/235/256, max4096, preferred=max(128,min), granularity1; Hmin-1 and 4097 correctly rejected -998, Hmin/Hmin+1/4096 accepted and disposed, prepared-state rate change rejected -997, probes 8/8. Same host PID 21924 observed 44.1k29→48k32 epoch1→2. Windows PowerShell parse and MSVC configure/build exit0; synthetic R3ScheduleTest40, AdaptiveWakeTest40, RateAdaptiveContractTest48/142536f PASS. Actual 960.2989353 seconds, 165840749f/675296 records. All 64 PCM files compared in 500000f chunks against uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741 (prior pattern and first-frame cross-check); P1/P2 exact. No separate P0 raw; generated metadata and deterministic reference. Verified P0/P1/P2/span generation/seq/frame/half/epoch/proof/QPC correspondence and exact flags. All product/callback faults0, stop/consumer exit0, normal terminal. Field before/after candidate and Golden binary identities match; 17 Golden source hashes before/after match, five local embedded candidate sources directly rehashed and matched; private diff rehashed and inspected (seven existing files changed plus new test). Native changes restricted to getter/createBuffers negotiation; R3Schedule/AdaptiveWake unchanged. Binary originals not submitted, hashes are field-recorded rather than direct binary rehash. Windows NT 10.0.26300.0, i9-10900K 20 logical, Balanced, no imposed load/background uncontrolled, 23:00:39–23:17:17. Registration cleanup field-recorded.

## 2. P01–06 results
T=actual H/Fs. Steady fit/phase/jitter/latency excluding prefill; all gap >2T; sampled CPU QPC differences divided by 20 logical processors. T02 measures acquisition/delivery boundaries, not physical output latency. 32-row key summary; separate private derived CSV calculates observed Hz/fit ppm/phase, gap and jitter P50/P95/P99/max, >2T count/excess, short gaps, T01/T12/T02 P50/P95/P99/max, host/consumer CPU/WS/private memory and recovery counters. CSV hash below. No new numerical P02–06 acceptance gates.
| Fs | Family | H=S | P1 ratio % | peak debt ms | end debt ms | P1 >2T | P2 >2T | P2 jitter P99 ms | T02 P99 ms | CPU % | P01 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
|44100|32|29|99.688537|104.4865|93.2783|218|228|0.59944|0.071|0.372352|FAIL|
|48000|32|32|99.999275|40.7451|0|61|64|0.396733|0.044386|0.296779|PASS|
|88200|32|59|99.999957|40.0616|0|34|36|0.3938|0.0356|0.377432|PASS|
|96000|32|64|100.000002|2.7264|0|42|53|0.395233|0.0333|0.327983|PASS|
|176400|32|118|99.999843|7.0231|0|98|106|0.399344|0.0406|0.421728|PASS|
|192000|32|128|99.935985|57.1384|18.8372|135|136|0.401955|0.0415|0.385342|FAIL|
|352800|32|235|99.999827|1.4499|0|91|99|0.3858|0.0369|0.382714|PASS|
|384000|32|256|99.999684|49.4906|0|118|128|0.409839|0.046|0.328118|PASS|
|44100|64|59|99.999999|1.326|0|1|3|0.564751|0.0614|0.346296|PASS|
|48000|64|64|99.999913|0.9298|0|0|1|0.577363|0.071391|0.289017|PASS|
|88200|64|118|99.998677|0.7444|0|0|2|0.661699|0.093032|0.348792|PASS|
|96000|64|128|99.999998|0.8102|0|2|1|0.665033|0.085882|0.304561|PASS|
|176400|64|235|99.999268|1.0034|0|1|3|0.57166|0.051171|0.296732|PASS|
|192000|64|256|99.999616|0.8041|0|2|2|0.642659|0.0689|0.312386|PASS|
|352800|64|470|99.998852|0.851|0|2|2|0.688879|0.102244|0.356609|PASS|
|384000|64|512|99.999949|0.7663|0|0|1|0.662153|0.110086|0.346227|PASS|
|44100|128|118|100.000003|0|0|0|0|0.592464|0.09302|0.148371|PASS|
|48000|128|128|99.99931|0|0|0|0|0.627715|0.097245|0.205628|PASS|
|88200|128|235|99.999994|0|0|0|0|0.630899|0.1008|0.213534|PASS|
|96000|128|256|99.999998|0|0|0|1|0.657082|0.1|0.200477|PASS|
|176400|128|470|99.999998|0|0|0|0|0.594928|0.103|0.179629|PASS|
|192000|128|512|99.999935|0|0|0|0|0.620545|0.1031|0.244768|PASS|
|352800|128|941|99.999999|0|0|0|0|0.620834|0.1043|0.239501|PASS|
|384000|128|1024|99.999658|0|0|0|0|0.592734|0.105046|0.213457|PASS|
|44100|256|235|99.998395|0|0|0|0|0.669179|0.102007|0.036448|PASS|
|48000|256|256|99.999204|0|0|0|0|0.688369|0.1009|0.046852|PASS|
|88200|256|470|99.999789|0|0|0|0|0.762448|0.107072|0.054662|PASS|
|96000|256|512|99.999156|0|0|0|0|0.732395|0.105425|0.05468|PASS|
|176400|256|941|99.998589|0|0|0|0|0.704455|0.116475|0.080702|PASS|
|192000|256|1024|99.999788|0|0|0|0|0.707033|0.114674|0.036445|PASS|
|352800|256|1882|99.999439|0|0|0|0|0.655635|0.1376|0.096333|PASS|
|384000|256|2048|99.999268|0|0|0|0|0.722367|0.1296|0.059877|PASS|

## 3. Failure scope and analysis
44.1k29: P1 43962.644709 Hz(99.688537%), peak/end debt 104.4865/93.2783ms, phase end93.4480ms, P1/P2 >2T218/228, P2 excess27.7899ms, jitter P99 .599440ms, T02 P99/max .0710/.4509ms, overdue2598/extensions6007/repay1250.6102ms. 192k128: 191877.091416 Hz(99.935985%), peak/end57.1384/18.8372ms, phase end19.2078ms, P1/P2 >2T135/136, P2 excess15.0044ms, jitter P99 .401955ms, T02 P99/max .0415/.6690ms, overdue359/extensions2130/repay154.015ms. Exact generated data and real-time supply are separate. 44.1k phase near normal first15s then ~57ms at20s/~51ms at25s/~93ms end; 192k near normal until25s then ~19ms end. Insufficient recovery after delay, not negotiation or PCM corruption. Exact OS/scheduling cause not established by aggregate evidence. Other six H32 cells end debt0 but transient peak up to49.4906ms. H64/128/256 24/24 normal end debt0; P1/P2 >2T totals8/15,0/1,0/0. H32 totals797/850. P2 jitter P99 ranges by family .3858–.5994/.5648–.6889/.5925–.6571/.6556–.7624ms. 48k H32 prior Golden→rc.1 P2 >2T131→64, jitter P99 .519813→.396733, T02 P99 .063279→.044386ms, CPU .348787→.296779%, peak debt2.1902→40.7451ms, T02 max .3787→2.6921ms; transient debt/tail regression. H64/128/256 prior→rc.1 P2 jitter P99 .468869→.577363/.567683→.627715/.709661→.688369, T02 P99 .0454→.071391/.0807→.097245/.10395→.1009ms. Single observations, not universal improvement.

## 4. Independent review request
Submit functional negotiation success and 30 successful real-time cells for preservation. Do not request overall rc.1 adoption with two failed H32 cells. Existing ASIO Golden, WASAPI and later A06 scope unchanged. Reviewer to judge existing algorithm debt creation/recovery and issue next instruction. No automatic retest or new candidate. Raw evidence and private sources not published.
| Artifact | SHA256 |
|---|---|
| Runner | 523184fe35d08861182b491be19269ae31175a15594e473a9e42a949cd999144 |
| Candidate DLL (field) | 5924bc8d0798da2c4b401a058e05706230eff353dc58c01c29411d9deaf5efe3 |
| MeasureHost.exe (field) | fa5aba330dd3a96670dd7729610270ee52342890f9c217d017796459093b7a22 |
| MeasureConsumer.exe (field) | 2ebac3cdc96e48d9958653ccd0009ea8f28158d746155cd8b11030bcc106560c |
| Private diff | 7542af41f5b81fd14eab23cd63bdfad4c94c019392dff16c1ac600d3d956788d |
| Golden DLL (field before/after) | 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6 |
| Full .001 | 69b5ab583c95aac7dadff489b949bd76c47b7f1ee1e51a08c380aa33d08fc93b |
| Full .002 | 0e4a5637edaa8602c2e5995469ab9a34ef404386898a8d3663d20bad4d5e7b54 |
| Full .003 | 90df5d932716e9485359f24c9aec652b6414623fe119c380b59b1fcbb6f8fb43 |
| Full .004 | 2e8d20f0f4ac9c7f4c28c32aa64ecd25d2a4343dd150cf1d714754e51b6d926d |
| Full .005 | e0bb17d2b173c1905554bcc5624df0844a6e5a56382dbb31d8b9a99d8b75c1fe |
| Full .006 | 28afe218e8cec9d83aac94b1a1f60213d57dbaf51265dad601050fbdaabea4ba |
| Review .001 | 6a93390e41d0a859dee3cee94217b1acbd1287b140f712b96b5d036fc9ea4864 |
| Full P01–06 derived CSV (private delivery) | fa5b80f02cf1186d4a8c97a0cda7093d91578e50fa9ea0264e930640e8b2088b |
