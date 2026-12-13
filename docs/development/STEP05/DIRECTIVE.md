# Sound Device — STEP 05 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Establish PCM accuracy, actual latency, supply characteristics and resource cost of integrated acquisition/delivery.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/step05-07-problem-refinement`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 04 integrated path, R20 baseline and existing full PCM comparison/QPC/supply instrumentation.

## Implementation and confirmation scope
Verify full sequence, continuity and actual latency distributions at defined P0/P1/P2 boundaries. Record supply intervals, jitter, clock, compute/memory use and load. Establish T01/T02 only with actual P0 data and timing identity. Preserve comparable baseline performance and correct only actual defects.

### Current integrated test rules
Designer decision (2026-12-13): FIX all four modes (Ultra, Low-latency, Media, High-quality) at 68f referenced to 48kHz (1.416667ms), round-half-up mapping to actual negotiated rate, retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate; measure, record and compare all P02–P06. End cumulative individual gates and sequential refinement. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements of each step.

Measure all P01–P06. P01 8/8 sole supply-performance gate; P02–P06 baseline metrics. Final continuous 180s for each of eight rates.

[Final test directive](PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md). 68f passed P01 8/8 in the 30s selection test. Final 180s measured acceptance and STEP05–07 completion remain pending.

## Prohibitions
No substituting nominal period, buffer capacity or compute time for latency, unverified original-identity claims, arbitrary numerical thresholds or renewed 64-frame search. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
68f integrated P01 8/8 and 100% exact PCM/continuity. Measure all P01–P06 and establish baseline. P02–P06 numerical values are not gates.

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
