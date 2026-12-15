# ASIO A04 — shorten remaining real-use load test to 30 seconds
[한국어](A04_S64_LOAD30_PREPARATION_KO.md)

2026-12-15 KST · Designer directs shortening the test to 30s. [Eight-rate results](A04_S64_RATE_MATRIX_RESULT.md). Preserve all completed eight 180s trials. Shorten the remaining 48kHz H64/S64 high-load observation to 30s; unchanged P01 and P02–06 metrics. Do not report it as 180s load evidence. Existing short functional regressions unchanged.

Verified original Load runner SHA256. Change only the two measurement sources' sec!=180 guard to (sec!=30&&sec!=180); resulting source digests exactly match C07 records. Keep successful S64 DLL unchanged; no product build. Copy and verify 14 frozen source files into separate directory and build only MeasureHost/MeasureConsumer targets with existing CMake, SDK, candidate headers and instrumentation. Actual Windows build, parser and execution not yet tested. No overwrite. Nominal 1,440,000f; judge actual generated/captured/consumed frames, 30s normal termination and realtime evidence. Start external foobar DSD512 playback on separate physical DAC before running; no synchronized timing. Preserve registration cleanup, failure evidence, native 400MiB full/review, private raw data. No PASS or overall A04 completion claim before evidence. Retain original 180s load runner, superseded for this run. No further approval gate.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_S64_Load30.ps1 | b29ef7f629ac8e65cd60f0016fd9570691b60a27a0918e358f197f31e92ae845 |
| Frozen S64 DLL | c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e |
| 30/180s MeasureHost.cpp | 90674e5f358e3dcb2fc943eed142ffc070d9336aaaf5e10af257da33fe30ea9a |
| 30/180s MeasureConsumer.cpp | 86b000c44c892e56dfd3bf59e52d7c5a9d98d8b97c74659fe90c0eb137c620ed |
