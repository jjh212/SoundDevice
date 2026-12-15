# ASIO A04 — S=H direct supply 30-second field result and functional regression preparation
[한국어](A04_SH30_RESULT_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_SH_DIRECT_SUPPLY_DIRECTIVE.md) · [Preparation](A04_SH30_PREPARATION.md). **64/128/256/4096 normal realtime PASS; 32 exact PCM but realtime FAIL.** Freeze successful direct candidate, no 32 retry or new candidates. No product change.

Full 13996868B/83 files/131073925B; Review 2002110B/74 files/16478220B; independently verified archive hashes and extracted via libarchive; 82/82 manifest entries size/hash, common 72/72 and manifest byte-identical. Local candidate 15 source digests match field source list. Binary identities field-reported, binaries not submitted. Windows10.0.26300.0, i9-10900K/20 logical, Balanced, 14:26:39–14:29:30 KST, no imposed external load. Configure/build/unit exit0, existing padding/strcpy/export warnings. Windows 80 combinations/5555000f/8080 records and scheduler40 PASS. Cleanup reported.

All five actual H=S 48k stereo PCM32LE type18, getter unchanged. 7162240f exact independently byte-compared against deterministic token in both P1/P2. Every record one span, offset0 flags0, generation/half/position/frame/seq/epoch/proof/QPC correspondence and normal terminal/stop0/child0/fault0/normal1; read-only mapping reported. P0 deterministic reference and metadata, no separate raw. H4096 353 single records of 32768B PCM, no splitting. H32 runner Result=True/P01=PASS remains recorded as generated PCM exact; 1394880f in30.0089767s, 45120f below nominal30s, observed46481.799Hz=96.8371%, fitted46333.725Hz, final debt948.9614ms. Failure of realtime generation/capture cadence, not loss of generated data. Overall realtime FAIL, no new metric gate. Preserve C03; no 32 re-test. 128/256/4096 are 30s compatibility/normal delivery observations, not long-term guarantees.

Same metrics: steady excludes prefill; all-gap >2T/max; abs jitter; least squares/phase; equal frame-weighted latency; CPU QPC delta/20 logical (32 samples/process); sampled memory, QPF10MHz. T02 is P0 to P2, not physical output latency. Different H-specific periods. Prior 180s S64 H64 P2 >2T6 (~2/min)→1 (~2/min), max gap3.9457→2.7079ms, max T02 2.8376→.6693ms, P99 .0943→.102197ms, CPU .138445→.169236%. Prior declared-load S64 30s P2 >2T2→1, max gap3.1576→2.7079ms, max T02 1.1657→.6693ms, jitter P99 .696451→.698565ms, CPU .135385→.169236%. Not matched external load; single observation, no overall superiority or causal claim.

| H=S | 64 | 32 | 128 | 256 | 4096 |
|---|---:|---:|---:|---:|---:|
| Actual seconds |30.0062301|30.0089767|30.0098232|30.0043508|30.0151577|
| Exact P0/P1/P2 frames |1440320|1394880|1440640|1440512|1445888|
| Blocks/records/spans each |22505|43590|11255|5627|353|
| P1 observed Hz |47999.401367|46481.799062|47999.659613|47998.898105|47999.290395|
| P2 observed Hz |47999.336578|46481.767463|47999.686646|47998.805950|47999.321804|
| P1/P2 fitted Hz |48000.034751/48000.033877|46333.724777/46333.699503|47999.979017/47999.982071|47999.954457/47999.949333|48000.069722/48000.162361|
| PCM exact/normal terminal |PASS|PASS|PASS|PASS|PASS|
| Realtime verdict |PASS|FAIL|PASS|PASS|PASS|
| P1/P2 >2T |1/1|500/498|0/0|0/0|0/0|
| P1/P2 excess >2T ms |.059533/.041233|70.021033/71.777400|0/0|0/0|0/0|
| P1/P2 steady gaps <T/2 |0/5|0/64|0/0|0/0|0/0|
| P1 gap p50/p95/p99/max ms |1.2813/1.811690/2.023494/2.7262|.5512/1.105165/1.354417/2.6505|2.5719/3.053/3.123536/3.5945|5.3278/5.75396/5.933056/6.2849|85.3399/85.73935/86.06275/86.3885|
| P2 gap p50/p95/p99/max ms |1.2816/1.817/2.0312/2.7079|.55185/1.11959/1.359978/2.6855|2.5728/3.05394/3.126644/3.5931|5.3289/5.7552/5.93304/6.3023|85.3476/85.78575/86.06355/86.4015|
| P1 abs jitter p50/p95/p99/max ms |.240633/.500627/.690161/1.392867|.155067/.438498/.687750/1.983833|.125567/.400013/.489573/.927833|.190667/.476473/.703475/1.073233|.194267/.573967/.880350/1.073633|
| P2 abs jitter p50/p95/p99/max ms |.240633/.504657/.698565/1.374567|.157267/.454533/.693311/2.018833|.125967/.402833/.494029/.926433|.191433/.484080/.697321/1.077933|.196867/.622150/.880250/1.068167|
| P1/P2 end phase ms |.3742/.4147|949.121933/949.142333|.2128/.1959|.6887/.7463|.4428/.4232|
| P1/P2 max abs phase ms |2.342733/2.393533|950.676833/950.670533|.985833/.987267|1.222233/1.282833|1.237433/1.229333|
| T01 p50/p95/p99/max ms |.0002/.0007/.001/.0223|.0001/.0005/.0007/.0242|.0001/.0003/.0006/.0115|.0002/.0008/.0011/.0248|.0003/.001/.001745/.0028|
| T12 p50/p95/p99/max ms |.0212/.0699/.101597/.6691|.008/.0429/.067412/.4776|.0094/.0288/.069288/.1432|.0127/.0677/.0889/.4382|.02975/.15837/.184244/.5433|
| T02 p50/p95/p99/max ms |.0214/.0705/.102197/.6693|.0081/.0434/.068012/.4779|.0095/.0292/.069647/.1433|.0129/.0683/.08925/.4386|.03005/.159335/.185195/.5447|
| Reblock residence proxy ms |0|0|0|0|0|
| Host/consumer CPU seconds |.8125/.203125|.640625/.078125|.109375/.015625|.265625/.0625|.0625/0|
| Combined CPU % (20 logical) |.169236|.119756|.020827|.054680|.010411|
| Host WS/private max MiB |32.46875/22.41406|31.79688/22.36719|31.80078/22.37109|31.80078/22.36719|31.80469/22.37109|
| Consumer WS/private max MiB |23.11328/18.39063|25.33203/21.10938|21.23438/16.97656|20.60156/16.28516|21.61328/15.64063|
| R3 planned/entries |22504/22504|43589/43589|11254/11254|5626/5626|352/352|
| R3 overdue/extensions/repayments |111/5667/686|3817/15385/14790|0/0/0|0/0/0|0/0/0|
| R3 repaid ticks |898536|10884936|0|0|0|
| R3 peak/final debt ms |1.6156/0|950.0624/948.9614|0/0|0/0|0/0|
| Max wake late ticks |18131|23019|9856|12092|12318|

