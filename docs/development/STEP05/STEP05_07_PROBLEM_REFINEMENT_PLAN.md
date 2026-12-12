# STEP5, 6, 7 — Problem-resolution refinement test plan
[한국어](STEP05_07_PROBLEM_REFINEMENT_PLAN_KO.md) | English

2026-12-12 KST. Independent verifier plan, repository jjh212/SoundDevice, new branch `codex/step05-07-problem-refinement`.
[Constitution](../../../AGENTS.md) · [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [STEP05](DIRECTIVE.md) · [STEP06](../STEP06/DIRECTIVE.md) · [STEP07](../STEP07/DIRECTIVE.md).
This reorganizes the sequence and scope of individual technical experiments, not product design, acceptance criteria or STEP order. Registration performs no product changes or field execution.

## 0. Designer-mandated operating principles (2026-12-12)

1. **The objective is to pass STEP05–07 by refining and correcting the product.** Individual research, experiments, verification and documentation are means to that end, not independent objectives.
2. **The implementer requests verification from the verifier upon completion of correction/implementation.** Submit the necessary self-check and measurement results under the existing contract. Do not introduce unnecessary interim verification requests or repeated approvals during implementation.
3. **Except for the initial implementation directive, the verifier issues subsequent correction/implementation directives only upon receiving the implementer's verification request.** No preemptive follow-up directives or scope expansion before that request. Upon receipt, verify the submitted results and issue the next correction/implementation or individual technical step based on that evidence. The initial implementation directive is the exception.
4. **Prohibit unnecessary expansion, verification and checks that waste experiment or refinement time.** Limit work to what directly contributes to passing STEP05–07 and resolving the target problem; reuse valid evidence and successful methods. No duplicate audits, repeated checking of the same evidence, unrelated new research/tests/documents or additional procedures. Preserve mandatory acceptance, safety and recovery criteria without using them as a pretext for unnecessary procedures.

These principles govern the timing of follow-up directives and the scope of experiments and verification in this plan.

## 1. Objective
**Pass STEP05–07 through refinement and correction.**

PCM exactness 100% and stable continuous delivery are mandatory; minimize acquisition/delivery latency, jitter, clock error and resource costs. Test a single hypothesis and minimum change per problem, freeze and accumulate successful methods, then integrate. Do not change every failing metric simultaneously or repeat all modes/formats for each candidate. Reject improvements that materially regress established performance or safety.

## 2. Baseline decision
Product SHA [1cc792f2](https://github.com/jjh212/SoundDevice/commit/1cc792f2c234e2e0985143571127f1b17b3d6677) (U01-R2), 44 product/e02 blobs, with actual long Stage1/2/3 history. Reuse tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. Preserve R5.2 wake EWMA 1/8 cap400us, actual notify-return 750us protection, T/8 debt recovery and R6.2 NORMAL/Pro Audio/7 credits. This is the selected existing measured development baseline on the reviewed evidence, not a claim of best values for every metric or integrated PASS. Retain the successful R6.2 60s targets; different load/duration comparisons do not establish causality.

| Candidate | Evidence and decision |
|---|---|
| U01-R2 1cc792f2 | Prior Stage2 A52 exact100%, >2T 1, jitter P99/max .480067/1.109167ms, phase4.4598ms, abs1.812801ppm, T02 P99 2.7982ms; Stage3 A52 B31 interruption. Selected measured baseline. |
| f4aeed9a C01/C02 | A52 >2T 1, max1.277467ms, phase8.956033ms; new B12/B25 gaps 2/1. Changes not adopted. |
| 53215489 clamp | A52 >2T 5, drift1162.3496ms; recovery regression. Exclude. |
| e2a0cb67 MappedArm | A52 >2T 3, phase5.1173ms, mixed non-Ultra improvements/regressions. Reference only. |
| fb2bb4f2 E02 immutable period cache | Arithmetic equivalence independently reviewed; standalone measured performance unresolved. Included in B01 but effect not isolated. Separate resource candidate, adopt only after testing. |
| D01 | BugCheck 0x20; no reinstall of unsafe binary; preserve research. |
| 6453b2a1 B01 | A52 >2T 3, jitter .488967/1.219467ms, phase5.4094ms, T02 P99 2.8528ms. Additional phase advance not adopted. |

[Prior low load](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE2_U01_R2_LOW_LOAD_RESULT.md) · [High load](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_RESULT.md) · [MappedArm independent review](https://github.com/jjh212/SoundDevice/blob/04b718a7dea89668a5635eec3f2ec9755985bf5b/docs/development/STEP05/U01_R2_MAPPED_ARM_STAGE2_INDEPENDENT_FIELD_REVIEW.md) · [E02](https://github.com/jjh212/SoundDevice/blob/04b718a7dea89668a5635eec3f2ec9755985bf5b/docs/development/STEP05/U01_R2_E02_PERIOD_CACHE_INDEPENDENT_REVIEW.md) · [D01](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW.md) · [B01](https://github.com/jjh212/SoundDevice/blob/12a2dd0910905680158eaf06d3d35ab22fd0aa7a/docs/development/STEP05/U01_B01_A52_FIELD_RESULT.md).
Product-development HEAD f5dfa7d9 differs in 6/44 blobs; reoptimization 04b718a7 and B01 6453b2a1 each differ in two. Do not equate their HEADs with the latest successful product. The new branch retains the baseline product unchanged and imports the four amended Korean/English constitution and overall directive blobs verbatim from 04b718a7.

## 3. Individual refinement sequence and tests
| ID | Target and hypothesis | Focused test | Adoption target |
|---|---|---|---|
| P01 | B31 interruption. Distinguish producer wake/ReleaseBuffer, SetRenderPacket entry, registration/gLock and current generation transition. If exact in-flight registration race, assess safe minimal C-S3-02; otherwise select a producer-delay alternative. | Ultra 1 TURN (§3.1) | 8/8 each 60s PCM100%, B31/normal FAULT/timeout/late/interruption 0, normal terminal; no debt/jitter/latency regression. |
| P02 | Long-term clock/phase: separate instantaneous delay and accumulated debt; improve safe recovery efficiency preserving EWMA/repayment/protection. B54 is not debt. | Ultra 1 TURN (§3.1) | abs ppm≤9.25, phase P-P≤4.02ms, drift/repayment verified; retain P01. |
| P03 | >2T gaps: e_i-e_(i-1)≤T. Separate arm/due/expiry/entry/P1 and prior early/later delayed delivery. Preserve existing WDF high-resolution timer and R5.2 protection; no repeat of B01 or clamp. | Ultra 1 TURN (§3.1) | >2T 0, interruption 0, retain P02.  |
| P04 | Jitter P99/max: first improve P1 supply timeline. Select methods according to expiry/phase/protection contribution across eight Ultra rates. Evaluate other modes in final integration. | Ultra 1 TURN (§3.1) | Ultra .486/.953ms; retain P01–P03. |
| P05 | T01/T12/T02 latency: separate acquisition/scheduling from PcmPublish/request completion/IOCP/receiver scheduling; minimal change to actual bottleneck. T02 is the combined result. | Ultra 1 TURN (§3.1) | Ultra T01/T12/T02 targets below; retain P01–P04. |
| P06 | Resource optimization: E02 immutable period cache or other demonstrably equivalent candidate; only if needed. | Ultra 1 TURN (§3.1) | Measured CPU time/WS/private improvement under comparable conditions, preserve PCM and established latency/clock/jitter/supply results. No arbitrary absolute resource limit. |

For P01 apply and record the load appropriate to B31 resolution and existing safety conditions. Do not routinely require separate low-load and high-load turns for individual 1 TURN acceptance. Final Stage3 entry criteria remain separate. C-S3-01 unconditional waiting/unregistered slot consumption is forbidden. C-S3-02 only if actual in-flight evidence, lifetime, synchronization, terminal and deadline safety are established. Do not claim an unresolved cause fixed.

P02/P03/P04 are physically coupled on the timeline. Separate objective/change scope, not measurement obligations. Reuse evidence when a single change improves multiple metrics. For P05, receiver ready-to-switch-in is a major observed diagnostic delay, not proof of the internal OS cause. Distinguish actual WDF completion from IOCP observations; changing tester priority/credits is not product improvement. P06 is optional and justified only by direct objective contribution; do not force unnecessary experiments.

### 3.1 P-test verification and acceptance — 1 TURN

Designer decision (2026-12-12): **The individual P01–P06 acceptance unit is 1 TURN: all eight sampling rates in Ultra mode (52 frames at 48kHz), 60 seconds each, 480 seconds (8 minutes) of net measurement time.** Each single-rate test is not a separate turn.

| Sampling rate (kHz) | Fixed Ultra frames | Measurement time (s) |
|---:|---:|---:|
| 44.1 | 48 | 60 |
| 48 | 52 | 60 |
| 88.2 | 96 | 60 |
| 96 | 104 | 60 |
| 176.4 | 191 | 60 |
| 192 | 208 | 60 |
| 352.8 | 382 | 60 |
| 384 | 416 | 60 |
| Total 8 rates | | 480 |

- Test all eight rates with the same candidate source and binary. 52 frames refers to 48kHz; use existing fixed frame mappings for other rates. Reuse the existing PCM16 stereo exclusive/event test contract.
- Accept an individual P stage when all 8/8 rates in one turn meet that stage's fixed targets, PCM exactness 100%, common mandatory safety/termination/recovery requirements, and previously passed technical improvements remain preserved. Record unresolved subsequent metrics separately from passed items.
- Any failing rate means the turn fails; unexecuted or insufficiently evidenced rates cannot pass. A subsequent corrected candidate's turn tests all eight rates. Do not combine partial successes from different binaries as one passing turn.
- The implementer records P stage/turn number, candidate SHA, actual frames and 60s results per rate, 8/8 verdict and preservation of previously successful methods. Request verification upon correction/implementation completion. The verifier decides acceptance upon that request, freezes the passing source, and directs the next P stage.
- Do not require additional 180s long tests, all-mode/all-representation tests or repeat turns as individual acceptance conditions after a passing turn. P06 remains optional when needed. Existing safety stop rules apply.
- This supersedes earlier individual P-test 180s, 3s screens and separate mode-test requirements. Final integration Stage2/3 and mandatory STEP06 format/STEP07 lifecycle acceptance contracts are unchanged.

## 4. Existing fixed targets
All timings in ms, ppm separately. Retain [existing criteria](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN.md).
| Metric | Ultra 52f | Low 72f | Media 480f | HQ 4800f |
|---|---:|---:|---:|---:|
| T01 P50/P99/max | 2.04/2.66/3.48 | 3.1/3.5/4.1 | 20.1/20.5/21.1 | 200.1/200.5/201.1 |
| T12 P50/P99/max | .036/.451/.758 | .10/.50/1.0 | .10/.50/1.0 | .10/.50/1.0 |
| T02 P50/P99/max | 2.09/2.78/3.51 | 3.2/4.0/5.1 | 20.2/21.0/22.1 | 200.2/201.0/202.1 |
| jitter P99/max | .486/.953 | .6/1.0 | .6/1.0 | .6/1.0 |
| abs ppm | 9.25 | 20 | 5 | 5 |
| phase P-P | 4.02 | 6 | 2 | 2 |

All tests retain mandatory PCM/format/order 100%, modification/missing/extra/duplicate/reorder/normal FAULT/timeout/late/interruption/digital defects/ETW loss/malformed 0, normal termination and recovery. >2T 0 remains mandatory final criterion; record and check regression before P03 as well. Adopt individual candidate on target achievement and no material regression of established performance; not-yet-resolved metrics remain OPEN/FAIL, not overall PASS. Small differences in single uncontrolled samples do not establish improvement or causality; only necessary reproducibility checks. No arbitrary tolerances or relaxed criteria.

## 5. Execution and accumulation
- Preserve fixed 1ms declaration, 48k 52/72/480/4800, actual 8 rates×5 stereo representations (40) and 32 frame mappings, ABI v1 Direct I/O/Inverted Call, P0/P1/P2, original copy/slot/epoch/credits/lifecycle. Distinguish 1ms and T; use existing fixed mappings at other rates.
- Low load YouTube (separate DAC)+browsing; high load foobar+oxmuseEngine DSD512 (separate DAC)+browsing. Acquire synthetic PCM only, not external load audio. Reuse tester, execution flow, valid signer and recovery. No arbitrary system/power/resolution changes, reissuance, repeated certificate input, persistent execution locks or per-run approval. Current amended constitution governs.
- Each candidate starts from last adopted SHA and one hypothesis/minimal diff. Existing evidence defines hypothesis/change/falsification → self-check → necessary incremental build and existing signer → focused field measurement → implementer completion report and verification request → independent decision. Retain only necessary safety approval and recovery. Do not disguise tester changes as performance. Individual P01–P06 acceptance is standardized to 1 TURN in §3.1; the final integration 180s contract is unchanged.
- Freeze successful candidate with SHA and actual results; use as next baseline. Preserve failed candidates and evidence; return to last adopted SHA. Do not combine unadopted methods. Allow needed comparable-load measurements/retries, not pointless automatic repetition.
- Additional diagnostics only when existing evidence cannot decide an actual modification, using existing tools minimally. Distinguish diagnosis from performance. Stop and recover on safety or PCM failure; record unexecuted tests.
- Preserve per-test source/runner/tester/package SHA, negotiated frames/format, conditions/duration/count, existing Results/Clock/Delay/Boundary/Resources/terminal, raw hashes/manifest, effect/regression/decision/residuals in bilingual Git records. Record large original location/hash/access limitations. Verifier inspects evidence and diff and decides PASS/FAIL/HOLD without editing product source.

## 6. Final integration verification
After individual accumulation, freeze one final binary. Keep Stage1 idle skipped. Execute existing Stage2 low-load A4 180s each, B39, two C01, existing controls and mandatory residual lifecycle checks under the approved contract. Only after all existing targets and independent Stage2 PASS perform full Stage3 high-load on the same binary. Verify the actual integrated artifact, not an addition of individual passes. Reuse valid evidence. STEP08 follows mandatory completion of 05–07. Plan registration is not an individual performance or product PASS.

## 7. Implementer directive
Begin P01: select minimal candidate from existing high-load B31 raw evidence and source. Do not simultaneously change P02–P06 source. Preserve existing refined methods and safety contract; submit focused measurement and regressions in one report. After the initial directive, the verifier decides the result and issues a follow-up correction/implementation directive only upon receiving the implementer's verification request. The next technical step is likewise determined by the decision and directive responding to that request. Do not burden designer with duplicate checks/procedures beyond essential field action. Only actual design changes require separate design approval.
