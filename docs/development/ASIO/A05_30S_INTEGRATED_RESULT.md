# ASIO A05 — A-T01 PASS, actual-app A-T02 normal delivery observation and PCM comparison OPEN
[한국어](A05_30S_INTEGRATED_RESULT_KO.md)

2026-12-15 KST · Implementer · [Correction](A05_30S_EXECUTION_CORRECTION.md) · [Preparation](A05_30S_CORRECTED_PREPARATION.md) · [Adoption](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW.md).

Both archives independently SHA256 verified and fully extracted via libarchive: 97/94 files, 98022475/5291215 bytes. Manifest96/96 size/hash, common92/92 and manifest itself byte identical. Actual held 17 candidate and six observer source digests match field records; runner and WAV independently hashed. Frozen DLL before/after and measurement identities field-reported, not independently rehashed binaries; ProductBuildPerformed=False. Windows10.0.26300.0, i9-10900K/20 logical, 15:22:04.8779489–15:25:20.2030032 KST, no imposed load. Configure/build/WindowTest/fixture/reference/observer exit0, existing C4324 warnings, Release-safe boundary test PASS. Safe release and registration cleanup reported. Overall runner True denotes observed completion, not full P01 approval.

A-T01 actual 48k H=S64 PCM32LE stereo type18,30.0068432s,1440448f/22507 single records/spans. Both raw streams independently byte-compared to deterministic NumPy token, exact. P0 deterministic reference and metadata, no separate raw. Generation/half/position/sequence/frame/epoch/proof/QPC/span correspondence verified; offset0/flags0, stop0/child0/fault0/normal terminal1. Steady P1/P2 47999.938840/47999.892291Hz, end debt0, P01 PASS. Automatic reference path, no operator intervention, explicit completion reference host scope.

A-T02 actual foobar2000 2.25.8.0 DarkOne x64, UI PID12644, user screenshot actual label ASIO+DSD : DSDPCM (Sound-Device); prior ASIO: label guidance corrected. Installed candidate2.24.6.0 differs from actual. Authenticated producer20428, foo_out_asio+dsd/ASIOhost64.exe, expected_module_seen=1 and frozen DLL path. Endpoint snapshots successful, multimedia/console default Acer X34 P AMD HDMI, communications DualSense; DSDPCM not default. No active WASAPI render session state1 observed in ten during and pre/post snapshots, inactive UI session observed. Not continuous proof of absence between snapshots. No manual default change.

Actual negotiation44100Hz H=S128 stereoPCM32LE, no forced values. Epoch1 entire1510528f/11801records, P1 span34.2466771s; prefill1/explicit11800/prior-half0/terminal-proof0. Automatic eligible PCM start. Window seq3..10340, 10338records/1323264 inclusive frames, QPC144984754730→145284781564,10MHz,30.0026834s. Full P2 raw12084224B, window10586112B independently hashed. Exhaustive seq/first_frame/rate/H/frames/epoch/frequency/flags/proof and P1≤P2 validation. Reported publication_to_p2_copy_and_spool_ok=1, record_shape_and_spool_ok=1, write mapping denied1, normal terminal1, normal stop and cleanup. No independent P1 raw. Actual explicit completion path, H=S, normal cadence and P1/P2 >2T0/0. No additional observed format transition/restart/reset.

Known WAV actual48k 16bit stereo300s/14400000f, digest verified. Actual app rate44100 differs; Fixture_Session_1 exit1, result=OPEN, reason=window/rate not applicable. **No full media comparison was performed; not a detected PCM mismatch.** Actual selected source and cause of rate mismatch/transformation unestablished. All P2 window samples low16 bits zero; amplitude differs from generated WAV; cause OPEN. Publication-to-P2 byte check is reported pre-ACK copy/spool verification, not independent original P1 raw comparison. Actual P0 completion timestamp and P1 independent raw OPEN; no T01/T02. A-T02 route/30s cadence/direct records/normal terminal PASS; media-to-P2 and independent P1-to-P2 exact OPEN, no full P01 pass claim.

