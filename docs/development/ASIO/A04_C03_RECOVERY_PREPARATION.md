# ASIO A04 — C03 minimum-safe deadline recovery optimization and test sequence
[한국어](A04_C03_RECOVERY_PREPARATION_KO.md)

2026-12-14 KST · Implementer · baseline decd2b7bdb85aa49a5df0bed2946913a6c186201. [C02 field result](A04_C02_R3_FIELD_RESULT.md), [A04 approval](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md). Designer instruction: compare H32/64/68 after algorithm optimization. No new C03 Windows results yet. Preserve C02/C05/A02/A03-C03 successful artifacts and WASAPI product. Keep 48k S68 and rate mapping, IPC v2, data schema v1, completion ownership, PCM reblocking, credit and drain unchanged.

## 1. Sequence
Select optimization candidate at H68 and freeze algorithm, then compare 48k H32/64/68, S68, each180s. Preserve H72 C01 evidence, not a new final comparison candidate. Subsequently verify remaining seven rates each180s, distinguishing representative H from S policy, and format/lifecycle/load. Actual hosts/apps A05, cross ownership A06 unchanged. C03 comparison H68 only; reuse C01/C02 evidence. P01 sole performance gate, no separate numeric P02–06 gates. No final adoption or stage approval before results.

## 2. Direct evidence reanalysis and hypothesis
Joined actual C01/C02 P1/P2.csv by frame index at H=S68. C01 max P2 gap8.435ms corresponds to P1 gap1.996ms, preceding/current P2-P1 latency .0100/6.4490ms. C02 max P2 gap6.5203ms corresponds to P1 gap1.5318ms, preceding/current P2-P1 .4419/5.4304ms. P2-only >2T15→8. Worst gap not attributable solely to P1 scheduler; this does not isolate worker/consumer/OS cause. C02 four P1 >2T gaps3.0489/2.8688/2.8999/3.0721ms, same P2 boundaries3.0265/2.8797/2.8989/3.1001ms. C02 peak debt3.3046ms/end0, overdue211, guard18509. P1 <T/2 zero, P2 tail improvement, P1/P2 p99 and CPU regressions. Defer unisolated P2 thread changes. Hypothesis: C02 overdue rebase now+T can add unnecessary debt beyond the actual minimum spacing; retain safety and remove surplus full-period wait to reduce recovery burden and phase deviation. Not a guarantee of P2-only or p99 improvement.

## 3. EXP-ASIO-A04-C03 change
Only overdue branch of C02 R3Schedule.h plan changes now+period→max(completion+floor,now+1). When base=nominal+existing debt<=now, add target-base only. Preserve ordinary branch, temporary guard extension not added to debt, max T/8 repayment, rational nominal cadence, early wake rewait, overflow and stop/ownership/transport faults. NativeDriver uses completion=now same QPC anchor; at H68/QPF10MHz existing rebase addition14166 ticks→7084 ticks, difference7082 ticks (.7082ms). Safety spacing unchanged; no early callback, skips, duplicates or invented silence. Theoretical selected deadline difference, not measured delay reduction. Other four C02 files including NativeDriver.cpp byte identical; change only product header and unit test. Timer API/priority/power/resolution unchanged, no R5.2/periodic change.

## 4. Self-check
Actual GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror and Clang C++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined build/run exit0. Nominal, minimum-safe overdue rebase, T/8 recovery, guard, early wake, overflow, completion<now edge and eight rates×five H 40 virtual180s schedules PASS. Separate C02/C03 same synthetic input comparison: 48k/H68/QPF10MHz,127058 reservations, every8191st 42500 tick(4.25ms) virtual wake delay, otherwise zero, completion=actual+10 ticks. C02 peak debt42510 ticks/repaid637640/end0/max phase42510; C03 peak35428/repaid531410/end0/max phase42500, both overdue15/extensions0. Debt reduction under identical synthetic input, not proof of actual scheduler/OS or p99 improvement. Existing supply/queue binaries rerun exit0: 48 rate/H 3603680f/28829440B exact, independent POSIX128000f/1024000B exact, stale nonce/full/prefix/abnormal/invalid credit. No actual Windows build/PowerShell parser here (toolchain unavailable).

## 5. Invocation
Private Run_ASIO_A04_C03.ps1 once elevated. Verify C02 six sources/three artifacts, C01/C05 and SDK identities; six embedded files byte/hash verified. Build separate candidate DLL and R3ScheduleTest only; reuse actual C02 MeasureHost.exe DD451711A7C0D7F7A7DE68CB627037B63843AB7F65072F3697E3C1E61FBE6E97 and C01 MeasureConsumer.exe 0A59B0ABCFD61B935F35751CCBDD4C95259D7FD8A015815BA77D29B872C0C55B unchanged to reduce instrumentation confounding. H68/S68/48k stereo PCM32LE180s, existing instrumentation/signal/load conditions, same P01–06/R3Stats, native 7z -v64m and volume hashes, preserve failures, temporary registry cleanup. Single trial/uncontrolled background limitations remain. Preserve C02/C05 if improvement fails and decide after analyzing results. SDK integration source/binaries/raw PCM private. Candidate identity:
| File | SHA256 |
|---|---|
| R3Schedule.h (changed) | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
| R3ScheduleTest.cpp (changed) | 0679f96a236ef8d42fc13c595b52992b0066b4cb16a603382f12d5819af606e8 |
| NativeDriver.cpp (unchanged C02) | b5bb81ce26435821439d92d9e57ddd4ac229009cf50c4edcc2c2b6797f87bfa2 |
| MeasureHost.cpp (unchanged C02) | ea1beabe9888a0013de75e85147d238e03e7d56b5265cdad93dedf97c6e72b09 |
| Measure.h (unchanged C02) | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| CMakeLists.txt (unchanged C02) | d509fc7b1174a551de48f7a8d40e8d607c08558d7f815912e894cd3161b0d349 |
| Run_ASIO_A04_C03.ps1 | b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70 |
