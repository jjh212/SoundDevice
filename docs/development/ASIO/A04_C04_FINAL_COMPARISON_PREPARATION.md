# ASIO A04 — C04 frozen C03 algorithm H32/64/68 final comparison preparation
[한국어](A04_C04_FINAL_COMPARISON_PREPARATION_KO.md)

2026-12-14 KST · Implementer · baseline f73fa221a2738cc4ca60e97ec2fcb7e8c36d3d24 · [C03 result and freeze](A04_C03_RECOVERY_FIELD_RESULT.md) · [A04 approval](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md). Designer decision: compare 32/64/68 after optimization. No product change, build or new field measurement in this preparation.

## EXP-ASIO-A04-C04
48kHz stereo PCM32LE, same C03 DLL, existing C02 host and C01 consumer, same token/instrumentation, no imposed external load, uncontrolled actual background. H32/64/68 in order each180s (540s total), S68 fixed. Preserve C03 minimum-safe deadline/T/8 repayment, PCM/ownership/IPC v2/data schema v1/68f rate mapping. Test whether prior C01 H32 interruption (5.54s, missing36f) is resolved and compare H64/H68 supply stability, reblocking, latency and resources. H32 success not guaranteed. Exclude new H72; preserve C01 evidence. Retain prior C03 H68 result; include H68 in designer-requested equal-condition three-candidate comparison.

P01: actual H/S/format negotiation, exact all generated/acquired/independently consumed frames, normal 180s/terminal/stop/dispose, zero modification/missing/duplicate/reorder/abnormal interruption. P02–06 same C01–C03 definitions and analysis code: clock/phase/recovery, separate H/S >2T, jitter/bursts, actual P0/P1/P2 QPC latency, CPU/memory including instrumentation, R3Stats. P01 sole performance gate; among passing candidates prioritize stability and assess latency/resources. Preserve P1/P2 causal separation and single-trial limitations. Selected H is representative host candidate, not S policy change or forced app configuration. Remaining seven rates/format/lifecycle/load, A05/A06, access/licensing OPEN.

## Runner
Private Run_ASIO_A04_C04.ps1 once elevated. Verify actual frozen C03 DLL, C02 host, C01 consumer SHA256; six C03 and five measurement source identities. Directly rehashed retained six C03 sources and prior runner against actual field records, matching. Reuse C03 registration/trial/evidence flow, no rebuild or SDK reinstallation/recheck. Default three previous run directories, override possible. Fresh host/independent consumer per candidate, 15s progress, retain failure evidence before next candidate. On runner exception with owned host still running, stop only that process (existing Job owns consumer), avoid overlap. Reject registration collision, clean temporary registration, record OS/power/CPU/memory, native 7z -v64m/test/SHA256; preserve originals if compression fails. No system changes, one-use lock or manual timing. Python static checks (three candidates/180s, no build, split archive); actual PowerShell parser/Windows execution unverified. Fixed binary hashes based on previous execution records, to be rehashed locally. No actual comparison result or final product adoption yet. SDK/restricted sources/binaries/raw PCM private.

## Fixed identities
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C04.ps1 | 0ace46a9573944f6d398dbbb86f00fdfa1fc8543bc3b77ef245d008c1adbda64 |
| Frozen C03 SoundDeviceAsio.dll | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |
| Reused C02 MeasureHost.exe | dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97 |
| Reused C01 MeasureConsumer.exe | 0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b |
