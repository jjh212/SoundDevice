# SH02 — Shared H32 stability refinement field result and independent review request
[한국어](SH02_H32_STABILITY_REFINEMENT_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/95b5bd3304c5706e671082658f1de0d90502761a/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_DIRECTIVE_KO.md) · [Preparation](SH02_H32_STABILITY_REFINEMENT_PREPARATION.md)
2026-12-16 KST · Implementer · run20261216-040849_31b2d44f · product07b8a3128e0ce5f5ae4cf8d93751779ede11f31b. **Same trace SYS 8/8 complete30s exact, P01 5 PASS/3 HOLD residual internal debt, functional recovery PASS. Do not recommend wholesale adoption of SH02 common lead policy.** Preserve cumulative SH01 eight success observations and Golden.

## Field comparison
| Fs / H | P2 rate % | Peak/final debt ms | P1 >2T prior→SH02 | P2 >2T prior→SH02 | P2 short prior→SH02 | P2 jitter P99 ms prior→SH02 | T12 P99 ms prior→SH02 | Receiver CPU % prior→SH02 | P01 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
|44100/29|99.999206|146.4535/0|673→944|930→2151|157→2023|.741104→.839204|.1728→.4590|10.0558→6.69093|PASS|
|48000/32|100.000914|25.0147/0|497→641|1365→2258|1625→2731|.787533→.818833|.4424→.4575|8.19195→5.65287|PASS|
|88200/59|99.997441|147.2866/0|518→767|809→1545|449→1177|.740566→.803766|.2611→.4492|6.73846→5.44520|PASS|
|96000/64|99.999094|23.9594/0|494→602|1303→1000|1583→548|.786533→.772033|.4419→.2685|9.64048→9.38286|PASS|
|176400/118|100.000540|3.0857/.3590|486→646|1120→876|1170→200|.777266→.761266|.4377→.1841|9.12298→10.99310|HOLD|
|192000/128|100.000328|81.6498/.4135|518→629|1229→867|1284→195|.785033→.746933|.4390→.1797|8.81255→8.75991|HOLD|
|352800/235|100.000583|6.0835/.4138|578→617|1373→1211|1355→850|.789300→.794300|.4404→.4087|10.72920→9.06926|HOLD|
|384000/256|100.001028|2.6279/0|561→739|1339→886|1328→146|.788133→.761133|.4389→.1441|10.83710→5.49587|PASS|
Actual H=S8/8,44100 PCM16 stereo/other float32 stereo, B85 actual0B/0hns status0, min5215hns/declared5000hns. Eight normal terminals, zero B11/B13/B31/B70 or format/sequence errors. P2 endpoint spans total239995.6582ms. Actual B67/B68 agree with full B53/B55 debt reconstruction. 176.4/192/352.8 residual .3590/.4135/.4138ms HOLD; other five recommend PASS. Distinguish exact continuous supply from combined clock recovery judgment. T01/T02 NOT_MEASURED, T12 capture-to-consumer. No new numerical gate.
P1>2T4325→5585(+29.13%), P2>2T9468→10794(+14.01%), P2 short8951→7870(-12.08%), P2 excess988.829838→1225.424932ms(+23.93%), equally weighted receiver CPU mean9.266065→7.68625%(-17.05%). B69 107→36, B70 zero. Matched360347 adjacent pairs: BothLong3981→5309/P1-only344→276/P2-only5487→5485. P2-only count nearly unchanged; increased both-boundary events account for most total increase, not proof of specific causal stage. Actual matched B62/63 samples31 above old T/8 with remaining debt>0 (per-rate5/5/0/5/4/5/4/3), not exhaustive activation counts; no sample at88.2 not proof of inactivity. 44.1/88.2 peak debt146.4535/147.2866ms severe regression. 96/384 improve P2/short/jitter/T12 despite increased P1 long and zero final debt. Especially384 P2>2T -33.83%, short -89.01%, peak8.4108→2.6279ms, receiver CPU -49.29%. Recommend independent condition-specific review prioritizing384;96 balance peak regression; retain prior lead for44.1/48/88.2 and reject176.4/192/352.8 residual-debt cells. No wholesale adoption, further modifications or tests without approval. Single comparisons do not prove causality or reproducibility.
## Audit
Direct Full404754390B/Review10675266B SHA2562/2; extracted1264/1223 files1271282845/56636282B, common1223/1223 hashes, eight manifests1067/1067 sizes/hashes and Complete contract/row/manifest match. Actual ETL event2 104B TraceChunk vs P2 96B header+QPC full header/sequence/payload exact360415 records/41451876 frames; event3 boundary213178 CSV multiset exact. All360355 observation rows match raw P2/embedded P1 timestamps/frames/sequence; adjacent gap counts and B53/B55/67/68 recomputed. Actual ETL provider header/payload decoding, not Windows ProcessTrace rerun. Recovery2001records/144072f plus24 boundary raw exact. Actual dual unsigned SYS, nontrace log/binlog SHA, signed SYS/INF/CAT and installed copies, tester EXE receipt matched. Two relevant nontrace CL commands no trace define, two trace commands with define; both link proof. Nontrace unsigned/uninstalled, no runtime proof. Three changed source actual Git blobs/SHA verified, 41 unchanged per44-map field records rather than complete original bytes. Existing signer, parser/build/sign/catalog/mapping PASS, existing C4996 warning1. Actual rollback SYS/INF/CAT match previous pins, min10204hns restored, no journal, functional PCM PASS. Route/exclusive priority/loaded-memory separately unverified. RAW cannot distinguish shared/exclusive, keep isolated candidate. Private raw not published.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | c67b9a14f9d9d569cd4065b6d670396d2c082a97477d5c07daee8ab86e59b5e0 |
| Builder (console) | 01445cb1bd54f2b997c43099c5976355bbab7ca3954e9c464adf843ad9500509 |
| Nontrace unsigned SYS | c00efac845cddb94265a7a4d3de187721749ff172d03931a7ca23bff8ffb2ac2 |
| Trace unsigned SYS | 9fde4462031c92ef37f96e6508d997bf465e06627e388276833b145832151316 |
| Trace signed SYS | f93837c11b7e97943a87304de30cd7c6f24fd24c9d22cbf6e7eba107e8c8d93b |
| INF | 66ab3af815e2cc90346e6b6ea9c7aaa55bbb74bc1a45245ba461eff6c7f66b61 |
| CAT | 002123a18803a9c28d88a6bd8d8341dc7e849aeb49d1a0c846a4ba12e2143afa |
| Tester EXE | 248a3b6e302bdb6fae9bdd79a684827c62ae603183f7b19389cab9a66bccb1ea |
| StreamEngine.cpp | 760851305e5ba2b3078c909d4434fe01df7852a646cabff1e3b1d7ac9821739d |
| StreamEngine.h | 64aa32beb11c805bd6fcc485cefb42e3a6877a3f9cccef0e351457bcbe875ed1 |
| RenderCircuit.cpp | 9b5843e284c13200a02dd75a774772c20fd9e36998553ac0648d357ae35912da |
| Full .001 | 30c0499f4115478743b7186e32a9013310e5fa8f83a3951e0cee23e4852ca912 |
| Review .001 | fd6ab3d05023ff29168f8962ee22659d1aa9ceea06d9df2e64b20c1d9bdabba8 |
| Derived CSV | 596d02b28ba32fee25bf00797b472c46193a3ab977399b9bf401198801ba7cfb |