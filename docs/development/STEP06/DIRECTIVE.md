# Sound Device — STEP 06 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Complete acquisition and lossless delivery compatibility for PCM formats needed in actual use.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 05 approved path and existing format negotiation, metadata and PCM comparison code.

## Implementation and confirmation scope
Identify needed sample rates, bit depths, channels and integer/float formats from consumer requirements and driver capabilities. Implement only necessary support; verify actual streams and P1/P2 accuracy/continuity. Distinguish capability queries, actual operation and unsupported combinations.

## Prohibitions
No unsupported claims of universal format support, sample conversion/resampling, unnecessary hardcoding or reimplementation. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Verify accuracy and continuity per actual supported format; disclose unsupported formats; no unnecessary format hardcoding or conversion

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
