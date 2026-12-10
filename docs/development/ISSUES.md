# Product development defect, failure and interruption register

English | [한국어](ISSUES_KO.md)

Preserve initial findings and append remediation/rechecks. Distinguish development defects, measured FAIL and evidence-insufficient HOLD.

| ID | Step | Defect / observation | Status | Required action |
|---|---|---|---|---|
| D-STEP01-01 | STEP 01 | Actual successful patch and E02 package absent from Git; development basis intake incomplete | OPEN / HOLD | Obtain existing original patch/package and establish actual E02 development basis identity; no retest |
| D-STEP01-02 | STEP 01 | 23 original R20 measurement files not received/registered; hashes/transcripts only | OPEN / HOLD | Preserve/register existing originals and verify hashes; no new experiments for missing raw data |

Evidence: [STEP 01 independent review 01](STEP01/REVIEW.md) · [Implementer intake blocker](../E02_STEP01_INTAKE.md). No new product performance trial has occurred, so no new performance FAIL is recorded. Track development basis intake separately from raw data preservation; do not delete or close unresolved defects.

## Historical research failures and interruptions
- [R21 64-frame FAIL](../../experiments/E01_E02/20261210/R21_RESULT.md) — preserve failure, refinement closed.
- [E03 field interruption](../../experiments/E03/20261210/FIELD_ATTEMPT_151128.md) — historical HOLD, PCM unmeasured.
- [Research closure](../../research/R003_E02_64_CLOSURE.md) — E03–E07 on hold, do not resume old research.

Link subsequent defects and remediation to actual observations, artifacts, reviewer verdicts and pinned commits. Never conceal failures or overwrite initial failures with later retest success.

## Implementer follow-up after original receipt (2026-12-10)
| ID | Observation and remediation | Status |
|---|---|---|
| D-STEP01-01 | Actual ZIP received, SYS hash matches, E02 patch 5/5 and upstream 31/31 match. Register product source | Implementer remediation complete / independent re-review pending |
| D-STEP01-02 | 23/23 originals received and hash-matched, five actual files registered; remaining actual sharing incomplete | Partially resolved / OPEN |
| D-STEP01-03 | Batch tool-call limit and cross-repository Blob direct reference 422. Grouped registration and SHA comparison | Resolved |
| D-STEP01-04 | Reviewer commit advanced HEAD during registration, initial registration failed. Integrate on latest HEAD preserving review | Resolved |
| D-STEP01-05 | Large publishable artifact upload tool limited; originals with private information cannot be public | OPEN |

[Implementation result](STEP01/RESULT.md) · [Evidence](STEP01/EVIDENCE.md). Retain initial independent HOLD; no final approval before re-review.

## Independent recheck 02
Target e9f17440b470903353c3358d7d1b35f9d2e2d28f. [Reviewer record](STEP01/REVIEW_02.md). D-STEP01-01 source 36/36 PASS, package independent verification/sharing OPEN. D-STEP01-02 registered files 5/5 rehashed PASS (4 of 23 listed plus ledger itself); remaining 19 and overall raw evidence independent verification/sharing OPEN. D-STEP01-05 large original access/sharing OPEN. Preserve implementer 03/04 remediation records. Overall HOLD; designer decides separate tracking and STEP02 progression. No new experiment needed.

## Verifier progression approval (2026-12-10)
By designer delegation, [STEP01 progression approval](STEP01/PROGRESSION.md): source basis PASS, STEP02 authorized. D-STEP01-01 binary preservation/independent verification, D-STEP01-02 raw evidence and D-STEP01-05 sharing remain separately tracked OPEN. Preserve prior HOLD and initial failures. No repeat experiments.

## Artifact preservation follow-up (2026-12-10)
Retain independent review and progression authorization. D-STEP01-01: source PASS; package original hash matches (implementer), restricted access/independent check OPEN. D-STEP01-02: 23/23 originals match, three more actual files registered (7/23 plus ledger), existing timing ZIP 8/8 byte match; remaining sharing OPEN. D-STEP01-05: public ZIP upload and stable private access OPEN. Initial registration failed when reviewer advanced HEAD; re-register on latest HEAD preserving authorization (D-STEP01-04 follow-up, resolved). [Evidence](STEP01/EVIDENCE.md). No product code changes or new experiments. STEP02 authorization unaffected.

