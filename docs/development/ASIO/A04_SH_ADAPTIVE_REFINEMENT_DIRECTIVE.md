# ASIO A04 — R5.2/R3 adaptive supply refinement and integrated four-condition S=H field test directive
[한국어](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE_KO.md)

2026-12-15 KST · Independent verifier · Designer approval ("진행해보자") · Intake baseline cafccb3424ed915e1c666df689ad752fcf122950.
[Prior direct supply results](A04_SH30_RESULT.md) · [C03 rationale](A04_C03_RECOVERY_PREPARATION.md) · [R3 port rationale](A04_C02_R3_PREPARATION.md) · [Prior closure](A04_CLOSE_A05_SINGLE_RUN_DIRECTIVE.md).

## 1. Objective and approved scope
Automatically apply the actual negotiated ASIO host buffer H as supply size S (S=H), delivering unchanged PCM on a normal real-time timeline. Improve the failed 32f real-time supply and preserve/improve successful 64/128/256f performance. Designer approval supersedes the prior A04 refinement and 32f exploration prohibition only for this single candidate and four-condition test. Preserve existing A04 success evidence and the C03 direct product; resume A05 execution after integrated result review. Implement one general adaptive algorithm candidate and compare all four conditions together. No buffer-size competition, separate load tests or arbitrary additional candidates.

## 2. Existing evidence and technical rationale
In the same C03 direct 30-second matrix at 48kHz PCM32LE stereo, 32f generated PCM was exact but real-time supply failed: 96.8371% supply rate, 498 P2 gaps >2T, 948.9614ms final debt. 64/128/256f passed normal supply with zero final debt. At 32f: 3817 overdue, 15385 guard extensions, 14790 repayments, 1088.4936ms repaid. Recovery operates but new accumulated delay exceeds repayment.
Reuse principles from R3 and the low-frame R5.2 path in WASAPI P01 [StreamEngine.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp), [P02-C01 failure](../STEP05/PROBLEM_REFINEMENT/P02_C01_INDEPENDENT_REVIEW_C02_DIRECTIVE.md), and [C02D timing analysis](../STEP05/PROBLEM_REFINEMENT/P02_C02D_INDEPENDENT_REVIEW.md). Registered implementation rationale indicates ASIO C03 contains R3 but not R5.2 wake lead. WASAPI C01 widened compensation and P02 regressed 19/32→13/32; C02D observed major due-to-entry variation without proving internal OS causality. Combine delay prevention with safe recovery as the hypothesis. The verifier has not directly inspected restricted ASIO native sources or per-packet timing; the implementer must inspect the actual original and existing evidence, select minimal changes and document the rationale.

## 3. Implementation
- Preserve frozen direct C03 DLL (field-reported SHA256 23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073), actual original sources, instruments, runner and valid success evidence. Change only a separate candidate.
- Retain absolute rational timing for actual H and rate. Analyze existing R3 minimum-safe-deadline rebooking, debt recovery and guards; prioritize R5.2-inspired EWMA wake-delay prediction and early reservation. Separate early wake from the permitted actual callback/PCM delivery deadline. Handle early wake via safe waiting or rebooking; prohibit early delivery. Do not transplant WASAPI's 750us floor or lead constants verbatim (32f/48k T=666.667us). Review against current ASIO T/2-style safe spacing, T/8 repayment limit and actual completion ownership. Modify guards or repayment only minimally when timing evidence and a hypothesis justify it, without undermining existing protection contracts. Record compensation constants, limits, initialization, learning exclusions, repayment policy and rationale. Reuse existing evidence; no unsupported repeated diagnostics.
- Preserve S=H direct single logical record, schema v2/control v3, actual negotiated H, order, epoch, ownership, backpressure, fault/stop/terminal, IPC and independent consumer contract. No forced H, splitting/merging/accumulation waits, PCM duplication/omission/silence insertion or timing/measurement manipulation. Preserve WASAPI SYS/ABI v1/68f/1ms and other approved functions. No arbitrary system power/timer resolution/priority changes. Do not pre-claim 32f performance or arbitrarily alter getter/negotiation range.
- Design one algorithm adaptive to actual H/rate. Avoid unnecessary changes to successful ranges; use common principles and justified adaptation instead of hard-coded 32f bypasses. Reuse instruments and metrics, documenting the rationale and impact of any essential minimal instrumentation change.

## 4. Single integrated field run
48kHz PCM32LE stereo, same refined DLL, existing measurement boundaries, reference PCM and environment. No artificial external load specified.

| H | S | Measurement |
|---:|---:|---:|
|32|32|30s|
|64|64|30s|
|128|128|30s|
|256|256|30s|

120 seconds of pure observation, excluding setup/teardown. One runner, one command, one required product build/registration, four automatically sequenced conditions. Record individual performance failures and continue if safe recovery is confirmed. Do not rerun completed existing tests. No additional load, buffer, long-duration or all-rate matrix tests. On completion perform cleanup, aggregation, native 7z -v400m full/review, SHA256 and one integrated review request. No one-shot lock or intermediate approval. Follow the charter and existing safety/recovery/evidence contracts.

## 5. Evaluation and delivery
P01 is the sole performance gate: full reference PCM exactness 100%, zero alteration/omission/duplication/reordering/abnormal termination, normal actual 30-second timeline, negotiated H/rate and supply, normal terminal. Generated-subset exactness alone is not a normal-supply PASS. Measure and compare P02–P06 with existing definitions: P1/P2 supply rate, >2T count/excess/max gap, jitter P99/max, phase/recovery, T01/T12/T02, CPU/memory; R3 overdue/guard/repayment/peak/end debt and lead-compensation observations. Compare with the existing direct four-condition matrix, keeping the subsequent 64f 30-second result separate as context. Objectives are normal 32f supply/final debt recovery, improved stability/latency and preserved/improved normal 64/128/256f performance. No separate P02–P06 numeric gates. Safety, functional and ownership contracts remain mandatory. On failure or regression preserve C03 successes and decide adoption from results (no automatic retest or additional refinement).
Record actual source diff/SHA, DLL/instrument identity, all four results and raw evidence hashes, hypothesis/change/failure/recovery/comparison/unverified items in bilingual results and request independent review. The implementer delivers only the title and pinned link. This is designer-approved implementation authorization, not a field-test or adoption PASS.
