# Sound Device — Overall implementation directive
English | [한국어](IMPLEMENTATION_DIRECTIVE_KO.md)

2026-12-10 KST. Governed by the [designer-approved purpose](../README.md) and [development constitution](../AGENTS.md). Product branch: `codex/e02-product-development`.

## 1. Objective
**Acquire PCM played on Windows promptly and accurately at the driver level and supply it losslessly and reliably to DSDPCM Sound Engine and DSDPCM Sound Processor.**

**Designer decision — 2026-12-16 KST.** Use 32 frames at 48 kHz as the reference and scale proportionally with sample rate. At connection, preserve the actual host-supplied frame count `H`. When the host supplies the 32-frame family and delivery is stable, use `S=H`. A larger period can be selected at connection for stability. Frame-count targets below the 32-frame reference are outside refinement scope. Record total latency separately at boundaries supported by evidence.

- **Exclusive — ASIO and WASAPI.** The application's request starts negotiation. If stable delivery at the actual `H` is difficult, **renegotiating a larger `H` with the application takes priority**. After successful renegotiation, deliver the new actual `H` as `S=H`. If renegotiation is unavailable and the existing `H` packets can be acquired losslessly, group consecutive `H` packets for delivery as `S=kH`. The aggregation factor `k` is variable and determined at connection. `S=2H` is the case `k=2`. Preserve the incoming `H`, PCM values and order.
- **Shared — app-selected and Windows default-output shared.** At connection, evaluate a stable request period with an adaptive test. Request that period from the Windows audio engine where negotiation permits. Deliver the actual host-supplied `H` as `S=H`.

The purpose of adaptive supply is stable PCM delivery across PCs with different CPU performance and timer, scheduling, and completion delays. Use observed delivery to adjust `T/x` and wake lead within validated safety bounds. Apply the same lossless, continuous-delivery and clean-termination criteria.

