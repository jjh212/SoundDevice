# ASIO A03 — C03 Windows independent-consumer integration candidate and field preparation
[한국어](A03_C03_FIELD_PREPARATION_KO.md)

2026-12-14 KST · Implementer · in progress. [A03](A03.md) / [A02 independent authorization](A02_C04_R1_INDEPENDENT_REVIEW.md) / [Data-plane self-check](A03_DATA_PLANE_PROGRESS.md). Baseline 3f59b84b174d8798860104408ded19e8f7452975, codex/asio-development.
Reconfirmed A02 R1 original SHA256 3c0c53a6ec371664c314b3e0593cecd554460efe4aa2ddcf4edc545510a0cdb4. Separate candidate source/build; preserve A02 original/artifacts, WASAPI product/e02 and SYS/ABI v1. SDK 2.3.5 and disclosure restrictions retained.

## Implementation candidate
- NativeDriver: preserve R1 QPC absolute deadline, Core/BufferAdapter/CLSID/name. Remove product start dependency on SdA02Attach and P1 pop fixture export. Non-RT start authenticates independent consumer before capture scheduler and supply worker. Worker alone Core.pop→Reblock→shared queue; no IPC/disk on host callback. 48k H128 S68, per-span P1 QPC, QPF and short actual residual record. Normal stop joins producer/worker, drains and checks returned credit up to two seconds. Peer death/full/abnormal end faults, never hidden as normal PASS. Optional test-only SdA03Observe P1 evidence copy (preallocated, supply worker) is neither a prerequisite for start nor P2.
- WinTransport: local per-session named pipe, remote reject/first instance, current user SID+SYSTEM DACL, PID/same user/session checks, BCrypt nonce, fixed handshake and mapping ACK, anonymous section/event and producer process handle duplicated to exact peer, read-only data and separate RW credit. Consumer tests producer PID and denial of data write mapping. Peer-death signal, bounded control wait, new epoch/handle lifetime. Not a full security boundary against malicious same-user peer; ACL/identity/actual forced exit/recovery OPEN. Failed in-flight grant may leave remote handles until peer exit; pipe close alone is not process-death proof.
- Host/ownership: actual SDK 2.3.5 common/asio.h ASIOOutputReady has no generation argument and may be late under overload. R1 synchronous completion alone supported as explicit normal acquisition. Async/late outside scheduler/callback faults and returns ASE_NotPresent, no guessed generation. No-outputReady uses R1 scheduled prior-half handoff; actual host and terminal completion unconfirmed, unknown tail faults (no invented silence/completion). Actual async/late/no-outputReady tests and normal support remain outside this C03 scope and open in A03.
- HostTest: CoCreateInstance reference host, separate ConsumerTest.exe without inherited handles, R1 synchronous outputReady/P0 tokens, two 3s cycles, bufferSwitch/timeInfo. Optional P1 observer diagnostics; actual separate-process P2. P1.csv/pcm, per-cycle P2 csv/pcm/span CSV, ConsumerMeta PID/QPF/negative write-map test, direct complete P1/P2 memcmp and P0 token comparison, stop/dispose/restart. First normal synchronous integration trial only; general apps/async/late/peer crash/second-peer access tests remain. No duplicate 180s trials.

## Actual self-check
Linux x64 container GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror reran existing AsioSupplyTest.cpp and AsioSharedQueueTest.cpp, exit 0. Actual outputs:
- PASS 48 synthetic rate/H combinations; 3603680 frames, 28829440 exact bytes, 26012 records; tail, provenance, sequence, backpressure, abort and restart
- PASS separate POSIX consumer, read-only data mapping, 128000 frames, 1024000 exact bytes, 1883 records including tail
- PASS stale nonce, bounded full, accepted prefix byte preservation, abnormal terminal, invalid credit
Three core headers match prior SHA256. New Windows source and PowerShell uncompiled/unexecuted/unparsed because Windows SDK/MSVC/PowerShell unavailable here. No Windows IPC/security/P01 PASS. Direct recheck of ten embedded source bytes/hashes in private runner succeeded; no SDK files embedded.

## C03 field invocation
Run_ASIO_A03_C03.ps1 delivered by private chat (not in public repository), save to Downloads and invoke once in elevated PowerShell. Check existing A02 private SDK, R1 source and SDK ZIP hashes; discover Visual Studio CMake; separate ASIO_A03_C03_* folder; x64 Release configure/build; reject existing CLSID/ASIO registration collision; temporary register→HostTest/ConsumerTest→cleanup check; logs, original synthetic PCM/CSV and SHA256 in native 7z. Preserve failed evidence, retry compression only if compression fails. No manual playback start/restart. No A02 rebuild. New A03 build/field test unexecuted. Keep sources, SDK originals and binaries private; external distribution/contract signature OPEN.
## Fixed candidate identity
| File | SHA256 |
|---|---|
| CaptureCore.h | f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454 |
| AsioBufferAdapter.h | 0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa |
| DriverIdentity.h | b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897 |
| AsioSupply.h | 82a64ae8f4d2e361154c08105d608dc90d23c43ce2ed7fa585762eea932e237f |
| AsioSharedQueue.h | 6eb709cf21c7f38387a6968abff4453c70451aa51b4a1780e69a854ba85a5235 |
| WinTransport.h | e17843053796f69deb4741eaff3d85684fe67e1c9dd38e60e1f31c20550fb7c7 |
| NativeDriver.cpp | 87bf363298c7dfa82c5179245926f08c2d4b5d4fb94495ee619cb2d48194850b |
| HostTest.cpp | e4f5f437385c1137799c23b7a7d48ee52731ac7504e54c863923b8750b97946e |
| ConsumerTest.cpp | 8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4 |
| CMakeLists.txt | 161c27a0b500ae05b87a7979d54ea094a21cf8b1dd132f4b1e17865305b4e1d5 |
| Run_ASIO_A03_C03.ps1 | 03374740360c056109c4abda0fbf5398f3dc4a8defc78ff3352f1ad237c2ffd5 |
