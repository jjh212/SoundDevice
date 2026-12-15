# ASIO v1.1.0-rc.3 — Clock-debt recovery refinement only for 44.1kHz 29f
[Korean](A04_V11_RC3_44100_RECOVERY_DIRECTIVE_KO.md) · [rc.2 result](A04_V11_RC2_H32_RECOVERY_RESULT.md) · [rc.2 directive](A04_V11_RC2_H32_RECOVERY_DIRECTIVE.md) · [rc.1 result](A04_V11_RC1_MATRIX30_RESULT.md)

2026-12-15 KST · Independent verifier · Designer authorization: proceed with T/4 recovery only for 44.1kHz 29f. Baseline 90e0043afa7ea248459dd47833768c059eef4599. Accept and preserve rc.2 192kHz 128f P01 PASS. Combined success evidence with rc.1 30 cases: 31/32. 44.1kHz 29f normal-timeline recovery HOLD. Retain ASIO v1.0.0 Golden; A06-03–06 pending.

## 1. Evidence and objective
rc.2 actual H=S/PCM exact/normal terminal 2/2, 7085067f/90651 records/60.0191149s. Verifier compared submitted metrics CSV, field console and actual embedded NativeDriver.cpp/AdaptiveWake.h sources. Direct archive extraction/rehash and PCM recomparison unavailable due to access restrictions; inherit implementer original-evidence audit.
| Fs/H | rc.1→rc.2 P1 rate % | peak debt ms | final debt ms | rc.2 T/8 hits/repayments | Verdict |
|---|---|---|---|---|---|
|44100/29|99.688537→99.995143|104.4865→2.2923|93.2783→0.8201|6320/7739|HOLD|
|192000/128|99.935985→99.999883|57.1384→1.9283|18.8372→0|828/1026|PASS|

44.1kHz actual added debt 1343.8885→579.1783ms, repaid 578.3582ms, final 0.8201ms. 81.66% of repayments reached the T/8 cap. A cap hit does not guarantee spare recovery slack but supplies measured grounds to refine the ceiling. Preserve successful rc.2 wake compensation and test whether increasing the repayment ceiling only in this condition improves effective recovery and normal delivery.

## 2. Single-candidate implementation scope
- Start from actual rc.2 field sources/DLL SHA256 085a44e533b9472de4815a18906b22890957f70e41863f665620266bb8e1675b, copy to a separate directory. Preserve all Golden/rc.1/rc.2 files and evidence. Verify rc.2 NativeDriver.cpp SHA256 c19e0e26f261c1ea02c041deebbad25858a1a0bc5fe83d8a1c3951f5f4793f5e, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b.
- Only for actual negotiated (Fs,H)=(44100,29), change R3 repayment cap from floor(T/8) to floor(T/4). At QPC 10MHz, 821→1643ticks (82.1→164.3us); use actual QPF and existing integer arithmetic. Repayment=min(cap, actual remaining debt, base-safe). All other Fs/H retain T/8 and rc.2 logic, especially rc.2 lead and repayment at 192000/128. Select by actual rate/H, not same rate at other H.
- Preserve R3 actual overdue accrual, temporary safety extension excluded from debt, no duplicate repayment during overdue plan, ceil(T/2) minimum completion spacing, absolute rational nominal, selected and actual-completion guards. Preserve rc.2 adaptive cap policy, EWMA/learning exclusions/stop/fault cancellation/500us bounded tail path. No additional reservations/spin/global setting changes. Preserve S=H, PCM bytes/format/order, ownership, transport/ABI, getter/createBuffers and normal terminal. No forced zero debt, fabricated post-stop recovery, timeline manipulation or changed measurement verdict formulas.
- Align existing repayment diagnostics with actual per-target cap, replacing T/8 hit indication where appropriate and documenting meaning/units. Minimal aggregate diagnostics: actual cap, repayment amount, cap hits/repayment counts, actual spare slack beyond cap, overdue/extensions, added/repaid/final, wake/lead and P02–06. Preserve comparability. Reuse existing functional tests; self-check target/non-target branching, safety bounds and accounting. Protect 31 successful cases by actual diff, branching and functional tests, not new field repetitions. No parallel candidate.

## 3. One field run, one condition
| Fs | H=S | Format | Observation |
|---:|---:|---|---:|
|44100|29|PCM32LE stereo|30s|

Use existing rc.2 environment/measurement definitions and deterministic signal. One command for needed build/temporary registration/automatic 30s field observation/normal restoration/evidence packaging. No imposed load, manual timing, intermediate approval, 192kHz rerun, repeated 32-condition matrix, automatic extra candidate/retest. Apply existing safety/restoration rules.

## 4. Evaluation and submission
P01 existing absolute condition: PCM exact100%, zero modification/missing/duplicate/reorder/abnormal stop, actual H=S, normal timeline delivery/normal terminal. Recovery objective: normal delivery and final debt recovery. Record all existing P02–06 definitions and compare corresponding rc.1/rc.2 44.1kHz observations. No new numeric gates. Examine effective recovery/cap hits, P2 >2T, jitter, T02, CPU and transient debt. Actual field evidence determines normal recovery. Submit actual source diff/hash, candidate DLL/runner/tester SHA256, raw PCM/QPC/CSV/recovery metrics/restoration, native 7z -t7z -v400m Full/Review and SHA256, bilingual result and pinned independent review request. No private source/raw publication. On success request disposition of combined coverage and preservation of 31 earlier successes, not a single-DLL 32-case measured claim. No automatic Golden promotion. This document is verifier implementation authority, not product modification or completed testing.
