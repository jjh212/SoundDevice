# ASIO A03 — C05 completion ownership and termination contract correction candidate
[한국어](A03_C05_FIELD_PREPARATION_KO.md)

2026-12-14 KST · Implementer · [C05 directive](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE.md), baseline 5e292a86351cb34fe72ba05fef873ae6e42de473. A03 remains HOLD, before C05 Windows trial. Directly rehashed all ten retained C03 source files, match; separate C05 candidate. A02/C03 original sources/artifacts and WASAPI product/e02/SYS/ABI v1 unchanged. S68 rate mapping, CaptureCore, Reblock and shared record/queue schema v1 preserved.

## 1. Correction
Ran sha256sum on retained OwnershipCounterexample.cpp (1289 bytes): eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8. Previous KO eb48c33a6c342a424788e3c05b2cdd719b4df7f093a986e7b80fa8 was a transcription error; EN correct. Preserve original fixed submission commit; append bilingual correction history on branch.

## 2. Corrections
AsioBufferAdapter: B prefill relies on SDK pre-start host contract (undisclosed violation cannot be detected). Issue epoch/generation/half ticket per callback. Capture only qualified explicit same-callback-lane outputReady; reject duplicate/wrong lane. Pending at scheduled next switch or unresolved stop faults without publishing PCM; even terminalOwnershipConfirmed cannot authorize capture without proof. Deadline handoff is a timely compliant-host contract, not actual write-completion proof. C05 strict explicit-only candidate does not normally support no-ready/async/late. Host API has no generation argument; false ready for another generation on same lane or premature ready cannot be directly detected. General host compatibility and optional outputReady normal support OPEN; no host modification required. Preserve successful synchronous path. H output latency getter reflects logical next H slice/B prefill model without additional prior-half copy, not physical output or measured P1/P2 delay. General-host latency/sync compatibility unverified. Inactive ready after fault rejected; probes before/after normal stop are capability queries, never PCM approval.
WinTransport: control protocol v2, unchanged data schema v1. Remove remote-handle injection/revocation risk by replacing anonymous duplicated handles with BCrypt 64-bit nonce Local session object names, reject collisions. Preserve local pipe, SID/session/PID, remote reject and single peer. User DACL data SECTION_MAP_READ, credit SECTION_MAP_READ|WRITE, event SYNCHRONIZE; SYSTEM full. Each peer opens only its own handles and closes via RAII; remove PROCESS_DUP_HANDLE/remote closes. Consumer failed open releases its mappings/handles. Not a security guarantee against malicious same-user peer knowing names or owner changing DACL. Cooperating peer closes its own handles after failure; malicious peer-owned handles not forcibly revoked. Other-user/remote verification OPEN. Pipe disconnect distinct from process death.
Termination: count accepted P1 frames at actual Core.pop, rb.records counts published records, credit count separate. Commit normal terminal only after successful reblock/tail flush, full returned credit drain and live peer check. Drain timeout/peer exit produces fault terminal. After final terminal publication notification failure does not reverse committed status (consumer polls shared state). Credit confirms P2 copy/validator acceptance, not file flush. Peer exit after commit does not retroactively undo accepted consumption; actual consumer terminal observation recorded separately by tests.

## 3. Executed self-checks
Actual SDK 2.3.5 headers + modified adapter + frozen Core on Linux: GCC -std=c++20 -O2 -Wall -Wextra -Wpedantic -Werror and Clang -std=c++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined; both compiled/executed exit0 with identical output:
PASS partial-write counterexample: no unconfirmed generation published
PASS explicit completion exact; duplicate rejected
PASS terminal cannot manufacture completion
PASS recovery and stale epoch rejected by core
Reran existing a03-recheck-supply/queue executables, exit0: 48 combinations 3603680f exact; independent POSIX 128000f exact; stale nonce/full/prefix/abnormal terminal/invalid credit PASS. No Windows toolchain/PowerShell available: changed Windows compilation, ACL/recovery and actual DLL regression unexecuted. All 13 embedded files byte/hash matched. Synthetic results do not prove general host compatibility.

## 4. Field trial
Private Run_ASIO_A03_C05.ps1. Verify ten C03 sources/three binaries and A02/SDK; separate x64 Release build. OwnershipTest; TransportTest (separate processes: disconnect after hello, bad ACK, ACK timeout and live-peer handle counts/object destruction, drain timeout, peer exit, normal recovery); HostTest two 250ms H128/S68 exact actual P0/P1/P2 normal regression; BoundaryTest partial write, duplicate ready, off-lane ready, normal recovery. Record actual disconnect failure stage; do not assume grant write necessarily fails. No other-user/remote test. Check logical H latency getter; no 180s or forced timer change. Native 7z evidence including failures and hash, registration cleanup. Preserve prior successful artifacts. Actual C05 result required before independent approval request.
## Candidate identity
| File | SHA256 |
|---|---|
| AsioBufferAdapter.h | 385e6172948621098b5453e35f115bfbd1ad2f610b22a1bccbe4f432098cae7c |
| AsioSharedQueue.h (unchanged) | 6eb709cf21c7f38387a6968abff4453c70451aa51b4a1780e69a854ba85a5235 |
| AsioSupply.h (unchanged) | 82a64ae8f4d2e361154c08105d608dc90d23c43ce2ed7fa585762eea932e237f |
| BoundaryTest.cpp | 495bf45444583b25e758e0ff1c0d80108ee3f7a5e6f332e4cc602324e4bb34f1 |
| CMakeLists.txt | 2a293cee2a16dec7076d595095dafdf368368a63c54a831f10644e8878f4c16f |
| CaptureCore.h (unchanged) | f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454 |
| ConsumerTest.cpp (unchanged) | 8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4 |
| DriverIdentity.h (unchanged) | b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897 |
| HostTest.cpp | c54477d142967826bbc255f2b33da89deff142d4dc39c9d899ba8940737a9e61 |
| NativeDriver.cpp | d9444ab7061be66f9d9118d16dae6914f2d3681aba29f014ed5d7a64e0b5152e |
| OwnershipTest.cpp | 1bef3e33a6e81b22a31b41258e142a4edede4cdc2f2c36a888b7658e01a14d32 |
| TransportTest.cpp | 3bebd528840fc2604e31c39d986fee949a23f3a109897a708010855fa8d3a657 |
| WinTransport.h | 493b318b0619dc2d3d5d709c03c3e826a2a82562938d5581f7f209d2c12d3f3a |
| Run_ASIO_A03_C05.ps1 | c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd |
