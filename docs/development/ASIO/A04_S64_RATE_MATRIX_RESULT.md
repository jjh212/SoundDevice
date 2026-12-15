# ASIO A04 — S64 proportional eight-rate 180-second results and remaining regression preparation
[한국어](A04_S64_RATE_MATRIX_RESULT_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_H64_S64_DIRECTIVE.md) · [48 kHz result](A04_H64_S64_FIELD_RESULT.md) · [S68 baseline](A04_C05_RATE_MATRIX_RESULT.md). **8/8 P01 PASS**, reusing 48 kHz, not overall independent A04 approval.

## Evidence and verdict
Full 10 volumes 3864578291B and Review 22977235B, all submitted SHA256 independently verified. Complete libarchive extraction: full 92 files/7 dirs/4029559657B, Review 79 files/7 dirs/188891856B. Manifest 91/91 size and digest matched, common Review files 77/77 and manifest byte identical. All 14 P1/P2 raw PCM files (3840667936B) matched independently generated deterministic token digests in 500000-frame chunks. P0 deterministic reference and generation metadata, not separate raw. Exhaustively checked generation, half, position, frames, sequence, epoch, proof, QPC, ordering, exact flags and span provenance. H=S, every record one span, offset0, no short tail; stop0/child0/fault0/normal terminal, read-only data mapping reported. Seven rates 240041746f, including prior 48 kHz 248682450f exact; no alteration/missing/duplicate/reorder/abnormal stop. Minimum observed steady P1 supply rate 99.9994427%. Field binary identity matches frozen S64, binaries not separately submitted. Recomputed 14 embedded source digests from first runner and matched field records 14/14. Runner hash matched, BuildPerformed=False, Result=True, cleanup reported. i9-10900K/20 logical, Balanced, Windows10.0.26300.0, 12:54:13.7421896–13:15:46.9709828 KST; no imposed load, uncontrolled background.

## Metrics and comparison
Prior 48k details linked; seven new rates use same definitions, steady excluding prefill, all gap >2T/max, abs jitter, QPC least squares cadence/phase, latency equal frame weights, CPU QPC difference/20 logical (182 valid samples/process), sampled memory maxima, QPF10MHz. Reblock residence proxy zero at all rates, not zero actual delivery latency. S68 comparison uses previously recorded metrics, not raw reanalysis this session. P2 >2T total163→107 (-34.4%), P1 total16→65 (+306.25%), each nominal period. P2 max gap improves at all eight rates, worst15.2572→8.1598ms; worst T02 max13.4817→7.1377ms. P2 jitter P99 worsens at all rates (.668267–.7341315ms), T02 P99 .0918–.127254ms, CPU .092007–.147999% higher at all rates, including 48k. P1 jitter and overdue/guard/repaid increase. 176.4k final debt368ticks=.0368ms, others zero; normal termination, no new gate. Single observation and uncontrolled background, measurement included, no causal or overall superiority claim. P01 satisfied, tail improvements distinguished from P1/central jitter/resource regression. No algorithm change or candidate search, preserve C03 and WASAPI S68.

| Hz | H=S | Actual seconds | Exact frames | Records/spans | P1/P2 >2T | P1/P2 jitter P99 ms | P1/P2 max gap ms | P1/P2 fitted ppm |
|---:|---:|---:|---:|---:|---|---|---|---|
|44100|59|180.0055490|7938332|134548|9/13|.7160865/.7341315|3.0490/3.4395|.052415/.058477|
|48000 (prior)|64|180.0126235|8640704|135011|3/6|.658559/.668267|2.8474/3.9457|-.186958/-.196542|
|88200|118|180.0038802|15876428|134546|11/16|.6570885/.6718885|3.9249/3.9267|-1.718151/-1.846852|
|96000|128|180.0126149|17281280|135010|9/11|.6748597/.6834667|3.0164/3.8933|-2.384678/-2.541098|
|176400|235|180.0080527|31753670|135122|10/25|.6637005/.6849815|3.3658/8.1598|-1.939608/-2.088382|
|192000|256|180.0113064|34562304|135009|4/8|.6679667/.6819607|2.8483/4.3153|-2.218162/-2.376781|
|352800|470|180.0124914|63509220|135126|9/17|.6595775/.6794005|2.9002/3.4168|-1.884052/-2.037675|
|384000|512|180.0005589|69120512|135001|10/11|.6749667/.6894667|3.0756/3.9858|-2.597990/-2.779488|

