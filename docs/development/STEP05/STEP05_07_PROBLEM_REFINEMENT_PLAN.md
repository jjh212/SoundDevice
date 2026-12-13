# STEP5, 6, 7 — Overall problem-resolution refinement directive
[한국어](STEP05_07_PROBLEM_REFINEMENT_PLAN_KO.md) | English

2026-12-12 KST. Independent verifier plan, repository jjh212/SoundDevice, new branch `codex/step05-07-problem-refinement`.
[Constitution](../../../AGENTS.md) · [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [STEP05](DIRECTIVE.md) · [STEP06](../STEP06/DIRECTIVE.md) · [STEP07](../STEP07/DIRECTIVE.md).
This reorganizes the sequence and scope of individual technical experiments, not product design, acceptance criteria or STEP order. Registration performs no product changes or field execution.

## Current execution plan — designer decision 2026-12-13
Designer decision (2026-12-13): FIX all four modes (Ultra, Low-latency, Media, High-quality) at 68f referenced to 48kHz (1.416667ms), round-half-up mapping to actual negotiated rate, retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate; measure, record and compare all P02–P06. End cumulative individual gates and sequential refinement. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements of each step.

68f passed P01 8/8 in the 30s selection test. Final 180s measured acceptance and STEP05–07 completion remain pending.

- 30s selection: 52/56/60/64/68f ×8 rates; P01 passes 52/60/64/68f; reject 56f, adopt 68f. [Measured results](PROBLEM_REFINEMENT/P01_PERIOD_SELECTION_30S_RESULT.md).
- Final test: 68f ×8 rates, 180 continuous seconds each, 24 minutes. [Final directive](PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md). No per-mode repetition or former 32×60s/focused-long additional gate.
- P01 8/8 mandatory. Measure, record and compare all P02–P06. Numerical misses alone do not disqualify. Former 20ppm/2ms and mode-specific values remain historical references only.
- Verify mandatory STEP06 format and STEP07 lifecycle/control contracts using valid existing evidence. No PASS without evidence. After mandatory completion, STEP08 validates compatibility and final measured performance in real use.
- Preserve safety/recovery/raw-evidence rules. Minimally correct actual defects only.

## Below: former plan preserved verbatim — historical, not active instructions
Conflicting sequential P refinement, cumulative gates, 52/72/480/4800 mapping, 32-case tests and numerical targets below are superseded by the current plan above. Preserve original text and success/failure/experiment evidence.

## 0. Designer-mandated operating principles (2026-12-12)

1. **The objective is to pass STEP05–07 by refining and correcting the product.** Individual research, experiments, verification and documentation are means to that end, not independent objectives.
2. **The implementer requests verification from the verifier upon completion of correction/implementation.** Submit the necessary self-check and measurement results under the existing contract. Do not introduce unnecessary interim verification requests or repeated approvals during implementation.
3. **Except for the initial implementation directive, the verifier issues subsequent correction/implementation directives only upon receiving the implementer's verification request.** No preemptive follow-up directives or scope expansion before that request. Upon receipt, verify the submitted results and issue the next correction/implementation or individual technical step based on that evidence. The initial implementation directive is the exception.
4. **Prohibit unnecessary expansion, verification and checks that waste experiment or refinement time.** Limit work to what directly contributes to passing STEP05–07 and resolving the target problem; reuse valid evidence and successful methods. No duplicate audits, repeated checking of the same evidence, unrelated new research/tests/documents or additional procedures. Preserve mandatory acceptance, safety and recovery criteria without using them as a pretext for unnecessary procedures.

These principles govern the timing of follow-up directives and the scope of experiments and verification in this plan.

## 0.1 Experimental direction — preserve successful methods and accumulate lessons from failure (designer-mandated, 2026-12-12 KST)

**Experiments accumulate successful methods and learn from failures to narrow the solution space. Source code may be reverted; technical knowledge must not be lost.**

- Freeze the last passing product as the original baseline. For P02, the P01-passing product `1cc792f2c234e2e0985143571127f1b17b3d6677` is the original; P02-C01 is the failed candidate. Rejecting C01 means rejecting its source changes, not discarding experimental lessons or evidence. C02 and later candidates use the original's successful methods and all relevant valid prior failure experience.
- Before designing a candidate, compare the changes, hypotheses, measurements and timelines of relevant past successes and failures. Distinguish established facts, supported or refuted hypotheses, and unresolved causes. Do not repeat failed methods or conditions without evidence or arbitrarily tune compensation constants. If substantive new evidence justifies revisiting a failed hypothesis, explain the difference and expected effect.
- The starting evidence for P02 is the [P01 baseline and C01 measurement comparison](PROBLEM_REFINEMENT/P02_RESULT.md) and [independent C01 decision](PROBLEM_REFINEMENT/P02_C01_INDEPENDENT_REVIEW_C02_DIRECTIVE.md). P01 met P02 targets in 19/32 combinations; C01 met them in 13/32 and was rejected, while PCM and P01 remained 32/32. There is no basis for reapplying the C01 guard re-arm and long-mode fresh-arm compensation wholesale. Distinguish U phase/recovery problems from M/HQ start/end phase variation; the cause of L misses remains unresolved. External environments were not controlled to equivalence, so do not attribute every difference directly to C01 changes. Learn also from relevant prior clamp, MappedArm and B01 failures recorded in §2.
- Each candidate identifies paths excluded by prior experience, remaining hypotheses, and the boundary targeted by the minimum change. Analyze which hypotheses are supported or refuted and how far the cause and modification scope have narrowed, carrying these lessons into the next candidate. If additional experiments yield neither learning nor a narrower search space, there is no reason to continue the same exploration. Reassess the direction using new evidence.
- The implementer concisely records lessons and grounds for subsequent decisions in the existing results and verification request. After receiving the request, the verifier assesses results, changes, target attainment, preservation of successful methods and use of failure experience. Do not introduce separate documents, interim approvals or additional test gates. Narrowing the solution space does not mean reducing the prescribed 32-combination test matrix; existing acceptance criteria, tester, safety/recovery contract and P sequence remain unchanged.

## 0.2 Self-recovery and experiment continuation

**Self-recovery and experiment continuation — designer-mandated (2026-12-13 KST)**

- After a failed or interrupted test, installation, build or similar operation, the implementer performs self-recovery within authorized scope using existing recovery methods and checks the established mandatory safety and functional conditions. Once normal recovery is confirmed, immediately continue the experiment/refinement without a separate recovery report, verification request, verifier reapproval or designer approval.
- Record the failure, recovery, actual checks and evidence together in the existing experiment results; request consolidated verification upon implementation completion. Do not conceal failures or describe unconfirmed recovery as successful. The verifier reviews these records in consolidated verification and must not introduce a separate recovery approval gate.
- Report immediately only if self-recovery is impossible, actual mandatory safety/functional conditions remain unmet, or direct designer intervention is necessary. Do not proceed with unsafe subsequent installation/testing while the device remains unrecovered. Retain the prohibition on reinstalling known unsafe binaries and all existing mandatory safety/recovery requirements.
- Once the implementer confirms actual successful recovery, the verifier's individual evidence-access limitations or incomplete separate recovery review alone must not block further experiments. Accurately document independent verification scope and unconfirmed evidence during consolidated review. This rule supersedes earlier per-recovery reporting, approval and experiment-resumption restrictions without changing performance acceptance criteria or final independent-verification requirements.

P02-C02D application: Use the recorded actual successful recovery in the [existing recovery recheck report](PROBLEM_REFINEMENT/P02_RESULT.md). Preserve the evidence-access HOLD from the [prior independent recovery review](PROBLEM_REFINEMENT/P02_C02D_RECOVERY_INDEPENDENT_REVIEW.md) as a historical independent-confirmation limitation, but do not require separate recovery verification completion as a prerequisite for new installation or field testing. Continue P02 refinement once the implementer has confirmed existing safety and functional requirements. No recovery retest, duplicate evidence submission or separate approval is required. This is not a P02 performance PASS.

## 0.3 Designer decision — common clock limit and optimal-period search (2026-12-13)

Unify all four modes at abs ppm ≤20: long-term relative clock accuracy is not proportional to packet size. Preserve historical measurements/dispositions. Retain regular phase limits and authorize [integrated Ultra/LowLatency search](PROBLEM_REFINEMENT/P02_DIRECTIVE.md) (60–96f/4f, eight rates, 15s each (feasibility screening), common P-P ≤2ms and >2T zero, all P01–P06 metrics from same evidence). Scoped search exception; final specification/phase/latency changes require designer selection after measurements. Apply common ppm in subsequent runner constants; preserve prior runners, testers and results. This section supersedes earlier restrictions on target changes and prior ppm values.

## 1. Objective
**Pass STEP05–07 through refinement and correction.**

PCM exactness 100% and stable continuous delivery are mandatory; minimize acquisition/delivery latency, jitter, clock error and resource costs. Test a single hypothesis and minimum change per problem, freeze and accumulate successful methods, then integrate. Do not change all failing metrics simultaneously or require unnecessary full-representation/repeat tests beyond the prescribed 32 combinations. Reject improvements that materially regress established performance or safety.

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

## 3. Refinement schedule and stage documents
| Stage | Target | Cumulative mandatory checks | Documents |
|---|---|---|---|
| P01 | Supply interruption | P01 | [Directive](PROBLEM_REFINEMENT/P01_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P01_RESULT.md) |
| P02 | Clock and phase | P01 + P02 | [Directive](PROBLEM_REFINEMENT/P02_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P02_RESULT.md) |
| P03 | Supply interval | P01 + P02 + P03 | [Directive](PROBLEM_REFINEMENT/P03_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P03_RESULT.md) |
| P04 | Supply jitter | P01 + P02 + P03 + P04 | [Directive](PROBLEM_REFINEMENT/P04_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P04_RESULT.md) |
| P05 | Acquisition and delivery latency | P01 + P02 + P03 + P04 + P05 | [Directive](PROBLEM_REFINEMENT/P05_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P05_RESULT.md) |
| P06 | Resource optimization | P01 + P02 + P03 + P04 + P05 + P06 | [Directive](PROBLEM_REFINEMENT/P06_DIRECTIVE.md) · [Result](PROBLEM_REFINEMENT/P06_RESULT.md) |
| FINAL | Integrated and focused long verification | All completed P and mandatory STEP05–07 contracts | [Overall result](PROBLEM_REFINEMENT/FINAL_RESULT.md) |

P01→P02→P03→P04→P05→P06 (if needed)→FINAL. Progress by acceptance. Only initial P01 is issued; P02–P06 are unissued drafts pending preceding verification-request decision and issuance. Results are unmeasured forms.

### 3.1 P-test verification and acceptance
**Full 1 TURN = four modes × eight rates = 32 combinations on one binary.** Reuse PCM16 stereo exclusive/event and existing fixed frame mapping.
| Rate (kHz) | Ultra | Low | Media | HQ |
|---:|---:|---:|---:|---:|
| 44.1 | 48 | 66 | 441 | 4410 |
| 48 | 52 | 72 | 480 | 4800 |
| 88.2 | 96 | 132 | 882 | 8820 |
| 96 | 104 | 144 | 960 | 9600 |
| 176.4 | 191 | 265 | 1764 | 17640 |
| 192 | 208 | 288 | 1920 | 19200 |
| 352.8 | 382 | 529 | 3528 | 35280 |
| 384 | 416 | 576 | 3840 | 38400 |

| Test | Scope | Per combination | Net time |
|---|---|---:|---:|
| Each P | 32/32 | 30s | 16min |
| FINAL after all P resolved | 32/32 | 60s | 32min |
| Focused long | N suspect mode/rate combinations | 180s | 3N min |

Focused long is a selected-set turn, not all 32 at 180s. Setup/transitions/termination additional. Supersedes Ultra-only 8×60s individual gate. Each P requires PCM100%, mandatory safety/termination/recovery and **all cumulative P01 through current P targets in every 32/32 combination**. Record later unresolved metrics from same data, without using them as premature acceptance gates (mandatory safety/PCM unchanged). Any failure/unexecuted/insufficient evidence cannot pass. After correction repeat current 30s TURN; no pooling partial successes of different binaries. Freeze passing source and advance. No additional 180s or repeat turns as per-P acceptance. If P06 unnecessary, record reason as unexecuted.

## 4. Existing fixed targets
All timings in ms, ppm separately. Retain [existing criteria](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN.md).
| Metric | Ultra 52f | Low 72f | Media 480f | HQ 4800f |
|---|---:|---:|---:|---:|
| T01 P50/P99/max | 2.04/2.66/3.48 | 3.1/3.5/4.1 | 20.1/20.5/21.1 | 200.1/200.5/201.1 |
| T12 P50/P99/max | .036/.451/.758 | .10/.50/1.0 | .10/.50/1.0 | .10/.50/1.0 |
| T02 P50/P99/max | 2.09/2.78/3.51 | 3.2/4.0/5.1 | 20.2/21.0/22.1 | 200.2/201.0/202.1 |
| jitter P99/max | .486/.953 | .6/1.0 | .6/1.0 | .6/1.0 |
| abs ppm | 20 | 20 | 20 | 20 |
| phase P-P | 4.02 | 6 | 2 | 2 |

All tests retain mandatory PCM/format/order 100%, modification/missing/extra/duplicate/reorder/normal FAULT/timeout/late/interruption/digital defects/ETW loss/malformed 0, normal termination and recovery. >2T 0 remains mandatory final criterion; record and check regression before P03 as well. Adopt individual candidate on target achievement and no material regression of established performance; Record unresolved later P metrics without applying them to the current P verdict. All previously passed P targets are cumulative mandatory gates. Small differences in single uncontrolled samples do not establish improvement or causality; only necessary reproducibility checks. No arbitrary tolerances or relaxed criteria.

## 5. Execution and accumulation
- Preserve fixed 1ms declaration, 48k 52/72/480/4800, actual 8 rates×5 stereo representations (40) and 32 frame mappings, ABI v1 Direct I/O/Inverted Call, P0/P1/P2, original copy/slot/epoch/credits/lifecycle. Distinguish 1ms and T; use existing fixed mappings at other rates.
- **No separate low-, high- or idle-load condition is prescribed for P Series tests.** Do not require external app execution/playback/browsing as a mandatory condition or acceptance gate. Record actual environment only. Acquire synthetic PCM only. Reuse tester, execution flow, valid signer and recovery. No arbitrary system/power/resolution changes, reissuance, repeated certificate input, persistent execution locks or per-run approval. Current amended constitution governs.
- Each candidate starts from last adopted SHA and one hypothesis/minimal diff. Existing evidence defines hypothesis/change/falsification → self-check → necessary incremental build and existing signer → focused field measurement → implementer completion report and verification request → independent decision. Retain only necessary safety approval and recovery. Do not disguise tester changes as performance. Individual P01–P06 acceptance is standardized to 1 TURN in §3.1; final integration uses the full 60s TURN and focused 180s TURN in §6.
- Freeze successful candidate with SHA and actual results; use as next baseline. Preserve failed candidates and evidence; return to last adopted SHA. Do not combine unadopted methods. Allow needed comparable-condition measurements/retries, not pointless automatic repetition.
- Additional diagnostics only when existing evidence cannot decide an actual modification, using existing tools minimally. Distinguish diagnosis from performance. Stop and recover on safety or PCM failure; record unexecuted tests.
- Preserve per-test source/runner/tester/package SHA, negotiated frames/format, conditions/duration/count, existing Results/Clock/Delay/Boundary/Resources/terminal, raw hashes/manifest, effect/regression/decision/residuals in bilingual Git records. Record large original location/hash/access limitations. Verifier inspects evidence and diff and decides PASS/FAIL/HOLD without editing product source.

## 6. Final integration verification
After all P resolved, freeze the same final binary and perform full 60s TURN (32/32, 32min), cumulatively judging all completed P targets. After 60s PASS, collect only suspect mode/rate combinations from historical failure and 30/60s results for focused 180s TURN (N×3min). Record selection reasons: interruption, >2T, clock/phase/jitter/latency weakness or proximity to thresholds. Include historic B31 at 48k/52f in focused long verification based on failure history. Do not split tests by low/high load or impose load-entry gates. No blanket 180s repetition of all 32; measure selected combinations only. This replaces blanket A4 180s integration timing with focused testing; satisfy mandatory residual STEP06 format and STEP07 lifecycle/control contracts using valid existing evidence. No PASS for unproven mandatory requirements. On final FAIL refine only affected P and check change impact and mandatory final gates. STEP08 follows mandatory completion of 05–07. Record decision in [overall result](PROBLEM_REFINEMENT/FINAL_RESULT.md).

## 7. Implementer directive
Begin P01: select minimal candidate from existing high-load B31 raw evidence and source. Do not simultaneously change P02–P06 source. Preserve existing refined methods and safety contract; submit focused measurement and regressions in one report. After the initial directive, the verifier decides the result and issues a follow-up correction/implementation directive only upon receiving the implementer's verification request. The next technical step is likewise determined by the decision and directive responding to that request. Do not burden designer with duplicate checks/procedures beyond essential field action. Only actual design changes require separate design approval.
