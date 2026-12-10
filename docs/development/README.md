# SoundDevice — Product development management

English | [한국어](README_KO.md)

Final objective: an installable, runnable distribution including test signing. Candidate research is closed. Product branch: `codex/e02-product-development`. [Overall implementation directive](../IMPLEMENTATION_DIRECTIVE.md) · [Designer-approved development schedule](../E02_DEVELOPMENT_SCHEDULE.md) · [Role constitution](../../AGENTS.md).

## Development register
| STEP | Implementation / verification objective | Implementation | Independent review | Evidence |
|---|---|---|---|---|
| 01 | Freeze existing successful E02 72-frame implementation and secure the actual product development basis. | Original/source intake complete / sharing HOLD in part | Source intake PASS / preservation HOLD (progression approved) | [Directive](STEP01/DIRECTIVE.md) · [Result](STEP01/RESULT.md) · [Evidence](STEP01/EVIDENCE.md) · [Initial review](STEP01/REVIEW.md) · [Independent recheck 02](STEP01/REVIEW_02.md) · [Progression approval](STEP01/PROGRESSION.md) |
| 02 | Apply existing E02 direct driver-level PCM acquisition to the product and complete working acquisition. | Existing normal acquisition confirmed / no source change needed | PASS (existing normal acquisition) / STEP03 authorized |[Directive](STEP02/DIRECTIVE.md) · [Result](STEP02/RESULT.md) · [Actual evidence](STEP02/EVIDENCE.md) · [Independent review / progression](STEP02/REVIEW.md) |
| 03 | Establish a public consumer contract for accurate, fast delivery of acquired PCM to independent programs. | Public consumer contract v1 approved | Design PASS / STEP04 authorized | [Directive](STEP03/DIRECTIVE.md) · [Contract](STEP03/CONTRACT.md) · [Selection result/evidence](STEP03/RESULT.md) · [Independent review / progression](STEP03/REVIEW.md) |
| 04 | Complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2. | Assigned source remediation confirmed / naming and minimum test prepared / actual HOLD | HOLD / STEP05 not authorized | [Directive](STEP04/DIRECTIVE.md) · [Result](STEP04/RESULT.md) · [Evidence](STEP04/EVIDENCE.md) · [Review request](STEP04/REVIEW_REQUEST.md) · [Independent review](STEP04/REVIEW.md) · [Continuation](STEP04/CONTINUE.md) · [Remediation result](STEP04/CONTINUE_RESULT.md) · [Field preparation](STEP04/FIELD_RUN.md) · [Recheck request](STEP04/RECHECK_REQUEST.md) · [Recheck](STEP04/RECHECK.md) · [Scope correction](STEP04/FIELD_SCOPE.md) · [Naming application](STEP04/NAMING.md) · [Minimum test and result](STEP04/FIELD_MINIMUM.md) · [Recheck request](STEP04/FIELD_RECHECK_REQUEST.md) |
| 05 | Establish PCM accuracy, actual latency, supply characteristics and resource cost of integrated acquisition/delivery. | Not started | Unverified | [Directive](STEP05/DIRECTIVE.md) |
| 06 | Complete acquisition and lossless delivery compatibility for PCM formats needed in actual use. | Not started | Unverified | [Directive](STEP06/DIRECTIVE.md) |
| 07 | Secure stable lossless supply under sustained playback, load and stream transitions. | Not started | Unverified | [Directive](STEP07/DIRECTIVE.md) |
| 08 | Establish actual acquisition and independent consumption compatibility for browsers, games, streaming and music playback. | Not started | Unverified | [Directive](STEP08/DIRECTIVE.md) |
| 09 | Complete an actual independently installable Release x64 test-signed distribution package. | Not started | Unverified | [Directive](STEP09/DIRECTIVE.md) |
| 10 | Complete actual installation, execution, removal and downloadable test distribution of the final package. | Not started | Unverified | [Directive](STEP10/DIRECTIVE.md) |

[Defect, failure and interruption register](ISSUES.md). The approved schedule is for designer/reviewer cost control. Do not communicate time allocations in implementation directives. Verify immediately on completion and advance. Record actual elapsed time only when established.

## Per-step records
Create records when actual work, changes or verification occur; do not pre-create empty reports for unstarted steps.
- `STEPnn/DIRECTIVE.md` and Korean counterpart: objective, pinned identity, reuse, scope, prohibitions and completion criteria.
- `STEPnn/RESULT.md` and Korean counterpart, or a link to an existing implementation report: implementer records actual changes/pinned SHA, implementation details, execution status, expected/observed results, self-checks and residual defects. Do not duplicate registered evidence.
- `STEPnn/EVIDENCE.md` and Korean counterpart, or link to an existing evidence register: actual artifact paths, pinned source SHA, SHA-256, reproduction/download links, receipt/independent verification status. Small publishable originals in Git, large publishable originals in stable versioned artifacts. Raw evidence shared across languages. Distinguish transcripts, hash lists and reports from actual files.
- `STEPnn/REVIEW.md` and Korean counterpart: independent reviewer records target SHA, directly inspected results/artifacts, unverified items, reviewer comments, PASS/FAIL/HOLD and defect IDs. Separate source, build, execution and signing where required by the step.
- `ISSUES.md` and Korean counterpart: failures, interruptions, defects, evidence, resolution, recheck and closure history. Append follow-up records without overwriting initial findings.

## Approval and preservation
An implementer report alone is not PASS. Directly inspect actual results and artifacts required by the step. Mark missing/unverified evidence HOLD or not applicable, never success. Avoid unnecessary repeated tests, evidence reprocessing or expansion into environment audits; focus on actual results/artifact preservation and verification. Link historical research successes/failures without altering them. Do not disclose protected content, personal data or signing private keys. Final completion requires actual test-signed distribution, installation/runtime verification and downloadable distribution files.

Shared record area: implementer registers RESULT/EVIDENCE, actual artifacts and remediation; independent reviewer registers REVIEW and re-review verdicts. README/ISSUES are shared; never overwrite the other role's records. Check latest HEAD before each registration.

Progression authority: by designer delegation, the independent verifier directly authorizes progression within the approved schedule. Track non-blocking residual defects and retain mandatory final completion criteria.
