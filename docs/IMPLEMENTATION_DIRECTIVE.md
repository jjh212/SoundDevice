# Sound Device — Overall implementation directive
English | [한국어](IMPLEMENTATION_DIRECTIVE_KO.md)

## 2026-12-15 supply contract revision (current precedence)
Windows/app shared S=68f (48kHz proportional mapping); WASAPI exclusive/ASIO S=H. Current scope is WASAPI exclusive correction and exclusive/ASIO tests in the [revised ASIO overall directive](development/ASIO/IMPLEMENTATION_DIRECTIVE.md). Supersede current application of all-mode 68f and compound T03–T08 tests. Preserve existing shared successes and unverified items.

---

## 이전 이력 / Historical record

2026-12-10 KST. Governed by the [designer-approved purpose](../README.md) and [development constitution](../AGENTS.md). Product branch: `codex/step05-07-problem-refinement`.

## 1. Objective
**Acquire PCM played on Windows as quickly and accurately as possible at the driver level, and supply it to DSDPCM Sound Engine and DSDPCM Sound Processor with lossless delivery and the lowest achievable latency.**
Complete an independent Windows PCM supply driver that maximizes time and system resources available to downstream real-time processing. The two products are principal consumers, not exclusive dependencies.

**Current design — designer decision 2026-12-13.** FIX all modes at 68f referenced to 48kHz (1.416667ms); round-half-up mapping to actual negotiated rate; retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate. Measure, record and compare all P02–P06; end cumulative individual gates and sequential refinement. Prioritize supply stability among qualifying candidates, then latency and resource efficiency. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements.

68f passed P01 8/8 in 30s selection; final measured verdict pending for eight rates ×180 continuous seconds (24 min). No per-mode repetitions. STEP08 combines actual app compatibility and real-use validation against final STEP05–07 measurements. Require P01 100% and compatibility, measure and compare P02–P06; mark T01/T02 unmeasured without P0 evidence.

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

### 4.1 Target users and acquisition routes — designer-approved (2026-12-10)
Principal users are advanced users seeking the lowest latency or highest sound quality. Exclusive mode is the core route; shared mode is a supplementary route for actual app compatibility. Do not sacrifice exclusive-mode accuracy, latency or stability for shared-mode support.

| Route | User setting | Actual PCM acquisition |
|---|---|---|
| Windows shared | Sound Device is Windows default; app uses default route | Direct driver acquisition of PCM supplied by Windows Audio Engine/Mixer |
| Application shared | App explicitly selects Sound Device; exclusive unsupported/OFF | Direct acquisition of PCM supplied through the same shared audio engine |
| Application exclusive | App actually opens Sound Device in exclusive mode | Direct PCM acquisition bypassing Windows Mixer |

Three user-facing routes, two actual acquisition paths (shared/exclusive). Explicit endpoint selection and actual exclusive open are distinct; do not claim mixer bypass or exclusive ownership from explicit selection alone. Explicit app routing takes precedence over default selection for that app, not exclusive ownership over other shared streams.

Preserve actual PCM delivered by Windows Audio Engine in shared mode and actually negotiated/delivered app PCM in exclusive mode, unchanged P1→P2. No direct Sound Control Panel interpretation or device-side conversion. Distinguish Windows default assignment / app explicit assignment with exclusive OFF / app explicit assignment with exclusive ON.

### 4.2 States and priority
| ID | State |
|---|---|
| S01 | Is Sound Device the Windows default output endpoint? |
| S02 | Is the app configured to use Sound Device as output (explicit selection or effective target inherited from default; record selection method separately)? |
| S03 | Is the app configured to use Sound Device in exclusive mode? |

Logically S03=ON requires S02=ON; S01 is independent. Distinguish configuration from actual stream opening, ownership and supply; mark unexposed external app settings unknown. Configuration ON alone does not establish actual exclusive-open success. Do not equate RAW processing mode with exclusive mode. Establish actual mode identification from supported APIs/evidence; disclose unavailable information.

Actual exclusive ownership > shared supply > idle. Under permitted Windows exclusive preemption policy, exclusive streams take precedence over shared streams; prohibit mixing other exclusive/shared sources into an active exclusive stream. A second exclusive open on the same endpoint must be rejected. Concurrent exclusive use of distinct endpoints is permitted without cross-endpoint PCM contamination. Check shared-route resumption capability after release. Do not assume stored endpoint selections across apps can be blocked; target actual opens/ownership. Endpoint hiding/disabling, forced exclusive conversion and OS policy bypass are not required. Multiple shared sources on one endpoint yield Windows Mixer output; do not claim pre-mixer per-app bit-perfect PCM. Preserve single-consumer/single-active-render-stream/epoch contract and normal termination/reconnection rules. Verify shared-to-exclusive transition and shared resumption after release under approved contract, including new epochs.

