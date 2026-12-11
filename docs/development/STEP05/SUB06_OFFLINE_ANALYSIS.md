# SUB06 — Additional offline analysis of SUB05 evidence
[한국어](SUB06_OFFLINE_ANALYSIS_KO.md)

2026-12-11 KST. No new field trial. Original STEP07_SUB05_PCM_20261211-124301_a9d1d6b8.zip, SHA256 828F7ED8C6C75821B79A1EDB617521FCFC49DD4976F4896BE1C1B51683EF580C. Join Submissions.csv and P2_observations.csv for each F44/F40/F36 on first_signal_frame=first_frame; retain signal_frames>0. Two-slot refill observation proxy = P0(n+2) submission QPC minus P1(n) acquisition QPC, milliseconds at 10MHz. Not identical to NotifyPacketComplete return and next slot registration boundaries; not proof of safety under the changed floor.

|frames|samples|P50 ms|P99 ms|max ms|>0.65ms|
|---:|---:|---:|---:|---:|---:|
|44|10908|.0082|.062593|.4887|0|
|40|11998|.0081|.10872|.6947|1|
|36|13332|.0166|.4313|.5570|0|

Boundary.csv B58 remaining HNS = flags + eos_bytes*2^32. 44: 4321 rows, median .2452ms, max .2696ms, <=.1ms 17 rows. 40: 4757 rows, median .2453ms. 36: 5182 rows, median .2445ms. A simple .1ms floor reduction cannot be claimed to eliminate all rearms or recover real-time clock. Retain single 44 candidate; no additional parameter change. Actual build/runtime unverified, runner registration restriction remains. No change to original product or SUB05 source.