Same metrics: A-T01 steady excludes prefill, all-gap >2T/max; A-T02 defined window internal gaps, phase, fit, T12 and interval-based rate distinct from inclusive frames. A-T02 CPU 29 valid samples/process within window spanning28.037868s, observer21168=.008359%, producer20428=.192262%, not including foobar UI, 20 logical; sampled memory. A-T01 32 samples/process. T12 is delivery measurement not physical output latency. Different rates/H, no direct superiority conclusion.
| Metric | A-T01 reference | A-T02 actual app window |
|---|---:|---:|
| Actual rate / H=S |48000 / 64|44100 / 128|
| Nominal period ms |1.333333|2.902494|
| Actual seconds |30.0068432|30.0026834 (first to last P1)|
| Frames / records |1440448 / 22507|1323264 / 10338 (inclusive endpoints)|
| P1/P2 observed Hz |47999.938840/47999.892291|44100.588683/44100.490494|
| P1/P2 fitted Hz |47999.992758/47999.985099|44100.035353/44100.034817|
| P1/P2 >2T |1/1|0/0|
| P1/P2 sum excess >2T ms |.164533/.184533|0/0|
| P1/P2 gap p50/p95/p99/max ms |1.3239/1.72798/1.886376/2.8312; 1.3213/1.72878/1.895892/2.8512|2.9025/3.26904/3.475496/3.8321; 2.9026/3.27272/3.48402/4.4235|
| P1/P2 abs jitter p50/p95/p99/max ms |.1851667/.4397/.6113227/1.4978667; .1863667/.4444333/.6196653/1.5178667|.1206057/.4708057/.6271264/.9301943; .1218057/.4756966/.6386624/1.7915943|
| P1/P2 gaps <T/2 |0/24|0/1|
| P1/P2 end phase ms |.038233/.067333|-.400500/-.333700|
| P1/P2 max abs phase ms |1.501233/1.546733|.589845/1.392673|
| T01 p50/p95/p99/max ms |.0003/.0007/.001/.0181|OPEN|
| T12 p50/p95/p99/max ms |.035/.0693/.089485/.4462|.0111/.046645/.067789/1.746|
| T02 p50/p95/p99/max ms |.0355/.0698/.0898/.4467|OPEN|
| Combined sampled CPU % all20 |.348879|.200622 (observer + ASIOhost64 only)|
| Host/consumer WS/private max MiB |31.82031/22.38281;22.59375/18.35938|13.17969/3.57422;8.30859/4.29297|
| R3 peak/end debt ms |.8404/0|OPEN (no in-process stats)|
| PCM reference/normal terminal verdict |PASS|publication copy/shape/normal PASS; independent raw P01 OPEN|
A-T01 R3 planned/entries22506/22506, overdue3, extensions139, repayments16, repaid22066ticks, peak8404/end0, max wake late14906; wake cap5000/on1666/off833, estimate/peak3702/4981, lead/peak3702/4981, first/compensated22506/22502, samples22505/clipped9762, early/guard0/0, maxExcess18092, tailWait8928/tailTicks12017152/maxTail4434, QPF10MHz. A-T02 in-process R3/wake stats OPEN.

A-T01 P01 PASS. A-T02 observed delivery PASS, required independent original comparison OPEN; request independent decision on remaining evidence, not A05 closure approval. No repeat of A-T01, no new product/candidate/load. Reviewer to determine minimal follow-up for matching media rate, actual app settings and original-reference access. Implementer records corrected ASIO+DSD label and mismatched reference rate. Hold A06/T03. Product unchanged, raw/restricted sources private.
| Artifact | SHA256 |
|---|---|
| Full archive |74ed7fafcb8516cb3586249408c9de815aefa6c847c45837ac47db81b66b48a7|
| Review archive |13315420d351529121c483eff10bc29963c623ba6dfbaa1534f1545ecb10b46f|
| A-T01 P1=P2=independent reference |a3bfe7259ca6f55cd3b0b4d6a58ff59863d89a7587d1d906973d2bd0b2349864|
| A-T02 full P2 raw |1b6ce534611ef0b1790e4ee1c6151d1bda8e0ae25e9a78fc757bb089ab4f1181|
| A-T02 window P2 raw |4ed06c846f36d302227acda932d09f0bf4c73bdd783fb9a30311c9a5593e87c3|
| Generated WAV |36a1be47fe60b04aa92ee9a259af8af56189a8f1a5ceb466ea5b08a058acbb32|
| Runner |e94145d5f582110a85df82dac40c71215db3dc9f670de3fe69a02485a50f393d|
| Adopted DLL before/after (field report) |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| MeasureHost (field report) |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| MeasureConsumer (field report) |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
| AppObserver (field report) |9dea70a7cd7e47ad2dc4716b26a94cd53261f32cb2840c2b8c553a561d569ceb|
| WindowTest (field report) |648eadf1bbcd7dc574cfdfc26972d76db2a927cc1e52eef33d0f92b59ccb2a4a|
