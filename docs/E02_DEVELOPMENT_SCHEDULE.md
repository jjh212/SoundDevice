# SoundDevice — E02 development schedule

English | [한국어](E02_DEVELOPMENT_SCHEDULE_KO.md)

2026-12-10 KST. Designer approval: adopt E02 72 frames, close 64-frame refinement, hold E03–E07. Maximum total technical work budget: 18 hours. This is a ceiling, not a duration target; finish early whenever possible. Intake SHA `a6c391a79f03cecc4b8793834d9e3b9bdb5deb2d`. [Research closure](../research/R003_E02_64_CLOSURE.md) · [Development handover](E02_SHARED_PCM_HANDOVER.md) · [Constitution](../AGENTS.md).

Candidate exploration research is closed. This is a product development schedule, not a research schedule.

## 1. Objective
**Final objective: completion of an installable, runnable SoundDevice distribution package including test signing.** Research closure, source implementation, successful compilation or release preparation alone do not complete development.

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
| 09 | Final product build, test signing and distribution packaging | 1.5h | 15.5h | Pending |
| 10 | Final distribution installation/runtime verification, artifact registration and public test-release completion | 1h | 16.5h | Pending |
| Reserve | Necessary technical defect resolution | 1.5h | 18h | Unused |

Work budgets are not measured elapsed time or completion guarantees. Designer field participation and testing are included in total work; prior planning estimate about 2–4 hours, not measured. Proceed immediately upon completing a step. Prefer early completion and unused budget. Use reserve only when needed.

## 3. Cost control and verification principles
- Maximize reuse of working implementations, evidence and experiment tools; no redundant research, verification or experiments. Review relevant internet prior art before choosing new technology.
- Make only changes necessary for the objective; do not consume time merely to fill the schedule. Avoid unnecessary repeated invocations, approval fragmentation and evidence reprocessing.
- At each step state objective, estimated actual work and number of user invocations, and stop conditions. Report blockers or possible budget overruns to the independent verifier, who decides continuation within approved scope. Scope/design changes require designer approval. Do not communicate time allocations to implementers.
- Separate implementer and independent reviewer roles. Do not omit mandatory verification. Preserve actual experiment results and measurement artifacts (PCM, ETL, QPC, CSV, logs, SHA-256) on GitHub, including failures and interruptions; distinguish transcripts from originals. Link publishable large data using stable versioned artifacts with hashes and retrieval instructions.
- Preserve E02 successful baseline; product changes in a separate development branch. No 64-frame search, E01 retest, E03–E07 work or unauthorized Windows system setting changes. Existing isolated-host and recovery rules remain.
- Actual application tests limited to supported ordinary apps and unprotected content; no anti-cheat games in test-signing state or protected content bypass. Test signing and completion of the test distribution are within the 18-hour development scope. External production signing/review and production distribution approval for ordinary Windows environments remain separate.
- Completion requires actual functionality and valid measurement evidence. Do not mark unverified items successful.

## 4. Final development completion criteria (STEP 09–10)
- Build Release x64 from final product source and create the actual distribution package. Include the driver (SYS/INF/CAT), consumer interface and receiver, required installation/removal procedures and dependencies for independent use. Follow the existing development design for the specific package format.
- Complete test signing and catalog verification of the actual distributed driver. Document certificate validity, public certificate and necessary trust setup; never distribute private keys. Do not conflate test signing with production Microsoft distribution signing.
- Install the same final distribution in an approved test environment and verify actual device loading, Windows Mixer shared PCM acquisition, lossless delivery to an independent consumer, normal stop and removal. Reuse valid prior results and perform only verification necessary for changed final paths.
- Register the actual downloadable distribution files as GitHub test-release artifacts. Record version, source commit, file SHA-256, actual verification results, installation/run/removal instructions and test-signing environment restrictions. Source, hashes and reports alone are not distribution completion.
- Development is complete only when final distribution artifacts and actual installation/runtime evidence are secured and independently verified. If mandatory criteria are unmet, record incomplete/HOLD or FAIL and remaining defects. Keep existing work budgets unchanged; use reserve only as necessary.

## 5. STEP 01 start and intake criteria
Research closure and freeze baseline documents are already registered at the intake commit. Do not rewrite them or retest. Use R20 72 frames (48 kHz PCM16 stereo exclusive event-driven, 10s×3 + 60s, 4,320,000/4,320,000 exact frames reported) as baseline; confirm intake and preservation feasibility of successful source, patches, package and actual measurement artifacts. Actual original availability, backups, rehashing and reproducible source intake are still unverified. Explicitly record gaps and do not regenerate existing artifacts. Proceed to STEP 02 with independent verifier approval when essential development-basis intake is confirmed. Track non-blocking preservation defects separately as OPEN. No shared acquisition/delivery implementation, build or measurement performed by this schedule registration.
