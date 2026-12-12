# Sound Device — Overall implementation directive
English | [한국어](IMPLEMENTATION_DIRECTIVE_KO.md)

2026-12-10 KST. Governed by the [designer-approved purpose](../README.md) and [development constitution](../AGENTS.md). Product branch: `codex/e02-product-development`.

## 1. Objective
**Acquire PCM played on Windows as quickly and accurately as possible at the driver level, and supply it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless delivery and the lowest achievable latency.**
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

### 4.1 Target users and PCM acquisition modes — designer definition (2026-12-10, refined 2026-12-11)
Principal users are advanced users seeking the lowest latency or highest sound quality. Exclusive mode is the core route; shared mode is a supplementary route for actual app compatibility. Do not sacrifice exclusive-mode accuracy, latency or stability for shared-mode support.

| PCM acquisition mode | In-app output selection | Exclusive use | Endpoint selection owner | Actual PCM acquisition |
|---|---|---|---|---|
| 1. Application Shared | Sound Device explicitly selected | Unsupported/OFF; actual shared | Application | Direct driver acquisition of PCM supplied by Windows Audio Engine/Mixer |
| 2. Application Exclusive | Sound Device explicitly selected | ON and actual exclusive open | Application | Direct PCM acquisition bypassing Windows Mixer |
| 3. Windows Shared | In-app selection unavailable or unused | Actual shared | Windows default output assignment (required) | Direct driver acquisition of PCM supplied by Windows Audio Engine/Mixer |

Classification depends on actual selection owner and actual stream mode, not a fixed app capability list. Exclusive-capable apps may operate shared with exclusive OFF. Record Windows Volume Mixer per-app routing separately from in-app explicit selection as actual routing evidence. If OS per-app routing alone supplies Sound Device while Windows default is another endpoint, it is technically a shared path, but does not satisfy the designer-defined Windows Shared default-output requirement. Record actual endpoint/stream state separately if configuration differs from effective routing. ASIO support alone is not evidence of WASAPI exclusive opening. Shared acquisition uses mixer output format; exclusive uses actually negotiated native PCM. No internal Sound Device SRC/bit-depth conversion.

**PCM acquisition format policy — designer decision (2026-12-11)**

| Acquisition mode | Sample rate determined by | Bit depth determined by |
|---|---|---|
| Application Exclusive | App request and actual negotiation | App request and actual negotiation |
| Application Shared | Windows `DSDPCM(Sound-Device)` endpoint default format | Same endpoint default format |
| Windows Shared | Windows `DSDPCM(Sound-Device)` endpoint default format | Same endpoint default format |

Both shared modes have identical format selection policy; only routing differs. Application Shared follows Sound Device's own default format even when another DAC is Windows default. Distinguish Audio Engine internal representation and app-submitted format from endpoint supply format. Preserve actual negotiated sample rate, container bits, valid bits, integer/float PCM representation and channel information. If configured and actual supplied formats differ, document the cause and hold equivalence verification. No unilateral format change at this stage; Ultra/Low Latency 48kHz lock remains a post-measurement decision.

**Existing PCM format support and mandatory reuse — designer confirmation (2026-12-12)**

