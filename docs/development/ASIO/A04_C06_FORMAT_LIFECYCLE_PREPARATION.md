# ASIO A04 — C06 actual PCM format, lifecycle and fault recovery regression preparation
[한국어](A04_C06_FORMAT_LIFECYCLE_PREPARATION_KO.md)

2026-12-14 KST · Implementer · baseline 3982a410d353a9a334f94b5c4da1079d31e14f6f · [A04 approval](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md) · [Eight-rate field result](A04_C05_RATE_MATRIX_RESULT.md). No new product modification/build. Preserve frozen C03, representative H68 and S mapping, A03 C05 IPC v2/data schema v1, WASAPI SYS/ABI v1. Preparation is not field PASS or A04 completion.

## Reuse and remaining scope
Reuse A04 eight rates each180s P01–06, C04 H32 FAIL/H64/H68 PASS, A03 C05 same explicit synchronous completion and IPC/fault evidence. No repeated long rate trials. C03 NativeDriver.cpp getChannelInfo exposes two output ASIOSTInt32LSB (enum18), signed integer32 little-endian only; separate ASIOSTInt16LSB/Int24LSB, Int32LSB16/24, float, big-endian, mono/input not negotiated by current contract. Distinguish preserving source 16/24-bit signal already expressed in a 32-bit container from actual separate sample-type negotiation. No artificial product padding, numeric conversion, SRC/DSP. Any additional formats require actual host contract/design-scope evaluation. Preserve existing exact32-bit evidence for eight rates.

## EXP-ASIO-A04-C06
Build only separate LifecycleHost/FormatConsumer based on prior measurement sources. Ten short normal sessions, 2s each (20s target): start48k H/S68, stop/start48k with same prepared buffers, sequential dispose and same IASIO object setSampleRate/createBuffers at44.1/88.2/96/176.4/192/352.8/384k, finally release and recreate COM object and return to48k. H=S, legacy bufferSwitch at44.1k and time-info elsewhere. Check actual channel/type/rate/H/logical latency and min/max/preferred/granularity; InvalidMode/InvalidParameter/NoClock, unprepared start, idle stop, duplicate/mono/input rejection, prepared/running rate changes and running dispose rejected, inactive sample position, normal stop and disposed buffer pointers. Driver-originated kAsioResetRequest not exposed or tested; host-driven COM recreation is distinct.
P0 fixture f%3=0/1/2 generates 16/24/32-bit signed values directly in 32-bit left-aligned representation with zero/positive max/negative min/-1, distinct channel/session seed. Actual format always PCM32LE, no product bit processing. Existing observer P1 raw and independent-process P2 raw full reference and byte comparison, epoch/generation/position/half/proof/frame/sequence/span/terminal, actual 2s QPC and normal termination. After first dependent lifecycle failure retain evidence and mark remaining cases not run, run boundary regression separately. P01 100% gate, short functional verification not represented as 180s performance measurement.
Reuse existing A03 C05 BoundaryTest.exe/ConsumerTest.exe with C03 DLL: four previous expected behaviors—partial-write unpublished incomplete generation, duplicate/offlane explicit failure, exact normal recovery. H128 existing 48k/S68 regression fixture, not new representative frame contest. Distinguish expected-fault pass from normal PCM pass. Reuse existing TransportTest evidence, no unchanged IPC redundant test. Other-user/remote ACL, actual apps/optional or async ready, real-use load, physical output and transition pops/ticks not established by new trial. Do not substitute WASAPI load evidence for ASIO pass; track outstanding A04 scope or use valid A05/A06 actual-app evidence. No imposed external load/manual timing/system-setting change.

## Runner and self-check
Run_ASIO_A04_C06.ps1 once elevated. Verify C03 DLL/six sources, five C02/C01 instrumentation source identities/two EXEs, thirteen C05 sources/two boundary EXEs, existing SDK headers. Static byte/SHA256 check of four embedded test sources. Reuse existing SDK/build environment/registration and cleanup; no product build. GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror and Clang C++20 -O1 same warnings/ASan/UBSan each passed 2,000,000 fixture values including masks/endpoints/channels/seeds. Actual Windows host/consumer compilation, PowerShell parser and field execution not performed here. Preserve failed evidence. Native 7z -t7z -v400m/test with full PCM, per-file manifest and volume hashes, preserve prior successes, retry compression only on packaging failure. No duplicate review archive for small evidence. Restricted SDK integration source and binaries/PCM remain private. After actual result distinguish unsupported/unmeasured and assess remaining scope before integrated review.

## Identities
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C06.ps1 | e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f |
| CMakeLists.txt (test only) | 25813c1421d976e3f26d875a36b28cc61d89835058cc79ecf51f3a8e45bb274c |
| FormatConsumer.cpp | b54312a81febb88bd8988ee1829fbca22983d509e1eb1e099c9cd7c57e41a4cf |
| FormatFixture.h | 6ac86991c2bad42f66f00e3b9f7cd87c2a51df3baa986d90d59bcb09cd56fb13 |
| LifecycleHost.cpp | 9a53bb2d861ffc2601ac5b9b0620542e72c2684f4ddc3f66c7abcc0181ce571c |
| Frozen C03 DLL | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |
| Reused A03 C05 BoundaryTest.exe | ef34b570b0a7c4a9a8b25120270fabab49f05479d07e3c918445967e3bf30215 |
| Reused A03 C05 ConsumerTest.exe | fca42006382c6222beb327daeFA5c27c04c77e0796b23c405115211daec6d6c7 |
