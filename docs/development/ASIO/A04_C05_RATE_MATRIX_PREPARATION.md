# ASIO A04 — C05 remaining seven sample-rate verification on frozen C03
[한국어](A04_C05_RATE_MATRIX_PREPARATION_KO.md)

2026-12-14 KST · Implementer · baseline f725b6af316b24f05c28d9b5933cc0b6230d952c · [C04 result](A04_C04_FINAL_COMPARISON_RESULT.md) · [A04 approval](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md).
Retain C03 algorithm and representative H68. No new product change/build/field trial. Preserve WASAPI/SYS/ABI v1, A03 C05, A02/A03 C03 and prior successes. Reuse actual C04 H68 48kHz normal 180s. H32 rejected, H64 compatibility candidate. No forced app H or S-policy change.

## EXP-ASIO-A04-C05
Same C03 DLL and C02 host/C01 consumer, stereo PCM32LE, deterministic token, explicit synchronous reference host, no imposed external load (uncontrolled background). H=S=floor(rate*68/48000+0.5). Actual rate negotiation, createBuffers/sample type/QPC/position/full original and independent received sequence/normal terminal. 7×180=1260s.
| Rate Hz | H=S frames | Seconds |
|---:|---:|---:|
|44100|62|180|
|88200|125|180|
|96000|136|180|
|176400|250|180|
|192000|272|180|
|352800|500|180|
|384000|544|180|

P01 exact and normal supply100% sole performance gate. P02–06 same prior calculations/R3Stats, H/S-specific 2T, jitter, actual P0/P1/P2 latency, CPU/memory and debt recovery. Distinguish independent P1/P2 boundaries and instrumentation cost. Higher-rate copy/validator cost is a hypothesis, no pre-field improvement/PASS. Source allows eight rates and H/S mapping, C03 getChannelInfo ASIOSTInt32LSB=18. Separate 16/24-bit sample types not exposed by candidate; original bits in 32-bit container distinct from actual 16/24-bit negotiation. Detailed format/lifecycle/usage load remain; A05 general apps/A06 cross ownership/access/licensing OPEN.

## Runner and evidence
Adapt existing C04 runner to seven rates/actual mapping/180s, actual local hashes of same three binaries and eleven source identities, fresh process per rate, preserve failures and continue, temporary registry setup/cleanup, no settings change/build. Existing full PCM tests and evidence writing unchanged. At384k two PCM preallocations total approx1.17GB, conservative total with metadata approx1.63GB (excluding other product/OS memory). Seven rates nominal raw PCM 3,840,480,000B; full original plus archives may exceed approx8GB. Record free space, warn below10GiB, no arbitrary execution gate. Existing20s post-stop consumer file writing wait unchanged; distinguish acquisition from storage/verification termination failure if timeout occurs.
Generate FileHashes.csv of every Evidence file path/length/SHA256 (excludes itself), native full 7z -v64m/test/SHA256 including raw PCM; separate Review excludes only raw *.pcm, retains all timing/verdict/logs/original file hashes plus ReviewScope.txt, same native 7z/test/SHA256. Retain full raw evidence locally; submit Review volumes and both manifests/console first. Claim direct independent raw byte comparison only with actual full evidence access; review can compare reported PCM digests to independently generated deterministic token digest and use actual tester results. Further original evidence for failures/as needed, no unnecessary large repeat uploads. Preserve originals and retry compression only if packaging fails. Raw PCM/SDK/restricted integration source/binaries private.

## Self-check and fixed identities
Directly matched six retained C03 and five C02/C01 measurement sources; checked rate/H/capacity arithmetic. Reran R3 40 synthetic schedules, supply 48 rate/H 3603680f exact, POSIX queue128000f exact and fault/credit/epoch tests exit0. Runner static check seven rates/180s/same EXEs/no build/two native archives. Actual Windows PowerShell parser and seven-rate execution unverified (toolchain unavailable).
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C05.ps1 |0519e659503b39b880eeb17b74e508a5101f90713cbea631401c3fdd5792fb1b|
| Frozen C03 DLL |453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8|
| C02 MeasureHost.exe |dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97|
| C01 MeasureConsumer.exe |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
