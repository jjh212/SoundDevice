# Sound Device — STEP 08 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## 2026-12-15 current revision (takes precedence)
Preserve shared S=68f reference, WASAPI exclusive S=H and ASIO S=H. Inherit prior T03 [review](../ASIO/A06_T03_R2A_INDEPENDENT_REVIEW_HS_AUDIT.md). Current [revised A06](../ASIO/A06.md) covers exclusive delivery correction/verification only. Prior T03–T08 integrated resumption/forced 180s/exclusive 68f requirements do not apply to current A06. Preserve remaining shared STEP08 tasks OPEN, outside this execution scope. Retain historical record and nonconflicting safety/quality rules below.

---

## 이전 이력 / Historical record

## Objective
**Verify acquisition-mode compatibility in actual applications and validate the lossless supply performance established in STEP05/06/07 under real application use.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/step05-07-problem-refinement`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 07 approved path, existing app acquisition evidence and endpoint/consumer contract.

## Implementation and confirmation scope
Verify actual sustained acquisition and independent consumption for browser, game, streaming and music playback. Record app-specific format, routing and conditions preventing duplicate playback, self-output recapture and feedback. Correct only necessary compatibility defects. Identify unsupported or unverified apps and reasons. Claim app-original identity only with direct comparison evidence.

### Representative apps and state-based tests
Apply designer-approved policy in [overall directive §4.1–4.3](../../IMPLEMENTATION_DIRECTIVE.md). The table is designer-supplied classification, not PASS before actual app capability confirmation.

| App | In-app output selection | Exclusive setting | Verification target |
|---|---|---|---|
| YouTube (browser) | No | No | Windows default shared |
| PUBG | Yes | No | App-selected shared |
| DJMAX | Yes | No | App-selected shared |
| EZ2ON | Yes | No | App-selected shared |
| TIDAL | Yes | Yes | Actual exclusive/shared with exclusive ON/OFF |

- Record S01 (Windows default assignment), S02 (app configured to use Sound Device; distinguish explicit/default inherited selection), S03 (app exclusive configuration). Record configuration separately from actual stream open/ownership/PCM supply mode; mark unavailable information unknown. S03 logically requires S02; S01 is independent. Confirm app version and actual support.
- Verify representative Windows default shared, app-selected shared and app exclusive routes. Account for both shared routes using the same Windows Audio Engine and minimize redundant tests. With multiple simultaneous shared apps, verify supply of the relevant endpoint mixer output.
- Check actual exclusive-request priority over existing shared streams (when Windows preemption is permitted), absence of shared PCM mixing during exclusive ownership, rejection of second exclusive open on the same endpoint, and normal contract reconnection of shared supply after exclusive release. Do not infer successful exclusive opening from settings alone. Record new epochs and normal termination/errors. Reuse STEP07 transition/recovery evidence. No OS policy changes, forced exclusive conversion or endpoint hiding required.
- Record actual sustained P1→P2 supply, actual mode, accuracy/continuity, supply period and latency at evidenced boundaries for supported apps/formats. Separate shared latency from exclusive performance and assess low-latency feasibility for rhythm games. Reuse valid STEP05 instrumentation/evidence; without app-original/timing evidence, mark T01/T02 and app-original identity unverified. Do not substitute nominal periods for measured latency.
- Do not execute/bypass anti-cheat games in test-signing state or protected content. If a game or TIDAL actual environment meets a prohibited condition, record non-execution reason and verify only the equivalent route with a permitted independent test program/unprotected signal. Never mark the target app verified on that basis. No standalone UI development or unapproved ABI changes.

### Fixed settings and acquisition boundary
Windows shared: set Windows default output to DSDPCM (Sound-Device), app inherits default. App shared: select DSDPCM (Sound-Device) explicitly in app, exclusive OFF. App exclusive: same explicit selection, exclusive ON. Standalone app-selected tests use a separate physical DAC as Windows default; concurrent shared/priority tests use Sound Device as default. Shared supplies PCM actually delivered to P1 by Windows Audio Engine; exclusive supplies actually negotiated app PCM, both unchanged P1→P2. No direct interpretation of Sound Control Panel settings, device-side resampling or bit-depth conversion. Distinguish actual exclusive opening from setting ON.

### Eight fixed scenarios
| ID | YouTube | DJMAX | TIDAL | Check |
|---|---|---|---|---|
| T01 | Windows shared | — | — | Default route |
| T02 | — | App shared | — | App-selected route |
| T03 | — | — | App exclusive | Exclusive route |
| T04 | Windows shared | App shared | — | Concurrent mixer output |
| T05 | Windows shared | — | App shared | Concurrent mixer output |
| T06 | Windows shared | — | App exclusive | Priority, isolation, shared restoration |
| T07 | Separate physical DAC | — | App exclusive | No noise/contamination during other default DAC playback |
| T08 | — | — | App exclusive | Concurrent foobar2000 D2R exclusive playback; endpoint independence |

T06: YouTube playing then TIDAL exclusive request; TIDAL exclusive playing then YouTube request; shared restoration after exclusive release. Record actual OS preemption policy and app reconnection. Do not conflate normal transition epoch termination/restart with abnormal interruption. Retain same-endpoint second exclusive-open rejection and feedback prevention. T04/T05 verify lossless post-mixer PCM, not pre-mixer app originals.

T08 — Start foobar2000 exclusive playback on D2R, then TIDAL exclusive playback on DSDPCM (Sound-Device). Verify actual exclusive opening and concurrent operation on both endpoints, normal D2R playback, lossless continuous TIDAL PCM delivery P1→P2 on Sound Device, and no foobar2000 PCM contamination. Require P01 100%; measure P02–P06 and compare against baseline. D2R analog measurement and Sound Processor rendering to D2R are out of scope. Distinguish second exclusive opening on the same endpoint (rejected) from concurrent exclusive use on different endpoints. Record actual negotiated formats and playback states; check reverse start order and independent stopping if needed.

### STEP05–07 performance revalidation
Designer decision (2026-12-13): FIX all four modes (Ultra, Low-latency, Media, High-quality) at 68f referenced to 48kHz (1.416667ms), round-half-up mapping to actual negotiated rate, retain 1ms declaration. Adopt successful P01 baseline `1cc792f2c234e2e0985143571127f1b17b3d6677` (no C01/C02/C03). P01 100% lossless PCM and uninterrupted supply is the sole supply-performance gate; measure, record and compare all P02–P06. End cumulative individual gates and sequential refinement. Preserve mandatory format, lifecycle, compatibility, safety and recovery requirements of each step.
Inherit actual approved results from [final 180s baseline test](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md). Separate signal generation from observation in existing tester to observe real app signals; reuse P1/P2 PCM comparison and timing/resource instrumentation. Mandatory: compatibility requirements and P01 100% exact PCM, zero abnormal interruption/errors. Measure and compare P02 clock/phase/recovery, P03 intervals/>2T, P04 jitter P99/MAX, P05 T01/T12/T02 P50/P99/MAX and P06 CPU/memory. Numerical misses alone do not disqualify. Mark T01/T02 unmeasured without P0 reference signal/timing evidence; no estimates as substitutes. Record actual negotiated format, app version, routing, load, duration, sample counts and boundary differences; compare only comparable conditions directly. App-original bit-perfect requires actual app-output evidence. Full P1→P2 sequence comparison remains mandatory. Minimally correct actual compatibility defects only. Each scenario uses 180s; no new numerical performance gates.

### Common 180-second observation and live format-change test — designer decision (2026-12-13)
- Observe each T01–T08 for 180s wall-clock (24 min total for eight cases; preparation, installation, recovery and necessary retests separate). Verify attachment to already-playing apps. Preparation untimed. Perform prescribed transitions/exclusive requests/releases during observation; do not arbitrarily restart windows or erase failures.
- Windows shared and app shared: while playing, separately change supported bit depth and sample rate in Windows Sound Control Panel default format for Sound Device. For concurrent shared playback, check both apps and newly negotiated mixer output format. App exclusive: verify actual output format changes through unprotected tracks of different supported PCM bit depths/rates or actual app settings. Do not force conversion of exclusive PCM based on Windows default format changes. T06 checks applicable routes before/after shared/exclusive transition; T07/T08 verify other DAC playback independence during Sound Device format changes. Record actual change order, values and count; distinguish unsupported/unverified changes where app/OS does not permit them. No arbitrary exhaustive format combinations or added duration gates.
- Verify actual negotiated P1/P2 formats, frame mapping, epochs, sequence and original-byte exactness before/after each change, normal termination/drain, renegotiation, reconnection and resumed supply. Retain time-based 68f mapping; record actual shared engine negotiation differences. No reinterpretation of old PCM as new format, silence/frame insertion/deletion or other-source contamination.
- Record change request/notification time (only actually evidenced boundary), prior last P2 to new first P2, new ARM to first P2, actual format notification to new first P2, and uncaptured intervals. Do not equate UI Apply click with notification time. Distinguish normal OS/app transition interruption from abnormal supply defects, without concealing or assuming normality of uncaptured intervals. Judge a transition normal only with evidence of intended cause and actual recovery. P01 requires 100% full-sequence exactness and zero abnormal supply failures in each actual active epoch plus verification of overall transition compatibility. Measure/record P02–P06 by format/epoch and compare with 180s baseline where comparable. Mark T01/T02 unmeasured without P0 evidence; mark transition latency unmeasured if notifications missing/ambiguous. No new numerical acceptance thresholds.
- **Designer-controlled free changes:** During the 180s observation, the designer freely changes supported bit depth and sample rate at any chosen time, order and count. No fixed schedule, order, combinations, counts, waiting interval or manual timing input. Separate or simultaneous changes are permitted. Observer automatically detects changes and retains actual before/after formats and events. Record failed/unapplied changes, multiple notifications and further changes during transitions. Mark an unexercised bit-depth or sample-rate change as unverified.
- **Per-transition timing:** On a common QPC clock record actual format-change notification, previous last P1 acquisition/last P2 supply, previous epoch STOP/end, new epoch start/ARM and new first P1 acquisition/first P2 supply, wherever evidenced. (1) Stop delay = signed actual notification to prior supply ending, (2) restart delay = signed actual notification to first new supply, (3) supply gap = prior last P2 to new first P2, (4) new ARM to first P2. Also record P1 last-to-first gap separately. Last-packet interval is not audible silence length or exact STOP execution time. If actual STOP/START event timestamps cannot be established, mark those metrics unmeasured and distinguish last/first PCM observations. If notification-to-epoch attribution is ambiguous, mark notification-based delay unmeasured; preserve negative differences. Distinguish uninterrupted format changes with actual format and continuity evidence; do not force interruptions. Per-transition CSV records before/after bit depth, container/valid bits, sample rate, PCM encoding, epochs, raw QPC and ms, P01 verdict, uncaptured intervals and recovery status. Timing values are measurements, not new numerical acceptance gates.
- **Pop/tick noise verification at format changes:** Analyze existing PCM observation evidence around every actual format transition during the free 180s observation, including prior last/new first P1 and P2 PCM and adjacent samples. Identify candidate abrupt per-channel sample changes, short impulses/spikes, abnormal silence, loss, duplication, reordering or format reinterpretation and correlate with transition event/QPC, epoch and frame position. Decode each epoch using actual container/valid bits and encoding; amplitude normalization is permitted only on analysis copies. Do not assume a single continuous sequence across different sample-rate boundaries or process product PCM. Record analysis windows, detection method, actual measured quantities and limits; reuse existing instrumentation first. Do not attribute natural musical transients, normal source stop/start or OS/app-originated transition discontinuities to Sound Device without evidence.
- **Attribution and verdict:** Compare original P1 and P2 at matching epoch/frame positions to distinguish transients already present at P1 and passed unchanged from new data/supply defects at P2. Even when P1/P2 data match, separately check supply gaps and normal/abnormal termination/resumption events. Confirmed Sound Device-attributable digital defects such as PCM alteration/loss or abnormal supply interruption fail existing P01/compatibility requirements. Candidate detections or amplitude values alone do not disqualify. Link per-transition P1/P2 candidate counts, positions, measured quantities, attribution (present at P1/device defect/unknown), observation limits and transition delays. Mark missing evidence unmeasured and uncertain attribution unknown. Actual analog DAC pops/ticks and audible silence/noise are outside Sound Device scope; PCM analysis cannot guarantee silence. No independent additional test, arbitrary numerical acceptance thresholds, pop-suppression DSP, fades or silence insertion. Analyze existing 180s evidence after capture; retain actual audio locally and submit non-audio measurements only in Review.
- Reuse current T01 live-attach/180s format-switch candidate first. No candidate PASS before field evidence. Preserve successful P01 supply algorithm; correct actual compatibility defects only. Retain evidence protection/privacy/recovery and local raw evidence/non-audio Review submission rules.

## Prohibitions
No protected-content bypass, anti-cheat game testing in test-signing state, high-latency loopback fallback, mandatory particular mode or unauthorized system changes. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Eight compatibility scenarios, 180s each, live bit-depth/sample-rate changes, recovery and transition pop/tick digital-defect verification; actual negotiated format, routing, exclusive priority, restoration and isolation; P01 100%; measure all P02–P06 and compare against final 180s baseline. Disclose failures, unsupported, unmeasured and limitations.

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.

## Resumption condition after ASIO fork — 2026-12-14
On codex/asio-development inherit WASAPI T01/T02 normal-delivery PASS. Defer T03–T08 until [ASIO A01–A05 catch-up](../ASIO/SCHEDULE.md) completes and independently passes. Resume original T03–T08 on same product with [A06 integrated testing](../ASIO/A06.md). Preserve original objectives, mandatory requirements and OPEN items.

## Independent mode Golden versions (2026-12-15)
[Four-mode Golden registry](../CAPTURE_MODE_GOLDEN_REGISTRY.md) assigns ASIO v1.0.0, WASAPI-EX v1.0.0, WASAPI-SH v1.0.0, WIN-SH v1.0.0 separately. See registry for frozen identities, validated scope and protected prior successes. No new field test or product change.