- Reuse the existing DSDPCM(Sound-Device) Windows endpoint-properties default-format selector unchanged. The designer confirms the configured range of 16/24/32bit × 44.1/48/88.2/96/176.4/192/352.8/384kHz (24 nominal combinations). Distinguish format exposure in Windows settings from actual shared-stream delivery verification.
- The [STEP05–07 frozen candidate RenderCircuit.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp#L338-L373) already registers eight stereo native PCM rates and five representations (16/16 integer, 24/24 integer, 32/24 integer, 32/32 integer, 32/32 float), totaling40. Distinguish the 24 nominal Windows UI combinations from 40 native representations. Reuse existing STEP05–07 evidence; do not claim complete shared-mode PASS from UI exposure alone.
- Windows Shared and Application Shared capture bit-perfect the actual mixer-output PCM at the bit depth/sample rate selected by the user in that endpoint's properties. Application Exclusive does not force that setting and captures actual app-emitted negotiated PCM bit-perfect. P1→P2 always preserves exact native PCM. No Sound Device SRC, bit-depth conversion, volume correction or dithering.
- STEP08 must reuse existing endpoint format settings, negotiation, acquisition and delivery. No new format-settings UI, reimplementation of existing format features or modification of working logic. Reuse existing tester/evidence, verify actual representative app supply format against settings and integrity, and minimally fix only demonstrated compatibility defects. Do not require redundant format verification or unnecessary exhaustive retesting. This definition is not an instruction to change ongoing STEP05–07 or authorization to start STEP08.

Three user-facing routes, two actual acquisition paths (shared/exclusive). Explicit endpoint selection and actual exclusive open are distinct; do not claim mixer bypass or exclusive ownership from explicit selection alone. Explicit app routing takes precedence over default selection for that app, not exclusive ownership over other shared streams.

### 4.2 Endpoint assignment, states and priority — designer decision (2026-12-11)

| Priority | PCM acquisition mode | In-app `DSDPCM(Sound-Device)` selection | Windows default `DSDPCM(Sound-Device)` assignment | Exclusive |
|---|---|---|---|---|
| 1 | Application Exclusive | Required | Not required | Actual ON |
| 2 | Application Shared | Required | Not required | OFF/unsupported |
| 3 | Windows Shared | Not required | Required | OFF |

Priorities 1/2 may retain another DAC as Windows default. Priority 3 requires Sound Device as Windows default and the app actually using that default. Priority 1 is first successful actual exclusive ownership (not merely a saved setting); to change apps, release existing ownership, then select/open Sound Device exclusively in the other app. No forced preemption/automatic release of an existing exclusive owner. Priorities 2/3 describe user routing preference, not exclusive ownership among shared streams or per-app selection/exclusion/muting after mixing. If both shared routes simultaneously supply one endpoint, acquire the entire mixer output.

| ID | State |
|---|---|
| S01 | Is Sound Device the Windows default output endpoint? |
| S02 | Is the app configured to use Sound Device as output (explicit selection or effective target inherited from default; record selection method separately)? |
| S03 | Is the app configured to use Sound Device in exclusive mode? |

Logically S03=ON requires S02=ON; S01 is not required for priorities 1/2 and must be ON for priority 3. Distinguish configuration from actual stream opening, ownership and supply; mark unexposed external app settings unknown. Configuration ON alone does not establish actual exclusive-open success. Do not equate RAW processing mode with exclusive mode. Establish actual mode identification from supported APIs/evidence; disclose unavailable information.

Actual exclusive ownership > shared supply > idle. Under permitted Windows exclusive preemption policy, exclusive streams take precedence over shared streams; prohibit mixing other exclusive/shared sources into an active exclusive stream. A second exclusive open must be rejected. Check shared-route resumption capability after release. While an exclusive owner holds `DSDPCM(Sound-Device)`, limiting selection by other apps is a design goal. If a supported safe method exists, hide it from other apps' lists or disable their selection item (greyed out); otherwise mandatory actual open/use refusal applies regardless of displayed selection. Preservation of the first owner's normal PCM supply, session, format and endpoint identity is mandatory. External app UI control is unverified; no forced UI manipulation/hooks, system-wide endpoint disabling/removal, unauthorized configuration changes, forced exclusive conversion or OS policy bypass. Restore normal select/open availability after release. Do not claim stored app settings have been blocked. Multiple shared sources on one endpoint yield Windows Mixer output; do not claim pre-mixer per-app bit-perfect PCM. Preserve single-consumer/single-active-render-stream/epoch contract and normal termination/reconnection rules. Verify shared-to-exclusive transition and shared resumption after release under approved contract, including new epochs.

Technical references (Microsoft Learn): [Exclusive-Mode Streams](https://learn.microsoft.com/en-us/windows/win32/coreaudio/exclusive-mode-streams), [Endpoint device states](https://learn.microsoft.com/en-us/windows/win32/coreaudio/device-state-xxx-constants), [Recovering from an Invalid-Device Error](https://learn.microsoft.com/en-us/windows/win32/coreaudio/recovering-from-an-invalid-device-error).

No standalone Sound Device control panel, settings window or tray UI. Windows and apps own device selection/exclusive settings; Sound Processor/Engine or external consumers own presentation and necessary supported controls. Sound Device supplies supported status, information and control contracts. No changes to approved STEP03 ABI without separate authorization.

### 4.3 Representative apps and test assignment
| App | In-app output selection | Exclusive setting | Expected user route |
|---|---|---|---|
| Chrome/YouTube (browser) | Unavailable or unused | Ordinary shared | Windows shared |
| PUBG | Yes | No | Application shared |
| DJMAX | Yes | No | Application shared |
| EZ2ON | Candidate; verify | Exclusive capability to verify | Application exclusive candidate if actual WASAPI exclusive open; shared if actual shared |
| TIDAL | Yes | Yes | Application exclusive (actual open), shared (OFF) |
| foobar2000 | Yes | Yes (supported output configuration) | Application exclusive/shared according to actual open |

The table is designer-supplied test classification, not verified version-specific app capabilities or product results. Record separate browser/OS per-app routing under actual conditions. Verify representative routes and exclusive preemption/ownership limits in [STEP08](development/STEP08/DIRECTIVE.md). Do not test anti-cheat games in test-signing state or protected content; record limitations. Permitted test programs using equivalent routes may verify the route itself, never substitute for app PASS. Measure actual shared-route latency where boundary evidence permits and assess latency reduction for rhythm games. Do not impose new arbitrary shared numerical limits or force exclusive support. Preserve ongoing STEP05–07 40 PCM representations/32 frame mappings, four-mode 52/72/480/4800 and 1ms FIX, 60/180/180s plus 240s supplementary limit. Designer decides shared Ultra/Low Latency 48kHz lock with preserved bit depth after full measured comparison. This refinement is not STEP08 start approval or a new product implementation directive.

## 5. Delivery and public consumer contract
Preserve acquired PCM sample values, frame count/order, channel order, sample rate and valid precision.
Define format, frame range/sequence, buffer ownership/lifetime, synchronization, clock/time information and normal termination, interruption, error and reconnection semantics. Minimize unnecessary copying, waiting, computation and memory. Do not hide underruns, overruns or loss by silence insertion, overwrites or frame deletion. Select technology, ABI and buffer values from evidence, not arbitrary mandates.
Verify actual delivery with an independent receiver without proprietary DSDPCM dependencies. Provide a contract applicable to Sound Engine and Sound Processor common PCM input; modifying those products' source is outside this project.

## 6. Performance and verification contract
**Accuracy and stability are mandatory constraints; minimize acquisition/delivery latency and compute/memory cost subject to them.**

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

Designer authorization, 2026-12-10: advance initial naming application to before the STEP 04 minimum test build. Confirm product display names, INF metadata and installed device display in STEP 04; preserve the same names in the STEP 09 final package and installation/removal documentation, and independently verify final distribution display and documentation in STEP 10. No internal identifier or signing publisher changes. No new step or budget change. [Naming directive](development/STEP04/NAMING.md).

## 10. Document hierarchy and transition
Root approved purpose → overall implementation directive → schedule → per-step directives. This is the overall product contract; it does not arbitrarily determine detailed schedule, budgets or technical methods. Preserve historical research and STEP 01 approval records. Do not execute the superseded mandatory shared acquisition STEP 02 instruction under the amended purpose. Proceed according to the amended schedule and relevant step directive. Registration itself is not a new test, build, installation or performance PASS.

## Experiment execution and retry rule (designer-approved)
- Experiment runners must not block retries based on one-shot execution locks, persistent .used/consumption markers, past execution counts or prior approval usage. Within approved experiment scope, the designer and implementer may rerun as needed after failures or interruptions and for reproducibility, comparison or remeasurement, without per-invocation approval or re-signing. Only prevention of actual concurrent driver-update conflicts is permitted, using a temporary OS resource automatically released when its process terminates. Preserve past run records solely as evidence. Treat actual unmet safety prerequisites, such as an unrecovered device, an active operation or invalid signing, separately. This rule supersedes earlier directives imposing one-shot approval consumption, permanent locks or blanket bans on retries. It does not require pointless automatic repetition and retains prohibitions on reinstalling known unsafe binaries and step-specific performance gates.
