# Sound Device — Product development schedule
English | [한국어](E02_DEVELOPMENT_SCHEDULE_KO.md)




## 2026-12-16 latest decision — SH01 shared-mode implementation authorized
[Minimum-period contract and 24-case matrix directive](development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE.md). Candidate0.5ms, minimum32f@48k rate-scaled, S=H. STEP01 contract/1f check→STEP02 8rate×32/48/64f30s each one command→STEP03 select induction policy after independent review. Preserve68f/exclusive Goldens;24 common engine cases for both shared routes, no extra trials. A06-03–06/final integration pending.

## 2026-12-16 latest decision — exclusive algorithm Golden freeze
[Exclusive algorithm versions](development/EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE.md). ASIO v1.1.0 and WASAPI-EX v1.0.0 algorithm Goldens, each cumulative P01 32/32. Final single-binary integration/identity and detailed intermediate H tests deferred. Preserve successful binaries/shared Goldens. Shared design discussion next; A06-03–06 pending.

## 2026-12-16 latest decision — ASIO refinement closed; shared-mode design discussion next
[Selected policies and closure](development/ASIO/A04_V11_REFINEMENT_CLOSURE.md). Cumulative P01 32/32, rc.1 29 cases, rc.2 1, rc.4 2. End further performance trials. Single-DLL integration/Golden v1.1.0 pending; preserve current Goldens. Discuss both shared modes' rate-scaled 64f@48k reference and actual H=S negotiation policy with designer before implementation. A06-03–06 pending. Supersedes older restart sequence below.

## 2026-12-15 subsequent designer decision — ASIO v1.1.0 first (latest)
**Next work: [ASIO rate-dependent minimum negotiation and integrated 32-condition field test](development/ASIO/A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE.md).** Preserve A04 Adaptive Golden, eight rates × four families each30s in one run. Resume A06-03–06 after independent candidate disposition. Preserve four Golden baselines and success evidence. This decision supersedes the previous restart order below.

## Latest intake and next restart — 2026-12-15 (supersedes historical status table and all-mode68f wording)
**Today's close: A06-02-R3 adoption and four independent Golden baselines. Next A06-03 — ASIO standalone evidence intake.** [Handover](development/CAPTURE_HANDOVER_20261215.md) · [Golden registry](development/CAPTURE_MODE_GOLDEN_REGISTRY.md) · [Detailed schedule](development/ASIO/SCHEDULE.md).
Current shared two S=68f@48k proportional; WASAPI exclusive/ASIO S=H. Distinguish existing1ms and approved R3 H32 0.5ms candidate exception. Earlier status table historical; current below. Preserve original10 STEP objectives/completion criteria and historical budgets. No further test/implementation today.
|Stage|Current status/next work|
|---|---|
|STEP01–07|Inherit existing development/success evidence; track residual scope in existing docs; no restart of early stages|
|STEP08 T01/T02|Inherit successful delivery, preserve shared Golden, compatibility OPEN|
|ASIO A01–A05|Existing approvals/A04 adaptive/A05 evidence, actual app raw/P0 OPEN|
|A06-01|Source review PASS, no change required|
|A06-02|R3 H32 8/8 adopted, prior1ms24/24 preserved; not same final binary integrated PASS|
|A06-03|**Next restart** — inherit ASIO evidence/check integration impact, only necessary standalone30s|
|A06-04|WASAPI first owner/late ASIO refusal|
|A06-05|ASIO first owner/late WASAPI refusal|
|A06-06|Release/new epoch recovery, reuse evidence|
|Remaining STEP08|Review scope after A06; no automatic wholesale old T03–T08|
|STEP09|Package pending|
|STEP10|Final install/run/remove/test release pending|
Independent Golden versions ASIO v1.0.0 / WASAPI-EX v1.0.0 / WASAPI-SH v1.0.0 / WIN-SH v1.0.0. No repeat successful cases, extra load or new numeric gate. Transition to patent review; not release/standard enactment.

