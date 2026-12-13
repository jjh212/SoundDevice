# P01 — 52/56/60/64/68f integrated 30-second results and independent review
[한국어](P01_PERIOD_SELECTION_30S_RESULT_KO.md)

2026-12-13 KST. Verifier report directly requested by designer. [Authorized directive](P01_PERIOD_SELECTION_30S_DIRECTIVE.md). 40 finalized cases, 38 completed measurements, two P01 failures. Sole gate P01: 52/60/64/68f 8/8 each, 56f 6/8 disqualified. **Recommend 68f as common Ultra/Low-latency candidate; final joint designer decision pending.** Other P targets are reference metrics, not disqualifiers.

## Identity and evidence
Product 1cc792f2c234e2e0985143571127f1b17b3d6677. Actual SYS SHA256 in both runs verified: 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450. Tester 66cda367e8d3f67fa57ce90ba0306ece7a6c4c12, blob b4be65cde3f8f0e602864361b7b3a35709c37298, actual EXE SHA256 617B88397E8F3785138EF21E2F4FCB90C3512843DBFF12ED300FC7541D7B3BF0 verified. Git configure admission extension for five mapped 30s PCM16/load0 periods; identical suffix from const GUID G1 versus 637af9e7. No loaded-memory attestation.
Final runner b7256873d814eb6bf41997fda0b1d8ca9c07ff5c; runs 20261213-153612_e9a431a8 (10 finalized), 20261213-155104_06ea91b2 (remaining 30). PCM16 stereo exclusive/event, 30s, eight rates, 1ms declaration, NORMAL/Pro Audio/7, internal load0, no prescribed external load; environmental equivalence not fully established.
Raw P01_PeriodSelect30_20261213-155104_06ea91b2.zip 1773069444B, SHA256 1EB8816AC9AAACF152019477CE5A636FA58C033737424D727508C6FECDC62BAD verified via five stored split parts (419430400B×4 +95348046B), ZIP offset32. 1247 entries; 1246/1246 manifest lengths/hashes/read CRC match. Review SHA256 30C1E24E0B6F5EFE97157CC854A70FBCCADF4EF255DE575197F66469D7B2164A verified; 1038 entries, 1037 common (1036 manifest-listed) match. Original evidence retained at D:/SoundDeviceLab and designer upload, not in Git.
38 completed cases: 200036357 matched PCM frames per existing tester; no independent full payload or P1 ETL re-decode. Recomputed ppm, phase PP, >2T and max jitter from complete signal records in P2_observations for 38 cases, matched within floating-point error and zero count differences. P99/latency/resources use original measurements. Checked failed Results/ExecutionErrors/Context/BoundaryStatus; root cause not established. Final recovery 144072/144072 PCM PASS and console SELF_RECOVERY=PASS. Communications role warning and actual routing/priority verification limitation preserved.

## P01 failures
56f/48k: producer render event timeout or abort, 400344 matched frames (~8.34s), terminal6/reason6, execution_ok=0, exit2. 56f/192k: actual224f, same error, 4193728 frames (~21.84s), terminal6/reason6, execution_ok=0, exit2. Matched data had no alteration/loss/insertion, but neither completed 30s. B31=0 in both; do not label B31 fault. Partial 192k run had one additional >2T (2.5512ms), not included in completed-case 13. 56f disqualified. Continued following 3s functional check.

## Candidate comparison
Worst values among completed cases; counts/branches/repaid amounts summed. 56f only six completed cases; missing failed values are not zero. 2ms P02 reference, not gate.
| 48k ref f | 52 | 56 | 60 | 64 | 68 |
|---|---:|---:|---:|---:|---:|
| P01 | 8/8 | 6/8 | 8/8 | 8/8 | 8/8 |
| 20ppm | 7/8 | 4/6 | 7/8 | 8/8 | 8/8 |
| P02 (20ppm/2ms) | 0/8 | 0/6 | 0/8 | 0/8 | 6/8 |
| P03 zero gaps | 6/8 | 1/6 | 8/8 | 7/8 | 8/8 |
| >2T count (completed) | 2 | 13 | 0 | 1 | 0 |
| Worst abs ppm |22.707|110.607|56.862|13.915|13.519|
| Phase PP ms |7.035|13.942|4.622|3.475|2.856|
| Jitter P99 ms |.520|.695|.721|.674|.583|
| Jitter max ms |1.253|2.310|1.203|1.410|1.184|
| T01 P50/P99/max ms |2.040/2.751/3.511|2.241/3.218/5.170|2.490/3.185/4.224|2.574/3.322/4.466|2.755/3.324/4.706|
| T12 P50/P99/max ms |.0868/.5163/.8012|.0539/.4549/.7600|.0528/.4559/.8049|.0520/.4556/.7953|.0688/.4505/.7901|
| T02 P50/P99/max ms |2.112/2.865/3.613|2.310/3.278/5.179|2.513/3.283/4.332|2.648/3.436/4.539|2.845/3.485/4.872|
| CPU ms max |2671.875|2500|2359.375|2234.375|2375|
| CPU one-core max % |8.873|8.298|7.835|7.419|7.884|
| peak working set bytes |62758912|62566400|62316544|62169088|61947904|
| peak private bytes |53682176|53448704|53223424|53035008|52879360|
| B53 / B54 / B55 / B56 (Trials) |0/65080/25372/1945|2525/64690/31733/0|830/41722/9046/0|105/20715/1123/0|9/10022/103/0|
| Repaid ms (Trials) |1708.1616|3259.5746|1123.6444|148.5578|14.3988|

