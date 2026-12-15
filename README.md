# DSDPCM Sound Device

English | [한국어](README_KO.md)

## Program purpose — designer-approved (2026-12-10 KST)

**Acquire PCM played on Windows as quickly and accurately as possible at the driver level, and supply it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless delivery and the lowest achievable latency.**

Sound Device is not a sound processing application. It is an independent Windows PCM supply driver that maximizes the time and system resources available for downstream real-time sound processing. It is developed as an open-source product that can be used and built independently of proprietary DSDPCM products.

### Objectives and priorities

| Aspect | Requirement |
|---|---|
| Acquisition coverage | Acquire PCM from browsers, games (including rhythm games and FPS), streaming and music playback |
| Acquisition accuracy | 100% bit-perfect at the defined acquisition boundary |
| Acquisition speed | Minimize driver-level PCM acquisition latency |
| Delivery accuracy | Zero sample alteration, loss, duplication or reordering through delivery to the consumer |
| Delivery speed | Minimize latency of delivering acquired PCM to the consumer |
| Stability | Sustained lossless supply, zero unexplained discontinuities or pops caused by digital supply defects, and minimal supply jitter |
| Independence | A public common PCM interface independent of any particular consumer |
| Resource efficiency | Minimize compute and memory use while preserving accuracy and stability |

Accuracy and stability are mandatory constraints. Minimize acquisition and delivery latency and resource cost subject to these constraints. Preserve sample values, channel order, sample rate and valid precision. Establish identity with signals before acquisition using actual evidence at the relevant boundary; do not claim bit-perfect identity to unverified original application samples.

### Product responsibility boundary

Windows playback PCM → **Sound Device direct driver acquisition → lossless low-latency delivery → public PCM supply interface** → Sound Engine / Sound Processor / other independent consumers.

DSP, resampling, modulation, EQ, filters, sound-field processing, gain/volume processing, physical DAC output, virtual microphones, recording-device control, product UI, telemetry and network transport are outside the scope. Do not tie the product to a particular sample rate, bit depth or consumer.

### Development direction

- Freeze and preserve the successful E02 72-frame implementation and reuse it to the fullest extent. At 48 kHz, 1.5 ms is the nominal period, not measured end-to-end latency.
- Shared, exclusive and other supported modes are technical means, not objectives. Do not revert to the existing high-latency Windows Mixer loopback acquisition path or impose shared mode as a mandatory development objective.
- Reuse valid existing evidence. Do not reopen 64-frame optimization or the suspended E03–E07 research.
- Verify actual application/format support, accuracy, stability and latency at defined boundaries. Do not guarantee unmeasured values or unverified support.
- Complete an independently installable, runnable and distributable product. Distinguish test signing and test distribution from production distribution signing.

This purpose is the governing criterion for the current development schedule and directives. Existing documents that mandate a particular acquisition method must be revised in accordance with this purpose; preserve historical successes and failures. Record specific schedule amendments and implementation directives separately.

**Current design — designer decision 2026-12-13.** FIX all modes at 68f referenced to 48kHz (1.416667ms); round-half-up mapping to actual negotiated rate; retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate. Measure, record and compare all P02–P06; end cumulative individual gates and sequential refinement. Prioritize supply stability among qualifying candidates, then latency and resource efficiency. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements.

Preserve actual PCM delivered by Windows Audio Engine in shared mode and actually negotiated/delivered app PCM in exclusive mode, unchanged P1→P2. No direct Sound Control Panel interpretation or device-side conversion. Distinguish Windows default assignment / app explicit assignment with exclusive OFF / app explicit assignment with exclusive ON.

68f passed P01 8/8 in 30s selection; final measured verdict pending for eight rates ×180 continuous seconds (24 min). No per-mode repetitions. STEP08 combines actual app compatibility and real-use validation against final STEP05–07 measurements. Require P01 100% and compatibility, measure and compare P02–P06; mark T01/T02 unmeasured without P0 evidence.

## Final product identity — designer-approved (2026-12-10 KST)

| Field | Fixed name |
|---|---|
| Brand | DSDPCM |
| Lineup | Sound |
| Product | Device |
| Full name | DSDPCM Sound Device |
| Windows device name | DSDPCM (Sound-Device) |
| Driver name | Sound-Device |
| Manufacturer | DSDPCM |

Preserve capitalization, spaces, parentheses and hyphens exactly. Apply the relevant fields consistently to final product display names, driver package metadata, installation/removal instructions and official distribution documentation. The driver name is the fixed display designation; this decision does not separately specify SYS/INF/CAT filenames, service name, hardware IDs, version or signing publisher identity. Do not confuse the actual signing certificate publisher with the product manufacturer name. Preserve existing successful source, binaries and experiment records in their original form.

## Status

**Latest handover (2026-12-16):** [Current verifier resumption record](docs/development/CAPTURE_HANDOVER_20261216.md). ASIO/WASAPI exclusive algorithm Goldens, cumulative shared H32 8/8 successful policies. SH02-R2 directive issued, result pending. The 68f record below is historical; see current handover, constitution and schedule for latest decisions.

68f passed P01 8/8 in 30s selection; final measured verdict pending for eight rates ×180 continuous seconds (24 min). No per-mode repetitions. STEP08 combines actual app compatibility and real-use validation against final STEP05–07 measurements. Require P01 100% and compatibility, measure and compare P02–P06; mark T01/T02 unmeasured without P0 evidence.

Preserve E02 72f as historical research evidence.

## Project documents

- [Development constitution](AGENTS.md)
- [Development objectives and plan — initial charter](docs/PROJECT_CHARTER.md)
- [Overall implementation directive](docs/IMPLEMENTATION_DIRECTIVE.md)
- [Development schedule](docs/E02_DEVELOPMENT_SCHEDULE.md)
- [Open-source and signing readiness](docs/SIGNING_READINESS.md)
- [Security policy](SECURITY.md)
- [Change history](CHANGELOG.md)

## License and distribution

Preserve upstream source, applicable licenses and attribution notices. Proceed with public distribution and production signing after actual verification and satisfaction of applicable approval requirements.
