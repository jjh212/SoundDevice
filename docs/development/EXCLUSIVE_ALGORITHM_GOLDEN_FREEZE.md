# Exclusive capture algorithm Golden freeze and independent version management
[Korean](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md) · [ASIO closure](ASIO/A04_V11_REFINEMENT_CLOSURE.md) · [WASAPI exclusive freeze](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE.md)

2026-12-16 KST · Designer approval: designate both exclusive-mode algorithms Golden and manage independent versions. Defer detailed unmeasured H tests; discuss shared-mode design next. Baseline 1979aca049ac4cd2aa56060ee4b64d88102e5932.

## Current algorithm Goldens
|Mode|Independent algorithm version|Frozen policy|Success evidence|
|---|---|---|---|
|ASIO|v1.1.0|Selected rc.1 29 cases, rc.2 1, rc.4 2|Cumulative P01 32/32, final debt0|
|WASAPI-EX|v1.0.0|A06-02-R3 H32 and protected prior H64/128/256 successful paths|Cumulative P01 32/32, final debt0|

ASIO MINOR increment for approved refinement. WASAPI-EX retains v1.0.0 because its approved algorithm is unchanged. Algorithm Golden freezes selected policy, successful source identities and evidence, not a newly measured single DLL/SYS or signed release.

## Common contract
Minimum reference32f@48kHz, Hmin=round-half-up(32*Fs/48000). Capture and deliver actual negotiated H with S=H unchanged; not fixed32f or representative-frame-only contract. Actual support depends on API/device negotiation. Minimum mapping29/32/59/64/118/128/235/256f at44.1/48/88.2/96/176.4/192/352.8/384kHz. Representative observations use rate-scaled32/64/128/256f@48k across32 cases per mode. Detailed normal delivery tests for intermediate H such as48f@48k deferred; prior ASIO C07 H48/S68 is not evidence for S=H success. Distinguish WASAPI R3 0.5ms contract and actual H32 PCM32 stereo/two-slot/<1ms applicability, prior 1ms successful paths and untested H.

## Frozen identities
ASIO v1.1.0: [selected policy matrix and rc.1–6 field DLL hashes](ASIO/A04_V11_REFINEMENT_CLOSURE.md). 44.1k/29 rc.4 preventive500us+T/4, 192k/128 rc.2 debtOnly500us+T/8, 384k/256 rc.4 debtOnly500us+T/8; other baseline T/8. Do not adopt the entire rc.4 DLL unchanged; restore baseline for48k/32 and88.2k/59. Prior ASIO v1.0.0 DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6 preserved as historical binary Golden/restoration reference. Final v1.1.0 single-DLL integration and identity OPEN.
WASAPI-EX v1.0.0: R3 product40c1af2506a141348081195d11a6f4a7741f7967, SYS43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10; prior 1ms24 cases SYS95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8. Preserve R3 actual generation/refill defer, safety floor, debt separation/repayment and bounded early reservation. [Independent disposition and scope](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE.md). Single-SYS full matrix and other H remain OPEN. Do not represent cumulative evidence across successful binaries as single-candidate full-matrix observation.

## Management and next work
Independent MAJOR.MINOR.PATCH; candidate rc.N; increment only upon approved algorithm change. Preserve prior successful identities and failed history. No automatic cross-mode promotion. No product source edit, new build/tag/sign/install/test. Inherit field hashes and raw-audit scope/access limitations from prior independent records. Preserve P01 absolute gate and P02–06 comparative measurements. Detailed tests/final binary integration/A06-03–06 await later approval. Shared Goldens WASAPI-SH v1.0.0 and WIN-SH v1.0.0 and 68f successes unchanged; begin shared-mode design discussion.
