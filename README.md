# DSDPCM Sound Device

English | [한국어](README_KO.md)

## Why we built Sound Device instead of using a virtual cable

The early Sound Device prototype used VB-CABLE. VB-CABLE and Virtual Audio Cable connect existing applications through playback and recording endpoints. Sound Device serves a different integration need. It gives a local consumer direct access to captured PCM through a versioned WASAPI receiver contract, with frame indices, timestamps and counters for measuring delivery. The public C++ SDK and example show how to use that contract. [VB-CABLE](https://vb-audio.com/Cable/) · [Virtual Audio Cable manual](https://vac.muzychenko.net/en/manual/principles.htm) · [PCM SDK](https://github.com/jjh212/SoundDevice/blob/a9e7677e215bc0b19981854caec8b979644d7646/product/e02/consumer/README.md)

| Project test | Measurement boundary | Result |
| --- | --- | --- |
| **Early VB-CABLE prototype, shared mode** | Test-signal submission → capture, 44.1 kHz | Two reruns averaged **79.68 ms** and **76.69 ms**. Exact sample matches were **77.0685%** and **77.0843%** respectively, with deviation within ±1 LSB at 16-bit precision. A paused TIDAL session was present in the test setup, so the source of the differences was undetermined. |
| **Early VB-CABLE prototype, exclusive mode** | Test-signal submission → capture, 16-bit/44.1 kHz, 300 timing samples | **48.498 / 50.006 / 51.614 ms** minimum / mean / maximum. All **264,600** reference samples matched exactly. |
| **Sound Device, DJMAX WASAPI shared** | Driver capture → independent receiver (P1→P2), 180-second gameplay window | **0.008 / 0.057 / 0.736 ms** minimum / mean / maximum. Mean block interval **10.00 ms**. All **10,482,570** frames in the independently compared run, including preparation and shutdown, matched byte for byte. |
| **Sound Device, DJMAX ASIO** | Driver capture → independent receiver (P1→P2), 180-second gameplay window | **0.003 / 0.015 / 1.198 ms** minimum / mean / maximum. Mean block interval **1.33 ms** at 48 kHz with 64 frames. No missing frames or sequence gaps in the window. One interval exceeded twice the nominal period. Independent byte identity was undetermined for this run. |

The December 9, 2026 prototype used VB-CABLE driver **3.5.2.0**. At a separate exclusive TIDAL test, its **1,536-sample** setting failed to sustain music capture, while **6,144 samples** sustained 51 seconds without panel warnings. Those settings are buffer capacities. TIDAL's absolute capture latency was unmeasured.

The prototype figures start at source submission. The DJMAX latency figures start at driver capture. They establish the project history and the performance of each measured segment. A speed ratio, a current VB-CABLE benchmark or an audible quality ranking would require matched tests. [Sound Device field measurements](https://github.com/jjh212/SoundDevice/blob/d9f7eda03fbb32b8a93cd8eaf4c72bae9fc0bce4/README.md)

## Program purpose — designer-approved (2026-12-10 KST)

**Acquire PCM played on Windows promptly and accurately at the driver level and supply it losslessly and reliably to DSDPCM Sound Engine and DSDPCM Sound Processor.**

Sound Device is not a sound processing application. It is an independent Windows PCM supply driver that maximizes the time and system resources available for downstream real-time sound processing. It is developed as an open-source product that can be used and built independently of proprietary DSDPCM products.

### Objectives and priorities

**Designer decision — 2026-12-16 KST.** Use 32 frames at 48 kHz as the reference and scale proportionally with sample rate. At connection, preserve the actual host-supplied frame count `H`. When the host supplies the 32-frame family and delivery is stable, use `S=H`. A larger period can be selected at connection for stability. Frame-count targets below the 32-frame reference are outside refinement scope. Record total latency separately at boundaries supported by evidence.

- **Exclusive — ASIO and WASAPI.** The application's request starts negotiation. If stable delivery at the actual `H` is difficult, **renegotiating a larger `H` with the application takes priority**. After successful renegotiation, deliver the new actual `H` as `S=H`. If renegotiation is unavailable and the existing `H` packets can be acquired losslessly, group consecutive `H` packets for delivery as `S=kH`. The aggregation factor `k` is variable and determined at connection. `S=2H` is the case `k=2`. Preserve the incoming `H`, PCM values and order.
- **Shared — app-selected and Windows default-output shared.** At connection, evaluate a stable request period with an adaptive test. Request that period from the Windows audio engine where negotiation permits. Deliver the actual host-supplied `H` as `S=H`.

The purpose of adaptive supply is stable PCM delivery across PCs with different CPU performance and timer, scheduling, and completion delays. Use observed delivery to adjust `T/x` and wake lead within validated safety bounds. Apply the same lossless, continuous-delivery and clean-termination criteria.

### Minimum sample period and adaptive application timing

**Designer decision — 2026-12-16 KST.** Record the timing of the two decisions separately.

| Item | Application point and timing boundary |
|---|---|
| Minimum sample-period selection | Measure from the connection request through initial negotiation, any needed renegotiation and confirmation of actual delivery until `H` and `S` are settled for that connection. **The target is within 100 ms of the connection request.** Exclusive mode prioritizes renegotiation with the application. Shared mode selects a requested period through a connection-time adaptive test and confirms the host-supplied `H`. Reevaluate for changed host, format or period conditions. |
| Adaptive decision and actual adjustment | Start PCM supply with the validated fixed policy. Separately record the first PCM, the decision based on eligible observations, and the first actual change to `T/x` or wake lead. Use the fixed policy when observations are ineligible. For stable delivery, record **decision complete, adjustment unnecessary** and leave actual application time unset. Continue to use the connection's `H` and `S`. The 100 ms connection target does not impose a deadline on this decision or adjustment. |

Measure the connection target and validate delivery stability in actual tests. Record candidate observation counts and their period equivalents as test settings. Use actual measurements for product application time.


| Aspect | Requirement |
|---|---|
| Acquisition coverage | Acquire PCM from browsers, games (including rhythm games and FPS), streaming and music playback |
| Acquisition accuracy | 100% bit-perfect at the defined acquisition boundary |
| Acquisition speed | Verify driver-level PCM acquisition latency at the approved supply baseline |
| Delivery accuracy | Zero sample alteration, loss, duplication or reordering through delivery to the consumer |
| Delivery speed | Verify delivery latency to the consumer at the approved supply baseline |
| Stability | Sustained lossless supply, zero unexplained discontinuities or pops caused by digital supply defects, and minimal supply jitter |
| Independence | A public common PCM interface independent of any particular consumer |
| Resource efficiency | Minimize compute and memory use while preserving accuracy and stability |

Accuracy and stability are mandatory constraints. Reduce resource cost while preserving supply stability. Preserve sample values, channel order, sample rate and valid precision. Establish identity with signals before acquisition using actual evidence at the relevant boundary; do not claim bit-perfect identity to unverified original application samples.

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

The E02 72-frame research baseline has been adopted and product development is underway. Research results do not establish final product application compatibility, end-to-end delivery latency, or completion of production signing and distribution. See the [research closure](research/R003_E02_64_CLOSURE.md) and [development schedule](docs/E02_DEVELOPMENT_SCHEDULE.md).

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