Next: frozen direct DLL, ten original C06 two-second functional sessions (8 rates, restart, COM recreation, left-aligned 16/24/32-bit fixture in PCM32LE container), representative H=S and single span, discard forced reblock/tail sessions. Four original C05 boundary cases and six original IPC cases plus actual previous magic/control2 hello rejection. IPC fixture now 128f single record. Test-only CMake adds TransportTest. No product rebuild. Static adaptation and all seven embedded file SHA256 verified; Windows parser/build/run not yet performed. Verify 15 frozen sources, DLL and SDK; existing temporary registration cleanup and 400MiB archive. Direct 30s real-use DSD512 load remains open, as do ordinary host/A05/cross-ownership etc. Preserve prior 180s S64 evidence; do not label short functional sessions as 30/180s performance tests. Not independent A04 approval.

| Artifact | SHA256 |
|---|---|
| Full archive |8a1ae91bd48ba2934b5e1aa9c3f450bcd9eaeee01ce28e8d9beddc8c750e8eea|
| Review archive |7065d8dd30320bbd8edc2ed445ff532d44c8e6c810a7d93128e792820fdce379|
| H64 P1=P2=reference |5887b40b8d46d65473ce34a50b418a0262283944f7c51db32bc2958e061acc22|
| H32 P1=P2=reference |3715819c801995e4c2b6902f91445e8c253ca0bb4ca8239e0c6c69dda7e8b710|
| H128 P1=P2=reference |be66d7341949d418775268c128da56eb69e070728add9d35c0f656cccddce34e|
| H256 P1=P2=reference |6583c82451c49792a4d5f34c38236cc6bcc382ddf0e934ad8a4016fdfdb6f41f|
| H4096 P1=P2=reference |8a44f820e0c78c6bf1b3a705ffb8f7072eb2e370d2116ba43a011032ff4cb3ff|
| Direct DLL (field reported) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
| MeasureHost (field reported) |4cdc24bbe88e45e1c843f8490c37416c7953d02a8fc206e7181fb8539c70e978|
| MeasureConsumer (field reported) |5306b64eb2e61a6d7d93f0ddc29d64b443953e54d0342007ce2fbd656fff8083|
| Run_ASIO_A04_SH30.ps1 |59f7300268f4dadca3e0334aad80aa85f44fe1644d972dee58d07949828f1edf|
| Run_ASIO_A04_SH_Regression.ps1 |0e8f9215aa5224f61840ec36123f9bbdf104875caea316b194e2365ff804fe70|
| LifecycleHost.cpp |4fd71540f1aa91dddef27014b5a02c7d356e9e3973151c481e18c66e04ef6fdd|
| FormatConsumer.cpp |5564d589e5dab98469c0de39760920dfe3bae6093372bf8c6622a3c5f6f1ded4|
| FormatFixture.h |6ac86991c2bad42f66f00e3b9f7cd87c2a51df3baa986d90d59bcb09cd56fb13|
| BoundaryTest.cpp |72b3fbcef3f27e3dbd1e3da8c3e984e667da3689c07be39a22b929ebbc4f744d|
| ConsumerTest.cpp |8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4|
| TransportTest.cpp |6f545536b4fcf6fc74d1c6083376d8715658b30dd6a3f899cee7bfb52314f8e4|
| Test-only CMakeLists.txt |7c5e724d671118391e2a24a6c98736ef84395ea3b433a5cbe7b884ffc0c38b40|
