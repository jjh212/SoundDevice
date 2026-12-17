# DSDPCM Sound Device

English | [한국어](README_KO.md)

**Capture Windows playback PCM in the driver and deliver the samples unchanged.**

## Welcome

Hello from the DSDPCM Sound Device team. Real-time audio processing starts with getting PCM on time, whether it comes from a rhythm game or a music player. We built that first stage and measured its speed and accuracy during actual gameplay.

## About Sound Device

DSDPCM Sound Device is an open-source Windows audio driver that captures playback PCM and delivers it to other programs. Sound Engine, Sound Processor, and independent applications can connect through the public PCM interface.

## Why we built it

The goal is to preserve time and system resources for downstream real-time audio processing. The driver preserves the captured sample values, channel order, sample rate, and valid precision. The receiving application can handle EQ, filtering, gain, and resampling.

## Highlights

### Sound quality and distortion · Byte-for-byte PCM verification

During actual DJMAX gameplay, we compared all **10,482,570 frames** between the driver capture point (P1) and an independent receiver (P2) on the WASAPI shared path. **100% of PCM bytes matched**, with zero alterations, losses, duplications, or reordered frames. This result applies to the digital delivery path. Analog output THD and THD+N require separate measurements.

### Latency · ASIO measured at 64 frames

We measured 180 seconds of actual DJMAX gameplay in each mode. The game's buffer setting was Minimum (64) in both tests. ASIO negotiated and delivered 64 frames at 48 kHz. WASAPI shared received 441-frame blocks at 44.1 kHz from the Windows audio engine.

| Measurement | WASAPI shared | ASIO |
| --- | ---: | ---: |
| Mean PCM delivery interval | 10.00 ms | 1.33 ms |
| Capture-to-receiver delay, min / mean / max | 0.008 / 0.057 / 0.736 ms | 0.003 / 0.015 / 1.198 ms |
| P99 receiver interval jitter | 0.763 ms | 0.473 ms |
| Effective receiver rate error relative to QPC | +1.841 ppm | +0.600 ppm |

The delivery interval is the time between consecutive PCM blocks. Capture-to-receiver delay runs from driver capture to receipt. Latency from game input to capture or physical playback remains unmeasured.

### Stability · Continuity during gameplay

In the 180-second WASAPI shared window, zero of 7,938,000 frames were lost and zero intervals exceeded twice the nominal period. In the ASIO window, there were no frame-count or sequence gaps across 8,640,064 frames, and one interval exceeded twice the nominal period. The independent PCM byte-match result (P01) remains undetermined for this ASIO run.

## Supported audio modes

| Playback mode | How to use it |
| --- | --- |
| **WASAPI shared mode** | Set `DSDPCM (Sound-Device)` as the Windows default playback device, or select it directly in the app with exclusive mode disabled. |
| **WASAPI exclusive mode** | In an app that supports exclusive output, select `DSDPCM (Sound-Device)` directly and enable exclusive mode. |
| **ASIO** | In an ASIO-capable app, select the `DSDPCM (Sound-Device)` ASIO driver. |

The public PCM v1 interface provides WASAPI PCM, timestamps, and status counters. ASIO reception uses a separate interface. [PCM v1 contract](docs/development/STEP03/CONTRACT.md)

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

The 68-frame candidate passed all eight P01 checks in the 30-second selection test. STEP 08 measured compatibility and delivery performance in real applications.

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

STEP 08 field verification is complete. The figures above come from those field tests. STEP 09 release package preparation is pending.

Preserve E02 72f as historical research evidence.

## Project documents

- [Public PCM SDK and receiver quick start](product/e02/consumer/README.md)
- [Development constitution](AGENTS.md)
- [Development objectives and plan — initial charter](docs/PROJECT_CHARTER.md)
- [Overall implementation directive](docs/IMPLEMENTATION_DIRECTIVE.md)
- [Development schedule](docs/E02_DEVELOPMENT_SCHEDULE.md)
- [Open-source and signing readiness](docs/SIGNING_READINESS.md)
- [Security policy](SECURITY.md)
- [Change history](CHANGELOG.md)

## License and distribution

Preserve upstream source, applicable licenses and attribution notices. Proceed with public distribution and production signing after actual verification and satisfaction of applicable approval requirements.
