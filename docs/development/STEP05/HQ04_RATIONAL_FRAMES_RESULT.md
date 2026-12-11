# HQ04 rational frame grid — 180s results
[한국어](HQ04_RATIONAL_FRAMES_RESULT_KO.md)

2026-12-11 KST. [Plan](https://github.com/jjh212/SoundDevice/blob/37fc13e596cae752efaa8b1546295fb0ac8142ff/docs/development/STEP05/HQ04_RATIONAL_FRAMES.md).

ZIP STEP07_HQ04_RationalFrames_20261211-161455_1a7108c6.zip, 356913626 bytes, SHA256 614F7BB71DAE45AC54264B1FE40AC49D5D1FC7459D6DDAAE23B790141B295192; manifest 144/144 size/hash matched, only FileHashes.csv extra. FileHashes.csv 89D464FA48ACFC7D9D3C1BB86A5B8E3471EBB7DFFD0FB8951D099DD55F719E9B; BuildIdentity F77BBBDC7DB679F4E6FFB0493F14A186E08487D055473B78652D638D28521D90; RunStatus 544CB3190883FD90B8E779749A0FEED970A4B29F5652D3F47878D5F02F4F4035; Context 3BC9E6590F746C3CEBFE79CEF6210E9928CFC551CEE40849C92FD77CB1120D77; Trials FF6C39E9F8C2817C01EF5D5FF856108C69DC4994DD7A095085ACE003F0604E05; SourceBlobs C2084B58C37CBAA7FDB5B7F2D8C4D34D04C33E155B39E868563AE787125551EC; TesterSourceBlobs 6CF4C62ABC5CA1C7C3827CC7D064198207D45CA8D25380906EDC7917B8291C0D. Source 8d6f91a1c6815b6471c8703247e6ca892c1bafe7, runner 37fc13e596cae752efaa8b1546295fb0ac8142ff. Signed SYS 579B2DB6BB95C4E2B40521E16017FAEC6FB26A1DC9F8723C24787584F9398B1A; unsigned SYS 19E2E83FE6173A960C1591596CDA9B63989B6F0959884B55F1BD65B2E2DEC1A2; INF E350D5E0074257B354D26449644D45C1966FD4E8A7064637AC499C27631973EE; CAT 14FD089DA49ABC150F6CF6B5B938B93FA8EA406D4065A004CC5F949D77B8449B; tester 188AB2E0D61E6327C6F5AFEEA01164D02442BDF596F20C122D1F9CF2A5175987. Cache HQ04Build_20261211-161455_1a7108c6/Source.

48k PCM16 stereo exclusive/event, 1ms declaration, 19200B cap/7 actual credits, NORMAL/worker0, YouTube on separate output (uncontrolled), same signed driver/tester, 180s×5. Field build/sign successful, exact negotiation and PCM gate5/5, original file/live endpoint recovery reported. Windows GetDevicePeriod minimum1.0204/default10ms identical. Verified ZIP manifest and independently compared all P2.bin tokens43,212,480/43,212,480 (8640000 signal + one zero-tail packet each); continuous seq/first_frame and P1/P2 QPC CSV agreement. Results.txt all modified/missing/extra/metadata/sequence/duplicates/out-of-order/gaps/ETW loss/malformed/P0 errors/status missing/pending/inflight0, terminal5/3, accepted=published. BoundaryStatus24 events each, malformed/lost0, Trials.csv B13/53/54/55/56/57/58=0. >2T all0. No independent P1 ETL decode. File identity not loaded-memory attestation.

|Frames|Records|Exact frames|Full signal intervals|Effective Hz|Drift ms|ppm|Jitter P50/P95/P99/max ms|Phase P-P ms|Phase P-P each 60s segment ms|
|---:|---:|---:|---:|---:|---:|---:|---|---:|---|
|480|18001|8640480|17999|48000.0289616|-.108600|.603367217744|.161800/.470300/.639300/.968100|1.008400|1.002800/1.007800/.938500|
|1200|7201|8641200|7199|48000.124791|-.467900|2.59981228745|.179400/.504500/.699300/1.125400|1.185400|.905000/1.184700/.908200|
|2400|3601|8642400|3599|47999.8055468|.729000|-4.051108901|.177700/.547700/.722100/1.066600|1.221400|1.215600/.952400/.921100|
|3600|2401|8643600|2399|47999.9726019|.102700|-.570793060262|.183700/.540300/.724500/1.006200|1.139400|1.138000/.927300/.994200|
|4800|1801|8644800|1799|48000.006537|-.024500|.136186788957|.151600/.471100/.677000/.823000|.938200|.811200/.934700/.897900|

|Frames|T01 P50/P99/max ms|T12 P50/P99/max ms|T02 P50/P99/max ms|Tester CPU% one-core|System busy%|Peak WS B|Max observed private B|
|---:|---|---|---|---:|---:|---:|---:|
|480|19.914200/20.499700/20.813300|.052300/.419500/.757000|19.979200/20.582200/21.106400|1.509460|6.760989|47964160|38899712|
|1200|49.912100/50.508000/51.074700|.057400/.430800/.577900|49.978700/50.610900/51.134600|.052044|8.718847|46759936|37703680|
|2400|99.913400/100.589700/100.829200|.054400/.428500/.505600|99.974300/100.672900/100.948500|0|7.343006|46268416|37445632|
|3600|149.914300/150.612200/150.915700|.045100/.427600/.541700|149.969700/150.691400/150.956800|.043357|7.519791|46243840|37429248|
|4800|199.898700/200.482100/200.743900|.046600/.424400/.673000|199.961900/200.595700/200.980400|0|8.598556|46067712|37507072|

QPC10MHz. Phase P-P full signal P1 relative nominal, ranges per 60s segment. T01/T02 equal signal packet weighting, T12 all records, higher percentile. CPU sampled process counter delta one-core; zero means no increment observed, not proof of zero CPU usage. Defer CPU ranking. Actual wakes unmeasured. Six decimals do not imply physical ns accuracy.

4800 leads P50/max/phase/absolute ppm, 480 leads P95/P99 with T02 about20ms vs200ms for4800. Both endpoints are stronger candidates than intermediate points. Max sample count1799 vs17999; do not compare maxima alone. No candidate meets .6ms P99 aspiration; only480/4800 meet max1ms. 4800 long-run clock .136187ppm vs480 .603367ppm. 4800 prior60s P99 .5878/.6428 vs current180s .6770. Single ordered runs, uncontrolled external load and duration differences; no physical DAC jitter/noise measured. Keep4800 limit and 1ms FIX. Propose actual DSD512 concurrent comparison of480/4800 before repeating intermediate points (implementer choice, not approved), same180s and reverse repeat if warranted. 480 possible Media candidate, Media remains deferred. 4800 leading High Quality candidate, no final FIX or independent approval. Existing product source and Ultra/Low Latency FIX unchanged; preserve unmet integrated latency requirements. Existing HQ04 signed package and tester can be reused subject to identity, signer validity and recovery gates.
