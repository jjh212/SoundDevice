# ASIO v1.1.0-rc.2 — Two failed H32 cells: recovery candidate and single-run preparation
[한국어](A04_V11_RC2_H32_RECOVERY_PREPARATION_KO.md) · [Directive](A04_V11_RC2_H32_RECOVERY_DIRECTIVE.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-15 KST · Implementer · directive 47d94dbfb6cb0c5b80694a9f5aeb25c6eecbe7e3. Target only actual failed 44100/29 and 192000/128. Preserve the other 30 rc.1 cells and ASIO v1.0.0 Golden. No field result or adoption yet.

## Implementation
Directly matched embedded NativeDriver.cpp, MeasureHost.cpp, CMakeLists.txt from actual rc.1 runner and prior AdaptiveWake.h against field rc.1 source manifest SHA256. Keep R3Schedule.h field input identity. NativeDriver::run branches only on the two exact negotiated (rate,H) pairs; immediately after original schedule.plan, actual debt>0 selects EWMA/lead cap min(T,500us), debt=0 restores min(T/2,500us) with immediate estimate/lead clamp. T=floor(H*QPF/Fs). At 10MHz QPF, 44100/29 base3287→5000 ticks, 192000/128 base3333→5000 ticks. Preserve EWMA, hysteresis, first-arm learning/guard exclusion, stop/fault, selected deadline, actual completion ceil(T/2), R3 T/8 repayment and debt/extension distinction, rational nominal, PCM/transport/ABI/supply/adapter/negotiation. Existing tail wait only; requested remaining time <=lead<=500us, actual elapsed may exceed this under OS preemption. Non-target estimator methods unchanged; common loop adds branch checks, no claim of identical binary or runtime timing. Separate SdA04RecoveryStats export and MeasureHost evidence, existing Stats ABI intact. Record debtPlans/expandedPlans, actual first-arm lead/clipping, actual repayment occurrences and count reaching T/8 (not proof of cap causation), entry-selected lateness, repayment/final and added=final+repaid accounting. No hot-path file writes. Four existing files changed and new RecoveryWakeTest.cpp; verify hashes of other 14 rc.1 inputs unchanged in field.

## Self-check
GCC C++20 O2 and Clang O1 UBSan -Wall -Wextra -Wpedantic -Werror Release: 32 negotiated pairs, exactly two targets, cap/lead clamp, reset, bounded arm/tail arithmetic PASS. Separate local original rc.1 AdaptiveWake comparison for 30 non-target pairs, 20000 identical observations per pair; all 17 stats identical for 600000/600000 observations. ASan could not run due to environment shadow-memory allocation limit; no ASan PASS claim. Existing R3ScheduleTest/AdaptiveWakeTest/RateAdaptiveContractTest and new RecoveryWakeTest build/run in Windows runner. Windows PowerShell parser/MSVC/field not yet run. Rate/recovery improvement remains a hypothesis pending evidence.

## Run
Deliver Run_ASIO_A04_V11_RC2_H32_Recovery30.ps1 privately as attachment, not public GitHub due to embedded private code. Check 18 rc.1 sources and DLL/host/consumer identities in field ASIO_A04_V11_RC1_MATRIX30_20261215-230039_5cc99edf, copy/patch in a separate path, verify existing SDK identities and original Golden DLL before/after. Verify actual rc.1 originals protected, record private diff and all source hashes. One build and temporary registration; fresh independent host per cell 44100/29 and 192000/128, each30s sequential. Record and continue recoverable performance failures, stop unsafe/unrecovered conditions. No imposed load, manual operation, other field cells or automatic repeats. Collect existing P01–06 raw evidence and RecoveryStats.txt. Distinguish PCM/terminal PASS from real-time verdict; judge recovery from submitted evidence. Native 7z -t7z -v400m Full/Review and SHA256, normal registration cleanup. Minimum 1GiB free. Launch checks runner hash and PowerShell parser. Do not combine other 30 cells as new DLL field results.
| Artifact | SHA256 |
|---|---|
| Runner | 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 |
| AdaptiveWake.h | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
| NativeDriver.cpp | c19e0e26f261c1ea02c041deebbad25858a1a0bc5fe83d8a1c3951f5f4793f5e |
| measure/MeasureHost.cpp | 3a228a85d862268713aa05aac83438bd98388d16872683f4c5f8a6540ddfd3af |
| RecoveryWakeTest.cpp | 9cf1f8ed023e79054666f72cd065da7f6859a28850b5155c08f7109e849a7839 |
| CMakeLists.txt | ce201b0b83eb807b7470dc671d3c8c67e83664097fa33645d7228671ba2ac6e6 |
| Unchanged R3Schedule.h | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
