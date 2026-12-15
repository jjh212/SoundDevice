# SH01-rc.2 — Exclusive R3 reuse, shared H32 eight-cell field result and independent review request
[한국어](SH01_RC2_H32_EXCLUSIVE_REUSE_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/c94d6b3669d04c9aa92578a82139fec60d0420e5/docs/development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE_KO.md) · [Preparation](SH01_RC2_H32_EXCLUSIVE_REUSE_PREPARATION.md)
2026-12-16 KST · Implementer · 20261216-022714_3cc53a90. **8/8 finalized, 7/8 complete 30s exact PCM, B11/B13/B31=0, implementer P01 6 PASS/1 HOLD/1 FAIL.** Persistent 44.1/29 initialization failure, 88.2/59 actual final debt1.8148ms. Preserve R3 interruption recovery evidence; no final adoption/promotion.

## Audit and recovery
Fix01 restored missing hex digit in prior rc.1 CAT pin (63→64 digits); first run0/8 without build/install. Actual runner/builder parser PASS, MSVC/WDK build/existing signer/catalog membership/eight mappings passed, one existing sscanf C4996 warning. Product 3bab03b503fd7594a49da7c5d745736a104d9a59. Full393015854B/Review9281721B SHA256 2/2 directly matched; extracted1178/1138 files 1261052158/49744037B. Common1138/1138 and eight manifests978/978 verified direct hashes/sizes, Complete contract/row/manifest receipts matched. Direct P1 ETL G2 event2 104B TraceChunk vs P2 96B Record+QPC audit:314790 records/40129402 frames exact, all204987 event3 boundary records match CSV multiset. 44.1 no PCM, other7 actual float32 stereo, H=S. Recomputed P1/P2 endpoint rate, >2T, short gaps, jitter P99, drift and span matched. Verified one unique B67/B68 sequence each, recomputed actual final/peak. Field map44 inputs4 changed/40 equal, directly hashed four submitted changed sources; complete protected source not directly available. Actual SYS/INF/CAT matched installed copies and receipt. Actual rollback SYS/INF/CAT matched prior hashes, 144072f three-second functional recovery PASS, min10204hns restored, no active journal. Candidate property DECLARATION_MATCH base/RAW/DEFAULT5000hns, actual min5215hns. Distinguish functional recovery from independent route/priority review outstanding. T01/T02 unmeasured without mixer correspondence; T12 capture-to-consumer, not physical DAC latency.

## Performance
| Fs / H | P2 rate % | Peak / final internal debt ms | P1 / P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | Receiver / render CPU one-core % | P01 |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| 44100 / 29 | — | — | — | — | — | — | — | FAIL negotiation |
| 48000 / 32 | 100.000966 | 34.4505 / 0 | 497 / 1365 | 1625 | .787533 | .4424 | 8.19195 / 1.197667 | PASS |
| 88200 / 59 | 99.992576 | 16.0368 / 1.8148 | 541 / 1430 | 1783 | .791666 | .4426 | 9.22757 / 1.457996 | HOLD |
| 96000 / 64 | 100.000284 | 8.7143 / 0 | 494 / 1303 | 1583 | .786533 | .4419 | 9.64048 / 1.718397 | PASS |
| 176400 / 118 | 100.002183 | 9.5894 / 0 | 486 / 1120 | 1170 | .777266 | .4377 | 9.12298 / 1.510056 | PASS |
| 192000 / 128 | 99.997893 | 7.2575 / 0 | 518 / 1229 | 1284 | .785033 | .4390 | 8.81255 / 1.405963 | PASS |
| 352800 / 235 | 100.000819 | 12.9187 / 0 | 578 / 1373 | 1355 | .789300 | .4404 | 10.72920 / .885221 | PASS |
| 384000 / 256 | 100.000006 | 8.4108 / 0 | 561 / 1339 | 1328 | .788133 | .4389 | 10.83710 / 1.405955 | PASS |

Seven P2 endpoint spans total209.9967645s. Actual R3 B63 observed7/7, B69 refill rearm119, B70 unresolved0; B71 sampled only. Former 88.2/176.4/384k interruptions now complete30s. Four comparable complete rc.1 cells(48/96/192/352.8): P1 >2T2959→2087(-29.47%), P2 >2T3495→5270(+50.79%). Across seven rc.2 cells P1/P2 >2T3675/9159. P2 short gaps and T12/CPU regress; separate boundary-specific gains and regressions. Prior rc.1 reconstructed debt not same measurement as actual rc.2 internal debt. 44.1/29 identical native float32 mix, MATCH_FORMAT=0, IsFormatSupported S_OK, min23 fundamental1 legal, initialization still0x88890016; cause not established. 88.2 residual internal debt HOLD; other six recommend P01 PASS for recovery, no new numeric P03 gate. Final supply-stability adoption separate. Single observations do not establish causation/reproducibility. Keep H32 goal; no further modifications/tests/48/64 repeats/promotion pending independent review. Private PCM/raw not published.
| Artifact | SHA256 |
|---|---|
| Fix01 runner | 678022757323e47dd3f32568412af596ce320b1b5c1448d891cd7847fb7eab17 |
| Fix01 builder | 29734ba3b5802fe2025f74eea078e378cb57fa198ff2903efba9715efb90cfd2 |
| Signed SYS | 4d984456c2d9d7ab6be3cf48faa227d7d48207fb9d6b8d25d8c885d530103833 |
| INF | 5c1492c446e81af4d5aa0bc45e3ba335dc482949b8682643bd932305d4face8c |
| CAT | 6762f73807729330baa4c34729c7d50026f0586602857fb4a887ae96f05911ba |
| Tester EXE (field receipt) | 7fd863caecf3566b640a37697908b793c52865b81e9efb3f745daf6f3fa287ff |
| Full .001 | 285e8fec99ffb6f546bf37bf5b962d2ab2a45c468ace30894b5e13e7867885f6 |
| Review .001 | b07dfa324e2f83d4edc770d93a1d605b441e096dbb922cba547b2dcf18d3b465 |
| Derived CSV | 850a5c9918568d76ae451d446ededceb10a40c127ef7befaedb9f51ceedd0f6b |
