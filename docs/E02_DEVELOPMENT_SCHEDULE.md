# Sound Device — Product development schedule
English | [한국어](E02_DEVELOPMENT_SCHEDULE_KO.md)

2026-12-10 KST, amended purpose reflected. [Approved purpose](../README.md) → [Overall implementation directive](IMPLEMENTATION_DIRECTIVE.md) → this schedule → per-step directives. Retain the original ten step identifiers and completion criteria, consolidate 05·06·07 as one execution and approval unit, and reduce the maximum work budget from 18 to 12 hours by additional designer instruction. Retain completion criteria. Preserve the [original schedule](https://github.com/jjh212/SoundDevice/blob/a43591c6f8e9b29d1228fc215ac8ef0a6980bd88/docs/E02_DEVELOPMENT_SCHEDULE.md) and [research closure](../research/R003_E02_64_CLOSURE.md) as history. This is product development, not candidate exploration research.

## 1. Overall objective
Complete an independent Windows PCM supply driver that acquires PCM played on Windows as quickly and accurately as possible at driver level and supplies it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless delivery and the lowest achievable latency. Accuracy and stability are mandatory; minimize acquisition/delivery latency and compute/memory cost. Final completion is independent verification of an actual test-signed installable/runnable distribution and GitHub test release.

## 2. Per-step objectives and schedule
| STEP | Objective | Completion criteria | Work budget | Cumulative budget | Status |
|---|---|---|---:|---:|---|
| 01 | Freeze existing successful E02 72-frame implementation and secure the actual product development basis. | Confirm successful source/patch identity and intake suitability; track residual original preservation separately | 0.5h | 0.5h | Source intake PASS / progression approved; preservation OPEN |
| 02 | Apply existing E02 direct driver-level PCM acquisition to the product and complete working acquisition. | Confirm actual P1 boundary, accuracy, continuity, format and valid evidence of preserved performance; only address missing connections; no mandatory shared mode | 0.5h | 1h | Existing acquisition progression approved |
| 03 | Establish a public consumer contract for accurate, fast delivery of acquired PCM to independent programs. | Use relevant prior art; define format, frames, buffer lifetime, synchronization, timing, error/termination and implementation approach | 0.75h | 1.75h | PASS |
| 04 | Complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2. | Actual receiver reads PCM, full P1→P2 sequence 100% exact, zero alteration/loss/duplication/reordering, normal stream control | 2.5h | 4.25h | Normal delivery accepted / progression approved; original HOLD / intermittent OPEN |
| 05·06·07 integrated | Integrated implementation and verification of PCM formats, accuracy, latency, jitter, resource cost and sustained/load/transition stability | Preserve all three original criteria; [integrated experiment design and targets](development/STEP05/INTEGRATED_05_07.md) | 4h (existing combined ceiling) | 8.25h | Integrated start approved |
| 08 | Establish actual acquisition and independent consumption compatibility for browsers, games, streaming and music playback. | Sustained acquisition/delivery in supported ordinary real apps; verify endpoint routing and conditions preventing duplicate playback/feedback; disclose failures, unknowns and limits | 1.5h | 9.75h | Pending |
| 09 | Complete an actual independently installable Release x64 test-signed distribution package. | Final-source build, SYS/INF/CAT, independent receiver, public contract, necessary dependencies and install/removal instructions; verify signature/catalog | 1h | 10.75h | Pending |
| 10 | Complete actual installation, execution, removal and downloadable test distribution of the final package. | Same package loads device, acquires PCM, delivers losslessly, stops/removes normally; actual GitHub test-release files, hashes, results and independent approval | 0.75h | 11.5h | Pending |
| Reserve | Address technical defects necessary to complete the objective | Use only for actual necessary defects | 0.5h | 12h | Unused |

Keep each step's objective identical to its directive. Reuse valid existing evidence meeting completion criteria; no unnecessary reimplementation or retesting. If existing E02 working acquisition already meets STEP 02 requirements, progress to STEP 03 with verifier approval without additional implementation.

## 3. Cost and progression
12 hours is a ceiling, not a target duration or completion guarantee. Designer field participation/testing is included; the prior 18-hour plan's estimate of about 2–4 hours was not measured; no separate field participation time is established for the revised budget. Record actual elapsed time only when established. Prefer early completion; reserve only as needed.
At step start, verifier manages objective, estimated actual work, designer invocation count and stop conditions. Do not put budget allocations in implementer directives. No step fragmentation, unnecessary separate approvals, repeated executions or evidence reprocessing. On completion, verifier decides next step immediately and tracks non-blocking OPEN separately. Involve designer only for actual design/scope changes or essential field actions.

## 4. Mandatory preservation and verification
Follow the [overall directive](IMPLEMENTATION_DIRECTIVE.md) and [constitution](../AGENTS.md). Preserve E02 72-frame success; no E01 retest, 64-frame search, E03–E07 restart, return to high-latency loopback or mandatory shared mode. Distinguish verifying actual support from mandating a means.
Preserve actual PCM, ETL, QPC, CSV, logs, SHA-256, failures and interruptions. Link large publishable evidence as stable versioned artifacts; do not disclose personal data, protected material or signing private keys. Maintain isolated test, recovery and build approval boundaries; no unauthorized system changes. Real app tests are limited to supported ordinary apps and unprotected content; no anti-cheat game tests in test-signing state or protected-content bypass.
Do not mark unmeasured performance/support PASS. Actual final verification and test signing/test distribution are within this schedule; external production signing/review/release remain separately approved work.

## 5. Intake status
Preserve STEP 01 existing 36/36 source PASS and progression approval. Track residual D-STEP01-01, 02 and 05 in product-branch defect register. Preserve STEP 02 prior start-approval history but do not use superseded mandatory shared acquisition instructions under amended purpose. Do not start new implementation before the amended per-step directive applies. Schedule registration is not a new test, build, product-source change or performance approval.

## 6. Designer consolidation instruction (2026-12-10)
Consolidate STEP05·06·07 into one implementation, test and review. Retain prior 4h combined allocation only as a ceiling; remove separate stage tests/approvals and duplicate work. No new numerical budget was specified by designer, so retain overall 12h ceiling. STEP04 actual approximately 4h (designer report), approximately 1.5h over; total actual elapsed unknown. Keep three STEP08 improvement tasks in that stage. [Integrated directive and targets](development/STEP05/INTEGRATED_05_07.md) supersede separate progression clauses in STEP05 START.