No standalone Sound Device control panel, settings window or tray UI. Windows and apps own device selection/exclusive settings; Sound Processor/Engine or external consumers own presentation and necessary supported controls. Sound Device supplies supported status, information and control contracts. No changes to approved STEP03 ABI without separate authorization.

### 4.3 Representative apps and test assignment
| App | In-app output selection | Exclusive setting | Expected user route |
|---|---|---|---|
| YouTube (browser) | No | No | Windows shared |
| PUBG | Yes | No | Application shared |
| DJMAX | Yes | No | Application shared |
| EZ2ON | Yes | No | Application shared |
| TIDAL | Yes | Yes | Application exclusive (ON), shared (OFF) |

The table is designer-supplied test classification, not verified version-specific app capabilities or product results. Record separate browser/OS per-app routing under actual conditions. Verify representative routes and exclusive preemption/ownership limits in [STEP08](development/STEP08/DIRECTIVE.md). Do not test anti-cheat games in test-signing state or protected content; record limitations. Permitted test programs using equivalent routes may verify the route itself, never substitute for app PASS. Measure actual shared-route latency where boundary evidence permits and assess latency reduction for rhythm games. Do not impose new arbitrary shared numerical limits or force exclusive support. Preserve STEP04 and 72f success history. Current STEP08 uses eight YouTube/DJMAX/TIDAL/foobar2000 (D2R) scenarios, 180s each. Verify live bit-depth/sample-rate changes, actual renegotiation, supply recovery and transition latency. Use Windows default format changes in shared mode and actual app output format changes in exclusive mode; record P01 and P02–P06 before and after transitions.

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

### 6.1 Current measurement contract
Measure P01 exactness/continuity, P02 clock/phase, P03 intervals/>2T, P04 jitter, P05 T01/T12/T02, P06 CPU/memory. Numerical misses in P02–P06 alone do not disqualify. STEP08 compares with final 180s baseline; full P1→P2 sequence comparison remains mandatory.

## 7. Common implementation and verification rules
Reuse working implementations and valid evidence, make only necessary changes, review prior art when selecting new technology, maintain implement→confirm→correct→build/accept sequence. No unnecessary repeated experiments, refactoring or full rebuilds.
Implementers implement only assigned objectives and report actual changes, self-checks and residual defects at pinned SHA. Independent verifier checks actual source, execution, measurements and artifacts, decides PASS/FAIL/HOLD, and does not modify product source. Verifier decides progression within approved schedule; track non-blocking OPEN separately without waiving final requirements. Avoid repeated designer involvement except actual design changes or essential field actions.
Consolidate and minimize necessary Windows field actions in authorized isolated environment under recovery rules. Retain existing build/install authority. Preserve actual raw evidence, failures, interruptions, hashes and source identity on GitHub; provide stable download paths for publishable large artifacts. Do not disclose personal data, protected audio or signing private keys.

**Self-recovery and experiment continuation — designer-mandated (2026-12-13 KST)**

- After a failed or interrupted test, installation, build or similar operation, the implementer performs self-recovery within authorized scope using existing recovery methods and checks the established mandatory safety and functional conditions. Once normal recovery is confirmed, immediately continue the experiment/refinement without a separate recovery report, verification request, verifier reapproval or designer approval.
- Record the failure, recovery, actual checks and evidence together in the existing experiment results; request consolidated verification upon implementation completion. Do not conceal failures or describe unconfirmed recovery as successful. The verifier reviews these records in consolidated verification and must not introduce a separate recovery approval gate.
- Report immediately only if self-recovery is impossible, actual mandatory safety/functional conditions remain unmet, or direct designer intervention is necessary. Do not proceed with unsafe subsequent installation/testing while the device remains unrecovered. Retain the prohibition on reinstalling known unsafe binaries and all existing mandatory safety/recovery requirements.
- Once the implementer confirms actual successful recovery, the verifier's individual evidence-access limitations or incomplete separate recovery review alone must not block further experiments. Accurately document independent verification scope and unconfirmed evidence during consolidated review. This rule supersedes earlier per-recovery reporting, approval and experiment-resumption restrictions without changing performance acceptance criteria or final independent-verification requirements.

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

## ASIO branch decision — 2026-12-14
Freeze WASAPI T01/T02 normal-delivery passes; ASIO catch-up then integrated T03–T08. On codex/asio-development apply [ASIO overall directive](development/ASIO/IMPLEMENTATION_DIRECTIVE.md) and [ASIO schedule](development/ASIO/SCHEDULE.md). Preserve original objective and success records. Defer T03 until independent ASIO catch-up approval.
