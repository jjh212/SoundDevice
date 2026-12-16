# Sound Device — Product development schedule
English | [한국어](E02_DEVELOPMENT_SCHEDULE_KO.md)

## Current progression — 2026-12-16 KST, designer approved

Retain the product objective and STEP 01–10 completion criteria. The four modes use the proportional 32-frame reference at 48 kHz and the connection-time stability policy below. Carry forward completed tests and approvals. SH03 diagnosis is complete. The 12 hours below remain the WASAPI work budget. The designer's target is to complete the Sound Device test release and its independent verification by the end of 2026-12-16 KST. Each step retains its completion criteria.

| Scope | Confirmed status and pinned evidence | Remaining work |
|---|---|---|
| STEP 01–04 | Successful source intake, R20 direct-acquisition scope, public PCM contract design, and normal independent-receiver delivery evidence accepted. [STEP 01–04 review records](https://github.com/jjh212/SoundDevice/blob/f5dfa7d9b6f96e127f575ac2de858ec0b0693b17/docs/development/README.md) | Carry forward existing approvals. Track original-evidence preservation and independent confirmation OPEN in the existing records, and verify behavior of paths changed in the final candidate. |
| STEP 05–07 | Earlier measurements, eight rates × 180 seconds, PCM16 stereo exclusive event-driven measurements, P01 8/8. [Independent review](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/STEP05/PROBLEM_REFINEMENT/FINAL_RESULT.md) | Reuse valid evidence and verify the format, continuity, lifecycle, load and recovery scope affected in the final candidate. Preserve the U01-R2 high-load failure record. |
| STEP 08 — shared SH03 | Single 48 kHz float32 stereo H=S=32f, 30-second diagnostic passed P01 and core rollback. [Independent review](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) | Delivery diagnosis complete. Carry forward the evidence into integration. |
| STEP 08 — Golden, integration and compatibility | ASIO v1.1.0 and WASAPI exclusive v1.0.0 algorithms each have cumulative P01 32/32. Carry forward the existing app-shared and Windows-shared results. [Golden registry](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/CAPTURE_MODE_GOLDEN_REGISTRY.md) | Pin the integrated source, SYS and DLL identities implementing the approved policy. Verify A06-03–06 natural ASIO playback, ownership preservation and later-request rejection in both directions, and supply in a new epoch after release. Check normal-build runtime and remaining STEP 08 app, routing and format transitions. Add only field measurements required by the existing evidence and integration changes. [Detailed ASIO schedule](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/SCHEDULE.md) |
| STEP 09 | Final package pending. [STEP 09 directive](https://github.com/jjh212/SoundDevice/blob/f5dfa7d9b6f96e127f575ac2de858ec0b0693b17/docs/development/STEP09/DIRECTIVE.md) | Prepare the Release x64 test-signed package from approved final source and verify the public contract, independent receiver, installation/removal instructions, signature, catalog and hashes. |
| STEP 10 | Final test release pending. [STEP 10 directive](https://github.com/jjh212/SoundDevice/blob/f5dfa7d9b6f96e127f575ac2de858ec0b0693b17/docs/development/STEP10/DIRECTIVE.md) | Verify installation, device load, lossless supply, normal stop and removal with the same package. Register downloadable files, identity, hashes and test limits, and complete independent verification. Production signing and release require separate approval. |

Cumulative mode results apply within the scope of their evidence. Judge final package integration from evidence for that package. Carry forward E02 R-series, SUB, HQ and U01 evidence. Adaptive supply research follows the shared success baseline freeze and adds no prerequisite to product test distribution. [Adaptive research roadmap](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/TRANSIT_ADAPTIVE_RESEARCH_ROADMAP.md)

## Adaptive supply development order

**Designer decision — 2026-12-16 KST.** Use 32 frames at 48 kHz as the reference and scale proportionally with sample rate. At connection, preserve the actual host-supplied frame count `H`. When the host supplies the 32-frame family and delivery is stable, use `S=H`. A larger period can be selected at connection for stability. Frame-count targets below the 32-frame reference are outside refinement scope. Record total latency separately at boundaries supported by evidence.

- **Exclusive — ASIO and WASAPI.** The application's request starts negotiation. If stable delivery at the actual `H` is difficult, **renegotiating a larger `H` with the application takes priority**. After successful renegotiation, deliver the new actual `H` as `S=H`. If renegotiation is unavailable and the existing `H` packets can be acquired losslessly, group consecutive `H` packets for delivery as `S=kH`. The aggregation factor `k` is variable and determined at connection. `S=2H` is the case `k=2`. Preserve the incoming `H`, PCM values and order.
- **Shared — app-selected and Windows default-output shared.** At connection, evaluate a stable request period with an adaptive test. Request that period from the Windows audio engine where negotiation permits. Deliver the actual host-supplied `H` as `S=H`.

The purpose of adaptive supply is stable PCM delivery across PCs with different CPU performance and timer, scheduling, and completion delays. Use observed delivery to adjust `T/x` and wake lead within validated safety bounds. Apply the same lossless, continuous-delivery and clean-termination criteria. [Designer-approved objective](../README.md#objectives-and-priorities)

1. Confirm the four modes' 32-frame-reference pass evidence and carry forward existing approvals.
2. Record the variables and adopted mode-specific values in Git.
3. Develop adaptive T/x and automatic variable control from that inventory.
4. Test the adaptive implementation against each mode's approved baseline.

Keep the schedule, experiments, implementation, tests and review evidence in remote Git. [Variable baseline](https://github.com/jjh212/SoundDevice/blob/b14b5b61d559e9c1099f50a7e0718ecfb14903a0/docs/development/STEP08/ADAPTIVE_SUPPLY_VARIABLE_BASELINE_KO.md)

---

2026-12-10 KST, amended purpose reflected. [Approved purpose](../README.md) → [Overall implementation directive](IMPLEMENTATION_DIRECTIVE.md) → this schedule → per-step directives. Retain the existing 10 steps and reduce the maximum work budget from 18 to 12 hours by additional designer instruction. Retain completion criteria. Preserve the [original schedule](https://github.com/jjh212/SoundDevice/blob/a43591c6f8e9b29d1228fc215ac8ef0a6980bd88/docs/E02_DEVELOPMENT_SCHEDULE.md) and [research closure](../research/R003_E02_64_CLOSURE.md) as history. This is product development, not candidate exploration research.

## 1. Overall objective
Complete an independent Windows PCM supply driver that acquires PCM played on Windows as quickly and accurately as possible at driver level and supplies it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless, reliable delivery. Once the approved supply baseline is met, prioritize supply stability and reduce compute and memory costs while preserving it. Final completion is independent verification of an actual test-signed installable/runnable distribution and GitHub test release.

## 2. Per-step objectives and schedule
| STEP | Objective | Completion criteria | Work budget | Cumulative budget | Status |
|---|---|---|---:|---:|---|
| 01 | Freeze existing successful E02 72-frame implementation and secure the actual product development basis. | Confirm successful source/patch identity and intake suitability; track residual original preservation separately | 0.5h | 0.5h | Source intake PASS / progression approved; preservation OPEN |
| 02 | Apply existing E02 direct driver-level PCM acquisition to the product and complete working acquisition. | Confirm actual P1 boundary, accuracy, continuity, format and valid evidence of preserved performance; only address missing connections; no mandatory shared mode | 0.5h | 1h | Preserve start-approval history; apply amended directive |
| 03 | Establish a public consumer contract for accurate, fast delivery of acquired PCM to independent programs. | Use relevant prior art; define format, frames, buffer lifetime, synchronization, timing, error/termination and implementation approach | 0.75h | 1.75h | Pending |
| 04 | Complete lossless, stable delivery of acquired PCM from P1 to independent consumer P2 at the approved supply baseline. | Actual receiver reads PCM, full P1→P2 sequence 100% exact, zero alteration/loss/duplication/reordering, normal stream control | 2.5h | 4.25h | Pending |
| 05 | Establish PCM accuracy, actual latency, supply characteristics and resource cost of integrated acquisition/delivery. | 100% accuracy at defined boundaries; measured T01/T12/T02 and distributions where evidence exists, supply jitter and compute/memory recorded; preserve valid performance | 1.5h | 5.75h | Pending |
| 06 | Complete acquisition and lossless delivery compatibility for PCM formats needed in actual use. | Verify accuracy and continuity per actual supported format; disclose unsupported formats; no unnecessary format hardcoding or conversion | 1.5h | 7.25h | Pending |
| 07 | Secure stable lossless supply under sustained playback, load and stream transitions. | Zero unexplained normal-supply discontinuities and pops caused by digital supply defects; jitter/resources recorded; verify start/stop/resume/error/release | 1h | 8.25h | Pending |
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