| Hz | Observed P1/P2 frames/s | End phase P1/P2 ms | Max abs phase P1/P2 ms | Excess >2T P1/P2 ms | Steady gap <T/2 P1/P2 |
|---:|---|---|---|---|---|
|44100|44099.860601/44099.860944|.568992/.567592|3.387350/3.386350|1.006767/2.329620|0/121|
|88200|88199.724659/88199.742201|.561929/.526129|3.371624/3.334524|3.089693/4.440709|0/59|
|96000|95999.832312/95999.834712|.314433/.309933|3.143733/3.167833|1.205300/2.527767|0/36|
|176400|176399.016927/176399.019181|1.003179/1.000879|3.451849/7.244105|1.300609/28.033323|0/130|
|192000|191999.207120/191999.205520|.743367/.744867|3.468367/3.470067|.256033/3.580167|0/75|
|352800|352799.541625/352799.515363|.233881/.247281|3.362462/3.412462|1.111308/4.474315|0/90|
|384000|383999.499873/383999.497526|.234433/.235533|3.310200/3.358800|1.675933/3.822267|0/56|

| Hz | T01 p50/p95/p99/max ms | T12 p50/p95/p99/max ms | T02 p50/p95/p99/max ms |
|---:|---|---|---|
|44100|.0002/.0008/.0012/.1134|.0129/.0714/.1263/2.1210|.0130/.0722/.127254/2.1227|
|88200|.0001/.0008/.0011/.0754|.0103/.0625/.0931/1.5923|.0104/.0633/.0941/1.5928|
|96000|.0001/.0007/.0010/.0883|.0103/.0674/.0910/1.9346|.0105/.0681/.0918/1.9351|
|176400|.0001/.0007/.0011/.0794|.0105/.0678/.1028/7.1371|.0106/.0685/.1036/7.1377|
|192000|.0001/.0008/.0011/.0910|.0106/.0692/.1017/2.7970|.0107/.0700/.102593/2.7976|
|352800|.0001/.0007/.0011/.0278|.0109/.0676/.1005/2.9826|.0110/.0683/.1012/2.9829|
|384000|.0001/.0007/.0010/.1359|.0108/.0679/.0996/2.4795|.0110/.0686/.100401/2.4800|

| Hz | Host/consumer CPU seconds | Host/consumer CPU % all20 | Total CPU % | Host WS/private max MiB | Consumer WS/private max MiB |
|---:|---|---|---:|---|---|
|44100|4.203125/1.125|.116750/.031249|.147999|98.1172/90.5195|90.1406/86.0039|
|88200|2.640625/.796875|.073349/.022135|.095484|186.0078/178.5742|162.0469/158.0547|
|96000|2.578125/.734375|.071610/.020398|.092007|201.6211/194.2539|174.8047/170.8320|
|176400|3.078125/.75|.085500/.020832|.106332|361.8477/354.7969|305.9336/302.2109|
|192000|3.0625/.8125|.085064/.022568|.107632|392.9531/385.9609|331.3477/327.6875|
|352800|3.0625/.65625|.085064/.018228|.103291|713.4492/707.0820|593.6055/590.4570|
|384000|3.421875/.8125|.095052/.022569|.117621|775.6367/769.3984|644.4648/641.4102|

| Hz | Planned/entries | Overdue | Extensions | Repayments | Repaid ticks | Peak debt ticks | End debt ticks | Max wake late ticks |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
|44100|134547/134547|1078|30697|6729|8615447|26529|0|20813|
|88200|134545/134545|530|15125|3291|4308282|25729|0|26185|
|96000|135009/135009|850|18707|5295|6722443|24831|0|20516|
|176400|135121/135121|623|16380|3856|5034826|27919|368|23347|
|192000|135008/135008|586|19632|3754|4874730|28060|0|20031|
|352800|135125/135125|564|16042|3616|4664652|27005|0|21301|
|384000|135000/135000|930|19511|5774|7311739|22883|0|22873|

