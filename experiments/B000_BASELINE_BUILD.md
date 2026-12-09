# B000 — Local baseline build of seven original candidates

English | [한국어](B000_BASELINE_BUILD_KO.md)

2026-12-10 KST. [E000](E000_EXPERIMENT_PLAN.md). Review of actual designer-provided Windows build evidence: 7/7 original builds PASS; runtime, signing and PCM performance unverified.

## Environment and evidence
Windows 11 Pro x64 build 26300 (environment check), Visual Studio 2026 Community, MSBuild 18.10.1.42706, MSVC 14.51.36231 (V2 log), SDK/WDK 10.0.28000.0; SDK 26100 retained. [Pinned source evidence](../research/R002_SOURCES.md). Original pinned [WIL submodule 3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928](https://github.com/microsoft/wil/tree/3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928); com.h/resource.h present.
V3 evidence ZIP SHA-256: ef618bb53588ee7fbfe42210556ef2860cb7ab5826890b04a8854721a5591ff3. Designer-held original ZIP contains logs/CSV/hash records, not SYS binaries. Public evidence: [results CSV](B000_BUILD_RESULTS.csv), [unique SYS hashes CSV](B000_SYS_HASHES.csv) with personal paths removed and the excerpts/history below. The private raw ZIP is not a public download. Hash records reviewed; independent rehash of actual binary bytes not performed.

## Results
| ID | Candidate | Exit code | SYS file count | Unique SYS | Successful attempt elapsed (s) |
|---|---|---:|---:|---:|---:|
| E01 | SimpleAudioSample | 0 | 2 | 1 | 906.81 |
| E02 | ACX AudioCodec | 0 | 2 | 1 | 907.53 |
| E03 | Cableloom | 0 | 1 | 1 | 3.32 |
| E04 | SysVAD | 0 | 2 | 1 | 7.64 |
| E05 | SdcaVad | 0 | 6 | 3 | 8.36 |
| E06 | Virtual Audio Driver | 0 | 2 | 1 | 5.49 |
| E07 | DeckX | 0 | 2 | 1 | 4.85 |
17 file records, 9 unique hashes after excluding package copies. E01/E02 elapsed includes worker-exit waiting and is not compile time or a performance comparison. V3 locally checked existence/SHA256 equality of the five previously successful artifacts before copying records, then incrementally built E04/E05. E04/E05 MSBuild.log ends with 0 warnings/0 errors and actual MSBuild elapsed 7.49/8.22 seconds. E03 V2 elapsed 3.32 s; E06/E07 V2 5.49/4.85 s. Original builds are distinct from experimental instrumentation builds.

## Failures and corrective actions
- V1 started 02:04:09. Start-Process -Wait, /m, enabled node reuse: lingering workers delayed progression after actual build. E01/E02 succeeded; E02 proceeded after worker termination. E03 PS1 execution policy UnauthorizedAccess, no compilation. E04 SYS generation logged, stalled, remained stalled after worker cleanup and was interrupted with Ctrl+C (recorded exit -1); E05–E07 not attempted.
- V2 started 02:44:38. Direct MSBuild, /nr:false, MSBUILDDISABLENODEREUSE=1; direct execution of E03 original build commands without policy change. E01/E02 hashes preserved; E03/E06/E07 passed. E04: 9 C1083 'wil/com.h' errors; E05: 8 C1083 'wil/resource.h' errors and 3 MIDL C4819 warnings. V2 Korean console text encoding corruption. Missing original WIL submodule established as E04/E05 failure cause.
- V3 started 02:48:03. git submodule update --init --depth 1 -- wil, exact SHA verified. Only E04/E05 incremental builds; 7/7 PASS; five existing PASS records preserved. Failed raw evidence not overwritten.
- Lessons: preflight dependencies, disable worker reuse, direct execution and visible logs, preserve successful outputs. Build delay is not PCM performance evidence.

## Reproduction commands/scope
Six solutions: E01 audio/simpleaudiosample/SimpleAudioSample.sln; E02 audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln; E04 audio/sysvad/sysvad.sln; E05 audio/SoundWire/Samples/SdcaVad/SDCAVad.sln; E06/E07 VirtualAudioDriver.sln in respective repositories. MSBuild /t:Build /m /nr:false /p:Configuration=Release /p:Platform=x64 /p:WindowsTargetPlatformVersion=10.0.28000.0 /p:SignMode=Off /p:EnableInf2cat=false (V1 lacked /nr:false). E03 directly executed cl/link commands from [pinned build-driver.ps1](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/build-driver.ps1), SDK/WDK 28000, x64. No original driver source modification; WIL is the original Microsoft dependency.
No driver installation, test signing, security configuration change or actual PCM measurement. Build PASS is not runtime, bit-perfect, acquisition latency, stability or production-signing PASS. Next: minimal experimental paths, approved isolated environment and actual tests under revised E000.
