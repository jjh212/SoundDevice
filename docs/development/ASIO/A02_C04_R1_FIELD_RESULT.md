# ASIO A02 — C04-R1 Windows field result and independent review request
[한국어](A02_C04_R1_FIELD_RESULT_KO.md)

2026-12-14 KST · Implementer · [A02 directive](A02.md) / [R1 correction](A02_C04_BUILD_R1.md) / [Field design](A02_NATIVE_FIELD_PREPARATION.md).
Baseline 72a19e4d1f99164f9d9dc6edbbaeffa780fb7f13, codex/asio-development. Existing WASAPI source/SYS/ABI v1 unchanged.

## 1. Evidence and identity
Designer supplied ASIO_A02_20261214-150117_0e6faefe.C04_R1_20261214-150951_a6829750.7z, 1,171,538 bytes, SHA256 B50B769E35512BCF41F1D72DF1B64FA40AAAC4A91C66D89ED7D989D168BDA656, matches console. Linux libarchive read all nine files (two empty), 2,419,266 bytes, no errors. Original private; no public SDK/integration source/binaries/raw PCM. Initial failed archive not received, inherit Context hash only.
SDK ZIP ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6; R1 runner 60c213d24db7e97db4575c545e8028f599a7aae9b8d51af365d82a782c93566f. Original driver 5cf92eb4069033bf1799cf1fb34a1d0cb2aeea944fd60ab24168e149b6d9069d; R1 3c0c53a6ec371664c314b3e0593cecd554460efe4aa2ddcf4edc545510a0cdb4. All eight SourceHashes recomputed against retained private source, exact match. BinaryHashes order indicates DLL 1B4BDF277E7520C82B2E292CE0C678402C634620A3B6407BE81B26BBC517EECA, HostTest EXE 1BCC29F24D376B146F62039C9D0309EA7A3C686C0D35B109F9147E08D4472CEB; attribution based on runner ordering, path display truncated; binaries not supplied, no direct rehash.
Windows x64, VS18/MSVC 19.51.36260.0, Windows SDK 10.0.28000.0 (prior configure), MSBuild 18.10.1. 15:09:51.6017814–15:10:06.7003446 KST. Build exit=0, HostTest exit=0, Context Result=True and temporary registration cleanup checked; registry not independently reinspected. Seven build warnings (C4324 once, C4996 four, LNK4104 twice), both stderr empty, zero errors. Reused build cache. Actual elevated PowerShell Run_ASIO_A02_FixR1.ps1, cmake --build existing private-build --config Release, HostTest.exe absolute DLL path. Load not recorded, no external player.

## 2. Field measurement and independent recomputation
Reference host CoCreateInstance succeeded, stereo PCM32LE, 48kHz, H=128f; declared min/max/preferred/granularity=32/4096/128/1, not evidence of other negotiated buffers. Two 3s cycles: 0 bufferSwitch, 1 bufferSwitchTimeInfo, synchronous outputReady and prefill. HostTest source reviewed for purpose/ownership/timestamp semantics.
| Metric | Cycle 0 | Cycle 1 | Total |
|---|---:|---:|---:|
| Blocks | 1126 | 1127 | 2253 |
| Frames | 144128 | 144256 | 288384 |
| Exact bytes | 1153024 | 1154048 | 2307072 |
| Modified/missing/duplicate/reordered frames | 0 | 0 | 0 |
| Prefill/explicit completion | 1/1125 | 1/1126 | 2/2251 |
| Stop return | 0 | 0 | normal |
| Result | PASS | PASS | PASS |
All 2253 CSV rows: generation contiguous from zero per epoch, first_frame=generation*128, half=1-generation%2, frames=128, exact=1. Both QPC sequences strictly increasing, P1>=P0 every row. Independently recomputed all 576768 little-endian uint32 words from HostTest token formula (frame*2654435761 mod 2^32) XOR channel 0x62ed149b/0x93bde741, restart frame zero per cycle; zero wrong words/frames. Consumed all 288384f/2307072B with no excess/shortage. Agrees with reported expected=generation, stop/dispose/restart PASS. P0 denotes fixture QPC after actual buffer write, not entire original track or physical DAC.
Raw timing in ticks:
| Metric | Cycle 0 | Cycle 1 |
|---|---:|---:|
| P1 span | 29978992 | 30001459 |
| P1 gap min/p50/p95/p99/max | 1210/26545/31194/33256.6/38373 | 1038/25973.5/30749/32475.75/36279 |
| P1-P0 min/p50/p95/p99/max | 0/2/7/9/163 | 0/1/6/9/196 |
NumPy linear percentile. Includes prefill→first callback interval, not equivalent to steady-state cadence. QPC frequency absent in evidence; do not claim ms/2T/absolute jitter/drift. Raw tick differences only. P2, full P02–P06 measurements unexecuted; 180s verification A04/A05. Fixture P1 exact PASS, not P1→P2 P01 PASS.

## 3. Review scope and remaining work
Implementer C04-R1 PASS (Windows build/COM load/reference negotiation/synchronous completion capture/stop/restart/dispose, raw comparison). DLL rejects start absent SdA02Attach internal fixture; independent consumer transport A03. Actual general-host selection/playback, async/late outputReady and real host without outputReady/unresolved tail, other buffers/rates/long run, cross-API ownership, direct binary hash verification and QPC frequency recording remain OPEN. Not general-app compatibility/product release/contract execution/full P01 PASS. Request independent verifier review of A02 reference boundary and remaining A03/A04/A05/A06 obligations and next-step decision. No implementer self-approval. SDK and own integration code distribution rights/signature unresolved.
## 4. Internal file hashes
| File | SHA256 |
|---|---|
| BinaryHashes.txt | 027351f12ab14dd88e1fa70ed0ce55539e16f27c814dfaef6c7e631bc46868cf |
| Build.stdout.txt | 3e0ec072053b69107ee3b532cc3d54ce0163406522bc5d96736715778733dcde |
| Context.txt | 63b065e7969289bd6f704f9bebd7191bee4132dc0cf6946df1119f97f4573af4 |
| HostTest.stdout.txt | 2ca39c1c598554948698dec6f5ed9703f014e470d0ef7ff3bccd44d63936c730 |
| P1.csv | 4bb7f28bae889a607d174c7a7b60992fb7b9e5b84c393fd93b26a2067797568d |
| P1.pcm | 321556d14cef51b5c5963ce5fc4599e5a0861ba3f7161825d406aaa97237493f |
| SourceHashes.txt | 6f29c1c017b288b0f3d566a70a3620a6c36a0eedd8ec5ac05a6beee5d5e85ae6 |
| Build.stderr.txt / HostTest.stderr.txt (empty) | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
