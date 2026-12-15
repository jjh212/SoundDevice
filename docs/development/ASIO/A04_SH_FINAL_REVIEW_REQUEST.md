# ASIO A04 — Final S=H 30-second field result and consolidated independent review request
[한국어](A04_SH_FINAL_REVIEW_REQUEST_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_SH_DIRECT_SUPPLY_DIRECTIVE.md) · [Implementation](A04_SH30_PREPARATION.md) · [Frame trials](A04_SH30_RESULT.md) · [Functional regression](A04_SH_REGRESSION_RESULT.md) · [Prior S64 eight rates](A04_S64_RATE_MATRIX_RESULT.md).

Both submitted archive digests independently matched, fully extracted via libarchive (23/22 files, 27480235/4429106B). Manifest 22/22 size and SHA256 matched, 20/20 common manifest files and manifest itself byte identical. Actual held candidate sources 15/15 and runner hash matched. Field-reported DLL unchanged before/after, same measurement binaries, no build, temporary registration cleanup reported; binaries/registry not directly inspected. Windows10.0.26300.0, Balanced, 20 logical, 14:38:14.7412236–14:38:52.4673909 KST.
Actual 48k H=S64 PCM32LE stereo type18, 30.0125295 seconds, 1440704 frames, 22511 blocks/records/spans. Both 11525632-byte raw streams independently byte-compared to deterministic reference, exact. P0 deterministic reference and generation metadata, no separate raw. Exhaustive generation/half/position/frame/seq/epoch/proof/QPC/span correspondence, one span offset0 flags0, stop0/child0/fault0/terminal1/normal1, write mapping denied reported. P01 PASS, steady observed P1/P2 47999.370180/47999.374658Hz (99.998688/99.998697%), fitted 48000.101227/48000.101376Hz; both >2T zero.
Declared FoobarDSD512, both snapshots contain same 19 Chrome PIDs, CPU delta9.5 CPU seconds; no foobar* observed. Actual DSD512 playback/DAC format not established. Preserve PCM pass, do not certify high load. Request operator playback confirmation and reviewer decision, no conclusion of absence of playback solely from process snapshots, no unnecessary repeat.

Same P02–06 definitions, steady excludes prefill, all gap >2T/max, absolute jitter, QPC least squares/phase, equal frame-weighted latency, CPU QPC delta/20 logical (32 samples/process), sampled memory, QPF10MHz. Prior reported comparison values reused.
| Metric | S64 prior 30s | Direct initial 30s | Direct final 30s |
|---|---:|---:|---:|
| Actual seconds |30.0070027|30.0062301|30.0125295|
| Exact frames |1440448|1440320|1440704|
| P1/P2 >2T |2/2|1/1|0/0|
| P1/P2 max gap ms |3.1313/3.1576|2.7262/2.7079|2.5956/2.6136|
| P1/P2 jitter P99 ms |.684651/.696451|.690161/.698565|.6484587/.6550347|
| T02 P99/max ms |.101595/1.1657|.102197/.6693|.081191/.5109|
| Peak/final debt ms |2.5308/0|1.6156/0|1.9280/0|
| Combined CPU % (20 logical) |.135385|.169236|.132757|

P1 gap p50/p95/p99/max 1.2813/1.74362/1.981792/2.5956ms, P2 1.2823/1.73876/1.9844/2.6136ms. P1 jitter .2343667/.4257667/.6484587/1.2622667ms, P2 .2348333/.4287067/.6550347/1.2802667ms. P1/P2 end phase .3938/.3910ms, max absolute phase 2.7778333/2.7771333ms, excess >2T 0/0ms, steady <T/2 0/6. T01 .0002/.0007/.0009/.018ms, T12 .0174/.0668/.080591/.5104ms, T02 .0176/.0673/.081191/.5109ms (p50/p95/p99/max). Reblock residence proxy zero, not zero delivery or physical output latency. Host/consumer CPU .640625/.15625s, .106726/.026031%; WS/private maxima31.8125/22.37109 and22.59375/18.359375MiB. R3 planned/entries22510/22510, overdue144, extensions4252, repayments1182, repaid1124844 ticks, peak19280/end0, max wake late18466. Single observations, uncontrolled background, not matched high-load or causal comparison.

Consolidated independent review requested:
- Preserve C03 scheduler, actual negotiated H=S direct supply without split/merge/accumulation, ASIO schema v2/control v3, advertised 32..4096 unchanged, 4096 single-record field proof; reject old versions, update independent consumer together. WASAPI SYS/ABI v1/68f/1ms and prior approvals untouched.
- New 48k 30s H64/128/256/4096 normal realtime PASS; H32 generated PCM exact but 96.8371% realtime and 948.9614ms final debt, FAIL. Preserve H64, no further H32 search. Advertised minimum distinguished from proven realtime capability.
- Direct normal functional 10/10, API369/369, boundary4/4, IPC fixture7/7; eight rates at representative H=S approximately 2s each, 16/24/32-bit left-aligned fixture in PCM32LE, 2972356f exact. Prior S64 eight-rate 180s evidence retained as prior product evidence, not new direct 180s or separate 16/24-bit ASIO type negotiation. Old hello rejection proved within IPC fixture scope.
- Final 30s PCM PASS, DSD512 condition unconfirmed. Reviewer to decide need for additional changed-impact 30s rate trials, load confirmation and A04 closure scope. Existing OPEN for driver reset request, general host completion/actual apps, cross-API ownership, cross-account/remote ACL and licensing.
- Submit frozen direct DLL and consumer contract for independent review, not claiming overall A04 approval. Hold A05/A06. Keep restricted sources/raw private, preserve previous successful and failure evidence.

| Artifact | SHA256 |
|---|---|
| Full archive (12091102 B) |49e62dcea58b20968a0763554c1ed007693697c376aad8744fa6a998047886f1|
| Review archive (569220 B) |d9163952213324df264494233d118c36b53455160a6012764b317d947d99262c|
| P1=P2=independent reference |18f3ca02216caa9cb456270f6019317c0b8d5abe65378dbb77c4dd62109b311d|
| Run_ASIO_A04_SH_Load30.ps1 |505f170426fa85150fdae4b2320d86178d3f50fa9ef97cb8e825d6132ba7c20b|
| Frozen DLL (field report before/after) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
| MeasureHost (field report) |4cdc24bbe88e45e1c843f8490c37416c7953d02a8fc206e7181fb8539c70e978|
| MeasureConsumer (field report) |5306b64eb2e61a6d7d93f0ddc29d64b443953e54d0342007ce2fbd656fff8083|
