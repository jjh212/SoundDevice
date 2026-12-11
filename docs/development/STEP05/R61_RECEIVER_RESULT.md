# R6.1 result — fixed 52-frame receiver priority comparison
English | [한국어](R61_RECEIVER_RESULT_KO.md)

2026-12-11 KST. Designer fixed 52 frames and absolute bit-perfect gate. 48k PCM16 stereo exclusive/event, NORMAL then HIGH 60s each, exact same signed R5.2 driver and R6.1 tester, 7 credits/MMCSS Pro Audio, separate YouTube output/uncontrolled load, concurrent DSD512 untested. One user build; no driver build/sign; original file/live endpoint restoration reported (not loaded-memory attestation).
Runner 45d5eb09c337d42382bcb8819ad522837b266d65; driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb (R5.2); tester 7d16134651997b1fe695eebdf2bb9ea446e272b0.
ZIP STEP07_R61_Receiver_20261211-133324_7ca50d09.zip, 58543982 bytes, SHA256 07FA9E71F1DD71FEFBAEE2C2B92BAD9009A7FDE4AE10A5E749FD8DC43583FF53.
Manifest 88C076BBB47776522D7F6A674A4EBDE310A48399ED0F7FAECE0049179B0ED568; BuildIdentity 8E3C425478C23E48B348573FA6027FF67C2F8EC49EC5ACD036066C6933BD1A59; RunStatus 50B8362A5B18912C3C36C4167BF338D65F146767D955D1B75334B5E2300367FD; SourceBlobs DF065871B2802924E8B1D427D151D2EF80B26BA06E74D65C9271160496048EDB; Trials 8BC07671266B9EDBFD15B3B85BFBDCC985F5FB0A431F03326630A3144ED4771D.
Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70; INF 96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95; CAT BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43; tester 9557BFB65ECCD7644B32D3CD8836401953B22A39467851F0048F8AECBB98BE4F.

|Metric|NORMAL|HIGH|
|---|---:|---:|
|Exact frames|2880072|2880072|
|Effective Hz|47999.0535111|48000.155205|
|Drift ms|1.1831|-.1940|
|Phase p2p ms|4.44263333333|14.3243|
|Jitter P99/max ms|.485266666667/.972866666667|.478666666667/.961666666667|
|Gaps >2T|0|0|
|B54|21384|10616|
|B55 / repaid ms|8309 / 556.5535|3708 / 249.3534|
|B56 / added ms|635 / 558.0807|293 / 249.3534|
|B58|14614|7379|
|T01 P50/P99/max ms|1.9965/2.6837/3.5666|2.0281/2.6329/3.2985|
|T12 P25/P50/P75/P95/P99/max ms|.0349/.0762/.3712/.4331/.4662/.7384|.0300/.0371/.0702/.4197/.5047/.7658|
|T02 P50/P99/max ms|2.1209/2.8559/3.6287|2.0864/2.7747/3.3958|
|T12 >.3ms count|18008|7769|
|CPU one core test process %|6.94032048|3.48291563|
|Peak WS bytes|29401088|29429760|
|Max private bytes|20221952|20262912|
|Max debt B56−B55 ms|3.4618|13.4235|
|Final debt ms|1.5272|0|


Raw evidence independently rechecked: 78/78 manifest size/hash match, only manifest additional. Each P2.bin 55386 records (2880000 token+72 zero tail frames) all exact; contiguous record_seq/first_frame, P1/P2 QPC match observations. Total 5760144/5760144. Field P1/P2/synthetic gate PASS; zero modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed, B13=0, B40/41=3/3 each, terminal5/3, accepted=published=55386, pending/inflight=0. No separate independent P1 ETL decoding. T01/T02 signal-frame-weighted, T12 all records, higher percentile. Phase p2p = nominal-relative P1 phase range (first_frame<2880000). Clock.csv uses 55383 complete packet intervals (partial tail excluded), different scope from phase. CPU first/last Resources delta, not kernel-only or long-term leak evidence.

HIGH T12 P50 falls 51.3%, P75 .3712→.0702ms, >.3ms 32.51→14.03%, T02 P50/P99 improve. T12 P99 .5047ms and phase p2p deteriorate. HIGH debt analysis: B55/56 HNS flags+eos_bytes*2^32, cumulative B56−B55. Relative to first P1, max debt 13.4235ms at 47.3549886s, max phase13.5200667ms at47.3573534s, debt0 at47.634055s (~279ms recovery). Overall B55 cap1354 HNS hit 336/3708, 22/347 (6.34%) when post-repayment debt>4ms. Insufficient grounds to raise repayment cap alone; temporal match of transient debt and peak phase, external scheduling cause not established. NORMAL max debt3.4618ms, final1.5272ms. HIGH variation rises at35–50s, not persistent accumulating drift.

Implementer decision: R5.2+HIGH promising but single sequential A/B confounded by time/external load. Reverse-order HIGH→NORMAL 60s each once to screen reproducibility using exact same driver/tester binaries, no build/sign; continuous same video on separate output, minimize deliberate seeking/tab switches. External load not guaranteed controlled. No product source changes, new cap/repayment tuning or public ZIP/binary upload. Integrated approval incomplete.
