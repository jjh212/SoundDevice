# Sound Device — STEP 06 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Complete acquisition and lossless delivery compatibility for PCM formats needed in actual use.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/step05-07-problem-refinement`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 05 approved path and existing format negotiation, metadata and PCM comparison code.

## Implementation and confirmation scope
Identify needed sample rates, bit depths, channels and integer/float formats from consumer requirements and driver capabilities. Implement only necessary support; verify actual streams and P1/P2 accuracy/continuity. Distinguish capability queries, actual operation and unsupported combinations.

### Current integrated test rules
Designer decision (2026-12-13): FIX all four modes (Ultra, Low-latency, Media, High-quality) at 68f referenced to 48kHz (1.416667ms), round-half-up mapping to actual negotiated rate, retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate; measure, record and compare all P02–P06. End cumulative individual gates and sequential refinement. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements of each step.

Map 68f at 48kHz to negotiated rate by round-half-up. Do not claim full format support from PCM16 stereo 180s test alone. Retain valid format-specific evidence and confirmation of unproven mandatory items.

| Hz | Frames |
|---:|---:|
|44100|62|
|48000|68|
|88200|125|
|96000|136|
|176400|250|
|192000|272|
|352800|500|
|384000|544|

[Final test directive](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md). 68f passed P01 8/8 in the 30s selection test. Final 180s measured acceptance and STEP05–07 completion remain pending.

## Prohibitions
No unsupported claims of universal format support, sample conversion/resampling, unnecessary hardcoding or reimplementation. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Accuracy and continuity for actual supported PCM formats, 68f rate mapping, disclose unsupported formats, no conversion. Preserve valid evidence and confirm unproven mandatory items.

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
