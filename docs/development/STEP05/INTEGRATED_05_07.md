# DSDPCM Sound Device — Integrated STEP05·06·07 directive and experiment design
[한국어](INTEGRATED_05_07_KO.md)

2026-12-10 KST. By designer instruction, consolidate the three steps into one implementation, test and independent approval unit with predefined experimental conditions and targets. Preserve all original completion criteria. This supersedes the separate progression/no early STEP07 clauses of STEP05 START.

## 1. Objective and intake
**Establish accurate, stable, lossless, lowest-latency supply in practical PCM formats; measure latency, jitter and resource costs.**
Repository jjh212/SoundDevice, branch codex/e02-product-development. Intake product f766e19df9a11219de8543c4594bd9d0513e76e5; successful script 7c12773492f1134dc1513c4cf8bb24ee42c50520 (do not rerun old E02 preflight). [STEP04 approval](../STEP04/FINAL_INDEPENDENT_REVIEW.md), intake HEAD 1a0a6cd6ba429dac0b8f5b9e80b896f862ccd2e5; adopt this directive's registration HEAD. Read [constitution](../../../AGENTS.md), [overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [schedule](../../E02_DEVELOPMENT_SCHEDULE.md), [05](DIRECTIVE.md), [06](../STEP06/DIRECTIVE.md), [07](../STEP07/DIRECTIVE.md), [public contract](../STEP03/CONTRACT.md).

## 2. Targets and judgments
Submitted R20 48kHz PCM16 stereo 72-frame baseline T01 P50/P99/max 3.0421/3.4749/4.0785 ms, jitter P99/max 0.5522/0.9919 ms. Final STEP04 three-second synthetic T12 P50/P99/max 0.0547/0.4390/0.4589 ms. Preserve original-evidence HOLD and previous intermittent failure OPEN. Targets below are reviewer engineering targets based on these submissions, not measured results or guarantees for all formats.

| Metric | Target/judgment |
|---|---|
| Accuracy | Full P1/P2 bytes/metadata/sequence 100%, zero alteration/loss/extra/duplicate/reorder; full P0 comparison where evidence exists. Absolute requirement |
| Stability | Zero unexpected FAULT/timeout/discontinuity/pops due to digital supply defects during normal supply; normal terminal accepted=published, pending/inflight=0, successful new epoch on resume. Absolute requirement |
| T01 (48k baseline) | P50 ≤3.1 ms, P99 ≤3.5 ms, max ≤4.1 ms |
| T12 (48k baseline) | P50 ≤0.10 ms, P99 ≤0.50 ms, max ≤1.0 ms |
| T02 (48k baseline) | P50 ≤3.2 ms, P99 ≤4.0 ms, max ≤5.1 ms; same-run measurement only |
| Supply jitter (48k baseline) | P99 ≤0.6 ms, max ≤1.0 ms (same R20 definition) |
| CPU/memory | Zero unnecessary regression or persistent resource leak in equivalent repeated runs; one RT PCM copy, zero RT dynamic allocation/file I/O/consumer wait. Existing cap 8 credits, 16KiB payload, 131840B retained output; changes require evidence/contract process. No prior measured absolute CPU/memory baseline, obtain comparable baseline first; report CPU time/core-normalized usage, working set/private bytes and available kernel pool/MDL cost. |
| Formats | Actual negotiation, accuracy and continuity for priority formats below; distinguish unsupported and unverified. |

Apply latency/jitter targets to equivalent normal 48k conditions. Record negotiated period and distributions separately for other formats/load; seek equal or better performance without imposing arbitrary identical limits. Absolute requirement failures FAIL. Target misses require cause, practical impact and minimum improvement assessment for reviewer decision; no arbitrary moving targets or endless optimization. Missing P0 evidence means T01/T02 HOLD, no substituted boundary or addition of separate measurements.

## 3. Experiment design
RenderCircuit.cpp 305–339 currently registers only 44.1/48k PCM16 stereo. A declared format structure is not actual support. Reviewer-proposed priority stereo targets: 44.1/48/88.2/96/176.4/192 kHz, PCM16 and PCM24-in-32. Also verify representative packed24, PCM32 integer and float32 at 48/96k; specify and verify remaining combinations required by actual consumers in the support list. Attribute mono/multichannel/other bit depths according to actual requirements and contract evidence; disclose unsupported. Exclusive first; general shared/exclusive app compatibility remains STEP08.

| Test | Condition | Verification |
|---|---|---|
| A baseline | 48k PCM16 stereo, existing 72 frames, exclusive/event, idle 60s once | Concurrent accuracy, T01/T12/T02, jitter, CPU/memory; reuse equivalent valid evidence |
| B formats | Priority and actual additional supported combinations, each 3s synthetic once, record negotiated period | Full P1/P2 and evidenced P0, latency/jitter/resources concurrently; no repeat of A combination |
| C stability | 48k baseline 60s under load once (predeclare load type/level), 3 start/stop/resume cycles, normal/partial/zero EOS, cancellation/credit error, safe device power/release/recovery boundary | Lossless uninterrupted normal supply, explicit errors, exact prefix, one completion and cleanup. Includes D-STEP04-09 branch13, D-STEP04-02/03 and D-STEP02-01. Reuse source/valid wrap evidence; no 2^32-packet prolonged test |
| D results | Reuse same originals; after correction retest impacted scope only | One A/B/C result matrix, cause/fix/evidence/residuals |

Use safe synthetic inputs/existing tools in authorized isolated host. State load and measurement tools before execution. Under load, accuracy/stability are absolute and latency distribution is recorded; no guarantee under unlimited overload. Verify power/cancel/protection only within authorized safe boundary; actual impossible tests remain HOLD. No protected-content bypass.

## 4. Execution
Reuse successful product/installation/receiver/tester/public ABI and originals first. Preserve working acquisition; correct only necessary format/defect issues. Collect common synthetic tokens, existing P1 ETL, P2 records/PCM, P0 submission QPC with exact frame mapping and CPU/memory in one test system. Judge reusable evidence first and consolidate only missing tests. Extend existing tools for necessary formats/metrics/scenarios only; no duplicate meter.
Designer and implementer own build/self-check. Consolidate necessary changes for incremental build and reuse identical artifacts. Preserve successful script/installation. Prefer one field command; document any safety-required separation. Stop on first required gate failure, preserve evidence and analyze condition; no speculative fixes/repeated builds. Retest only impact scope.
Do not bring forward STEP08's three tasks (YouTube shared, YouTube/game concurrent, exclusive noise with other DAC playing). Preserve failures and evidence-access HOLD; new experiments verify new requirements, not merely regenerate old evidence.

## 5. Completion and independent verification
Submit one bilingual GitHub report with A/B/C targets/results/differences/sample counts/judgments, supported formats, actual PCM/ETL/QPC/CSV/logs/hashes, source/install/run identity, changes and residuals. Check all original 05/06/07 criteria individually in integrated matrix. No intermediate approval requests; one integrated independent review request. Required failures/unknowns FAIL/HOLD, only nonblocking residuals OPEN separately. Reviewer decides STEP08 progression. Registration does not modify product source or successful script.
