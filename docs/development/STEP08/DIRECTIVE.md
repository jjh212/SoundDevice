# Sound Device — STEP 08 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Establish actual acquisition and independent consumption compatibility for browsers, games, streaming and music playback.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
STEP 07 approved path, existing app acquisition evidence and endpoint/consumer contract.

## Implementation and confirmation scope
Verify actual sustained acquisition and independent consumption for browser, game, streaming and music playback. Record app-specific format, routing and conditions preventing duplicate playback, self-output recapture and feedback. Correct only necessary compatibility defects. Identify unsupported or unverified apps and reasons. Claim app-original identity only with direct comparison evidence.

### Representative apps and state-based tests
Apply designer-approved policy in [overall directive §4.1–4.3](../../IMPLEMENTATION_DIRECTIVE.md). The table is designer-supplied classification, not PASS before actual app capability confirmation.

| App | In-app output selection | Exclusive setting | Verification target |
|---|---|---|---|
| Chrome/YouTube (browser) | Unavailable or unused | Ordinary shared | Windows default assigned shared |
| PUBG | Yes | No | App-selected shared |
| DJMAX | Yes | No | App-selected shared |
| EZ2ON | Candidate; verify | Exclusive capability to verify | Actual WASAPI exclusive candidate and actual shared |
| TIDAL | Yes | Yes | Actual exclusive/shared with exclusive ON/OFF |
| foobar2000 | Yes | Yes (supported output configuration) | Actual exclusive/shared |

- Record S01 (Windows default assignment), S02 (app configured to use Sound Device; distinguish explicit/default inherited selection), S03 (app exclusive configuration). Record configuration separately from actual stream open/ownership/PCM supply mode; mark unavailable information unknown. S03 logically requires S02; S01 is not required for application exclusive/shared and must be ON for Windows Shared. Confirm app version and actual support.
- Verify representative Windows default assigned shared (Windows Shared), app-selected shared (Application Shared) and actual app exclusive (Application Exclusive) routes. Distinguish in-app and OS per-app selection. OS per-app assignment alone does not satisfy the default-output requirement. Verify application exclusive/shared with another DAC as Windows default. Priority: exclusive > application shared > Windows Shared; verify first successful exclusive ownership and release before a different app opens exclusively. Shared priority describes routing preference, not separation/blocking of apps after mixing on the same endpoint. ASIO support alone does not establish a WASAPI exclusive open. Account for both shared routes using the same Windows Audio Engine and minimize redundant tests. With multiple simultaneous shared apps, verify supply of the relevant endpoint mixer output.
- Check actual exclusive-request priority over existing shared streams (when Windows preemption is permitted), absence of shared PCM mixing during exclusive ownership, rejection of second exclusive open, and normal contract reconnection of shared supply after exclusive release. Do not infer successful exclusive opening from settings alone. Record new epochs and normal termination/errors. Reuse STEP07 transition/recovery evidence. While exclusively occupied, assess hiding/greying out other apps' selection entries only if supported and safe for uninterrupted incumbent operation; otherwise actual open refusal (e.g., AUDCLNT_E_DEVICE_IN_USE) satisfies the selection restriction objective. Verify incumbent P1/P2 continuity and identity, refusal of other opens and reselection/open after release. Record external UI display separately from actual open results. No system-wide endpoint disabling/removal, UI hooks, unauthorized OS changes or forced exclusive conversion. This is not a separate new research or UI implementation directive; verify within existing STEP08.
- Verify actual shared supply sample rate/bit depth against the same Sound Device endpoint default format for both shared modes, including Application Shared with another DAC as Windows default. Record configured and negotiated/supplied formats separately (container/valid bits, integer/float); document mismatches and HOLD. Exclusive follows app request/actual negotiation. No unilateral format forcing in current scope.
- Record actual sustained P1→P2 supply, actual mode, accuracy/continuity, supply period and latency at evidenced boundaries for supported apps/formats. Separate shared latency from exclusive performance and assess low-latency feasibility for rhythm games. Reuse valid STEP05 instrumentation/evidence; without app-original/timing evidence, mark T01/T02 and app-original identity unverified. Do not substitute nominal periods for measured latency.
- Do not execute/bypass anti-cheat games in test-signing state or protected content. If a game or TIDAL actual environment meets a prohibited condition, record non-execution reason and verify only the equivalent route with a permitted independent test program/unprotected signal. Never mark the target app verified on that basis. No standalone UI development or unapproved ABI changes.

