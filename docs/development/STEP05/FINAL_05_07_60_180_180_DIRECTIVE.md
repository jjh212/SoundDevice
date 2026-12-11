# DSDPCM Sound Device — STEP05–07 final three-stage integration and verification revision (designer approved)
[Korean (authoritative)](FINAL_05_07_60_180_180_DIRECTIVE_KO.md)

2026-12-11 KST. Designer approves Stage1 60s×4 modes test/fix/repeat until complete; Stage2 low-load 180s×4 modes full verification; Stage3 high-load 180s×4 modes full verification. Supersedes conflicting duration and supplementary-cycle placement rules in [final plan](FINAL_05_07_EXPERIMENT_PLAN.md), [independent review F-01–05](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md), [180s supplementary cycle](FINAL_05_07_COMPACT_CYCLE_DIRECTIVE.md), and [Stage1 full-scope directive](FINAL_05_07_STAGE1_FULL_SCOPE_DIRECTIVE.md). Preserve existing completion, safety, evidence and product scope requirements.

## 1. Confirmed experiment structure
48k PCM16 stereo exclusive/event reference, 52/72/480/4800 frames (Ultra/Low Latency/Media/High Quality), common 1ms declaration FIX. Same mode order, synthetic reference, existing instruments, NORMAL/worker0 and seven actual credits baseline. Format/capacity trials record actual format and contract.

|Stage|Environment|Continuous signal per mode|Four-mode base signal|Supplementary cycle|Source changes|
|---|---|---:|---:|---:|---|
|1 (1-1,1-2,...)|Normal unloaded|60s|240s|Up to180s|Necessary minimal changes allowed|
|2|Low load: YouTube+browsing|180s|720s|Up to180s|Prohibited|
|3|High load: foobar2000+oxmuseEngine actual DSD512+browsing|180s|720s|Up to180s|Prohibited|

Each stage supplementary cycle includes F-01–05 field requirements: formats/frame mapping/capacity/start-stop-resume/new epoch/full-partial-zero EOS/cancel-credit/errors/release-recovery/resource reclamation. Reuse48k PCM16 test; remaining17 priority formats each3s (51s signal) plus needed mode/format boundary cases without duplication. Stages2/3 also cover full field verification scope under respective loads. Stage1 evidence does not automatically waive load-specific checks. Source review and valid load-independent evidence may be reused with rationale. Safe power/removal/recovery takes precedence; impossible within time or unverified means HOLD, never PASS by omission. Do not interrupt continuous supply trials to insert supplementary scenarios.

Base signal4/12/12min, total28min with one Stage1 iteration. With each supplementary cycle up to180s, planned test composition7/15/15min(total37min). Additional Stage1 iteration base4min plus needed supplementary up to3min. Not a runtime guarantee; separately record transitions/build/install/safe recovery/analysis. No change to overall development schedule budget.

## 2. Stage1 optimization
From1-1, test full scope on integrated artifact with technique selection matrix, source scope, format/lifecycle implementation and predeclared gates. From1-2, address all missing functions/defects as well as mode performance, recording cause/hypothesis/improvement/preservation metrics, minimally modifying and retesting. Each changed artifact gets four modes60s each and needed supplementary cycle; reuse only valid equivalent evidence for change/regression scope. Predeclare and approve performance-target conflicts per [review F-04](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md), no arbitrary relaxation. Do not claim180s endurance from60s success. End once mandatory gaps and optimization objectives resolved; no endless optimization. Freeze final source/binary/runner identity and F-01–05 traceability matrix.

## 3. Stage2/3 final verification
After Stage1 completion and freeze, Stage2 then Stage3 after Stage2 passes. Preserve same final artifact, measurement boundaries, settings and load evidence. YouTube and DSD512 actually play concurrently on separate physical outputs; prove DSD512 output and overlap. Both stages run four modes180s each and full supplementary tests; record load-specific accuracy/continuity/performance/resources/transitions/errors. Separate intentional fault tests from normal absolute gate. Stop safely and recover on first mandatory failure. If source change needed return to Stage1 and reestablish prior-stage valid evidence for changed artifact before sequential progression. No optimization/rebuild in Stages2/3. Final raw evidence, bilingual results and one combined independent review. No early STEP08 general app compatibility. No claim of DAC analog/engine DSP or actual app acquisition PASS from this experiment.

## 4. Implementer directive
Revise existing plan to this approved structure and submit bilingual technique matrix, integration scope, scenario order/automation/acceptance criteria, evidence reuse rationale and actual-load confirmation method. Plan revision and source preparation authorized. Field execution not approved before completed plan/source review. Preserve frozen successful sources/binaries, no new instrument, minimize operator involvement and redundant builds. Verifier does not change product sources/build/run field tests.
