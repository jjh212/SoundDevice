# R6.2 result — Bit-perfect PASS, HIGH delivery-latency benefit not reproduced
English | [한국어](R62_RECEIVER_RESULT_KO.md)

2026-12-11 KST. 52 frames, 48k PCM16 stereo exclusive/event, HIGH then NORMAL 60s each. Exact R5.2 driver/R6.1 tester reuse reported; zero build/sign. Separate YouTube output, continuous playback requested, actual load control unconfirmed, concurrent DSD512 untested. Original driver file/live endpoint recovery reported (not loaded-memory attestation). R6.1 values quoted from its result document.
Runner 7f36768d8daa76aaa5d54a4a5bc075cc268c4afc; driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb; tester 7d16134651997b1fe695eebdf2bb9ea446e272b0.
ZIP STEP07_R62_Receiver_20261211-134407_8146ed08.zip; 58388666 bytes; SHA256 3497FCD7BCAA7468D272025AEA4A096B54B1A89CC0270B0DB79468D0D29BCAA3.
Manifest 0D5B1E980C18C19979A218DE6E0227F88D58662DF88BBAC6FF30076997EF082E; BuildIdentity 4BDB71CC3F9483C4CDA652885A62D698CCD84CAEE1258DC2D527209C4EE3E3E5; RunStatus F1F0AA4A246B8EA4318DBE7E73A7B2FB7FF849CA65C419BB3BFD2606ED6CFB9A; Trials 9C95A0A76FE1503AEAEFF14DC1093CC71B9731C313113D8BF625E41504BC137E; SourceBlobs DF065871B2802924E8B1D427D151D2EF80B26BA06E74D65C9271160496048EDB.
Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70; INF 96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95; CAT BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43; tester 9557BFB65ECCD7644B32D3CD8836401953B22A39467851F0048F8AECBB98BE4F (BuildIdentity).

|Metric|R6.1 NORMAL #1|R6.1 HIGH #2|R6.2 HIGH #1|R6.2 NORMAL #2|
|---|---:|---:|---:|---:|
|Exact frames|2880072|2880072|2880072|2880072|
|Effective Hz|47999.0535111|48000.155205|48000.1889663|48000.443697|
|Drift ms|1.1831|-.1940|-.2362|-.5546|
|Phase p2p ms|4.44263333333|14.3243|4.39883333334|4.01926666667|
|Jitter P99/max ms|.485266666667/.972866666667|.478666666667/.961666666667|.482666666667/1.13536666667|.485866666667/.952866666667|
|Gaps >2T|0|0|1|0|
|T01 P50/P99/max ms|1.9965/2.6837/3.5666|2.0281/2.6329/3.2985|1.9929/2.6924/3.5292|2.0375/2.6525/3.4762|
|T12 P25/P50/P75/P95/P99/max ms|.0349/.0762/.3712/.4331/.4662/.7384|.0300/.0371/.0702/.4197/.5047/.7658|.0365/.0826/.3736/.4442/.5047/.7494|.0072/.0355/.0510/.3953/.4503/.7576|
|T02 P50/P99/max ms|2.1209/2.8559/3.6287|2.0864/2.7747/3.3958|2.1271/2.8681/3.6016|2.0832/2.7738/3.5080|
|T12 >.3ms count|18008|7769|18770|5092|
|B54|21384|10616|23890|9670|
|B55/repaid ms|8309/556.5535|3708/249.3534|9440/624.9266|2141/141.8895|
|B56/added ms|635/558.0807|293/249.3534|712/624.9266|159/141.8895|
|B58|14614|7379|15742|6858|
|CPU one core %|6.94032048|3.48291563|6.80942497139|2.98932359097|
|Peak WS bytes|29401088|29429760|29405184|29433856|
|Max private bytes|20221952|20262912|20217856|20262912|
|Max debt ms|3.4618|13.4235|3.7032|3.0488|
|Final debt ms|1.5272|0|0|0|

R6.2 ZIP SHA matches; all 72 manifest sizes/SHA match, only manifest additional. Direct exhaustive P2.bin comparison: 55386 records each, 2880000 synthetic tokens plus 72 zero-tail frames each, zero errors; record_seq/first_frame/P1/P2 QPC match observations. Field P1/P2/synthetic gate PASS, zero modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed, B13=0, B40/41=3/3 each, terminal5/3, accepted=published=55386, pending/inflight=0. P1 ETL not independently decoded. T01/T02 signal-frame weighted, T12 all records, higher percentile; phase nominal-relative signal P1 P-P, clock 55383 complete packet intervals. CPU first/last test process Resources delta, not kernel-only.

Second-run T12 P50/P75/CPU/B58 improvements recur in both orders. HIGH priority-specific T12 benefit not reproduced. HIGH absolute drift small in both trials (.194/.2362ms), but T12 P99 .5047ms in both (above existing .50 target); R6.2 HIGH max jitter1.1354ms and one >2T gap. NORMAL R6.2 T12 P50 .0355ms and max jitter .9529ms. No causal conclusion: order/system state/external load confounding; identical driver does not isolate cause. Defer HIGH default adoption; retain R5.2 and NORMAL baseline. Stop priority tuning and unsupported repeated runs. First analyze existing time-series/initial state/load/debt evidence; further experiments only with a justified isolating hypothesis and plan. No product source change. Integrated STEP05–07 approval, multi-format/lifecycle/DSD512-load validation incomplete.