Record connection-time period selection separately from adaptive decisions and actual adjustments during delivery. Target 100 ms from the connection request to settling `H` and `S`. [Approved timing definitions](../README.md#minimum-sample-period-and-adaptive-application-timing)

Complete an independent Windows PCM supply driver that maximizes time and system resources available to downstream real-time processing. The two products are principal consumers, not exclusive dependencies.

## 2. Product implementation scope
Windows playback PCM → direct driver acquisition (P1) → lossless low-latency delivery → public PCM consumer interface (P2).

| Component | Completion requirement |
|---|---|
| PCM acquisition | Actual direct driver-level acquisition and format/frame identity |
| PCM delivery | Minimal-latency supply without alteration, loss, duplication or reordering |
| Consumer interface | Public common contract, independent receiver and actual PCM consumption |
| Stream control | Normal start, stop, resume and termination; errors, resource release and recovery |
| Compatibility | Verify browsers, games, streaming, music and actually supported PCM formats |
| Distribution | Independently installable, runnable and removable test-signed package and actual test release |

Keep acquisition, delivery and consumer interface independent. The implementer determines the specific technology and architecture within the objective and rules.

## 3. Reuse and preserve successful implementation
Reuse successful E02 ACX source `e9f17440b470903353c3358d7d1b35f9d2e2d28f`, actual P1 boundary `CRenderStreamEngine::ProcessPacket`, existing instrumentation/test tools and valid evidence. Preserve the [research closure and frozen baseline](../research/R003_E02_64_CLOSURE.md).
R20 48 kHz PCM16 stereo exclusive event-driven 72 frames: four existing runs report 4,320,000/4,320,000 exact frames; the 60-second run reports T01 P50/P99/max 3.0421/3.4749/4.0785 ms and supply jitter P99/max 0.5522/0.9919 ms. 1.5 ms is the nominal period, not measured end-to-end latency. Do not extrapolate to other apps, formats or modes.
Preserve STEP 01 source intake PASS 36/36 and progression approval, including recheck evidence `2725fdc602c4256a4f9cf46115e6e9176df09e39`. Track residual binary/full raw evidence independent confirmation and sharing separately as OPEN. Do not rerun historical experiments or regenerate evidence.

## 4. Acquisition implementation rules
- Apply existing E02 direct driver acquisition to the product. Do not reimplement working functions; address only necessary connections and defects.
- Shared, exclusive and other supported modes are means. Do not mandate a particular shared-mode implementation. Do not revert to the existing high-latency Windows Mixer loopback acquisition path.
- Direct driver acquisition of a shared stream supplied to a virtual render endpoint differs from WASAPI loopback copying. Decide supply methods required for actual app compatibility according to the objective; do not claim pre-mixer identity or mixer bypass without evidence.
- Do not tie acquisition to a fixed sample rate, bit depth, channel configuration or integer/float format. Record actual support and negotiation. Do not force 72 frames for every format.
- Maintain endpoint/routing contracts that prevent duplicate original playback, self-output recapture and feedback. Physical output by the consumer is outside Sound Device scope.

## 5. Delivery and public consumer contract
Preserve acquired PCM sample values, frame count/order, channel order, sample rate and valid precision.
Define format, frame range/sequence, buffer ownership/lifetime, synchronization, clock/time information and normal termination, interruption, error and reconnection semantics. Minimize unnecessary copying, waiting, computation and memory. Do not hide underruns, overruns or loss by silence insertion, overwrites or frame deletion. Select technology, ABI and buffer values from evidence, not arbitrary mandates.
Verify actual delivery with an independent receiver without proprietary DSDPCM dependencies. Provide a contract applicable to Sound Engine and Sound Processor common PCM input; modifying those products' source is outside this project.

## 6. Performance and verification contract
**Accuracy and stability are mandatory constraints. Once the approved supply baseline is met, prioritize supply stability and reduce compute and memory costs while preserving it.**

| Item | Acceptance criterion |
|---|---|
| Acquisition accuracy | 100% exact full sequence against actual reference PCM at defined comparison boundary |
| Delivery accuracy | 100% exact P1/P2 sequence, zero alteration/loss/duplication/reordering |
| Stability | Zero unexplained discontinuities and pops caused by digital supply defects during normal supply; verify start/stop/resume/error behavior |
| Latency | Measure actual acquisition, delivery and end-to-end latency and distribution; compare under equivalent conditions |
| Supply | Record actual packet intervals, jitter, clock and frame progression; minimize jitter |
| Resources | Record actual compute/memory use and load conditions; minimize without compromising accuracy or stability |
| Compatibility | Actual sustained acquisition and consumption for target apps/formats; distinguish failure, unsupported and unverified cases |

These boundaries differ from downstream DSP P0–P8. P0 is the actual PCM supply reference defined by the test (R20 observed submission), P1 actual driver acquisition, P2 actual availability to the independent consumer. T01=P0→P1, T12=P1→P2, T02=P0→P2. Use common or calibrated clocks. Judge T01/T02 and boundary accuracy only where actual P0 data and timing evidence exist. Record unverified app-source identity separately. Never substitute nominal period, buffer capacity or compute time for measured latency. No numerical tolerance for bit-perfect. DAC analog noise is out of scope. Do not mandate existing observations or Sound Processor mode targets as new numerical thresholds for every Sound Device path.

## 7. Common implementation and verification rules
Reuse working implementations and valid evidence, make only necessary changes, review prior art when selecting new technology, maintain implement→confirm→correct→build/accept sequence. No unnecessary repeated experiments, refactoring or full rebuilds.
Implementers implement only assigned objectives and report actual changes, self-checks and residual defects at pinned SHA. Independent verifier checks actual source, execution, measurements and artifacts, decides PASS/FAIL/HOLD, and does not modify product source. Verifier decides progression within approved schedule; track non-blocking OPEN separately without waiving final requirements. Avoid repeated designer involvement except actual design changes or essential field actions.
Consolidate and minimize necessary Windows field actions in authorized isolated environment under recovery rules. Retain existing build/install authority. Preserve actual raw evidence, failures, interruptions, hashes and source identity on GitHub; provide stable download paths for publishable large artifacts. Do not disclose personal data, protected audio or signing private keys.

## 8. Prohibitions
No return to existing high-latency loopback, mandatory shared mode, E01 retest, 64-frame search or restart of E03–E07 research. No DSP, resampling, modulation, EQ, filters, sound-field, gain/volume processing, physical DAC output, virtual microphone, recording-device control, product UI, telemetry or network transport.
No damage to working implementation or original evidence, fabricated performance/evidence, hidden fallback, unauthorized system changes, weakened security, protected-content bypass or anti-cheat game tests in test-signing state. Do not label test signing as production distribution signing.

## 9. Final completion criteria
Secure final-source Release x64 build and actual test-signed package including SYS/INF/CAT, independent receiver, public contract, necessary dependencies and installation/removal instructions. Verify actual signature/catalog and installation, device load, direct PCM acquisition, lossless delivery, normal stop/removal of the same package in authorized environment. Register actual downloadable GitHub test-release artifacts with version, source SHA, file SHA-256, review results, environment limits and usage instructions, and pass independent verification. Source, build or hashes alone are not completion. External production certification, Microsoft distribution signing and production release retain separate approval requirements.

### Final product naming specification — FIXED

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

Apply the relevant naming information in the actual STEP 09 package and independently verify the installed Windows device/driver display information and distribution documentation in STEP 10. No new development step or budget change.

### Same-device priority and application labels — FIXED

- **ASIO and WASAPI ownership (D3).** The first API to activate successfully on the same Sound Device retains ownership. A later request from the other API is rejected while existing playback continues. ASIO operates as a single-client interface. Once ownership is released, a new session (epoch) can start. Other physical DACs operate independently. [Approved A06 ownership directive (Korean)](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_OWNERSHIP_AND_INTEGRATED_COMPLETION_DIRECTIVE_KO.md)
- **Within WASAPI.** Follow Windows settings for exclusive-mode access and priority. An exclusive request can preempt shared streams when exclusive priority is enabled. App-selected and Windows-default shared routes use the same shared mixer. Selecting the device directly in an app confers no additional priority. [Windows exclusive-mode policy](https://learn.microsoft.com/en-us/windows/win32/coreaudio/exclusive-mode-streams)
- **Application labels.** Use the same official device name, `DSDPCM (Sound-Device)`, for ASIO and WASAPI. Where the device and mode are selected separately, show the device name once and distinguish `ASIO`, `WASAPI Exclusive`, and `WASAPI Shared` in the UI or instructions. For a single list, append only the mode to the official device name. `System Default Output` follows the Windows default device. Native ASIO has no separate entry in the Windows default output list. Third-party apps control their display format. Use their verified labels in user guides. [Existing device name and routing contract (Korean)](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/RHYTHM_GAME_CONTRACT_KO.md)

## 10. Document hierarchy and transition
Root approved purpose → overall implementation directive → schedule → per-step directives. This is the overall product contract; it does not arbitrarily determine detailed schedule, budgets or technical methods. Preserve historical research and STEP 01 approval records. Do not execute the superseded mandatory shared acquisition STEP 02 instruction under the amended purpose. Proceed according to the amended schedule and relevant step directive. Registration itself is not a new test, build, installation or performance PASS.

## Experiment execution and retry rule (designer-approved)
- Experiment runners must not block retries based on one-shot execution locks, persistent .used/consumption markers, past execution counts or prior approval usage. Within approved experiment scope, the designer and implementer may rerun as needed after failures or interruptions and for reproducibility, comparison or remeasurement, without per-invocation approval or re-signing. Only prevention of actual concurrent driver-update conflicts is permitted, using a temporary OS resource automatically released when its process terminates. Preserve past run records solely as evidence. Treat actual unmet safety prerequisites, such as an unrecovered device, an active operation or invalid signing, separately. This rule supersedes earlier directives imposing one-shot approval consumption, permanent locks or blanket bans on retries. It does not require pointless automatic repetition and retains prohibitions on reinstalling known unsafe binaries and step-specific performance gates.
