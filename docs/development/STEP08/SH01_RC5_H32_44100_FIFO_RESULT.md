# SH01-rc.5 — Shared H32 44.1kHz/29f FIFO contract field success and independent review request
[한국어](SH01_RC5_H32_44100_FIFO_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/f182fa5a7cf63a0a6ccc1d8e475389c24a035651/docs/development/STEP08/SH01_RC5_H32_44100_FIFO_DIRECTIVE_KO.md) · [Preparation](SH01_RC5_H32_44100_FIFO_PREPARATION.md)
2026-12-16 KST · Implementer · measurement20261216-033840_d39e2224, recovery resume20261216-034519_9c9c9277. Product0ba791e890bb8932166fc3f109b17d88a3dcabab. **Recommend P01 PASS for44.1/29, actual final debt0, functional recovery PASS. Cumulative8/8 success evidence: rc.2 six, rc.3 one, rc.5 one; not a single-binary matrix.** No adoption or Golden promotion.

## FIFO and P01–06
Same PCM16/29f request as rc.4, actual B85 returned0B/0hns status0 verified directly. Prior128B→0x88890016 versus initialize0, observed Prepare and Start/Stop0. Actual H=S29, PCM16 stereo align4, B79/80 and PCM headers consistent. Engine mix remains float32 stereo, distinct from actual ACX PCM16. App buffer_frames62 is separate from ACX packet29. 0.5ms declaration match min5215hns. Requester route sampled, P1/P2 exact, format_changes0, normal terminal reason3. Requester cutoff30s/window_complete1 and receiver window_complete0 from normal source transition distinguished; raw observation span29.9995134s. B63 observed, unique B67/B68, actual internal peak33141hns/final0. B53+period added10701790hns, B55 repaid10701790hns, reconstruction agrees. >2T and short gaps remain improvement items, no new numerical P03 gate. Recommend P01 PASS for supply and clock recovery. T01/T02 NOT_MEASURED absent P0 correspondence; T12 capture-to-consumer. Raw T12 P95 added. Table runner P99 convention; independent linear percentile P1/P2 .7008856/.7410276ms, slight difference. Single-factor candidate success supports FIFO correction, not proof of all internal Windows rejection rules.
| Metric | rc.5 44.1kHz/29f |
|---|---:|
| Actual B85 FIFO bytes / delay hns | 0 / 0 |
| Initialize / Start / Stop HRESULT | 0 / 0 / 0 |
| Running engine H / ACX H / S | 29 / 29 / 29 |
| Actual ACX/PCM | PCM16 stereo 44100, align4 |
| P1/P2 exact records / frames | 45629 / 1323241 |
| Observed / drain frames | 1323009 / 232 |
| P1/P2 rate Hz | 44099.8416594 / 44100.0486361 |
| P1/P2 rate % | 99.999641 / 100.000110 |
| P1/P2 endpoint span ms | 29998.9966 / 29999.5134 |
| P1/P2 >2T count | 673 / 930 |
| P1/P2 excess ms | 61.198283 / 92.215948 |
| P1/P2 short gaps | 0 / 157 |
| P1/P2 max gap ms | 1.8222 / 1.8240 |
| P1/P2 jitter P99 ms (runner) | .700904 / .741104 |
| P1/P2 endpoint drift ms | .107711 / -.033085 |
| Internal peak/final debt ms | 3.3141 / 0 |
| Added/repaid trace debt ms | 1070.1790 / 1070.1790 |
| T12 P50/P95/P99/max ms | .0381/.0594/.1728/.6605 |
| Receiver/render CPU one-core % | 10.0558 / 1.614246 |
| Receiver/render peak WS bytes | 13557760 / 17645568 |
| Receiver/render peak private bytes | 4231168 / 10678272 |
| B11/B13/B31, B70 | 0/0/0, 0 |
| P01 implementer recommendation | PASS |

## Recovery and audit
First recovery installed prior driver/min10204hns then STEP04 terminal unavailable HOLD. Failed raw P1/P2/submissions retained, terminal absent; precise cause unestablished. Resume original runner validates Complete/contract/manifest, no H29 rerun/rebuild/resign, checks prior binding and three-second functional test. Second recovery144072f/2001records direct raw P1/P2 exact, recovery tester synthetic signal PASS, terminal5/reason3, default roles/format receipt match, min10204hns, journal absent. Route/priority and loaded-memory attestation outstanding. Preserve failed attempt.
Full16147725B/Review1816049B direct SHA2562/2, extracted294/266 files78780042/9425677B, all266 common hashes, manifest136/136 sizes/hashes and Complete contract/row/manifest verified. Actual G2 ETL event2 104B TraceChunk vs P2 96B Record+QPC full header/sequence/payload comparison: H29 45629records/1323241f exact, recovery2001/144072f exact. Event3 26ULONG raw multisets H29 29681 and recovery24 match CSV. 45621 observation rows match raw timestamps/frames. Actual FIFO0, B67/B68 and trace debt recomputed. P1/P2 rates and >2T/short counts match. Actual signed SYS/INF/CAT and both run package copies match, unsigned SYS receipt match. Actual StreamEngine.cpp Git blob3db2d1fd4c6a95cd6e04fa241489d07b9287b59c, exact17-line insertion compared with submitted rc.4 source. Field44 source map1 changed43 unchanged, not direct comparison of all protected source bytes; four tester source blobs rehashed, actual EXE hash matched. Windows parser/build/sign/catalog membership/eight mapping self-test passed, existing C4996 warning1. Actual rollback SYS/INF/CAT copies both runs match prior pins. Runner/builder SHA from field receipt/console. Private raw not published.
Independent reviewer to decide next: isolated synthetic-trace RAW H29 candidate may also affect identical exclusive conditions; general FIFO contract and nontrace release separate. No other seven repeats, additional candidate or promotion.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 5937e4b5321b992dd4c8d760028e510cf17a61197534fd9bc9fc0ca3f0c3f597 |
| Builder (field console) | 5163f8a47af6f97cb2e6ebf140adff8ae28e43916d639366ca7c189fcad3b85c |
| Signed SYS | 58286a47aff78c5a9ad9e79c7af1cec2873c940a82f98d4a5d995de4b4ac6d98 |
| Unsigned SYS | fa30e1642c2b750bb6604f6139f4920eaaec1516f0aecf6bb88024a5e715c8d4 |
| INF | 46b29e48239edd58e189c3f82013521688729c062061137fa71394bc465b313d |
| CAT | 58ba6b4bc443965bd3beeb2f2011a2ea71583ace5f5b7374cb8679349e76ca56 |
| Tester EXE | f39e5fad990db81e39e7553908cf81ee638aa233cb5fc8c092595af1d94a492d |
| StreamEngine.cpp | 0200bd88d9e50a99a7f5435321ff74ab8686f360c4b504cfa7a9dec99f04ad4a |
| Full .001 | c0c4a9bbeac39c8b69ffb14956b4dc16735765b3c8e2a8633605e690b1d3a069 |
| Review .001 | 9d94e0190248d74dc34c01a2075c6995e03e999d0536b6d640c5f056d342b685 |
| Derived CSV | c96acd30b77aa57ffa7eb7e0c39ef95dc8d78176b8254cb8940edc197b80aab2 |
