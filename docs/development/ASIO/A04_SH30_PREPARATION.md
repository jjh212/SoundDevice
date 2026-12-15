# ASIO A04 — S=H direct supply implementation and 30-second field preparation
[한국어](A04_SH30_PREPARATION_KO.md)

2026-12-15 KST · Implementer · [Latest directive](A04_SH_DIRECT_SUPPLY_DIRECTIVE.md) · base 7baa27c6500d6f49d5a0b44e5d75a6b6429aa15e. Preserve prior S64/S68 binaries and evidence, WASAPI SYS/ABI v1/68f/1ms, C03 scheduler and recovery.

DirectSupply from actual private S64 sources: one completed Block, one immediate emit, unchanged H frames, seq/generation/epoch/proof/QPC, one span offset0 flags0. No splitting, merging, carry, short tail flush or deliberate accumulation. Capacity 32..4096f; proportional helper renamed representativeFrames for test values only. NativeDriver.cpp changes one line Reblock→DirectSupply; ownership, worker, drain, terminal, fault, timer and scheduler preserved. ASIO record schema v2, queue magic v2, control protocol v3, existing pipe name/SID/session/PID/ACL/synchronization retained. Reject mismatched hello/grant/schema/magic/layout; consumer validates Reader before ACK. Old ASIO v1 consumer incompatible, update independent consumer together. Record 32864B (32768 PCM +96 metadata); DataPage 2103680B, 64 slots, DWORD capacity static assertion, initialize mapped page directly avoiding large stack temporary. Copy only metadata and active bytes after validation. SDK-independent public sources and tests synchronized; restricted native/SDK/runner private. Public Supply/Queue and two test Git blobs identical to tested inputs, preserve public/private CaptureCore differences.

Actual candidate SDK-independent checks: GCC C++20 O2 strict warnings and Clang O1 strict warnings ASan/UBSan both exit0, 80 rate/H combinations (8×10 H32/59/64/127/128/256/544/545/1024/4096), 5555000f/8080 exact single records; full/backpressure accepted prefix, invalid schema/layout/shape/range, stale nonce, sequence, abort and restart. Separate POSIX read-only data mapping process, six H32/64/128/256/1024/4096, 5600000f/6000 records exact, normal terminal. Queue-full waiting only in synthetic fixture, not product. Unchanged C03 R3ScheduleTest GCC 40 synthetic schedules PASS. Windows build/field/actual old protocol rejection/lifecycle/ACL regression not performed. Public CaptureCoreTest helper rename not separately run.

Runner verifies baseline 14 sources/3 binaries and 2 SDK headers, copies to isolated directory, verifies 9 changed/new embedded files, builds new DLL, measurement pair and two unit targets. 48kHz PCM32LE stereo H=S64/32/128/256/4096 each30s; H32 only after new H64 normal pass, H32 failure does not block later trials. 4096 confirms advertised upper bound and one record beyond 544. If H64 fails, explicitly skip 32 and preserve other results. P01–06 and actual timing, compare prior 180s evidence normalized by duration. No imposed external load. Existing temporary COM registration/cleanup, native 400MiB raw/Review, hashes and failure preservation. Windows PowerShell parser/field not yet verified. Remaining necessary rate/format/stop/restart/fault/recovery/old IPC rejection/load regression, prior H!=S/tail forced test discarded. C06 original available. Not overall A04 approval.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_SH30.ps1 |59f7300268f4dadca3e0334aad80aa85f44fe1644d972dee58d07949828f1edf|
| AsioSharedQueue.h |8678a0d86b208998094c38c98d9ae07136151c7e2efac4fc7947efdc997cf45d|
| AsioSupply.h |ae0eb7fd9367585a836354672e6f991acb160d3c9da5911d84c5e430d9cf3a71|
| CMakeLists.txt |5b64bdd3a791b1401d4e70c41460b610b9574c4bba3ca006d84452ae219fc01c|
| CaptureCore.h (private) |018c3e6470d12c2829840d47c9bdbc994f582f608d5faa828367421674619fa0|
| DirectSupplyTest.cpp |e5590080ee3a894ffc5d7fc282ff72b0f6960e80c6afbe080c25e5d8c1b618fc|
| DirectQueueProcessTest.cpp |d84d258e74c70ee18d3d21a2515fd2777747466bd1668877dad586d927eeaa77|
| NativeDriver.cpp |04ed1e9384522bcd5d8235f1bcd29d5f386c606c9308b723409f4e24277f29c4|
| WinTransport.h |5d8b5881ac3d94e3cc21f03c33769267eb7f5de683af3554af7f1110afd36eb6|
| MeasureConsumer.cpp |b98592d812e0bab16ca1cd380ca4ad482702b7553d712262d5ae5fa7e22c648b|
| MeasureHost.cpp |b4578774c3165fd107f8f929fca0080a2c32a1f9eb53acfa9a54268207f94765|
| C03 R3Schedule.h (unchanged) |a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b|
| Frozen S64 DLL (preserved field identity) |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
