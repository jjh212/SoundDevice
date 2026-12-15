# ASIO v1.1.0-rc.3 — 44.1kHz 29f only: T/4 repayment candidate and run preparation
[한국어](A04_V11_RC3_44100_RECOVERY_PREPARATION_KO.md) · [Directive](A04_V11_RC3_44100_RECOVERY_DIRECTIVE.md) · [rc.2 result](A04_V11_RC2_H32_RECOVERY_RESULT.md)

2026-12-15 KST · Implementer · directive 46ea9246b843401eb07fe4981054535b26e4845c. Only 44100/29. Preserve 31 successful cells and Golden. Windows build and field run not performed.

## Implementation and limitation
Matched rc.2 runner SHA256 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 and local NativeDriver/AdaptiveWake/MeasureHost/CMakeLists against field manifest. New quarterTarget(rate,H) matches precisely 44100/29, cap=floor(T/4) for target and floor(T/8) otherwise. The actual original R3 header is only on the field machine and its text was not available locally. In a separate directory, verify original SHA256, then transform only if a unique plan and three-operand min repayment expression anchored by T/8, debt and safe slack are recognized. Preserve original expression for all non-targets; target min(T/4,debt,slack) at the same repayment location. Preserve overdue/extension/selected/safety floor/timebase/PCM contracts. If expected source shape differs, preserve original as private evidence and stop before build or registration. Actual patched header hash/diff generated in field, not yet verified. 192k/128 retains rc.2 adaptive policy and T/8; AdaptiveWake.h is byte-identical. Preserve existing Stats layouts; new private SdA04Rc3RepaymentStats and RepaymentStats.txt report applied cap, available repayment above cap and actual repayment above old T/8. Existing repaymentAtCap denotes actual applied-cap hits. Other measurement equations and verdict logic unchanged. Common branch cost changes; no binary/runtime equivalence claim for non-targets.

## Local checks
GCC C++20 O2, Clang C++20 UBSan, -Wall -Wextra -Wpedantic -Werror: helper 32 negotiated pairs, exactly one target, 49 debt/slack cases PASS. Existing RecoveryWakeTest 32 pairs GCC PASS. All five embedded sources rehashed. Actual schedule test (32 pairs, default vs explicit T/8, overdue, safety, T/4 repayment and accounting) builds/runs on Windows alongside existing R3ScheduleTest, RateAdaptiveContractTest, AdaptiveWakeTest and RecoveryWakeTest. No local actual R3 test or PowerShell parser pass claimed. Field transformation may fail if source shape differs.

## Single run
Deliver Run_ASIO_A04_V11_RC3_44100_Recovery30.ps1 privately as attachment, not GitHub due to embedded private code. Field rc.2 directory ASIO_A04_V11_RC2_H32_RECOVERY30_20261215-234347_1ddb32e5; verify 19 sources, rc.2 DLL/host/consumer and SDK identity, copy to separate path. Verify rc.1 and Golden DLL before/after. One candidate build/temporary registration, one 44100/29 PCM32LE stereo 30s observation, existing raw evidence and R3/Recovery/Wake/Repayment diagnostics, cleanup, native 7z -t7z -v400m Full/Review SHA256. Planned four modified existing files (R3Schedule.h/NativeDriver.cpp/MeasureHost.cpp/CMakeLists.txt), two new files; other 15 inputs verified unchanged. Private source/diff not published. No imposed load, other field cells or automatic retest. Distinguish PCM/terminal from real-time P01; final verdict after evidence.
| Artifact | SHA256 |
|---|---|
| Runner | 210f192f9a404dc8677abe63859feb458c21dd84e487de1077be191c77e24491 |
| NativeDriver.cpp | e8fdd442fc52d8a1dfc627b4441d8aad6b0546f4ebee2e57c24af42a15f96b7b |
| measure/MeasureHost.cpp | a20f97350a14024d588201000195af83cfa00e6e4bb949756fa207323e77e0a9 |
| CMakeLists.txt | 8c5256068d52ca9ea60ba40739f012b2af6e4f5b22b222f0b672985138984d2f |
| Rc3RepaymentPolicy.h | c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 |
| Rc3RepaymentTest.cpp | 93bb613a11445c6fe364b864b69bfb13f661f1ab66485f9da731e80ff110f368 |
| Unchanged AdaptiveWake.h | 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106 |
| Original R3Schedule.h (field input) | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