## Remaining
Preserve C06 S68 format/lifecycle/fault evidence. Obtain original C06 runner (SHA256 e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f) to adapt only measurement contracts and expected S/boundaries against frozen S64 DLL, including H!=S nondivisible tail and recovery. Source not yet accessible; regression not executed. Real-use load runner Run_ASIO_A04_S64_Load.ps1 statically adapted from successful rate runner: one 48k H64/S64 180s, default FoobarDSD512 (previous use environment), optional YouTubeWeb. Designer starts normal external playback on independent physical DAC before runner, not ASIO input; no synchronized timing. Process snapshots and declared load do not prove actual DAC format. No rebuild, preserve registration cleanup and failure evidence, native 400MiB archives. Optional OutputRoot, recommend 1GiB free; previous free before matrix7754530816B, current free unknown, no deletion required. Windows parser/field run not performed. No additional approval; consolidated independent review after load/regression. General host/actual app/cross-ownership/license OPEN remain. Raw data and restricted source private.

| Evidence | SHA256 |
|---|---|
| .001 |4a4c7d7ce64907a5759132ce9ef7ca8a1244615153659a6fed5106f8ade8442b|
| .002 |fd000e507f84782ec224722ae6027c9e21902cd414e0d977aff9e7e56a132b78|
| .003 |4a82d1ab905a831736b9e7262f8f26e510311a1ae672773824a43d4b56a8968e|
| .004 |a2778539a60244e2913e2e7514dd39b491e5ad3b3f582ef390901e077bf92d0b|
| .005 |397c188719a5b4a17d6e9cca8eac70215e564a83f17d67b3ff4d9c7fc49c3c0c|
| .006 |662af22be5ffe4083b8acd302dde86aa1c96a0ab0718773dbbefc2fc818b50c1|
| .007 |dd9b7e7838b96d2d694d79379f8effacc88c17f6c1b2c17bf9d70423aa0a3905|
| .008 |33691001cb8908a188f00a1b6d450127a1070560bda3f5e8480a34615572f239|
| .009 |6c165d5992ab3fbe163fb4b6620ce99cb480daa6258945245328378801a19d68|
| .010 |387ded85c457a49cea1ca1c7fb4dba334c43536f3e3295845f5ef78da5162c0a|
| Review .001 |081f0d7fe9547375397e053179233183803413e6c3b270fd248662804bcdbddd|
| 44100 PCM P1=P2=reference |24534c84cdf0e690da591abc2b5c551c09345bcedf36dab21dfc40233aa97732|
| 88200 PCM P1=P2=reference |e10a3fbb3f19b3a0bcbf973b49ba08673a3951935de0423c225db5065c6776ae|
| 96000 PCM P1=P2=reference |b061a405636e0dcf28d091592c0334c544d67e455f24cd51be7967fda2c90d99|
| 176400 PCM P1=P2=reference |9e903d6c1ef2f37125634a832e8d839a93c8b647700113e372d2eb5ae6cce66e|
| 192000 PCM P1=P2=reference |12557054f8b36a7134b262d0f41db26ef8f996b546aa52f3e8b9ab7310438253|
| 352800 PCM P1=P2=reference |cd7170a109a3113979a8b62711b5827fb8c2aa673c5b942516392659a07212fc|
| 384000 PCM P1=P2=reference |9d14ba1fa141254ad3c8a579d1ba6384f82989b20e384dfacfdb636147f5c89b|
| Frozen S64 DLL (field reported) |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
| MeasureHost.exe (field reported) |4bea299aea9a1182b3175b63363acd4df8af37f49fbe811e414182df8484db91|
| MeasureConsumer.exe (field reported) |733852058cff2fafb3968c66ca63bfa9130c16cb02ef743456c794cda4069335|
| Rate runner |7fe863a8f90e47aa43b5150eff0347237e8764e9f1030e4752a47eaec8b89a38|
| Load runner |5586b750b3cfff4eed246df7ef03d9f44e9cb63090b349a09a5284b2d64f0a81|
