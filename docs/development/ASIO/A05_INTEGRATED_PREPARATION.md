# ASIO A05 — Frozen adopted adaptive DLL, integrated A-T01 and A-T02 preparation
[한국어](A05_INTEGRATED_PREPARATION_KO.md)

2026-12-15 KST · Implementer · [Independent adoption and execution directive](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW.md) · base 4ae89646e0b6cc999fdc203ac73d07c06ab4e3c6 · [A05](A05.md) · [Single-run rule](A04_CLOSE_A05_SINGLE_RUN_DIRECTIVE.md).

Accept adaptive 4/4 realtime results and A05 authorization. All 17 held candidate source SHA256 match field records. Runner verifies adopted DLL and two original measurement executables; no product or measurement rebuild. Preserve R5.2/R3, actual H=S, schema2/control3, C03 and WASAPI SYS/ABI v1/68f/1ms. No A04 repeat, imposed load or extra candidate. Build only new test observer and marker unit test; no SDK redistribution.

A-T01: reuse adopted DLL and MeasureHost/MeasureConsumer, representative 48k H=S64 stereo PCM32LE 180s, known PCM and actual QPC P01–06. Representative H64 is implementer choice, not a repeated four-H search. Operator sets separate physical default DAC and presses Enter; independent explicit-completion reference host, not general-host proof. Record individual failure and continue to A-T02 if safely released.
A-T02: arm consumer first; operator selects actual x64 ASIO-supporting app and ASIO DSDPCM (Sound-Device), non-protected PCM, no other PCM sources, separate physical default DAC. Record app/version, route/format and source. No forced H/rate. Unlimited setup, Enter QPC marker then observe >=180 seconds in one session/epoch starting first valid P1 record after marker; exact seq/frame/QPC boundaries. No synchronized playback start; early terminal/error/unsupported/Q abort recorded, no automatic retest. Continue consuming until normal stop; optional supported format transition/reversion/stop/restart, no extra 180s or fixed count. Confirm ownership release, never terminate external app.
Test-only ObserveTransport exposes authenticated producer PID; ObserveQueue verifies metadata and active PCM copy against shared slot before credit ACK, preserving layout and original reader/credit contract. Actual P1 QPC/proof/seq/epoch/H/rate, P2 QPC/raw, terminal, bounded asynchronous spool (32 batches ~1MiB each, explicit overflow/disk failure), CPU/memory. Normal OS PID/image/expected loaded DLL module query, Core Audio default endpoint and render session PID/state snapshots before/after and about every15s. Inaccessible/unobserved route data OPEN, declarations distinguished from evidence; no code injection, process-memory acquisition or security changes.
Generate deterministic 48k 16-bit stereo non-protected 300s WAV, digest recorded. If selected W, verify window P2 against known media offset and expected 32-bit left-aligned samples, other nonprotected PCM permitted. Media reference does not provide actual app P0 completion timestamp. Frozen driver P1 raw observer is in-process only; no independent app P1 raw capture without modifying/instrumenting app or product. Submit publication-to-P2 byte copy check, media-to-P2 exact if matched, P1 metadata and normal terminal, mark independent original P1 byte comparison and actual P0 timestamp OPEN. T12 available, no T01/T02 without actual P0. Do not preclaim full actual app P01, reviewer determines remaining evidence/steps. No product/app modification or injection.

GCC/Clang C++20 marker test five H boundaries and sequence/frequency rejection PASS; existing DirectSupplyTest adapted only to observer reader, 80 combos/5555000f/8080 records and full/invalid/abort/recovery PASS with strict warnings and Clang ASan/UBSan. Windows new observer build/parser and actual app untested. Six embedded source digests, adopted DLL identity before/after; register once with collision refusal, remove only own keys. Native 400MiB full/review and SHA256; review omits PCM/WAV; full raw/private runner remain private. Optional OutputRoot, recommend >=2GiB free (more for high rates/long setup). Runner exits reflect observation completion, final P01 REVIEW_REQUIRED. Consolidated bilingual result and independent review after field execution. A06/T03 held until approval.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A05_Integrated.ps1 |6bf9dd1a2ed5485c3640c19589e758c7002592c3bd05676c5b82d53143465c17|
| AppObserver.cpp |5747109acf7a85563826fff446a5da510394693d8fee1b7d273cd212ea670b1b|
| ObserveTransport.h |e9589af43a7c96a8c51080d91819d08aab3c34d310e5583fb7403795cb3dc4a6|
| ObserveQueue.h |28c2c65acbca51c99a42deb1c37cb3839f7d689ae353c2db8a675c46a10640f4|
| WindowTracker.h |611999f415058d08b43d3f630144a5a89e1f13ddc2b02881f7ae70f4d5b278f7|
| WindowTest.cpp |1659269930eee10739c75a910ea3c10a966306a517a8f44a71d07a6f3df8e341|
| Test-only CMakeLists.txt |a737e6d25680ecb8393f68c459063a3b883aa0d099028d296afba39a280a5c95|
| Adopted adaptive DLL (field reported) |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| Frozen MeasureHost.exe (field reported) |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| Frozen MeasureConsumer.exe (field reported) |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
