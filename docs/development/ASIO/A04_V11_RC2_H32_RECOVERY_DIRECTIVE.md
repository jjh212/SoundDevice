# ASIO v1.1.0-rc.2 — H32 clock-recovery refinement for the two failed conditions
[Korean](A04_V11_RC2_H32_RECOVERY_DIRECTIVE_KO.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md) · [Original matrix directive](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE.md) · [Successful WASAPI R3 technique](A06_02_R3_H32_IMPLEMENTATION.md)

2026-12-15 KST · Independent verifier · Designer authorization: refine only 44.1/192kHz of the 32f family, preserve remaining logic, reference WASAPI exclusive success, proceed. Baseline 738c0cec9981da6329230922b9c0169c3ed81254. Hold overall rc.1 adoption and retain v1.0.0 Golden. A06-03–06 pending.

## 1. Prior achievement and failure scope
rc.1 actual negotiation and PCM exact/normal terminal 32/32, normal-timeline P01 30/32. Independently cross-checked 32-row metrics mapping and totals (165840749f, 675296 records, 960.2989353s) and 32 console exact/terminal rows. Compared embedded NativeDriver.cpp originals to verify getter/createBuffers-only changes and checked public CaptureCore/AsioSupply validHostFrames policy. Independent extraction and PCM recomparison of the original archives was unavailable in this review environment; inherit implementer audit records. No rerun of 30 successful conditions.

| Actual Fs/H=S | P1 rate % | Debt added ms | Repaid ms | Final ms | Peak ms | P1/P2 >2T | Wake clip/samples |
|---|---:|---:|---:|---:|---:|---|---|
|44100/29|99.688537|1343.8885|1250.6102|93.2783|104.4865|218/228|28133/45022|
|192000/128|99.935985|172.8522|154.0150|18.8372|57.1384|135/136|20745/44944|

Actual R3Schedule.h SHA256 a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b: repayment=min(T/8,D,base-safe), transient extension not added to D. AdaptiveWake.h 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e: EWMA alpha1/8, clipping/lead cap=min(T/2,500us), enable T/8 and disable T/16. NativeDriver::run plans after callback return, uses first-timer wake lead and bounded cancellable QPC tail wait without changing selected. Wake clipping 62.49% at 44.1k and 46.16% at 192k; clipping also occurs in passing cases. Failures are delivery delay and insufficient recovery, not a proven specific OS cause or proven T/8 cap bottleneck.

## 2. WASAPI successful-technique reference and single candidate
Directly checked WASAPI-EX R3 product 40c1af2506a141348081195d11a6f4a7741f7967, StreamEngine.cpp blob 4e299573b4d3d236e6e4fb155d8b762bf5cf73c1 lines764–819: separate actual overdue from temporary safety extension, T/8 repayment, separate actual safety floor/selected deadline, slack-aware lead. H32 P01 8/8 and final D=0. ASIO user-mode wake/tail differs from WASAPI ACX kernel refill/notify. Do not directly port early delivery/slot policy or T/8 lead ceiling.

Single rc.2 hypothesis: reduce additional delay from saturation of wake-estimation/compensation during outstanding debt to preserve opportunities for existing T/8 repayment. No T/4 repayment change in this candidate.
- Activate refinement only at actual negotiated (Fs,H)=(44100,29) or (192000,128). All other rate/H pairs, six other H32 cases and 24 larger-family cases execute rc.1 logic unchanged. Do not affect larger H at same rate.
- Preserve R3 debt addition/repayment, T/8 repayment cap, ceil(T/2) safety spacing, rational nominal, actual completion/ownership safety and callback no earlier than selected. No relaxed safety spacing, PCM/frame/timeline manipulation or forced final-debt reset.
- Based on existing R5.2 lead algorithm, implement a single debt-recovery policy that adaptively uses estimation/lead cap up to min(T,500us) rather than min(T/2,500us) only while actual D>0 in the target conditions. Preserve existing EWMA alpha, hysteresis thresholds, learning exclusions, stop/fault cancellation. Return to prior cap/policy at D=0 (consistent estimate/lead, no stale state). Bound actual lead by remaining time; never callback before selected. Keep actual bounded tail wait at or below 500us, no additional repetitive reservation, unbounded spinning or global timer change. Apply WASAPI safety/selected separation: ASIO timer wake itself is not callback, so wake may precede safety floor but callback must meet both selected and completion spacing. No alternative repayment caps/candidate competition.
- Use existing raw evidence and accounting to analyze actual late wake, overdue, extension, repayment slack and T/8 cap binding. Add only minimal aggregate diagnostics if needed (actual lead, clip, debt-active, repayment opportunity/cap binding, added/repaid/final, actual entry vs selected). No PCM-path change or excessive hot-path logging. Reuse existing metrics/tester. Distinguish hypothesis from actual effect.

## 3. Experiment
| Fs | H=S | Field observation |
|---:|---:|---:|
|44100|29|30s|
|192000|128|30s|

Preserve actual rc.1 source/candidate DLL SHA256 5924bc8d0798da2c4b401a058e05706230eff353dc58c01c29411d9deaf5efe3 and original evidence. Separate rc.2 directory, one candidate, one command for needed build/temporary registration/two automatic sequential observations/cleanup/packaging. PCM32LE stereo, prior environment/metric definitions, same candidate DLL, 60s pure observation. No imposed load, other rate/H field runs, candidate exploration, manual timing, intermediate approvals or automatic retests. Verify preservation of other 30 cases through actual source diff, branch selection and existing functional checks, not new field repetitions. Use existing restoration procedure for actual safety stop.

## 4. Verdict and submission
P01 absolute normal timeline, PCM exact100%, H=S, normal terminal. Record P02 actual rate/phase/debt recovery/final remainder and existing P03–06 definitions; compare corresponding rc.1 cases. Objective: restore normal delivery and recover final debt in both failed conditions. No new numeric P02–06 gates. If both PASS, request independent disposition together with preservation evidence for prior 30 successes; do not describe different DLL evidence as a single 32-condition field rerun. On failure preserve evidence and analyze, no automatic modification/retest.
Actual private source diff/hash, candidate DLL/runner/tester SHA256, two-condition raw/CSV/PCM/QPC/recovery/wake/restoration evidence, native 7z -t7z -v400m Full/Review and SHA256. Bilingual result and review request pinned GitHub link. Protect ASIO v1.0.0 Golden, rc.1 successful 30 and WASAPI/shared Golden. Promotion only after independent review and designer decision. This commit registers verifier documents, not product implementation or completed field testing.
