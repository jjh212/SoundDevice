# Sound Device — STEP 02 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Apply existing E02 direct driver-level PCM acquisition to the product and complete working acquisition.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Amended directive under existing STEP 01 progression approval.

## Mandatory reuse
Successful E02 source `e9f17440b470903353c3358d7d1b35f9d2e2d28f`, independent recheck `2725fdc602c4256a4f9cf46115e6e9176df09e39`, [STEP 01 progression approval](../STEP01/PROGRESSION.md), R20 72-frame evidence, existing ACX render endpoint and `CRenderStreamEngine::ProcessPacket`.

## Implementation and confirmation scope
Confirm preservation of working acquisition and actual P1 boundary in product source. If requirements are already satisfied, submit evidence without source change, rebuilding or retesting. Correct only missing acquisition connections or direct defects. Reuse valid actual format, accuracy, continuity and baseline performance evidence; test only changed paths or essential unknowns. Preserve the [original mandatory shared-acquisition directive](https://github.com/jjh212/SoundDevice/blob/a43591c6f8e9b29d1228fc215ac8ef0a6980bd88/docs/development/STEP02/DIRECTIVE.md) as history.

## Prohibitions
No mandatory shared mode, forcing 72 frames for all formats, return to loopback, premature P1→P2 implementation or regeneration of STEP 01 evidence. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Confirm actual P1 boundary, accuracy, continuity, format and valid evidence of preserved performance; only address missing connections; no mandatory shared mode

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
