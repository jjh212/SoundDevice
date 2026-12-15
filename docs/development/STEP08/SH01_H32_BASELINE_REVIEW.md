# SH01 — Shared H32 cumulative 8/8 successful policies and refinement baseline
[한국어](SH01_H32_BASELINE_REVIEW_KO.md) · [rc.5 results](https://github.com/jjh212/SoundDevice/blob/4fdddb3e0421a13bc337e1d09865ac5c0a881ced/docs/development/STEP08/SH01_RC5_H32_44100_FIFO_RESULT.md)

2026-12-16 KST · Independent verifier. Approve cumulative H32 P01 successful policies, not a single final product or Golden promotion.

## 1. rc.5 disposition
Product 0ba791e890bb8932166fc3f109b17d88a3dcabab, SYS 58286a47aff78c5a9ad9e79c7af1cec2873c940a82f98d4a5d995de4b4ac6d98. Direct Git comparison against rc.4: one product file StreamEngine.cpp, 17 lines inserted, no deletion, blob3db2d1fd4c6a95cd6e04fa241489d07b9287b59c. Existing trace override returns FIFO0/Delay0 only for validated nonoffload RAW PCM16 stereo44100/H29/2×116B; existing base128/0, other conditions, R3 and 88200/59 T/4 preserved. Cross-checked report and private SH01_rc5_1cell_independent_metrics.csv. Raw Review materialization unauthorized, so no independent raw ETL/PCM/package recheck.
Same explicit PCM16/MATCH_FORMAT=1 as rc.4; B85 FIFO0/0, init/start/stop0, actual engine/ACX H/S=29/29/29, float32 mix unchanged. QPC30s, P2 span29.9995134s, reported exact45629records/1323241f (observed1323009+drain232), B11/B13/B31=0, format_changes0, terminal reason3, B63 and single B67/B68, peak/final debt3.3141/0ms, added/repaid1070.1790/1070.1790ms. Approve P01 PASS. T01/T02 NOT_MEASURED without P0 correspondence.
Preserve first restoration terminal-unavailable HOLD. Resumed restoration reported existing-driver functional test144072f/2001records exact, no H29 repeat/rebuild. Acknowledge restoration; original failure cause/loaded-memory/route and priority open.
Same H29/PCM16 FIFO128B failure in rc.4 and FIFO0B success in rc.5 validate the correction, not every internal Windows rejection rule. RAW does not distinguish shared/exclusive; same RAW exclusive path may be affected. **FIFO fix is currently inside SDPCM_SYNTHETIC_TRACE only; ordinary product build integration incomplete.** No overall product promotion.

## 2. Accepted evidence and P02–06 baseline
Retain each actual successful observation's product identity: rc.2 3bab03b503fd7594a49da7c5d745736a104d9a59 six cases, rc.3 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 one, rc.5 0ba791e890bb8932166fc3f109b17d88a3dcabab one. Cumulative8/8 across three identities, not single final binary8/8.
| Fs/actual H=S | Accepted | P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | receiver CPU one-core % | final debt ms |
|---|---|---:|---:|---:|---:|---:|---:|
|44100/29|rc.5|930|157|.741104|.1728|10.0558|0|
|48000/32|rc.2|1365|1625|.787533|.4424|8.19195|0|
|88200/59|rc.3|809|449|.740566|.2611|6.73846|0|
|96000/64|rc.2|1303|1583|.786533|.4419|9.64048|0|
|176400/118|rc.2|1120|1170|.777266|.4377|9.12298|0|
|192000/128|rc.2|1229|1284|.785033|.4390|8.81255|0|
|352800/235|rc.2|1373|1355|.789300|.4404|10.72920|0|
|384000/256|rc.2|1339|1328|.788133|.4389|10.83710|0|
P1/P2 >2T totals4325/9468, P2 short8951. Sums across separate30s successful observations, not one run. P01 sole supply-performance gate; measure/compare P02–06 without new numeric 2T gate.

## 3. Next work boundaries
Designer sequence: H32 completion → stability refinement → successful Golden freeze → adaptive T/x and adaptive H research. First-stage success evidence now obtained, not adaptive research start.
Next refinement plan prioritizes (a) minimal consistent actual virtual-render FIFO contract in trace/nontrace and isolation of effects on existing exclusive/shared paths, (b) separate analysis of P1 gaps and added P2 delivery gaps/short/T12/CPU using existing evidence and successful code. Do not confound initialization changes with scheduling/consumer refinements. Protect successful fixed recovery/wake/safety policies, H32, 0.5ms, S=H. Reuse ASIO/WASAPI successful evidence. No identical success repeats, external load or H48/H64 additions. Actual changes and integrated measurement scope require separate plan approval. Preserve existing68f/exclusive Goldens, A06-03–06 and mandatory integration/compatibility/distribution verification.
This record registers review, successful policy protection and next planning baseline. No product modification, additional test or final Golden promotion directive.
