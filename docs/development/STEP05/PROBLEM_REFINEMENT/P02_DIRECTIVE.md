# P02 — Clock and phase refinement directive
[한국어](P02_DIRECTIVE_KO.md) | English

Status: **ISSUED — after independent P01 PASS**. [Overall directive](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) and constitution govern. Inherited product 1cc792f2c234e2e0985143571127f1b17b3d6677, dedicated tester SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Authorized after independent P01 PASS.

## Objective and implementation
Preserve R5.2 EWMA/750us protection/T/8 repayment; separate instantaneous delay, debt, drift and phase. B54 extension is not debt. No failed clamp.

## Reuse P01 measurements and scope
Historical comparison of all 32 P01 raw Clock.csv against prior P02 criteria: 13/32 misses (U 5, L 0, M 3, HQ 5), abs ppm misses 12, phase P-P misses 2 (one overlap). Reuse [existing metrics](P01_TURN01_FINAL_METRICS.csv) and P01 evidence. U 88.2k/176.4k abs ppm about 34.94/34.45, several HQ ppm misses; U44.1k phase4.8439ms. Distinguish phase, average rate error and 30s endpoint effects; minimally change evidenced recovery/debt cause. No regular target changes except the designer-approved common 20ppm; no measurement formula/tester priority changes. Preserve zero interruption; no separate P03–P06 modifications. Reuse frozen tester without rebuild. Under the designer-defined P Series contract, prescribe no separate load condition. Do not require external app execution/playback. Record actual environment only; no additional 180s gate.

## 2026-12-13 designer decision — integrated Ultra/LowLatency optimal-period search (authorized)

