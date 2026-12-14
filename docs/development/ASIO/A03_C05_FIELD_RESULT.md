# ASIO A03 — C05 integrated correction field result and independent review request
[한국어](A03_C05_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 880fe566c6d309aaccb1534d8d88adf7b93527f3. [Directive](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE.md) · [Candidate and identities](A03_C05_FIELD_PREPARATION.md) · [C03](A03_C03_FIELD_RESULT.md) · [C04](A03_C04_FAULT_RESULT.md).
Implementer verdict: planned C05 tests PASS, submit integrated evidence for A03 mandatory scope. Request independent A03 completion/A04 decision, no self-approval. Preserve C03/A02/WASAPI products. No additional product modifications in this evidence review.

## 1. Raw evidence and identity
Submitted ASIO_A03_C05_20261214-162303_0a819e67.7z, 112002B, SHA256 c1c44e3fa40f32df7df78246aca98fb9d639e563692444e5f85f0f7b20202070, matches console. libarchive read all 10 folders/72 files (6 empty)/540051B without error. SDK 2.3.5 ZIP Context hash ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. Directly rehashed retained 13 C05 and ten frozen C03 source files, all match evidence. Actual runner SHA256 c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd matches. Rehashed prior C03/C04 archives c0c2edc82f6e026547f1c21bcba56f01fc593b74c53e74ee61c61c2f78410c99 / 5f68e62dbd86bb81f50dd31ae90efc6a30c80c1770f72a41748a5f0534c5782c. Actual OwnershipCounterexample.cpp SHA256 eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8; bilingual correction history in baseline, prior KO typo corrected, fixed original submission retained.
Windows x64 10.0.26300.0, VS18 2026/MSVC19.51.36260.0/SDK10.0.28000.0, x64 Release, 16:23:03.7221434–16:23:33.3906677 KST. Configure/Build/OwnershipTest/TransportTest/HostTest/BoundaryTest exit0; zero errors, 42 warnings (36 C4324, 4 C4996, 2 LNK4104), six empty stderr files. Context Result=True and temporary registration cleanup checked (no independent registry reinspection). Binary originals not supplied; reported identities below, not direct rehash. Three reported frozen C03 binary hashes match previous record. No public SDK/restricted sources/binaries/raw PCM.
| Binary | Reported SHA256 |
|---|---|
| SoundDeviceAsio.dll | 7B0DDF41FA94FEB3E647622A1E080C24FF44A5510AC08A20BAAF7802945187F0 |
| HostTest.exe | C6D42ECD1BBC0BE45C29FFF27721F17678687491A102472BAA2C0813F175BD33 |
| ConsumerTest.exe | FCA42006382C6222BEB327DAEFA5C27C04C77E0796B23C405115211DAEC6D6C7 |
| OwnershipTest.exe | 9B6054DEF1BA521FD48F89DC15DE1DA173C18C8776967CD8ADE99406A2BCD44B |
| TransportTest.exe | E04916817142640DC33E0AE6E7B5C481FB982B8D8A213B0DE0D05A8F48FC8921 |
| BoundaryTest.exe | EF34B570B0A7C4A9A8B25120270FABAB49F05479D07E3C918445967E3BF30215 |

## 2. Normal and boundary raw verification
48kHz stereo PCM32LE H128/S68, QPF 10MHz. Host PID12628, consumers PID11132/11080, two 250ms normal regression cycles, bufferSwitch/timeInfo, logical output latency getter H128f. Recovery consumer PID19660. All normal stop=0, normal terminal, child exit=0.
| Case | P1 frames | P2 frames | P2 records | P2 spans | Last record f | Normal |
|---|---:|---:|---:|---:|---:|---:|
| Host cycle 0 | 12416 | 12416 | 183 | 274 | 40 | 1 |
| Host cycle 1 | 12032 | 12032 | 177 | 265 | 64 | 1 |
| C05_partial_write | 128 | 68 | 1 | 1 | 68 | 0 |
| C05_duplicate | 256 | 204 | 3 | 4 | 68 | 0 |
| C05_offlane | 128 | 68 | 1 | 1 | 68 | 0 |
| C05_recovery | 4096 | 4096 | 61 | 91 | 16 | 1 |
| Total | 29056 | 28884 | 426 | 636 | — | — |

Actual P1 29056f/232448B and P2 28884f/231072B. Independently regenerated reference from frame zero per case/cycle using uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741; compared all P1 raw and P2 raw prefixes bytewise, zero errors. Normal paths 28544f/228352B exact, zero missing/modified/duplicate/reordered frames. Verified 227 P1 blocks, 426 P2 records, 636 spans: generation/half/first_frame/sequence/offset/frames/proof/epoch consistency within records/QPF/P0<=P1<=P2 and no time reversal. Normal short tails 40/64/16f exact. All six ConsumerMeta records data_write_mapping_denied=1 and three normal/three abnormal agree. Fault paths P1 512f, observed P2 340f, difference172f not normal lossless supply.
Partial write: host generations=2, only prefill128f at P1, zero unconfirmed generations published, stop=-999, child=1, fault=1. Duplicate ready -999, only already valid P1 256f, fault=1. Off-lane ready -1000, prefill128f only, fault=1. All three normal=0. Recovery 4096f exact, driver fault0, duplicate connect ERROR_PIPE_BUSY(231), all four boundary pipes absent ERROR_FILE_NOT_FOUND(2). OwnershipTest four assertion groups pass: partial-write, explicit+duplicate, terminal cannot manufacture completion, recovery/stale epoch. Not a guarantee of detecting arbitrary undisclosed writes or invalid same-lane ready in general hosts.
Short timing observations: normal regression P1 max gap 3.1401/3.2019ms, P2 gap>2*S/Fs 23/19; recovery P1 max 3.0762ms, P2 >2T 5. Include final short record, not long-run performance PASS. No additional timing gate.

## 3. IPC termination and access
TransportTest 6/6 PASS (actual separate process trial; source assertions and logs reviewed).
- Disconnect: opened=0, stage=grant. Badack/noack: opened=0, stage=ack. Each consumer handle count 61→61; live peer after cleanup, synchronized release. Badack/noack nonce objects (data/credit/event) reopen ERROR_FILE_NOT_FOUND checked by assertions; disconnect nonce=0 so no direct equivalent object-absence check. Data write open ERROR_ACCESS_DENIED asserted in badack/noack. No forced remote handle closure.
- Drain: 128f/2 records actually consumed, terminal=1 normal=0, normal commit denied after timeout. Exit: consumer exit77, alive=false, drain fails, normal finish denied, no consumer terminal observation. Recover: 128f/2 exact records, terminal=1 normal=1, normal drain. Pipe absent assertion after six cases. Not a measurement of all producer handles or exhaustive failure-path leaks.
- C05 control protocol v2; data schema v1/WASAPI ABI v1/S68 and CaptureCore/Reblock/queue preserved. SID/session/PID/local-only and least-access design retained. Other-user/remote negative field tests unexecuted; no comprehensive malicious same-user security or zero-leak guarantee. Normal terminal commit after credit drain; credit acknowledges memory copy and validator acceptance, not disk flush.

## 4. Integrated verdict and request
Preserve C03 normal 287360f exact and C04 expected fault/recovery 8/8. Strict explicit synchronous C05 candidate eliminates reproduced partial-write publication path and passes affected regressions. Normal no-ready/async/late support, standard deadline-handoff support, detection of arbitrary unreported violations and general-host latency compatibility OPEN. B prefill relies on SDK contract. Restrict proven scope to explicit synchronous reference host, do not elevate unsupported paths to normal PASS. Request transfer of optional outputReady compatibility to A05 actual host validation and any required design. Other-user/remote access trial OPEN. A04 32/64/68/72f each180s/rates/performance, A05 actual apps, A06 cross ownership, signature/distribution rights OPEN. No repeat of all C03/C04 normal trials, additional 180s, or forced timer changes. C05 planned test scope PASS; request independent A03 review and A04 decision. Do not start A04 before verifier approval.
## 5. Key evidence hashes
| Evidence | SHA256 |
|---|---|
| Context.txt | 5101f21ede87e3a313962b8b695c8bc833847f0b287a9fea2676c12df0baa3b0 |
| SourceHashes.txt | bb137096b5c4b0b2fdbf2ecfc14ac32a64aa51767be2564c298422f18a313059 |
| FrozenC03Hashes.txt | 285bb0db691ac55a3646274b5434306be0b04df1722ebdf6989cbed9267cb79c |
| BinaryHashes.txt | 288c0b1531a56d27f074107ef37a197fab757243bd72917b6b0c0f21374391ac |
| BoundarySummary.csv | b6d9b28954f0b3bc958c6f2f922a75a126515a064c9611e8d265847ae2d34b78 |
| P1.csv | d5bcdf1d9c1c140a6c0a7c1d1c52b1726fd7732f9850d711ab9240c2359ccadd |
| P1.pcm | d04f836e41c3f11dae064f3a3419e41f38d237d98f9a82f938c02c6cd25e5221 |
| P2_0.pcm | a78f170f9074bc0ccb7930b39a699f8cebc0682ffdf1330a96b845079447287f |
| P2_1.pcm | bda5725542bbd2a32a7e58c7af2b4cd0f0ab3cb29f683ee01dcc3596b6f94bea |
| TransportTest.stdout.txt | ebf5eb08e9c695b5dc026951b852da5fcf2db11fd62f6542a181bfaf0606aebf |
| OwnershipTest.stdout.txt | 0bcbbcd8dbbd57145bffd615364ff40308ea2ab1c3e46d5bec0c96c67fb7a1a1 |
| HostTest.stdout.txt | 6f24611039713953636d5ff9c9074604cc308279e53f707df3ab427b370f795f |
| BoundaryTest.stdout.txt | 38f285875f54d302e103235a442b3f098819f2e9f6273decb06e566ca3400ad1 |
