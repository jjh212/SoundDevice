# Sound Device — STEP 05 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Establish PCM accuracy, actual latency, supply characteristics and resource cost of integrated acquisition/delivery.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 04 integrated path, R20 baseline and existing full PCM comparison/QPC/supply instrumentation.

## Implementation and confirmation scope
Verify full sequence, continuity and actual latency distributions at defined P0/P1/P2 boundaries. Record supply intervals, jitter, clock, compute/memory use and load. Establish T01/T02 only with actual P0 data and timing identity. Preserve comparable baseline performance and correct only actual defects.

## Prohibitions
No substituting nominal period, buffer capacity or compute time for latency, unverified original-identity claims, arbitrary numerical thresholds or renewed 64-frame search. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
100% accuracy at defined boundaries; measured T01/T12/T02 and distributions where evidence exists, supply jitter and compute/memory recorded; preserve valid performance

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