2026-12-10 KST, amended purpose reflected. [Approved purpose](../README.md) → [Overall implementation directive](IMPLEMENTATION_DIRECTIVE.md) → this schedule → per-step directives. Retain the existing 10 steps and reduce the maximum work budget from 18 to 12 hours by additional designer instruction. Retain completion criteria. Preserve the [original schedule](https://github.com/jjh212/SoundDevice/blob/a43591c6f8e9b29d1228fc215ac8ef0a6980bd88/docs/E02_DEVELOPMENT_SCHEDULE.md) and [research closure](../research/R003_E02_64_CLOSURE.md) as history. This is product development, not candidate exploration research.

## 1. Overall objective
Complete an independent Windows PCM supply driver that acquires PCM played on Windows as quickly and accurately as possible at driver level and supplies it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless delivery and the lowest achievable latency. Accuracy and stability are mandatory; minimize acquisition/delivery latency and compute/memory cost. Final completion is independent verification of an actual test-signed installable/runnable distribution and GitHub test release.

**Current design — designer decision 2026-12-13.** FIX all modes at 68f referenced to 48kHz (1.416667ms); round-half-up mapping to actual negotiated rate; retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate. Measure, record and compare all P02–P06; end cumulative individual gates and sequential refinement. Prioritize supply stability among qualifying candidates, then latency and resource efficiency. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements.

68f passed P01 8/8 in 30s selection; final measured verdict pending for eight rates ×180 continuous seconds (24 min). No per-mode repetitions. STEP08 combines actual app compatibility and real-use validation against final STEP05–07 measurements. Require P01 100% and compatibility, measure and compare P02–P06; mark T01/T02 unmeasured without P0 evidence.

## 2. Per-step objectives and schedule
| STEP | Objective | Completion criteria | Work budget | Cumulative budget | Status |
|---|---|---|---:|---:|---|
| 01 | Freeze existing successful E02 72-frame implementation and secure the actual product development basis. | Confirm successful source/patch identity and intake suitability; track residual original preservation separately | 0.5h | 0.5h | Source intake PASS / progression approved; preservation OPEN |
| 02 | Apply existing E02 direct driver-level PCM acquisition to the product and complete working acquisition. | Confirm actual P1 boundary, accuracy, continuity, format and valid evidence of preserved performance; only address missing connections; no mandatory shared mode | 0.5h | 1h | Preserve start-approval history; apply amended directive |
| 03 | Establish a public consumer contract for accurate, fast delivery of acquired PCM to independent programs. | Use relevant prior art; define format, frames, buffer lifetime, synchronization, timing, error/termination and implementation approach | 0.75h | 1.75h | Pending |
| 04 | Complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2. | Actual receiver reads PCM, full P1→P2 sequence 100% exact, zero alteration/loss/duplication/reordering, normal stream control | 2.5h | 4.25h | Pending |
| 05 | Establish integrated acquisition/delivery performance | 68f P01 100%, measure all P01–P06 | 1.5h | 5.75h | Final measured verdict pending |
| 06 | Complete PCM format compatibility | Actual supported-format accuracy/continuity, 68f mapping, disclose unsupported, no conversion | 1.5h | 7.25h | Integrated review pending |
| 07 | Secure stability under sustained playback/load/transitions | Eight rates ×180s P01 8/8, P02–P06 recorded, verify existing valid load/lifecycle/recovery evidence | 1h | 8.25h | Final measured verdict pending |
| 08 | Real app compatibility and STEP05–07 real-use performance validation | Eight scenarios 180s each (24min observation), live bit-depth/sample-rate change and recovery, concurrent exclusive use of distinct endpoints, format/routing/exclusive priority/restoration/isolation, P01 100%, all P02–P06 measured and compared with final baseline, disclose limits | 1.5h | 9.75h | Start authorized |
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

## 2026-12-14 ASIO branch and schedule change
Inherit WASAPI T01/T02 normal-delivery PASS. Defer STEP08 T03–T08; apply [ASIO A01–A05 catch-up and A06 integration schedule](development/ASIO/SCHEDULE.md). Preserve original ten STEP IDs and evidence; above budget is retained as prior WASAPI schedule, ASIO estimate separate/provisional. Resume T03 after A05 independent approval.


**2026-12-16 designer decision — SH01-rc.2:** [Direct reuse of proven exclusive R3 and eight-rate H32 measurement](development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE.md). Initial rc.1 24-condition measurement complete, adoption withheld. Retain H32 target, 0.5ms and S=H; eight conditions, 30s each, one execution; preserve existing Goldens. Relaxation to H48/H64 only by designer after H32 refinement review. No new algorithm or unnecessary retests. Supersedes prior SH01 target selection rule.


## 2026-12-16 designer decision — Sound Device adaptive supply follow-up research
[Research roadmap](development/TRANSIT_ADAPTIVE_RESEARCH_ROADMAP.md). H=S foundation, adaptive T/x and adaptive sample-frame configuration. Research after current H32 P01 completion, stability refinement and successful Golden freeze; compare with fixed baselines. Current SH01-rc.3 and existing mandatory integration/distribution verification scope unchanged.


## 2026-12-16 — SH01 cumulative H32 8/8 successful policies approved
[Independent review and refinement baseline](development/STEP08/SH01_H32_BASELINE_REVIEW.md). Six rc.2 + one rc.3 + one rc.5, all final internal debt0. H29 FIFO0 success is trace-only isolated candidate; ordinary product contract and single integrated binary verification incomplete. Next stability refinement plan, then Golden freeze and adaptive research. Protect successful policies; no automatic extra tests/promotion.


## 2026-12-16 — SH02 shared H32 stability refinement start
[Directive](development/STEP08/SH02_H32_STABILITY_REFINEMENT_DIRECTIVE.md). Protect H32 successful policies, integrate FIFO trace/nontrace, one evidence-based stability candidate. Common change: eight rates each30s one run; limited change: affected cases only. P01 mandatory and P02–06 comparison. Adaptive research/Golden promotion after verdict.


## 2026-12-16 — SH02 verdict and SH02-R2
[Selection and delivery boundary directive](development/STEP08/SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE.md). Same SYS8/8 exact, P01 5 PASS/3 HOLD. Reject common lead, approve only384/256 debt-only lead, restore other seven. Approve FIFO commonization source. Next isolate added P2 gaps; if needed48k/32f30s new boundary diagnostics only. Golden and adaptive research after verdict.


## 2026-12-16 — Development close and current resumption record
[Current verifier handover](development/CAPTURE_HANDOVER_20261216.md). Resume with SH02-R2 result review. Updated [refinement registry](development/SUPPLY_REFINEMENT_ELEMENT_REGISTRY.md) and [adaptive roadmap](development/TRANSIT_ADAPTIVE_RESEARCH_ROADMAP.md). Connection-scoped contract follow-up research after Golden. Existing directive and required integration/distribution schedule retained. No additional test/product change today.
