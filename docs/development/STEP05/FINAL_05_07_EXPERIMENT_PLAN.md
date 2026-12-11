# DSDPCM Sound Device — STEP05–07 final integration and real-load experiment plan (review request)
[한국어](FINAL_05_07_EXPERIMENT_PLAN_KO.md)

2026-12-11 KST. Implementer record of designer's confirmed workflow, submitted for independent verifier review and decision. Not a completion report; no automatic relaxation of existing acceptance criteria.

## 1. Objective
Select successful optimization techniques according to each mode's objective, integrate into one driver artifact, and verify exactness, latency, relative supply clock, jitter, phase and stability. Stage 1 is iterative integrated optimization, NOT merely an unloaded control. After quality is established, verify ordinary real-use and high-compute real-use loads sequentially on the same frozen build. SoundDevice is responsible for digital PCM acquisition/delivery, not physical DAC clock/analog noise or engine DSP implementation.

## 2. Handoff and fixed design
- jjh212/SoundDevice, codex/e02-product-development, intake HEAD 0f6063174188340223e1596cbd412ed122b5b89b.
- Preserve [integrated directive](INTEGRATED_05_07.md), [constitution](../../../AGENTS.md), [overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [STEP05](DIRECTIVE.md), [STEP06](../STEP06/DIRECTIVE.md), [STEP07](../STEP07/DIRECTIVE.md), [consumer contract](../STEP03/CONTRACT.md).
- [1ms FIX](MINIMUM_PERIOD_CONTRACT_FIX.md), [four-mode FIX R2](MODE_FRAME_SELECTION_FIX.md). 10000 HNS declaration is distinct from reported Windows periods and actual negotiation.
- Preserve R5.2 successful source 7b933bdb447f37055ef82d9d49b01ed0c0976ecb, HQ04 source 8d6f91a1c6815b6471c8703247e6ca892c1bafe7, [results](HQ04_RATIONAL_FRAMES_RESULT.md), [HQ01 comparison](HQ01_FRAME_SCREEN_RESULT.md), [HQ03 comparison](HQ03_CONTRACT_SWEEP_RESULT.md).
- Work-in-progress branch codex/e02-unified-four-mode-load HEAD 4fade9e35b0dc4336e7ca99f02f0adce6136a648 only adds 52/72 explicit180s tester admission on HQ04 baseline. NOT completed integration or build approval. No unfinished runner registered/distributed. Product-branch code unchanged.

|Mode|Frames @48kHz|Nominal ms|Objective|Engine upsampling/EQ/filter/soundfield|
|---|---:|---:|---|---|
|Ultra|52|1.083333|Exactness absolute; extreme low latency and continuity|OFF/OFF/OFF/OFF|
|Low Latency|72|1.500000|Exactness absolute; low latency/stability balance|OFF/OFF/OFF/ON|
|Media|480|10.000000|Exactness absolute; latency/quality balance|OFF/ON/ON/ON|
|High Quality|4800|100.000000|Exactness absolute; prioritize digital clock/phase/jitter|ON/ON/ON/ON|

Frames/declaration are design FIX, not to be reopened without designer decision. Engine settings describe integration profiles; synthetic PCM delivery tests do not prove every engine setting combination.

## 3. Stage 1 — integration and iterative optimization (1-1, 1-2, 1-3 …)
1-1: compare sources, measured evidence, applicability and side effects of prior successful techniques by mode; produce selection matrix. Full product tree comparison found R5.2 to HQ04 changes only PcmDelivery.cpp and PcmStep04Test.cpp; StreamEngine.cpp/.h and Device.cpp identical. Product branch vs HQ04 differs in PcmDelivery.cpp/.h, StreamEngine.cpp/.h and PcmStep04Test.cpp. No blind overwrite; audit normal product path and contract regressions. Candidate techniques:
- Ultra: R5.2 low-frame scoped wake estimator cap4000 HNS, guard7500 HNS, debt repayment T/8 and existing boundary treatment. Verify lowFrameCandidate scope in StreamEngine.cpp; do not indiscriminately apply to other modes.
- Low Latency: preserve successful general-frame clock/spacing/debt/catch-up path for72. Distinguish HQ01 10s comparison and prior long-duration evidence.
- Media/High Quality: HQ04 successful general-frame path, existing exact PCM delivery, 19200B research capacity and diagnostic admission. Do not infer final all-format capacity. Research conditions 7 actual/8 max credits, retained154368B at96B record; retain ABI and review public contract/resource impact of cap expansion.
- Common: reuse existing engine/clock/RT copy and instruments. No artificial worker load, priority, OS power/security changes, gratuitous new algorithms/instruments, or unsubstantiated merging.

Build one fresh integrated driver and one existing tester, sign one package; same build for52→72→480→4800 each180s,720s total. Normal baseline environment without intentional browsing or external music/YouTube/DSD playback; uncontrolled OS background activity documented. In 1-2 onward, where evidence identifies improvement opportunity, record cause, mode, change scope, improvement/preservation metrics and experiment cost first, then minimally change unified source and rebuild. Each iteration verifies all four modes180s each (12min). Preserve failures and raw evidence; no blind repeat or unproven technique adoption. Reject/revert regressions or changes without benefit. No predetermined iteration cap; terminate based on evidence of remaining benefit and scope, not endless optimization. Freeze final integrated build/evidence before Stage2. Verifier decides acceptance and any performance-target conflict; only necessary designer decisions escalated.

## 4. Stages 2 and 3 — frozen build real-load verification
|Stage|Environment|Frame order|Duration|Entry|
|---|---|---|---|---|
|1-n|Integrated optimization, normal baseline|52/72/480/4800|180s each,12min/iteration|Technique selection/integration|
|2|YouTube playback + web browsing|52/72/480/4800|180s each,12min|Stage1 final pass and freeze|
|3|foobar2000 + oxmuseEngine actual DSD512 playback + web browsing|52/72/480/4800|180s each,12min|Stage2 pass|

Minimum signal time36min, each extra Stage1 iteration adds12min; excludes build/sign/install/transition/analysis. No rebuild in Stages2/3. A source change necessitates returning to Stage1 and re-establishing earlier pass evidence for changed artifact. Sequential entry only after prior stage pass; field self-check does not equal independent approval.

YouTube same video/resolution, separate physical output (e.g. Acer X34 P, actual identity recorded); DSD512 actual separate physical D2R output, same track/engine preset/output for all candidates. Record reasonably consistent page navigation/scroll/tab pattern and timing, variability and background activity limitations. Synthetic input to Sound-Device while external audio on separate output is not a test of app capture/shared-mode/end-to-end listening. Preserve actual playback/output state, concurrent interval, interruptions, separate device identity and operator start/end confirmation. Process presence or mere attestation alone is not automatic proof of actual DSD512 output. Uncertain/interrupted load is HOLD/FAIL as appropriate, no next stage until resolved.

## 5. Common measurement and gates
48k PCM16 stereo exclusive/event,1ms declaration, same synthetic tokens/7 credits NORMAL worker0; exact negotiated frame count and GetDevicePeriod default/min. Existing P0/P1/P2 instruments, P1 ETL/P2 PCM/QPC/CSV/logs/resources.
- Absolute gate: 100% PCM/metadata/sequence comparison; zero altered/missing/extra/duplicate/reversed samples, unexpected faults/timeouts/digital discontinuities; zero gaps >2T; normal terminal, accepted=published, pending/inflight0, ETW loss/malformed0. Missing evidence HOLD, not PASS. Stop safely and recover on first mandatory failure.
- T01/T12/T02 P50/P99/max same measured boundaries; jitter P50/P95/P99/max, phase time series/P-P, clock effective Hz/drift/ppm, >2T, zero digital residual, actual CPU time/memory and available kernel resources. Report sample counts, duration and comparability, wake measurement absence if applicable. QPC-relative supply clock is not absolute DAC clock.
- Preserve [existing integrated directive](INTEGRATED_05_07.md) 48k targets T01 ≤3.1/3.5/4.1ms, T12 ≤.10/.50/1.0ms, T02 ≤3.2/4.0/5.1ms, jitter P99/max ≤.6/1.0ms. Known conflicts for Media/High Quality T02 and HQ04 P99; verifier must explicitly address mode objectives versus final approval thresholds. Design FIX does not automatically approve/relax targets. Compare load distributions to final Stage1 baseline and analyze unreasonable deterioration/loss of prior gains. Unresolved comparators/performance thresholds are review items, no invented pass limits.

## 6. Deliverables, safety and review request
Record source/tree/blob, signed/unsigned SYS, INF/CAT, tester/runner/compiler identity, installation/recovery package hashes, stage/mode PASS/FAIL/HOLD, raw manifest, before/after comparison, adoption/rejection/regression evidence, actual load evidence, original driver file/live endpoint recovery in KO/EN. Existing signer validity/30min recovery margin, isolated host, installation identity and existing security/power settings preserved. Do not start if insufficient validity for planned time and transitions. Preserve existing product/success artifacts/FIX branch.

Request verifier review: (a) technique matrix and integration scope; (b) iteration/termination, sequential stage entry and mode-specific target conflicts; (c) actual load evidence requirements; (d) mapping to existing STEP05–07 A/B/C/D completion and remaining work. Non48k mapping/capacity/negotiation, shared-mode/lifecycle, independent P1 ETL reproduction, STEP08 compatibility are not closed by these tests. Preserve original completion requirements and separately plan/evaluate unverified items. Final combined independent approval and STEP08 entry remain verifier decisions.

Status: designer plan documented; completed technique matrix, integrated source, fresh build,12 field trials and final verification remain incomplete. Review document, not execution command.
