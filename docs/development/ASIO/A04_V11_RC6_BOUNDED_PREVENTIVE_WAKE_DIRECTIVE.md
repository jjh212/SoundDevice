# ASIO v1.1.0-rc.6 — 400us bounded preventive wake refinement for 48 and 88.2kHz
[Korean](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [rc.5 result](A04_V11_RC5_PREVENTIVE_WAKE_RESULT.md) · [rc.4 result](A04_V11_RC4_SUPPLY_STABILITY_RESULT.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-16 KST · Independent verifier · Designer authorization: adjust preventive wake cap to 400us only for 48kHz/32f and 88.2kHz/59f. Baseline 3a8e17ded0b78925e40ee4645b8a7e4aa877c297. Accept rc.5 P01 2/2 PASS, hold both policies and preserve rc.1 successful policies. Preserve approved rc.4 44100/29 and 384000/256 and rc.2 192000/128. No changes or new field tests of the other 30 cases. Preserve v1.0.0 Golden and rc.1–5 candidates/evidence. Cumulative 32/32 success evidence spans multiple DLLs, not a single-DLL measured matrix.

## 1. Objective and evidence
| Metric | 48000/32 rc.1→rc.4→rc.5 | 88200/59 rc.1→rc.4→rc.5 |
|---|---|---|
| P1/P2 >2T |61/64→124/127→128/294|34/36→90/96→38/45|
| P2 >2T excess ms |10.704667→10.796367→34.154800|3.216335→9.168926→3.296818|
| P2 short gaps |63→125→2664|43→196→919|
| Peak debt ms |40.7451→1.8703→1.2137|40.0616→1.6591→.6432|
| Added/repaid ms |128.6465→75.5883→220.5421|105.3090→83.6821→21.4750|
| P2 jitter P99 ms |.396733→.394227→.666567|.393800→.400900→.405668|
| T02 P99 ms |.044386→.038700→.363593|.035600→.050300→.049050|
| CPU % |.296779→.440024→.765498|.377432→.439908→.601508|

All P01 PASS and final debt0. At rc.5 preventive500us, 48k exhibits larger P2 than P1 gap regression; 88.2k approaches rc.1 P03 but short gaps/CPU increase. Test whether a 400us ceiling between prior approximately333us and500us improves the balance of supply stability and debt prevention. This is a new compromise hypothesis, not a confirmed cause or guaranteed success. Prioritize P03, preserve absolute P01 and evaluate P02/P04–06.

## 2. Single candidate scope
- Verify actual rc.5 field source and DLL SHA256 8019932e2b8187f41115787cf77b6b3890b24c1c0b8f04244621785ee93ff9af, copy separately. Runner 1ea8f0833bd86c1a215814c60ba063f46dfd5d4438c3a9a49b60d19599e38c7d, Rc4WakePolicy.h 2598c9097820e365d1a3907a422020816866617c202ecff0f0568f935bea3f09, NativeDriver.cpp 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618. Preserve originals.
- Only actual negotiated (Fs,H)=(48000,32) or (88200,59), change D=0/D>0 preventive cap to min(T,floor(QPF/2500)) ticks (400us). At QPF10MHz,4000ticks. Preserve initial base cap; permit400us once policy applied. Actual lead remains determined by existing EWMA(1/8), clipping and hysteresis, not a fixed lead. Apply ceiling to estimator input clipping and actual lead, preserve immediate estimate/lead clamp and normal reset. Diagnostic expandedCap must match actual ceiling.
- Preserve remaining 30 policies: 44100/29 preventive500us+T/4, 384000/256 debtOnly500us+T/8, 192000/128 debtOnly500us+T/8, other27 baseline. Exact rate,H selector. Only minimum necessary policy/cap parameter changes in shared code; verify existing default500us behavior and non-target observation equivalence.
- R3Schedule.h/Rc3RepaymentPolicy.h unchanged. Preserve T/8 repayment for targets, ceil(T/2) minimum safety floor, selected deadline, actual completion/ownership, rational nominal, overdue accrual vs temporary extension, existing timer arm/first observation/guard exclusions/cancellable tail/stop/fault. Target requested lead/tail at most400us; other ceilings unchanged. Record actual elapsed OS preemption separately. Preserve S=H/PCM/format/order/transport/ABI/negotiation/terminal. No added spin/reservation strategy/MMCSS/global timer resolution/HPET/power changes.
- Reuse rc.5 diagnostics and measurement definitions: D=0/D>0 actual cap/lead/clip/entry lateness, overdue/extensions/added/repaid/final, tail/CPU, P1/P2 gaps and transfer boundary. No new hot-path file logging. Existing functional checks plus exact 2 changed/30 protected, 8rate×1..4096 selector, cap/clamp/reset, deadline/safety checks. Actual source diff and functional equivalence for non-targets, not identical timing claims.

## 3. One command
48000/32 then88200/59, PCM32LE stereo30s each,60s pure observation, same candidate DLL. Existing environment/signal/tester/verdict definitions. One command build/temporary registration/two sequential runs/restoration/packaging. Record safe performance failures and proceed, existing unsafe/restoration failure rules. No imposed load/manual timing/intermediate approval/30 protected field tests/automatic extra candidate or retest.

## 4. Disposition and submission
Preserve P01 exact PCM, normal timeline delivery, normal terminal/restoration and final debt0. Prioritize P03, compare rc.1 successful reference and rc.4/5 trajectory, record all P02–06. Report P1/P2 >2T counts/excess, short/max gaps and jitter/transfer/CPU tradeoffs. No new numerical acceptance gates. Improvement over rc.4/5 alone does not justify inferior policy against rc.1. Per-case adopt/hold recommendation; preserve rc.1 successful policy if not improved. No automatic integration/edit/retest/Golden promotion. Submit actual diff/hash, field DLL/tester/runner hashes, P01–06 CSV/raw evidence, functional/restoration evidence, native 7z -t7z -v400m Full/Review SHA256, bilingual results and pinned review request. No private SDK/source/raw publication.
Verifier compared actual rc.5 embedded selector change, CSV and field console. Direct archive extraction/rehash unavailable due to access restrictions; inherit implementer raw audit. Directive registration is not product modification or completed testing.
