# ASIO A03 — C04 fault-path and recovery field evidence review
[한국어](A03_C04_FAULT_RESULT_KO.md)

2026-12-14 KST · Implementer · C04 expected behavior 8/8 PASS. A03 ongoing. [Plan](A03_C04_FAULT_PREPARATION.md), [C03 normal path](A03_C03_FIELD_RESULT.md), baseline 27e608b9f76e0445a566eb5e28e00065c1d77dc8. A02/WASAPI/SYS/ABI v1 and C03 DLL/consumer unchanged.
## Evidence
Submitted ASIO_A03_C04_20261214-154944_9a6c7e32.7z, 44153 bytes, SHA256 5F68E62DBD86BB81F50DD31AE90EFC6A30C80C1770F72A41748A5F0534C5782C matches console. Linux libarchive read all eight folders/55 files (six empty), 349592 bytes without errors. Windows 10.0.26300.0, VS18/MSVC19.51.36260.0, SDK10.0.28000.0. 15:49:44.1913963–15:50:00.9544079 KST, configure/build/FaultHost exit0, zero errors/seven C4324 warnings, three empty stderr files. Context Result=True, temporary registration cleanup checked (no independent registry reinspection). QPF 10000000. Directly rehashed ten C03 and two C04 sources, all match; runner SHA256 28ea146e07ba03978580ebcbf2d9b9d1cc8eac896abf640cd3758afe42533eb0 matches. Three FrozenC03Hashes binary identities match C03 record (no direct binary rehash). FaultHost.exe reported SHA256 AC247577040B6D98AA5BABC4533E441450FB1B52A33F21B289B57224EFEA0701. SDK, restricted integration source/artifacts/raw PCM remain private.
## Actual results (48kHz, stereo PCM32LE, H128/S68)
| Case | P1 f | P2 observed f | stop | child exit | expected behavior |
|---|---:|---:|---:|---:|---|
| 00_bad_hello | 0 | 0 | -999 sentinel, start denied | 0 | PASS |
| 01_async | 128 | 68 | -999 | 1 | PASS |
| 02_late | 256 | 204 | -999 | 1 | PASS |
| 03_no_ready | 3840 | 3808 | -999 | 1 | PASS |
| 04_peer_death | 3456 | 3072 | -999 | 77 | PASS |
| 05_recovery_after_death | 4096 | 4096 | 0 | 0 | PASS |
| 06_credit_full | 4480 | 4352 | -999 | 0 (fault fixture) | PASS |
| 07_recovery_after_full | 3840 | 3840 | 0 | 0 | PASS |
Total P1 20096f/160768B, observed P2 19440f/155520B. Regenerated entire reference per cycle from frame 0, uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741; direct byte comparison zero errors, observed P2 prefix matches respective P1 prefix. Checked 157 P1 blocks generation/first_frame/half/128f/P0<=P1/QPF/time order. All 178 regular nonempty P2 CSV records and 265 spans checked: seq/first_frame/frame count/flags, corresponding P1 generation/offset/frames/hostFrames/QPC/proof and P2>=P1. Stall CSV 64 records ordered/contiguous, no P2 span/QPC records. Forced death P2 CSV/spans empty; only 3072f PCM verified; unflushed suffix/timing unobserved. Total abnormal-path P1/P2 difference 656f not claimed normal lossless supply. No-ready 30 completed P1 blocks of 31 host generations; unconfirmed last 128f not normal completion or normal tail. Async/late return -1000, driver fault1 and stop error, abnormal consumer exit1. Bad hello sent=1 grant_received=0. Credit withheld one second, 64×68=4352f exact prefix, terminal=1 normal=0. Recovery normal 7936f/63488B exact, tails 16/32f preserved, both child exit0, driver fault0. Duplicate connect ERROR_PIPE_BUSY(231) twice; ERROR_FILE_NOT_FOUND(2) after all cases, pipe absent. Recovery with same COM instance and fresh sessions.
## Decision and remaining work
C04 expected fault/recovery behavior PASS, not normal async/late/no-outputReady support. Other-user ACL, remote rejection, all remote handle leaks and real general-app compatibility unverified. A03 not complete. Review remaining completion ownership and ACL contract and perform only necessary additional tests. A04 performance, A05 actual apps, A06 cross API remain. Contract/signature/distribution OPEN. No repeat of successful C03 required.
## Key evidence SHA256
FaultSummary.csv 699f23e5584a6db07ac06d3f795095ea4f73ad5eacfe0a4083b31af60bf37879
Context.txt 4634d30ad807090390a0d50893d553ea13b46108827d55affcb7923e402e21f1
FrozenC03Hashes.txt fde2b19050e49bb0e9d29f3cd855476c61603174f545916493a71c00defc9d12
SourceHashes.txt 4dcc81a6ffff3eb571b868a61349dd678d0c3267a7e9406f5196b28d764c962b
BinaryHashes.txt 083df1ec27a3d9f586d70f6b336d07a044ff192f08b5835404a0c426b4495d5c
FaultHost.stdout.txt 5b67a19c42bcb8217c69d22e3c5cd000e894080f2cc9cb4d9864f8053c4f4a82
