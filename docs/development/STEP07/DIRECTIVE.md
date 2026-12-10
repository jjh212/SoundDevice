# Sound Device — STEP 07 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Secure stable lossless supply under sustained playback, load and stream transitions.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 06 approved path and existing continuity, supply, clock and load instrumentation.

## Implementation and confirmation scope
Verify supply continuity, digital defects, jitter and resources under sustained playback and actual load. Verify normal start/stop/resume/error/release and recovery. Record duration, load and playback conditions; reuse valid evidence. Make only necessary corrections for actual defects.

## Prohibitions
No hidden failures, arbitrary silence/frame insertion or deletion, expansion into analog noise tests or unnecessary repeated long runs. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Zero unexplained normal-supply discontinuities and pops caused by digital supply defects; jitter/resources recorded; verify start/stop/resume/error/release

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
