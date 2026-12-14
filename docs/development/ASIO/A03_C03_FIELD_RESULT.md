# ASIO A03 — C03 Windows independent-consumer field result and raw evidence review
[한국어](A03_C03_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · C03 normal synchronous path PASS, A03 in progress (not stage independent approval request).
[Directive](A03.md), [Field design and source hashes](A03_C03_FIELD_PREPARATION.md), baseline aa933452bc2c72e2a59ecb9a43af78ad73da36be. No change to existing A02 R1 or WASAPI source/SYS/ABI v1.

## Evidence and execution identity
Submitted ASIO_A03_C03_20261214-153733_589a7349.7z, 1203964B, SHA256 C0C2EDC82F6E026547F1C21BCBA56F01FC593B74C53E74EE61C61C2F78410C99, matches console. All 19 files, total 5126250B, read without error by libarchive; three empty stderr files. All ten internal SourceHashes directly recomputed against retained actual private source and match; runner Run_ASIO_A03_C03.ps1 03374740360c056109c4abda0fbf5398f3dc4a8defc78ff3352f1ad237c2ffd5 directly matches; SDK hash ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6 recorded in Context. No public SDK/restricted sources/binaries/raw PCM; preserve originals privately.
Windows x64 10.0.26300.0, VS18 2026, MSVC19.51.36260.0, SDK10.0.28000.0. Elevated PowerShell Run_ASIO_A03_C03.ps1, new configure/build/HostTest all exit 0, zero compile/link errors, 27 warnings (21 C4324, 4 C4996, 2 LNK4104). 15:37:33.0828797–15:37:58.0506222. Context Result=True, temporary registration cleanup checked (no separate registry reinspection).
Reported BinaryHashes.txt identities (binaries not submitted, no direct rehash):
- SoundDeviceAsio.dll: 33EC82AEB7242E86A7C03ABE9F6583F6BA5B27C57329CDD4075C323832B34004
- HostTest.exe: DCABC3ECB835B68E10B6ECC86551303E59655A4930037D0A407062AD677E7C7D
- ConsumerTest.exe: 06C700E4EAD460E76DF29B4A93DE50C5F6645AE80AEA0210DB5990F7498FB176

## Normal path field result and direct raw review
48kHz PCM32LE stereo, H128 S68, two 3s cycles, CoCreateInstance, synchronous outputReady/prefill, bufferSwitch/timeInfo. Host PID2060, independent ConsumerTest PID10440/4460, exit0, two normal terminals, both ConsumerMeta data_write_mapping_denied=1. Actual P1/P2 QPF=10000000 Hz. Reported read-only mapping denial in independent consumer accepted, not a separate ACL attack/peer crash test.
| Metric | Cycle 0 | Cycle 1 |
|---|---:|---:|
| P1 host blocks | 1121 | 1124 |
| P1/P2 frames | 143488 | 143872 |
| Exact bytes | 1147904 | 1150976 |
| P2 records | 2111 | 2116 |
| P2 spans | 3166 | 3173 |
| Short tail frames | 8 | 52 |
| P1 gap P99 / max (ms, all gaps) | 3.185193 / 3.4723 | 3.194084 / 3.3640 |
| P1 gaps > 2H/Fs | 0 | 0 |
| P2 gap P99 / max (ms, all gaps) | 3.126437 / 3.4270 | 3.127848 / 3.3522 |
| P2 gaps > 2S/Fs | 172 | 180 |
| T12 frame-weighted p50 / p95 / p99 / max (ms) | .1233 / 2.8505 / 3.1975 / 3.4861 | .1131 / 2.8396 / 3.1707 / 3.3828 |
| P1-P0 p50 / p99 / max (ms) | .0005 / .0009 / 8.3087 | .0005 / .0009 / 6.5002 |
| P1 first-last span (ms) | 2984.3294 | 2992.3791 |
| P2 first-last span (ms) | 2985.4843 | 2993.5819 |

P1.pcm 2298880B (287360f), exact bytewise match to concatenated P2 files. Independently regenerate all 574720 words per cycle starting frame 0 from original HostTest/ConsumerTest token: uint32(frame*2654435761) XOR channel 0x62ed149b/0x93bde741; no errors in P1/P2. Zero missing/duplicate/reordered/modified frames within completed reference signal scope; checked all P1 generation/firstFrame/half/128f, P2 epoch/seq/firstFrame/68f/flags/tail. All 6339 P2 spans match actual P1 generation/offset/QPC/proof/hostFrames and contiguous frame ranges, P2>=each P1, P1>=P0, no QPC reversals. P2 timestamp after pop return, P0 fixture write-complete, prefill separate. NumPy linear percentile; T12 weighted by span frame count for (P2 QPC - corresponding P1 QPC)/10000. Consecutive-record observed gaps include initial prefill and final short record; thresholds P1 5.333333ms, P2 2.833333ms. P1-P0 max includes prefill. Total P2 >2T=352, separate H>S reblocking burst/residue and scheduling influence. Short-run timing observation, not performance PASS or automatic PCM loss/abnormal interruption. Long rate/drift/CPU/jitter and A04 comparison unexecuted. Three-second wall run differs from completed host block span; do not force comparison to 144000f; P0 is actually generated fixture frames.
## Decision and remaining work
C03 normal synchronous P0→P1→independent P2 exact PASS, two normal stop/restart/terminals, reference host candidate without fixture attach dependency operates normally. C03 scope only, not A03 completion or independent approval. Remaining A03: actual async/late outputReady and unsupported-host generation/final half/normal-or-fault validation; actual forced peer death/recovery; saturation/duplicate consumer/ACL/access negative tests and handle cleanup. General app A05, cross API A06, long performance A04, contract/signature/distribution OPEN. Preserve successful candidate; this record does not authorize enhancements/retests/next phase.
## Raw evidence hashes
| File | SHA256 |
|---|---|
| P1.csv | a4e99ca0509734f96fa0941c29fae7b59e50376c1b2526dc5d128e311f7f99b9 |
| P1.pcm | f1c1da096d59e2f485aaec2540421bbb3ce896d1e8e0359396bbd394f5e04cf7 |
| P2_0.csv | db6e17052ecc486409bd1981d90c2f9521c13ce193a5dde005dd752c375aa6ac |
| P2_0.pcm | 31c14b86d8617ed275b03498f0c3b0063db42dd68a493cf78a1d9000546696f6 |
| P2_1.csv | 0a354f981f399972884d17cfb21f6d395ddc51217a8e86c2258d447a38687267 |
| P2_1.pcm | 23b03104700991235bb938a7e1cdfa2aafbfdd53de6afff82aecee9fe08474ad |
| P2_spans_0.csv | f506960806b415895e9db92503e5fbb226dbb026d51053e3a72b83c00acf7067 |
| P2_spans_1.csv | 9238fdd22816a7a2eb4dce0f39d415386aee5f3e5a79b40810a1e6ff10b60bc5 |
| SourceHashes.txt | 0724ed3165b7eab11851c298be274bb15e14da7c333aefcac4d72ec13cb86495 |
| BinaryHashes.txt | cc7ced29770825fa0805c187f0b91d1136102ce2de74a9c73bf5c038ef4a4bc6 |
| Context.txt | f4786f8170f5937fb5b746a54c24d6b59420c460ea365e7dcc56ea50ed2903f7 |
| HostTest.stdout.txt | 6d32d9191b1c273c98df684d94725f8023581f04183626ed0bd5b91235cff30b |
| ConsumerMeta_0.txt | 480343222fd54fe41ad5cb046f1afe885d6c002a2312c2f345c3a052162129a8 |
| ConsumerMeta_1.txt | cebb427b5d866575089bdb550e013185896fc41343c4e2b6b735b49b101ca206 |
| Build.stdout.txt | 8d62ead7e14dadd2b478c5d04e107d4c7f97c662b31c45232aa7ef8d3f944581 |
| Configure.stdout.txt | 58d7df122a622ae07df75074819ee8a946f7172a268272b3cd3f8d86f0104312 |
| Build.stderr.txt, Configure.stderr.txt, HostTest.stderr.txt | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
