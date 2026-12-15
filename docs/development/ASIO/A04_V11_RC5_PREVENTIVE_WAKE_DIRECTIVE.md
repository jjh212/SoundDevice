# ASIO v1.1.0-rc.5 — Preventive wake refinement only for 48 and 88.2kHz
[Korean](A04_V11_RC5_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [rc.4 result](A04_V11_RC4_SUPPLY_STABILITY_RESULT.md) · [rc.3 result](A04_V11_RC3_44100_RECOVERY_RESULT.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-16 KST · Independent verifier · Designer authorization: refine only the two rc.4 unadopted conditions with preventive wake compensation. Baseline 39ce6aada26486efd527b287cef908a4c652bf31. Accept rc.4 P01 4/4 PASS. Approve rc.4 policies for 44100/29 and 384000/256; hold rc.4 policies for 48000/32 and 88200/59 and preserve the prior rc.1 successful policy. Cumulative P01 success 32/32 is evidence across different DLLs, not a single-DLL measured matrix. Preserve v1.0.0 Golden and all successful candidates/evidence. Golden designation awaits independent disposition and designer decision.

## 1. Objective and evidence
| Actual Fs/H=S | Metric | rc.1 successful reference | rc.4 unadopted |
|---|---|---:|---:|
|48000/32|P1/P2 >2T|61/64|124/127|
|48000/32|P2 >2T excess ms|10.704667|10.796367|
|48000/32|Peak debt ms|40.7451|1.8703|
|48000/32|Added/repaid ms|128.6465|75.5883|
|48000/32|P2 short gaps|63|125|
|48000/32|P2 jitter P99 ms|.396733|.394227|
|48000/32|T02 P99/max ms|.044386/2.6921|.038700/.9061|
|48000/32|CPU %|.296779|.440024|
|88200/59|P1/P2 >2T|34/36|90/96|
|88200/59|P2 >2T excess ms|3.216335|9.168926|
|88200/59|Peak debt ms|40.0616|1.6591|
|88200/59|Added/repaid ms|105.3090|83.6821|
|88200/59|P2 short gaps|43|196|
|88200/59|P2 jitter P99 ms|.393800|.400900|
|88200/59|T02 P99/max ms|.035600/.5378|.050300/.4220|
|88200/59|CPU %|.377432|.439908|

All prior observations P01 PASS and final D=0. rc.4 reduced peak debt by over 95% but regressed P03. At 44100/29, preventive policy improved P1/P2 >2T 259/326→142/243 and added debt929.0107→224.7570ms. Test whether transferring this successful wake-cap policy improves both debt prevention and delivery stability at the two targets. Since the 44.1k condition uses T/4 and differs in negotiated shape, transfer efficacy is a hypothesis. Approval of 44.1k/384k policies is not completed product integration.

## 2. Single candidate
- Verify actual rc.4 field sources and DLL SHA256 3305ab77de3de839fdbf52704088e068cc0029df85463c9a15bf2f2e20cb6ca1; copy to separate directory. NativeDriver.cpp 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22, Rc4WakePolicy.h 8a3c8bf80326890463147ba98f5e850942fca0554b539e53b950b251f5b3d945, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618. Preserve originals.
- Change Rc4WakePolicy::policy from debtOnly to preventive only for actual negotiated (48000,32) and (88200,59). Permit expanded cap=min(T,500us) both D=0 and D>0. Actual lead determined by existing EWMA 1/8 and hysteresis; no forced fixed500us lead. At QPF10MHz base3333/3344ticks→max5000ticks. Same wake-cap policy as successful 44.1k; retain T/8 repayment.
- Protect remaining 30 conditions: 44100/29 preventive+T/4 unchanged, 384000/256 debtOnly+T/8 unchanged, 192000/128 rc.2 debtOnly+T/8 unchanged, remaining 27 baseline unchanged. No extension to other H at same rate. Minimal selector/test and required tester-identification edits only. Reuse rc.4 diagnostics. Do not modify R3Schedule.h/AdaptiveWake.h/Rc3RepaymentPolicy.h or actual timer/callback path.
- Preserve callback not before selected, ceil(T/2) and existing safety floors, actual completion/ownership, rational nominal, overdue debt accrual vs temporary extension, S=H/PCM/format/order/transport/ABI/getter/createBuffers, stop/fault/terminal. Existing cancellable tail within500us and normal reset. No power/HPET/global timer resolution/MMCSS/additional spin changes. Record D=0/D>0 separate actual lead/clips/entry lateness/overdue/extensions/added/repaid/final/tail/CPU, P1/P2 gaps and T02. No additional hot-path file logging.
- Reuse functional tests and update policy checks: actual 2 changed/30 protected, full 8rate×1..4096 selector checks, prior target policy and non-target EWMA equivalence, cap/reset/deadline guards. No new field observation of protected cases. Source diff and functional checks prove policy preservation, not identical execution timing.

## 3. One command
48000/32 then 88200/59, PCM32LE stereo30s each, 60s pure observation, same candidate DLL. Existing rc.4 environment/signal/tester/verdict definitions. One command build/temporary registration/two sequential runs/restoration/packaging. Record safe performance failure and proceed; existing rules for unsafe or restoration failure. No imposed load/manual timing/intermediate approval/30 protected field runs/automatic repetitions/extra candidates.

## 4. Disposition and submission
Preserve P01 absolute requirement and final D=0 recovery. Prioritize P03 supply stability; assess P02 transient/added debt and all P04–06. No new numerical acceptance gates. Compare adoption against successful rc.1 policy, improvement trajectory against unadopted rc.4. Report P1/P2 >2T frequency/excess/max gaps/short gaps, jitter/transfer/CPU tradeoffs and per-case adopt/hold recommendations. Improvement over rc.4 alone does not justify automatic adoption if inferior to rc.1 supply stability. If not improved recommend preserving rc.1 baseline policy. No automatic source integration/edit/retest/Golden promotion. Submit actual diff/hash, field DLL/tester/runner hashes, raw data and P01–06 CSV, functional/restoration evidence, native 7z -t7z -v400m Full/Review SHA256, bilingual result and pinned review request. Do not publish private SDK/source/raw.
Verification basis: independent comparison of rc.4 embedded actual policy/NativeDriver changes, CSV and field console. Direct raw archive extraction/rehash unavailable due to access restrictions; inherit implementer raw audit. This directive is not product modification or completed testing.
