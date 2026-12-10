# Sound Device — STEP 03 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Establish a public consumer contract for accurate, fast delivery of acquired PCM to independent programs.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 02 approved acquisition/P1 boundary, existing public PCM transport prior art and instrumentation.

## Implementation and confirmation scope
Define format, frame sequence, buffer ownership/lifetime, synchronization, time/clock, connection/release/normal termination/error/recovery semantics. Use only necessary prior art; document transport technology, ABI, buffer policy and rationale. Produce a public contract applicable to both DSDPCM products and external independent consumers.

## Prohibitions
No premature transport implementation, broad candidate re-research, proprietary dependency or arbitrary format conversion. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Use relevant prior art; define format, frames, buffer lifetime, synchronization, timing, error/termination and implementation approach

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
