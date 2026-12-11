# R5.4 result — 52 frames Bit-perfect PASS, overall timing targets unmet
English | [한국어](R54_CLOCK_RESULT_KO.md)

2026-12-11 KST. Fixed 52-frame Ultra/Low Latency reference and absolute bit-perfect gate. 48k PCM16 stereo exclusive/event, one 60s trial, 7 credits/MMCSS, separate YouTube output under uncontrolled load, concurrent DSD512 untested. Cap3625 HNS for 52 only, other R5.3 behavior unchanged. Actual build/test signing/install and original file/live endpoint recovery reported successful (not loaded-memory attestation); no user-mode rebuild, multiple translation units rebuilt. ZIP/binaries retained on field host.

Runner 36ec01d471d3bfb060b368999665a2c6c133ab97; driver e1f5869da2c78bacf0e3bd56ab6ed94db3256c5b; tester c7957b34036a04395123fe29b1f2ed7ff64913f0.
ZIP STEP07_R54_Clock_20261211-132414_fd300bb2.zip, 30238173 bytes, SHA256 9B4EA2C794DBFC090DF2AF93D94E615F2E367F0898E59A894798D6C103173175.
Manifest E6E266AAEE9ECD4C6A81662966B1773E075DE5ED23A427617E19025B8171CE6C; BuildIdentity 181FD4E1379C2F2B9D0EF2C173A3B86738574FEE83311C143287579F94F9E72B; RunStatus 24995B667E456C83725005E78C6C97B5683B0533EEF4D27BF985629C055355C6; SourceBlobs DED6F4957A5A13A3487A7807277FB180CC2F2CB6F6C2071805F30D711732E27B; Trials 0C8A78666FE0A10B73E5885FC4828A15343E13C1C0AC6ADDD5D0326C96249178.
Signed SYS 56700EB53CEF1131609CF4BFE13793BBF35C8583706875170B093BC606AFBEF3; unsigned SYS 67CE4AC4A8DAB4326E07583979E10042150C21638B9865A4333DB0640F82943E; INF 4682C4DDD6FAB8953D87DA64A0642E44BBCDDAC6B820761C1A3D3925CFC351F3; CAT 15D890BBAABABAECA7916964AFE539617B1923D3A4F4240413D042EA22212AE6; tester B6A418C7F92D1E48B06F367E0B605990B132E30519594EE7E47ABB53D9406402.

|Metric|R5.2 60s|R5.3 60s|R5.4 60s|
|---|---:|---:|---:|
|Cap HNS|4000|3250|3625|
|Exact frames|2880072|2880072|2880072|
|Effective Hz|48000.3076909|47999.3011898|47999.4635903|
|Drift ms|-.3846|.8735|.6705|
|Phase p2p ms|4.9397|8.30633333333|5.76993333333|
|Jitter P99/max ms|.483866666667/1.27986666667|.488466666667/.990566666667|.480966666667/1.29756666667|
|Gaps >2T|2|0|1|
|B58|15423|10392|13485|
|T01 P50/P99/max ms|1.9964/2.6991/3.4316|1.9993/2.6693/3.4101|1.9958/2.7064/3.3938|
|T12 P50/P99/max ms|.0777/.4689/.7489|.0747/.4694/.7566|.0786/.4756/.7338|
|T02 P50/P99/max ms|2.121/2.8639/3.6639|2.1185/2.8533/3.521|2.1212/2.859/3.4305|
|Test process CPU one core %|6.70571|6.52482745865|6.81009718083|

Direct raw evidence check: 64/64 manifest sizes/SHA match, only manifest additional. P2.bin 55386 records, all 2880072 frames (2880000 synthetic tokens +72 zero tail) zero errors, contiguous record_seq/first_frame and matching P1 QPC observation. Field P1/P2 exact, zero modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed; B13=0, terminal5/3, accepted=published=55386, pending/inflight=0. No separate independent P1 ETL decoding. T01/T02 signal-frame-weighted, T12 all records, higher percentile, QPC10MHz. Clock.csv 55383 intervals, min/max gap .7544/2.3809ms; phase nominal-relative P1 p2p. CPU first/last Resources difference, peak WS29413376, max private20230144 bytes; kernel-only cost and long-term leak not determined. B54=24187, B55=11053/738.3448ms, B56=835/739.2239ms, B57=54 last .2705ms, B40/41=4/3.

Absolute bit-perfect gate PASS. T01 P50≤2ms met. R5.3 proposed drift/phase/jitter P99/max/T12 P50/T02 P50/P99/>2T targets unmet. R5.4 improves T02 max but insufficient evidence to replace R5.2 clock/phase or R5.3 maximum jitter. Single uncontrolled trial cannot establish causality or reproducibility. Implementer decision: stop repeated midpoint cap screening, freeze R5.2/R5.3/R5.4, retain R5.2 clock reference. Next analyze existing supply/consumer boundary evidence and consider only separately justified improvement factors. Product sources unchanged; integrated approval and actual multi-format/load verification incomplete.