## STEP02 self-check residual items (2026-12-10)
Product `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [Actual result and source evidence](STEP02/RESULT.md). Not an observed failure of normal R20 full-packet acquisition. No new trial.
| ID | Source observation and unverified risk | Status / follow-up |
|---|---|---|
| D-STEP02-01 | SetRenderPacket ignores Flags/EosPacketLength; ProcessPacket acquires entire packet, no separate submission status. Missing/late submission, partial EOS/transition accuracy unverified | OPEN / STEP03 contract, STEP04 connection, STEP07 verification; independent reviewer decides stage allocation |
| D-STEP02-02 | ETW result ignored, sample file-save initialization failure and buffer-exhaustion loss risk. Not a P2 guarantee | OPEN / STEP03/04 actual delivery/error contract and review removal/isolation of unnecessary file I/O; retain protection restriction |
Preserve STEP01 issues and approval. Product source 38/38 identical. Do not mark as new measured FAIL or independent PASS.

## STEP02 independent review and progression (2026-12-10)
[Independent review](STEP02/REVIEW.md): PASS for existing normal R20 full-packet direct acquisition; STEP03 authorized. D-STEP02-01/02 OPEN assignments confirmed (STEP03 contract, STEP04 actual connection/error handling, 01 also STEP07 runtime verification). New D-STEP02-03 OPEN: inherited virtual microphone circuit and INF registration confirmed; exclude from STEP03 consumer contract, remove unnecessary exposure in STEP04, verify STEP09/10 package/installation. Preserve normal acquisition and frozen originals. No new experiment.

## STEP03 contract incorporation (2026-12-10)
[Public PCM consumer contract v1](STEP03/CONTRACT.md) · [Precedents/selection](STEP03/RESULT.md). D-STEP02-01: submission validity/length/EOS/order/failure contract incorporated; STEP04 remediation and STEP07 verification OPEN. D-STEP02-02: async Direct I/O, explicit error/credits/protection and ETW/file exclusion incorporated; STEP04 implementation OPEN. D-STEP02-03: virtual microphone excluded; STEP04 exposure removal and STEP09/10 verification OPEN. Preserve prior independent approval/defect history. Single session/source, no-credit terminal, cap derivation and actual performance/protection/recovery recorded as design limitations and later verification; not new measured FAIL/PASS. STEP04 not started.

## STEP03 independent review and progression (2026-12-10)
[Independent review](STEP03/REVIEW.md): public consumer contract v1 design PASS, STEP04 authorized. D-STEP02-01/02/03 contract coverage confirmed, actual implementation resolution OPEN. STEP04 verify valid packets, protection, MDL/request lifetime, control-device/ACX lifetime and actual independent receipt. STEP08 verify app compatibility with single source/epoch/pre-ARM. Prior STEP01 OPEN remains. No new experiment.

## STEP04 implementation candidate and actual verification HOLD (2026-12-10)
[Result](STEP04/RESULT.md) · [Evidence](STEP04/EVIDENCE.md) · [Review request](STEP04/REVIEW_REQUEST.md). Source `8be6e8fa9f1d207958ee165fccac5e8acff19c70`. D-STEP02-01/02/03: implementer source remediation candidates registered; remain OPEN until actual build/runtime and independent review. D-STEP04-01: Windows build, full actual P1/P2 comparison and normal stream control unverified because WDK/ACX runtime unavailable — HOLD. Not a new measured FAIL/PASS. Preserve STEP01 residuals and prior approval history. STEP05 progression not requested.

## STEP04 independent source review (2026-12-10)
[Independent review](STEP04/REVIEW.md) · [Continuation directive](STEP04/CONTINUE.md). Overall HOLD, STEP05 not authorized. D-STEP04-01 build/runtime HOLD retained. D-STEP04-02 OPEN: OPEN session D0 loss termination omitted (source contract mismatch). D-STEP04-03 HOLD: verify terminal publication vs drain/cancellation completion race. Prior STEP01 and STEP02 OPEN retained. No new measurements.

## STEP04 assigned remediation candidates and execution preparation (2026-12-10)
[Remediation result](STEP04/CONTINUE_RESULT.md) · [Evidence](STEP04/CONTINUE_EVIDENCE.md) · [Field preparation](STEP04/FIELD_RUN.md) · [Recheck request](STEP04/RECHECK_REQUEST.md). Product `05867ec1651afa35396be3f29621fb06ccf02fd5`, script `784b4f8541a449aeff8dd31f02d643cd18468e1d`. D-STEP04-02 remains OPEN: source candidate for D0 loss termination including OPEN. D-STEP04-03 remains HOLD: drain reservation latch/STOP epoch protection source candidate, actual races unverified. D-STEP04-01 HOLD: integrated build/field preparation registered, no actual execution. Preserve reviewer HOLD/STEP05 nonapproval and STEP01/02 OPEN history.

## STEP04 remediation recheck and build scope correction (2026-12-10)
[Recheck](STEP04/RECHECK.md) · [Minimum build directive](STEP04/FIELD_SCOPE.md). D-STEP04-02/03 source remediation acceptable, runtime race/power OPEN/HOLD. D-STEP04-01 runtime HOLD. Existing dual-build Field execution not authorized; reduce to one test build. Final product build at STEP09. STEP05 not authorized. Preserve prior records.

## STEP04 naming and minimum test preparation (2026-12-10)
[Result/self-check/single field procedure](STEP04/FIELD_MINIMUM.md) · [Independent recheck request](STEP04/FIELD_RECHECK_REQUEST.md). Product `519c78c05c3fd7150df8f7b303c9487e4e9e4275`, script `8efcf18130942add0a6cbbc9665539b5ea0d88fd`. Apply designer-approved names in source, preserve internal identifiers/PCM/ABI. Prior dual build remains disapproved; prepare one synthetic incremental test build and identity-matched artifact reuse. D-STEP04-01 actual Windows build/runtime/displays HOLD, retain D-STEP04-02/03 actual power/race and prior STEP01/02 OPEN/HOLD. No field execution approval. STEP09 final build and STEP10 actual release display verification retained.

## STEP04 field attempt 01 (2026-12-10)
[Independent record](STEP04/FIELD_ATTEMPT01.md). D-STEP04-04 OPEN: extracted raw blob mismatch, safe SOURCE interruption. Existing driver/recovery identity confirmed; no build/install. Restore raw blobs then resume same procedure. Prior HOLD retained.

## STEP04 field attempt 02
[Actual compilation correction directive](STEP04/BUILD_FIX.md). D-STEP04-04 field recovery 44/44 succeeded (reusable procedure separate); D-STEP04-05 OPEN kernel/VC header conflict; D-STEP04-06 OPEN undeclared FLOAT identifiers. Build FAIL, no install, prior HOLD.

## STEP04 compilation remediation candidate (2026-12-10)
[Result and independent recheck request](STEP04/BUILD_FIX_RESULT.md). Product `73266da35bff3eb7caa43dc8e16f58c2a69b961a`, script `c0efee4aa18f1ab649909d186e6a221f8e39efea`. D-STEP04-05/06 source remediation registered, actual resolution of eight errors/30 warnings OPEN. D-STEP04-04 raw blob restoration included, actual validation OPEN. No build/install/run. Retain prior HOLD and STEP05 nonapproval.

## STEP04 field attempt 03
[Consumer compilation correction](STEP04/USER_BUILD_FIX.md). D-STEP04-04/05/06 field PASS: source 44/44, driver errors/warnings 0/0, 8.70s. D-STEP04-07 OPEN: PcmClient.h C2872 x3. No installation, STEP04 HOLD.

## STEP04 user-mode compilation remediation candidate (2026-12-10)
[Result and independent recheck request](STEP04/USER_BUILD_FIX_RESULT.md). Product `0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`, script `68505bc6c483400f80f53bbcd42a8e34d1c210d2`. Retain actual PASS D-STEP04-04/05/06. D-STEP04-07 qualify three Unknown references, OPEN pending user compilation. Reuse successful driver `73266da35bff3eb7caa43dc8e16f58c2a69b961a` only after original manifest and actual SYS/INF identity match, remove driver rebuild path. No actual build/install/test; retain STEP04 HOLD and STEP05 nonapproval.

## STEP04 field attempt 04
[SYS resource linkage correction](STEP04/RESOURCE_BUILD_FIX.md). D-STEP04-07 PASS: both user tools compiled, verified driver reuse/sign/install successful. D-STEP04-08 OPEN: missing Resources.rc project linkage and SYS version resource. PnP/service names correct, PCM test not run, prior driver restored PASS. STEP04 HOLD.

## STEP04 SYS version resource connection candidate (2026-12-10)
[Result and independent recheck request](STEP04/RESOURCE_BUILD_FIX_RESULT.md). Product `021614ae722d5e23dad35bc5f86e7248296d4587`, script `9ea0b400a6d5b1eb9d3479df32af9171dead56f0`. Retain prior PASS D-STEP04-04/05/06/07. D-STEP04-08 ResourceCompile connection, unsigned/signed actual PE/five version checks, incremental driver build and verified successful user EXE reuse prepared. OPEN pending actual RC/LINK, resources, install/test. Retain STEP04 HOLD and STEP05 nonapproval.

## STEP04 field attempt 05 and verifier replacement
[Handover](STEP04/HANDOVER.md). D-STEP04-08 actual resource/naming PASS; build/sign/install/recovery PASS. New actual PCM regression: 144 submitted, P1/P2 0/0, terminal 6/6, fault packet 1. Exact failing predicate in new submission gate unconfirmed. D-STEP04-01 delivery unmet, STEP04 HOLD. Stop new tests/correction directives; successor judgment. Preserve prior defects and first failure.

## STEP04 successor independent decision (2026-12-10)
[Correction directive](STEP04/PCM_REGRESSION_FIX.md). D-STEP04-09 OPEN / actual normal PCM supply failure: 144 submitted, P1/P2 0/0, StateFault / ReasonSubmissionInvalid, fault packet 1; exact predicate unconfirmed. Preserve D-STEP04-08 PASS and prior PASS; D-STEP04-01 delivery unmet. Minimal correction authorized, field rerun not approved. STEP04 HOLD, STEP05 not approved.

## STEP04 replacement implementer independent review
[Review and continuation directive](STEP04/IMPLEMENTER_FIX_REVIEW.md). Candidate eb24ab55a5c490761c9f7465c6cac94c87b08d0a. D-STEP04-09 OPEN: first-packet registration/consumption mismatch not resolved; Field script still pinned to old product. Exact field predicate unknown. HOLD, field rerun/STEP05 not approved. Preserve prior PASS.

## STEP04 initial packet correction independent recheck
[Review](STEP04/IMPLEMENTER_FIX_REVIEW_02.md). Product ec2de858, script 3eb64529. Both prior blockers have appropriate static corrections. Conditional one existing 72-frame field restart approved; actual cause and recovery remain unverified. D-STEP04-09 OPEN, D-STEP04-01 HOLD; STEP04 HOLD, STEP05 not approved.

## STEP04 field attempt 06 failure
[Independent decision](STEP04/FIELD_ATTEMPT06_REVIEW.md). Same observed 144 submitted/0 P1/P2, state/reason 6/6, packet 1. Build 6.95s, 0/0 errors/warnings, naming/sign/install/recovery PASS. D-STEP04-09 FAIL/OPEN, STEP04 HOLD. Stop speculative changes and further builds/field runs; root-cause analysis first.

## STEP04 build and PCM acquisition/delivery success review request (2026-12-10)
[Final review request](STEP04/FINAL_REVIEW_REQUEST.md). Frozen product f766e19df9a11219de8543c4594bd9d0513e76e5, script 7c12773492f1134dc1513c4cf8bb24ee42c50520. Normal-case actual success evidence for D-STEP04-01; intermittent failure remains open for D-STEP04-09, prior power/race items retained. [YouTube/concurrent game acquisition](STEP08/YOUTUBE_CONCURRENT_ACQUISITION.md) deferred to STEP08 by designer; no current changes. Independent verification and progression approval pending.

## STEP04 additional field report deferred to STEP08 (2026-12-10)
D-STEP08-01 OPEN (designer report): noise in exclusive acquired PCM while another DAC is default Windows output and actively playing. [Concurrent-device task](STEP08/EXCLUSIVE_OTHER_DAC.md). Raw data and cause unverified; separate from YouTube shared acquisition failure. STEP04 elapsed about four hours per designer. Successful product/script frozen, no current change, independent review/progression pending.
