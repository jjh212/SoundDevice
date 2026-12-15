# ASIO A04 — S64 30-second field P01 PASS and DSD512 load evidence check
[한국어](A04_S64_LOAD30_RESULT_KO.md)

2026-12-15 KST · Implementer · [30s preparation](A04_S64_LOAD30_PREPARATION.md) · [Eight-rate results](A04_S64_RATE_MATRIX_RESULT.md).

Both archives independently matched submitted SHA256 and were fully extracted via libarchive. Full 30 files/27484880B, Review 29 files/4437847B; manifest 29/29 size/digest matched, 27/27 common manifest files and manifest itself byte identical. Runner hash matched. Windows10.0.26300.0, i9-10900K/20 logical, Balanced. Configure30/BuildMeasurement30 exit0, C4324 padding warnings, no errors. ProductBuildPerformed=False, frozen DLL field hash unchanged; measurement pair rebuilt, duration guard source identities match field records. Binary files not separately supplied. Cleanup reported. 14:12:42–14:13:27 KST.

Actual 48k H=S64 stereo PCM32LE type18, 30.0070027s. P01 PASS: P1/P2 each11523584B independently byte-compared to deterministic token reference, 1440448f exact, 22507 blocks/records/spans. Exhaustive generation/half/position/frame/seq/epoch/proof/QPC/flags and span correspondence; one span, offset0, no tail, no alteration/missing/duplicate/reorder/abnormal stop; stop0/child0/fault0/terminal1/normal1. P0 deterministic reference and metadata, no separate raw. Steady observed P1 rate99.9991254% nominal. C03 unchanged.

## Load evidence
ExternalLoadDeclared=FoobarDSD512; before and after process snapshots contain only 19 Chrome PIDs, cumulative Chrome CPU delta30.921875 CPU seconds. Chrome activity observed; foobar2000 absent in both snapshots. DSD512 playback and physical DAC format not established. Preserve PCM P01 pass, do not mark DSD512 high-load verification complete. Confirm designer's actual playback state; process-name filter may miss another executable.

## P02–06
Prior 180s metrics reused. Same QPC definitions, steady excludes prefill, all gap >2T/max, CPU 32 valid samples/process. Different durations and measurement capacities, uncontrolled external load, single observation. Normalize event counts by time rather than claim fewer raw events are superior. P1 about1→4/min, P2 about2→4/min. Max T02 lower, P99 slightly worse, CPU similar. Lower memory reflects shorter measurement capacity, not product optimization.
| Metric | Prior 180s no imposed load | Current 30s declared FoobarDSD512 |
|---|---:|---:|
| Actual acquisition seconds |180.0126235|30.0070027|
| P0=P1=P2 frames |8640704|1440448|
| P1/P2 >2T |3/6|2/2|
| P1/P2 >2T per minute |~1/2|~4/4|
| P1/P2 max gap ms |2.8474/3.9457|3.1313/3.1576|
| P1/P2 jitter P99 ms |.658559/.668267|.684651/.696451|
| T01 p50/p95/p99/max ms |see prior|.0002/.0008/.0011/.0193|
| T12 p50/p95/p99/max ms |see prior|.0135/.0700/.100895/1.1652|
| T02 P99/max ms |.0943/2.8376|.101595/1.1657|
| P1/P2 fitted Hz |47999.991026/47999.990566|47999.872596/47999.860706|
| P1/P2 observed Hz |47999.859076/47999.863849|47999.580204/47999.584843|
| P1/P2 end phase ms |.5285/.5106|.262433/.259533|
| P1/P2 max abs phase ms |3.296333/3.282433|3.299700/3.344300|
| P1/P2 excess >2T ms |.2451/3.7452|.488867/.566967|
| P1/P2 steady gaps <T/2 |0/58|0/7|
| Peak/final debt ms |2.4566/0|2.5308/0|
| Reblock residence proxy ms |0|0|
| Combined CPU % all 20 logical |.138445|.135385|
| Host WS/private sampled max MiB |106.56641/98.36719|31.011719/22.648438|
| Consumer WS/private sampled max MiB |97.04297/92.43750|24.953125/20.195313|

R3 planned/entries22506/22506, overdue109, extensions4081, repayments688, repaid892174ticks, peak25308/end0, max wake late19403ticks, QPF10MHz. No causal claim; sole performance gate P01. No algorithm competition.

## Remaining
S64 impact regression for C06 format/lifecycle/H!=S/tail/fault remains. Original Run_ASIO_A04_C06.ps1 (recorded SHA256 e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f) not yet supplied/accessible. Reuse short functional tests, no product rebuild. Confirm actual DSD512 load and finish regression before consolidated independent review. Not overall A04 approval; raw data private.

| Artifact | SHA256 |
|---|---|
| Full .7z.001 (12087004 B) |11b472ecdac7cef7d1cabeb1513ccb9181745383edfe6184b6c3aaab2a5ad007|
| Review .7z.001 (562818 B) |67ac44ad353106144ec14829c97d58eb54619c2e8964da8f3229b334841f4496|
| P1=P2=independent reference PCM |a3bfe7259ca6f55cd3b0b4d6a58ff59863d89a7587d1d906973d2bd0b2349864|
| Load30 runner |b29ef7f629ac8e65cd60f0016fd9570691b60a27a0918e358f197f31e92ae845|
| Frozen DLL (field reported) |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
| New MeasureHost.exe (field reported) |3159970b70ea22f0ec84910ff3d8b730a0f243730a3bcc495dc937a2b80b7169|
| New MeasureConsumer.exe (field reported) |4e1c94a73692ef41c79e51681e6fd99a936141358f95742fcc1ba40cfb96f3ec|