## Per-rate measurements
| Ref | Hz | P01 | signed ppm | phase PP ms | >2T | jitter P99/max ms | T01 P50/P99/max ms |
|---:|---:|---|---:|---:|---:|---|---|
|52|44100|PASS|4.835|4.396|1|.494/1.253|2.040/2.708/3.511|
|52|48000|PASS|4.801|4.263|1|.498/1.087|2.015/2.686/3.228|
|52|88200|PASS|8.885|4.811|0|.520/.918|2.026/2.751/3.203|
|52|96000|PASS|18.926|4.488|0|.500/1.008|2.019/2.716/3.422|
|52|176400|PASS|16.619|5.526|0|.498/.931|2.012/2.723/3.224|
|52|192000|PASS|6.925|4.763|0|.476/1.026|1.993/2.744/3.298|
|52|352800|PASS|-22.707|6.548|0|.499/.937|2.018/2.689/3.177|
|52|384000|PASS|6.948|7.035|0|.475/.958|1.998/2.724/3.281|
|56|44100|PASS|10.276|3.381|2|.640/1.229|2.241/2.919/4.314|
|56|48000|FAIL|—|—|—|—|—|
|56|88200|PASS|-4.429|7.072|0|.673/1.107|2.223/3.164/3.749|
|56|96000|PASS|-110.607|9.786|4|.683/1.286|2.212/3.159/4.208|
|56|176400|PASS|-97.011|13.942|2|.678/2.310|2.215/3.153/5.170|
|56|192000|FAIL|—|—|—|—|—|
|56|352800|PASS|5.059|9.069|2|.695/1.190|2.200/3.218/4.248|
|56|384000|PASS|-17.327|10.310|3|.666/1.311|2.212/3.141/4.084|
|60|44100|PASS|10.563|3.332|0|.705/1.201|2.490/3.130/4.217|
|60|48000|PASS|-56.862|4.622|0|.720/1.203|2.468/3.141/4.224|
|60|88200|PASS|-16.059|3.645|0|.711/1.111|2.459/3.125/4.059|
|60|96000|PASS|7.224|4.183|0|.721/1.165|2.464/3.146/4.080|
|60|176400|PASS|-1.874|3.121|0|.707/1.123|2.447/3.158/4.052|
|60|192000|PASS|-10.937|3.467|0|.705/1.160|2.437/3.152/4.022|
|60|352800|PASS|5.500|3.289|0|.715/1.153|2.466/3.185/4.160|
|60|384000|PASS|12.641|3.941|0|.710/1.151|2.434/3.180/4.155|
|64|44100|PASS|3.339|2.317|1|.665/1.410|2.569/3.288/4.142|
|64|48000|PASS|-13.915|2.293|0|.669/1.077|2.560/3.307/4.020|
|64|88200|PASS|2.866|2.116|0|.662/1.078|2.558/3.322/3.862|
|64|96000|PASS|-12.588|2.292|0|.662/1.201|2.572/3.246/4.078|
|64|176400|PASS|-9.387|2.575|0|.674/1.168|2.566/3.252/4.448|
|64|192000|PASS|-13.792|2.519|0|.627/1.086|2.570/3.168/3.719|
|64|352800|PASS|1.073|2.539|0|.642/1.121|2.568/3.185/4.466|
|64|384000|PASS|4.936|3.475|0|.646/1.056|2.574/3.201/3.772|
|68|44100|PASS|-13.519|1.952|0|.583/1.025|2.719/3.305/3.866|
|68|48000|PASS|-.794|1.314|0|.560/.994|2.752/3.301/3.789|
|68|88200|PASS|2.702|1.236|0|.563/.966|2.755/3.291/3.715|
|68|96000|PASS|.302|2.856|0|.569/1.045|2.749/3.324/4.706|
|68|176400|PASS|-10.218|1.974|0|.575/1.184|2.744/3.318/4.389|
|68|192000|PASS|-2.981|1.834|0|.568/1.001|2.738/3.314/3.802|
|68|352800|PASS|-3.718|2.222|0|.567/.975|2.743/3.304/3.819|
|68|384000|PASS|-13.199|1.376|0|.566/.926|2.743/3.292/3.760|

## Selection
68f: P01 8/8, zero >2T, mean abs ppm 5.9292, phase PP 1.8456ms, jitter P99 .5688ms, max jitter 1.0145ms. Corresponding 52f 11.3308/5.2288/.4947/1.0147; 60f 15.2075/3.7001/.7118/1.1583; 64f 7.7370/2.5157/.6558/1.1496. 68f best combined clock, phase, supply interval and max jitter. 52f best P99 jitter/acquisition latency, larger phase excursion and recovery activity. Versus 64f worst T01 P99 difference .0017ms, P50 +.1809ms. 68f 96k T01 max4.706ms, 176.4k jitter max1.184ms are reference weaknesses, not fails. Lower B53/B55/repaid amounts observed, not proof of causal recovery superiority. R52Observed 52f 8/8, 56–68f 0/8; actual paths differ, no frame-only causal claim. Supply jitter of identical PCM is not direct sound quality difference. **Recommend 68f common candidate, retain 52f latency reference.** No product spec/source changes or new directive before designer decision. One 30s turn does not guarantee long-term uninterrupted operation.