### PCM capture format and bit-perfect adjudication — designer decision
Preserve the existing top-level PCM format selection policy and clarify the STEP08 verification boundary.

| Mode | Bit depth/sample rate authority | Bit-perfect comparison reference |
|---|---|---|
| Windows Shared | Windows DSDPCM(Sound-Device) endpoint default format | Actual Windows Audio Engine mixer-output PCM supplied to that endpoint |
| Application Shared | Same Sound Device endpoint default format | Actual Windows Audio Engine mixer-output PCM supplied to that endpoint |
| Application Exclusive | Actual application output and negotiated native PCM format | Actual PCM emitted by the application to Sound Device |

The two shared modes differ only in routing. Windows mixing/format conversion between application original and mixer output is not a Sound Device error; do not claim app-original bit perfection in shared mode. Exclusive does not force endpoint default format and captures actual app-emitted PCM bit-perfect. Distinguish source before app-internal DSP/volume from actual app output. Preserve negotiated sample rate, container/valid bits, integer/float, channels and order. No Sound Device SRC, bit-depth conversion, volume adjustment, dithering or arbitrary format conversion. Exact P1→P2 payload identity mandatory (zero modification/loss/duplication/order errors); judge P0→P1 bit perfection only with actual mode-specific comparison reference above. Mark insufficient evidence unverified and configured/actual format mismatch HOLD with cause. No change to supported scope, protection policy, ABI or mode performance targets. Not STEP08 start authorization or instruction to modify ongoing STEP05–07.

**Existing PCM format support and mandatory reuse — designer confirmation (2026-12-12)**

- Reuse the existing DSDPCM(Sound-Device) Windows endpoint-properties default-format selector unchanged. The designer confirms the configured range of 16/24/32bit × 44.1/48/88.2/96/176.4/192/352.8/384kHz (24 nominal combinations). Distinguish format exposure in Windows settings from actual shared-stream delivery verification.
- The [STEP05–07 frozen candidate RenderCircuit.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp#L338-L373) already registers eight stereo native PCM rates and five representations (16/16 integer, 24/24 integer, 32/24 integer, 32/32 integer, 32/32 float), totaling40. Distinguish the 24 nominal Windows UI combinations from 40 native representations. Reuse existing STEP05–07 evidence; do not claim complete shared-mode PASS from UI exposure alone.
- Windows Shared and Application Shared capture bit-perfect the actual mixer-output PCM at the bit depth/sample rate selected by the user in that endpoint's properties. Application Exclusive does not force that setting and captures actual app-emitted negotiated PCM bit-perfect. P1→P2 always preserves exact native PCM. No Sound Device SRC, bit-depth conversion, volume correction or dithering.
- STEP08 must reuse existing endpoint format settings, negotiation, acquisition and delivery. No new format-settings UI, reimplementation of existing format features or modification of working logic. Reuse existing tester/evidence, verify actual representative app supply format against settings and integrity, and minimally fix only demonstrated compatibility defects. Do not require redundant format verification or unnecessary exhaustive retesting. This definition is not an instruction to change ongoing STEP05–07 or authorization to start STEP08.

## Prohibitions
No protected-content bypass, anti-cheat game testing in test-signing state, high-latency loopback fallback, mandatory particular mode or unauthorized system changes. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Sustained acquisition/delivery in supported ordinary real apps; verify endpoint routing and conditions preventing duplicate playback/feedback; disclose failures, unknowns and limits

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
