# Sound Device — STEP 04 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 03 approved public contract, STEP 02 working acquisition, existing full PCM comparison/QPC instrumentation.

## Implementation and confirmation scope
Connect acquired PCM and metadata to an independent receiver according to the public contract. Implement buffer lifetime, synchronization, sequence, start/stop/error/release. Reduce unnecessary copies, waits and allocations. Verify actual reads and full P1/P2 comparison.

### Early application of fixed product naming
Under additional designer authorization, apply FIXED names before the STEP 04 minimum test build. Follow the [naming directive](NAMING.md) and [minimum test scope](FIELD_SCOPE.md) together. Preserve internal identifiers, PCM contract, test safety boundaries and functional completion criteria.

## Prohibitions
No hidden loss, silence insertion/overwrite/deletion/conversion, DSP or physical output development, or premature later comprehensive verification. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Actual receiver reads PCM, full P1→P2 sequence 100% exact, zero alteration/loss/duplication/reordering, normal stream control

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
