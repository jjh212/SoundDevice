# DSDPCM Sound Device — STEP05–07 final execution plan and 384kHz PCM support independent review request
[Korean (authoritative)](FINAL_05_07_FORMAT_EXTENSION_REVIEW_REQUEST_KO.md)

2026-12-11 KST. Review [R2 execution plan](https://github.com/jjh212/SoundDevice/blob/d6e52be71100387c12c2c5408bfed1dc08803e52/docs/development/STEP05/FINAL_05_07_EXECUTION_PLAN_R2.md), [60/180/180 designer directive](FINAL_05_07_60_180_180_DIRECTIVE.md), [F-01–05 review](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md), [consumer contract](../STEP03/CONTRACT.md), [four-mode FIX](MODE_FRAME_SELECTION_FIX.md). Review request, not field authorization or product PASS.

## 1. Objective and roles
Designer confirms that measurement and adoption criteria are already known: test and select using them. Reuse proven techniques, instruments, boundaries and evidence. Absolute PCM integrity/continuity; real-time rate, measured T01/T12/T02, jitter P50/P95/P99/max, phase P-P, drift/ppm, >2T and resources under existing definitions. Preserve 48k 52/72/480/4800 and1ms declaration FIX. No wholesale frame search, new instruments, unsupported algorithm search or blanket long-duration matrix. Investigate and minimally improve failing conditions.
Designer-approved roles: implementer implements/tests and submits results/raw evidence/source identity to verifier; verifier independently checks, compares, recommends and briefs designer; designer decides final adoption and end of optimization. Verifier does not unilaterally select or change design. Evidence PASS/FAIL/HOLD is separate from designer adoption; no unverified PASS. Existing delegated schedule progression authority remains, but designer decides this experiment's adoption/end of optimization. Preserve approved criteria/scope; avoid unnecessary intermediate designer involvement.

## 2. Expanded support
Designer requests 16/24/32bit ×44.1/48/88.2/96/176.4/192/352.8/384kHz (24 basic stereo combinations). Revise R2's18 priority combinations and192kHz ceiling. Review proposal including 24bit representations and shared Float32:8 rates×5 native representations=40 combinations; assess with actual consumer requirements and OS/ACX negotiation.
|Representation|Container/valid bits|Stereo block align B|
|---|---:|---:|
|PCM16 integer|16/16|4|
|PCM24 packed|24/24|6|
|PCM24-in-32|32/24|8|
|PCM32 integer|32/32|8|
|IEEE float32|32/32|8|
RenderCircuit.cpp currently registers only44.1/48 PCM16 stereo raw formats. Distinguish registration, actual opening and PCM comparison. Preserve native bytes/channel order/valid bits/padding/float bit patterns; no conversion/SRC. No guarantee of384kHz or shared Float32 negotiation before measurement. Distinguish unsupported/unverified/failed.

## 3. Time-based mapping and efficient tests
Ftarget=floor(F48*Fs/48000+0.5). Do not change frame target merely for bit depth/container/encoding/channels; payload uses actual blockAlign. Distinguish nominal period, negotiation and measured performance. Record target mismatch/deviation as HOLD, no silent fallback; assess only needed adjustments under existing objectives for designer decision.
|Rate Hz|Ultra|Low Latency|Media|HQ|
|---:|---:|---:|---:|---:|
|44100|48|66|441|4410|
|48000|52|72|480|4800|
|88200|96|132|882|8820|
|96000|104|144|960|9600|
|176400|191|265|1764|17640|
|192000|208|288|1920|19200|
|352800|382|529|3528|35280|
|384000|416|576|3840|38400|
Combine actual negotiation/normal supply of32 rate×mode targets with40 representation integrity tests. Proposal: distribute five representations across four modes at each rate; reuse A's four48k PCM16 modes.39 additional B trials can cover both axes (pre-execution combinatorial design). Prioritize R5.2 low-frame applicability, max rate/throughput/cap, packed24/float/24-in32 boundaries. No claim of direct testing all160 cross combinations; document common-path evidence and tested/untested combinations. Extra cross trials only for actual assurance needs or isolation hypotheses.3s tests screen negotiation/integrity/short continuity, not long-term clock/jitter approval. Retain long A trials; optimize only formats with actual performance issues.

## 4. Capacity contract
384kHz/32bit stereo/HQ100ms:38400 frames×8=307200B payload,96B header, exact RECEIVE307296B, seven credits2151072B, eight credits2458368B(~2.344MiB). Assuming4KiB pages:75 pages/packet, two packets614400B excluding overhead. Theoretical; verify actual packet/MDL/offset/overflow/credit/retained. Recalculate R2 cap153600B. Preserve ABI v1 layout and consumer contract; caps/exact RECEIVE consistency, explicit reject/FAULT above cap, RT copy1/no RT allocation/I/O/wait. Compare preallocated Space and fixed cap resource cost; session-specific cap changes need GET_CAPS/ARM sequence and ABI semantic review/approval. No unilateral contract changes.

## 5. Final tests and cost
Stage1 unloaded4×60s and all F-01–05 in iterative optimization; freeze after designer adoption. Stage2 YouTube+browsing, Stage3 actual foobar2000+oxmuseEngine DSD512 separate output+browsing, each4×180s plus full required load-specific checks. No rebuild in2/3; return to1 for mandatory fixes. Do not interrupt A continuous trials to substitute B/C.
For proposed40 representations, B39×3=117s signal, leaving63s in180s supplementary cap for transitions/instrumentation/lifecycle. Applying R2's17×6s+78s unchanged to39 trials gives312s;180s feasibility unproven. Recalculate actual batch/transition/C integration and valid evidence reuse. If over180s necessary, report rationale/alternatives for designer decision. No omitted mandatory PASS; safe recovery first. Retain all F-01–05, prior defects, real EOS, independent raw reproduction, performance criteria and load evidence.

## 6. Independent review requested
(a) full R2 plan and expanded format/32 mapping/40 representation matrix; (b) existing measured criteria and mode-specific adoption criteria, R2 proposed limits/regression judgment; (c) capacity/Space/ABI/low-frame applicability; (d)180s feasibility and full F-01–05 coverage; (e) actual EOS/lifecycle/prior defects/independent raw evidence/load evidence; (f) role adherence.
Verifier briefs designer with results/residuals/adoption recommendation for designer decision. Completed source/plan/runner review and approval required before field execution. Format expansion/source/build/measurements incomplete. STEP08 actual app shared/exclusive compatibility and DSP/physical DAC scope unchanged. No product source changes.
