# ASIO A03 — C04 fault-path and independent-consumer recovery test preparation
[한국어](A03_C04_FAULT_PREPARATION_KO.md)

2026-12-14 KST · Implementer · A03 in progress. [C03 normal field result](A03_C03_FIELD_RESULT.md), [A03 directive](A03.md). Baseline e0da70bb64d70c559b71e670437292e431ff5b7f. Preserve C03 287360f/2298880B exact PASS. No modification/rebuild of A02/WASAPI/SYS/ABI v1 or C03 product DLL and consumer EXE.

## Source review and test objective
Reviewed C03 NativeDriver.cpp (SHA256 87bf363298c7dfa82c5179245926f08c2d4b5d4fb94495ee619cb2d48194850b), WinTransport.h (e17843053796f69deb4741eaff3d85684fe67e1c9dd38e60e1f31c20550fb7c7), AsioBufferAdapter.h (0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa), SDK 2.3.5 and independent consumer test source. outputReady has no generation argument: exercise existing C03 fail-closed behavior rather than guess generation for off-lane or late notifications. No-outputReady prior-half capture with unconfirmed last half must not end normally. This tests existing fault behavior, not normal support implementation. Change product minimally only after actual results. General host and completion-contract obligations remain A03 OPEN.
48kHz stereo PCM32LE H128 S68; separate FaultHost.exe. Eight cases in one run, same COM instance with new consumer processes/epochs:
| Case | Expected |
|---|---|
| 00_bad_hello | Actual separate process malformed handshake, no grant, start denied, pipe removed |
| 01_async | Other thread calls outputReady during first callback, ASE_NotPresent, fault/abnormal terminal |
| 02_late | After first callback returns, other thread delivers its delayed notification during second callback; ASE_NotPresent and fault |
| 03_no_ready | Host runs without completion notification; prior-half exact prefix; unconfirmed last half causes stop/terminal fault |
| 04_peer_death | After at least 20 generations, terminate only test consumer (exit77); observe fault and stop error |
| 05_recovery_after_death | Recreate/restart same COM instance, new consumer, normal P1/P2 exact, second pipe open ERROR_PIPE_BUSY |
| 06_credit_full | Actual independent consumer withholds credit for one second; 64 records (4352f) accepted prefix exact, abnormal terminal, no overwrite |
| 07_recovery_after_full | New consumer, normal exact and second connection denial |
Check pipe absent after each case. Expected errors pass fault-behavior tests, not normal lossless PCM. P1 raw and actually read/flushed P2 prefix, P0/P1 QPC/frequency, child exit and verdict, FaultSummary.csv. Unflushed suffix from terminated consumer unobserved, not exactness evidence. Preflight verifies SDK, all ten C03 source files and DLL/HostTest/ConsumerTest hashes. No repeat of successful C03 two 3s normal trials or A04 180s trials.
Other-user ACL/remote rejection/all handle leaks and normal async/general host support remain unverified. Duplicate connection, bad hello and prior read-only mapping alone do not prove full ACL PASS.

## Identity and self-check
Private FaultHost.cpp SHA256 5fd9f686327dbb6fe8e76a80cf13d92d244e2e67c96aaa4c0fd858b668551e54, CMakeLists.txt 7591d78cb349b6634de6b35934fa8fe5d91e28219838072792bc58f8e7bb0391. Run_ASIO_A03_C04.ps1 SHA256 28ea146e07ba03978580ebcbf2d9b9d1cc8eac896abf640cd3758afe42533eb0. Both embedded source bytes/hashes independently rechecked. Original SDK/private fixture source/binaries stay private; GitHub documentation/hashes only.
Reran existing SDK-independent Linux binaries a03-recheck-supply and a03-recheck-queue, exit 0: 48 synthetic combinations 3603680f exact, independent POSIX 128000f exact, stale nonce/full/prefix/abnormal terminal/invalid credit PASS. New C04 Windows fixture and PowerShell compilation/parsing/execution unperformed, no Windows toolchain here. Not actual C04 PASS.

## Invocation
Run privately delivered Run_ASIO_A03_C04.ps1 once in elevated PowerShell. Reuse A02 SDK and C03 paths, build only new FaultHost in separate C04 directory, temporarily register frozen C03 DLL (refuse collisions), run eight cases automatically, remove/check registration, native 7z archive/test/SHA256 of nested Evidence including failures. No manual player operation. Retry compression only if compression fails. Judge/correct after actual results; not A03 completion/independent approval request.