**Objective: select the optimal stable minimum-latency Ultra and LowLatency periods by comparing actual P01–P06 performance.** Pause previous C03 technique exploration and use the successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677`. Do not reapply failed C01/C02 techniques.

### Scope
- Ten 48kHz reference candidates: 60,64,68,72,76,80,84,88,92,96f; 72f is the existing LowLatency control. Map equal nominal periods to 44.1/48/88.2/96/176.4/192/352.8/384kHz: frames=round_half_up(reference frames×actual rate/48000). Verify negotiated format, frames and actual T=frames/rate. 80 cases×15s, 20 minutes nominal signal excluding setup/transitions. Measure P01–P06 in one turn; no separate per-metric repeats or 180s trial.
- PCM16 stereo integer exclusive/event, preserve 1ms declaration and NORMAL/Pro Audio/7 credits. No prescribed external load; record actual environment. Prefer baseline driver and valid signed package reuse. No product code, ABI, scheduler or protection/recovery policy change. Record actual legacy/R5.2/R3 paths and protection values selected per candidate; do not assume identical paths merely because only frames change.
- Preserve frozen P Series tester. If admission rejects new mappings/15s, create a separate search-only copy and minimally extend admission to these 80 cases. Preserve formulas, PCM proof, P0/P1/P2, original exit semantics and safety checks. No product changes, new measurement algorithm or overwrite of regular tester. Record negotiation failures and reasons; no substitute-frame PASS. Reuse runner flow; provide one command including automatic 400MiB splitting.

Designer revision: this is a 15-second feasibility screening. Retain 20ppm/2ms and P01–P06 measurements and comparison criteria. At 15s, 20ppm represents about 0.3ms net time error and is sensitive to endpoint variation. Neither infer long-term stability or regular PASS from a single 15s result nor permanently reject candidates solely for a screening miss. Minimizing T01 acquisition latency is the core reason for abandoning VB-CABLE; do not recommend candidates exceeding 10ms acquisition latency. If valid 60s cases are already complete, preserve and use them with duration identified instead of unnecessarily repeating them. Do not pool different durations as equivalent qualification evidence. Retain immediate per-case persistence and resumption. After screening, verify only necessary candidates as warranted by results; this instruction does not require another blanket 60s turn.

### Integrated P01–P06 evaluation (same measurements)
| Stage | Metric and criterion |
|---|---|
| P01 | PCM/format/order 100%; interruption/B31/normal FAULT/timeout/late zero, normal termination/recovery |
| P02 | abs ppm ≤20, phase P-P ≤2ms (common search target) |
| P03 | Consecutive actual P1 interval >2T zero |
| P04 | Jitter P99/max: compare separately against existing U ≤.486/.953ms and L ≤.6/1.0ms |
| P05 | Measure all T01/T12/T02 P50/P99/max; compare with existing U/L absolute goals separately; distinguish structural delay due to T from implementation overhead. T01−2T and T02−2T are diagnostic comparisons only, not replacements for measurement or acceptance formulas |
| P06 | Compare existing CPU time/working set/private bytes and other resource metrics under comparable conditions. No new arbitrary absolute resource limit |

Tabulate eight-rate cumulative P01–P03 counts, role-specific P04/P05 and cumulative counts, worst metrics, failed rates, resource costs and observed latency for every candidate. Existing P05 limits were set for 52/72f: separate actual old-limit disposition from structural period differences; do not infer implementation defects solely from unavoidable period-related delay. No unilateral revised P05 target or false PASS. P06 assesses optimization need and relative cost, not a fixed numeric gate.

### Immediate per-case persistence and interrupted-run resumption (designer-mandated)
- Do not accumulate all 80 cases in memory for a single end-of-turn write. Create a persistent result root and independent folders by reference frame count and sample rate (e.g. F060/48000/attempt_001). Write raw evidence directly into the case folder during execution; immediately persist raw evidence, P01–P06 metrics, dispositions, negotiated parameters, execution identities and termination status at case completion. Close files and check required evidence before atomically updating the case completion state.
- Resume using the same result root after interruption, error or reboot. Verify actual product/tester/experiment-contract identities and required evidence for completed cases; do not repeat completed successful cases. Fully measured performance misses are valid failure evidence: retain them without automatic repetition. Retry only unexecuted, interrupted or evidence-incomplete cases. Use a new attempt folder; never overwrite prior success or failure evidence.
- If runner changes are needed, reuse valid existing results only when unchanged measurement semantics and identical product/tester/test conditions can be established. Never mix different product binaries or incompatible test contracts as qualification evidence for one candidate. Resume only after actual mandatory safety and recovery conditions are satisfied.
- Persist progress and summary after each case, and reconstruct the final aggregate from persisted case evidence. Retain automatic 400MiB splitting and final raw-evidence preservation; packaging or transfer failure must not trigger repeated measurements. No one-shot execution locks, forced whole-turn restart based on completion history, or separate intermediate approvals.

### Selection
1. First identify candidates satisfying common P01–P03 search targets in 8/8 rates.
2. Ultra: prefer the shortest eligible period meeting existing role-specific P04/P05. If none, compare candidates balancing minimum latency and remaining refinement burden, explicitly recording unmet limits and costs.
3. LowLatency: choose a longer eligible candidate by comparing role-specific P04/P05 attainment, clock/phase/jitter margin, latency and resource cost. Avoid unnecessarily large frames. Report if two distinct eligible candidates do not exist.
4. Record performance misses and continue safe cases. Stop affected cases for actual PCM/safety failures, self-recover and continue safely; no separate recovery approval. No arbitrary scope expansion or repeated tests.

Register integrated measurements, candidate comparison, selection grounds, identities and raw evidence location/hashes in existing bilingual P02 results, then request verification. Search does not change product specifications or confer regular P01–P06 PASS. Retain regular 52/72/480/4800f and existing phase/latency acceptance limits until designer selection. Reconcile mode specifications, regular cumulative tests and latency goals after selection. This direct designer instruction supersedes existing 32-case/30s/tester-admission restrictions only for this search.

## Test and acceptance
Full 30s TURN (four modes×eight rates, 32 combinations, 16min). Same binary, existing tester/frame mapping/conditions. PCM100%, mandatory safety/normal termination/recovery. Cumulative checks: **P01 + P02**.
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination
- P02: abs ppm ≤20 for all modes. Regular phase P-P: U ≤4.02ms, L ≤6ms, M/HQ ≤2ms.
Later P metrics recorded only. Freeze on 32/32 PASS. No extra 180s gate. On failure correct target and repeat TURN. 

## Submission
Record actual changes/experiments/verification request in [result](P02_RESULT.md), register in GitHub and deliver title/pinned link to verifier. No follow-up directive before request. No unnecessary expansion or duplicate verification.
