# ASIO v1.1.0-rc.4 — Supply stability and transient debt refinement for four problem cases
[Korean](A04_V11_RC4_SUPPLY_STABILITY_DIRECTIVE_KO.md) · [rc.3 result](A04_V11_RC3_44100_RECOVERY_RESULT.md) · [rc.2 result](A04_V11_RC2_H32_RECOVERY_RESULT.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-16 KST · Independent verifier · Designer authorization: prioritize supply stability; refine only four problem cases. Baseline a2d0636141240fba994384fa6b61e925e51225e2. Accept cumulative rc.1–rc.3 P01 success evidence 32/32 across different DLLs. Preserve rc.3 successful candidate and v1.0.0 Golden. New Golden promotion/shared-mode design/A06 integration await designer disposition after this review.

## 1. Objective and observed baseline
| Actual Fs/H=S | Baseline | P1/P2 >2T | Peak debt ms | P2 jitter P99 ms | T02 P99 ms | CPU % |
|---|---|---:|---:|---:|---:|---:|
|44100/29|rc.3|259/326|2.5381|.657496|.164346|.689996|
|48000/32|rc.1|61/64|40.7451|.396733|.044386|.296779|
|88200/59|rc.1|34/36|40.0616|.393800|.035600|.377432|
|384000/256|rc.1|118/128|49.4906|.409839|.046000|.328118|

All final debt0 and P01 PASS. Only these four cases may change. 44.1kHz exhibits >2T/short gaps (2510)/jitter/transfer latency/CPU cost and added debt929.0107ms; 48/88.2/384kHz exhibit large transient debt. P2 >2T totals 911 for 32f family, 15/1/0 for 64/128/256f families. The 48kHz v1.0.0 Golden peak debt2.1902ms is reference, not a new acceptance gate. Prioritize P03 supply stability, P02 prevention of debt generation, and associated P04–06 effects. P01 absolute. No change or field retest of the other 28 cases (including 192000/128).

## 2. Single candidate — preventive use of proven wake-compensation technology
Verify actual rc.3 field sources and DLL SHA256 e3f6f19f64abd44c6fc774952c4a5249b4cd664fbd55fc7261b974e6391c7362; copy to separate directory. NativeDriver.cpp e8fdd442fc52d8a1dfc627b4441d8aad6b0546f4ebee2e57c24af42a15f96b7b, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618. Preserve original sources/runners/binaries/evidence.

Actual existing code learns first timer-arm excess using EWMA (1/8), base cap=min(floor(T/2),500us), recovery cap=min(T,500us). rc.2 expands only actual 44100/29 or 192000/128 with D>0 and returns immediately to base at D=0. rc.3 adds T/4 recovery for 44100/29. Measured timer excess includes arm overhead and scheduling, not proof of causal mechanism.

- **44100/29:** for this exact negotiated pair only, permit expanded cap=min(T,500us) even at D=0 to test preventive use of existing debt-active compensation. Not forced fixed 500us lead: actual lead follows existing EWMA and activation/deactivation hysteresis. Preserve rc.3 D>0 path, T/4 repayment, actual safety floor and deadline. Normal initial/final reset.
- **48000/32, 88200/59, 384000/256:** apply rc.2-proven D>0 adaptive expanded cap only to these exact negotiated pairs. At D=0 restore base cap and clamp estimate/lead. Preserve T/8 repayment. At QPF10MHz base approximately333us→at most500us. All other 28 cases preserve existing policy (192000/128 retains rc.2 D>0 expansion). Actual rate,H, not family label.
- Preserve callback not before selected, existing ceil(T/2) and other existing safety floors, actual completion/ownership, rational nominal, overdue accrual vs temporary extension, T/8 and T/4 repayment, stop/fault, PCM/transport/ABI/negotiation/terminal. Do not modify R3Schedule.h or Rc3RepaymentPolicy.h. Existing cancellable tail path only; requested lead/tail at most500us, record actual elapsed time separately for OS preemption. No added spin/repeated reservation strategy/timer resolution/HPET/power/MMCSS changes or forced debt reset.
- Minimal aggregates: per-policy cap/actual lead, first arm clip and actual entry vs selected, D=0 vs D>0, overdue/extension/added/repaid/final, tail/CPU, P1/P2 gaps and P2 transfer latency. Preserve existing debt-active/expanded semantics or explicitly distinguish. No hot-path file logging. Existing functional tests plus exact four-target/28-nontarget branching (including 192k existing policy), reset/deadline/cap safety. Submit actual diff and source preservation. No parallel candidate or simultaneous unrelated algorithm.

## 3. One command — four cases
44100/29, 48000/32, 88200/59, 384000/256 in order, PCM32LE stereo 30s each, 120s pure observation, one candidate DLL. Existing environment/tester/signal/definitions. One command for build/temporary registration/four runs/restoration/packaging. Record safe performance failure and proceed, existing safety/restoration rules on unsafe failure. No imposed load/manual timing/intermediate approval/28-case field runs/automatic repetitions.

## 4. Disposition and submission
P01 PCM exact100%, normal timeline delivery, normal terminal/restoration and actual H=S. Preserve final debt recovery. No new numeric acceptance gates. 44.1kHz prioritize P1/P2 >2T, excess and short gaps, compare P02/P04–06. 48/88.2/384kHz prioritize lower peak debt with preserved/improved P03. Distinguish P1 callback-side and P2 delivery-side evidence; no causal OS claims from one observation. Per-case improvement/regression/unchanged disposition and adoption recommendation; no automatic adoption of inferior changes. Consider CPU/jitter/transfer costs jointly. Recommend retaining prior successful policy where no improvement; no automatic code changes/retests. No claim of 32 newly measured conditions on one DLL. Submit actual source diff/hash, field binary/tester/runner hashes, P01–06 CSV/raw evidence, functional tests/restoration, native 7z -t7z -v400m Full/Review SHA256, bilingual results and pinned review request. Do not publish private SDK/source/raw evidence. Directive registration is not product modification or completed testing.
