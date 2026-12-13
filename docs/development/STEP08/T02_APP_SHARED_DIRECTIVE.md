# STEP08 — T02 DJMAX application-shared 180-second compatibility directive
[한국어](T02_APP_SHARED_DIRECTIVE_KO.md)

2026-12-13 KST. Designer directs T02 and confirms180s observation. Intake HEAD fc688d38ac022ef520c0964dc317f89482ef9f52. [Overall directive](DIRECTIVE.md), [FirstRelease15 review](T01_FIRST_RELEASE15_INDEPENDENT_REVIEW_DIRECTIVE.md), [constitution](../../../AGENTS.md).

## Objective
**When DJMAX selects Sound Device directly and plays normally, acquire the final Windows Audio Engine PCM losslessly and deliver normally.** Reuse successful T01 shared delivery algorithm. If compatible, complete without product changes.

## Confirmed settings
| Item | Setting |
|---|---|
| Windows default output | Acer X34 P (AMD High Definition Audio Device) |
| DJMAX version | v2.811.9252 |
| DJMAX playback device | [WASAPI] DSDPCM(Sound-Device) |
| DJMAX audio buffer | Minimum(64) |
| Master volume | 10% |
| Background audio/keysound | ON/ON |
| Sound Device default format | 24bit/48kHz |
| Delivery | 68f at48kHz, retain1ms declaration |
| Spatial sound | OFF |
| Observation | 180s |

64 is an app UI setting, not assumed actual negotiated packet size. Verify actual shared opening and PCM delivery. Preserve Acer X34 P default output.

## Fixed execution sequence — same six steps as T01
1. DJMAX is already playing.
2. Designer executes one command.
3. Runner loads the driver.
4. Runner prompts to retain Acer X34 P as Windows default, select Sound Device directly in DJMAX and configure Sound Device sample rate.
5. Designer completes necessary settings and presses Enter. Automatic advance preparation is the implementer's responsibility; Enter signals setup completion.
6. Measure for 180 seconds after Enter.
No timed playback start/restart, extra input or separate preparation command. Existing safety rules remain in force.

## Implementation
1. Reuse FirstRelease15 candidate3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 and signed SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC. Preserve successful algorithm, MaxStreams=1, mapping and protection/exclusive contracts. Reuse tester/runner, adapt only necessary T02 app identity/routing conditions. No unnecessary product edits/build/signing.
2. Provide one command. Verify actual DJMAX direct selection/shared opening and P1/P2 delivery during normal playback. Requester-only signal is not DJMAX success. Preserve app/system security and anti-cheat rules. If prohibited under existing rules, do not execute actual game test; distinguish permitted path verification and record reason. No bypass.
3. Per designer, proceed with formal180s observation rather than repeating15s development trials. Integrate free format changes and recovery into same observation. No fixed timing/count/order or extra forced input. Automatically use existing68f time mapping for actual negotiated rates. Verify shared compatibility and P01 exact100%. Record/compare P02–06 automatically collected by existing tester in same run only. No separate P tests, optimization or new performance gates. Record transitions not exercised as untested.
4. Minimal correction and necessary retest only for actual compatibility defects. Complete without additional implementation if normal. Reuse recovery/7z procedure and submit bilingual Git result with title/pinned link.

## Progress decision
Designer judges supply problem resolved and directs180s and T02. T01 FirstRelease15 48kHz68f P01 epoch PASS recognized. Retain previously unproven full T01 transitions/final mix/formal180s in existing record; this directive does not substitute independent PASS. Do not delay T02 with unnecessary preceding gates. Verifier registers directive only; no product source changes.
