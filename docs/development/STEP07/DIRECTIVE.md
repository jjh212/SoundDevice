# Sound Device — STEP 07 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Secure stable lossless supply under sustained playback, load and stream transitions.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/step05-07-problem-refinement`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 06 approved path and existing continuity, supply, clock and load instrumentation.

## Implementation and confirmation scope
Verify supply continuity, digital defects, jitter and resources under sustained playback and actual load. Verify normal start/stop/resume/error/release and recovery. Record duration, load and playback conditions; reuse valid evidence. Make only necessary corrections for actual defects.

### Current integrated test rules
Designer decision (2026-12-13): FIX all four modes (Ultra, Low-latency, Media, High-quality) at 68f referenced to 48kHz (1.416667ms), round-half-up mapping to actual negotiated rate, retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate; measure, record and compare all P02–P06. End cumulative individual gates and sequential refinement. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements of each step.

68f eight rates ×180 continuous seconds (24 minutes), P01 8/8 mandatory, record all P02–P06. Reuse valid load/start/stop/resume/error/release/recovery evidence. End individual P refinement and per-mode repetition.

[Final test directive](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md). 68f passed P01 8/8 in the 30s selection test. Final 180s measured acceptance and STEP05–07 completion remain pending.

## Prohibitions
No hidden failures, arbitrary silence/frame insertion or deletion, expansion into analog noise tests or unnecessary repeated long runs. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
68f eight rates ×180s P01 8/8; record all P02–P06. Verify valid load/stream-lifecycle/recovery evidence. Zero abnormal interruption/digital errors during normal supply.

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
