# SoundDevice — E02 development schedule

English | [한국어](E02_DEVELOPMENT_SCHEDULE_KO.md)

2026-12-10 KST. Designer approval: adopt E02 72 frames, close 64-frame refinement, hold E03–E07. Maximum total technical work budget: 18 hours. This is a ceiling, not a duration target; finish early whenever possible. Intake SHA `a6c391a79f03cecc4b8793834d9e3b9bdb5deb2d`. [Research closure](../research/R003_E02_64_CLOSURE.md) · [Development handover](E02_SHARED_PCM_HANDOVER.md) · [Constitution](../AGENTS.md).

Candidate exploration research is closed. This is a product development schedule, not a research schedule.

## 1. Objective
Direct Windows Mixer shared PCM acquisition → E02 P1 → lossless low-latency delivery to independent consumer P2. Mandatory 100% bit-perfect at agreed post-mixer boundaries, zero alteration, loss, duplication, reordering or unexplained discontinuity. Measure T01, T12, T02 and supply characteristics. 72 frames/1.5 ms is the frozen exclusive-mode baseline, not an assumption of shared-mode support or total latency.

## 2. Approved schedule
| STEP | Objective | Work budget | Cumulative budget | Status |
|---|---|---:|---:|---|
| 01 | Research closure and E02 freeze/intake confirmation | 0.5h | 0.5h | Started — records registered; original intake confirmation pending |
| 02 | Direct Windows Mixer shared PCM acquisition | 2h | 2.5h | Pending |
| 03 | Delivery prior art and public consumer contract design | 1h | 3.5h | Pending |
| 04 | P1→P2 lossless delivery implementation | 3h | 6.5h | Pending |
| 05 | PCM exactness and T01/T12/T02 end-to-end latency verification | 2h | 8.5h | Pending |
| 06 | Supported PCM format expansion and verification | 2h | 10.5h | Pending |
| 07 | Sustained stability and load verification | 1.5h | 12h | Pending |
| 08 | Actual application compatibility | 2h | 14h | Pending |
| 09 | Product build and packaging | 1.5h | 15.5h | Pending |
| 10 | Final records and public test-release preparation | 1h | 16.5h | Pending |
| Reserve | Necessary technical defect resolution | 1.5h | 18h | Unused |

Work budgets are not measured elapsed time or completion guarantees. Designer field participation and testing are included in total work; prior planning estimate about 2–4 hours, not measured. Proceed immediately upon completing a step. Prefer early completion and unused budget. Use reserve only when needed.

## 3. Cost control and verification principles
- Maximize reuse of working implementations, evidence and experiment tools; no redundant research, verification or experiments. Review relevant internet prior art before choosing new technology.
- Make only changes necessary for the objective; do not consume time merely to fill the schedule. Avoid unnecessary repeated invocations, approval fragmentation and evidence reprocessing.
- At each step state objective, estimated actual work and number of user invocations, and stop conditions. Report blockers or possible budget overruns promptly; designer decides continuation. Scope/design changes require designer approval.
- Separate implementer and independent reviewer roles. Do not omit mandatory verification. Preserve actual experiment results and measurement artifacts (PCM, ETL, QPC, CSV, logs, SHA-256) on GitHub, including failures and interruptions; distinguish transcripts from originals. Link publishable large data using stable versioned artifacts with hashes and retrieval instructions.
- Preserve E02 successful baseline; product changes in a separate development branch. No 64-frame search, E01 retest, E03–E07 work or unauthorized Windows system setting changes. Existing isolated-host and recovery rules remain.
- Actual application tests limited to supported ordinary apps and unprotected content; no anti-cheat games in test-signing state or protected content bypass. External production signing/review and production distribution approval are outside the 18-hour technical budget.
- Completion requires actual functionality and valid measurement evidence. Do not mark unverified items successful.

## 4. STEP 01 start and intake criteria
Research closure and freeze baseline documents are already registered at the intake commit. Do not rewrite them or retest. Use R20 72 frames (48 kHz PCM16 stereo exclusive event-driven, 10s×3 + 60s, 4,320,000/4,320,000 exact frames reported) as baseline; confirm intake and preservation feasibility of successful source, patches, package and actual measurement artifacts. Actual original availability, backups, rehashing and reproducible source intake are still unverified. Explicitly record gaps and do not regenerate existing artifacts. Proceed to STEP 02 when essential development-basis intake is confirmed. No shared acquisition/delivery implementation, build or measurement performed by this schedule registration.
