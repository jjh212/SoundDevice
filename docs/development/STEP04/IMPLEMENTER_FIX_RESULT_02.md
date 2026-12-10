# STEP04 — Initial Packet and Acquisition Boundary Correction / Independent Recheck Request
[한국어](IMPLEMENTER_FIX_RESULT_02_KO.md) | English

2026-12-10 KST. Repository jjh212/SoundDevice / branch codex/e02-product-development. Addresses the [independent HOLD and continuation directive](IMPLEMENTER_FIX_REVIEW.md). Objective: preserve the known-good E02 acquisition and deliver acquired PCM to an independent consumer losslessly with minimum latency.

- Inherited independent HOLD: 64d1db5e516e91354b8a7fd6de3a4fdcd0166558.
- Known-good STEP02: 5cc243f9772d5d39210c4c414c0f359550d76cf8.
- First field failure: 021614ae722d5e23dad35bc5f86e7248296d4587; D-STEP04-09 OPEN.
- [Corrected product](https://github.com/jjh212/SoundDevice/commit/ec2de8585764fe0dda6428db65776081ca561548): `ec2de8585764fe0dda6428db65776081ca561548`.
- [Corrected field script](https://github.com/jjh212/SoundDevice/blob/3eb64529ca8dbd54999ebb047a344c75bb681bd3/docs/development/STEP04/Run_STEP04_Field.ps1): `3eb64529ca8dbd54999ebb047a344c75bb681bd3`. Product and script identities are distinct.

## Source changes and basis
The prior candidate eb24ab55 was flawed: unconditional restoration of the old admission denied registration of packet 0, and its explanation of N+1 did not account for ACX current counter advancement. Field attempt 05 submitted 144 frames, yielded P1/P2 zero and fault packet 1, but the exact first failed predicate and callback order remain unknown.

Microsoft [SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet) and [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) (consulted 2026-12-10): zero-based packets, pre-roll before starting, normal RUN current+1, completion notification on actual progression, late/overrun. The original R20 SdLabTest.cpp and STEP04 test use pre-roll ReleaseBuffer→Start→event→ReleaseBuffer; R20 72 frames, 4,320,000/4,320,000 matched. These records do not directly establish ACX callback numbers, flags or ordering.

- StreamEngine.cpp +10/-6: pass actual E02 currentPacket snapshot to PcmSubmit. Restore original ring index, packet buffer and first-packet offset calculation in ProcessPacket and supply that payload to PcmPublish. Preserve timer, packet completion, allocation and current counter.
- PcmDelivery.cpp +17/-13, PcmDelivery.h +2/-2: admission and slot registration under existing gLock, checking both ahead from current and delta from next unacquired generation. Explicitly permit pre-RUN current==next==packet pre-roll and RUN current+1. Both differences use unsigned modulo arithmetic. Keep stale generation, bounds, duplicate slots, flags, EOS, length, protection, MDL/credit/request lifetime checks and fault latch; report invalid submission via SourceFault. No fabricated valid slot or skipped first packet. PcmPublish copies the actual boundary payload through the existing Direct I/O path.
- Preserve public ABI, fixed DSDPCM Sound Device name, DSDPCM (Sound-Device) endpoint, Sound-Device driver, DSDPCM manufacturer, internal identifiers, resources, test and receiver. Other 41/44 product files unchanged.

## Static transition review (not actual callback observations)
| Condition | Expected code path |
|---|---|
| Pre-roll: current=next=0, packet=0, before RUN, slot empty | Register valid slot 0 |
| RUN: current=0, next=0, packet=1, slot 1 empty | Register valid slot 1 |
| ProcessPacket(0), slot 0 valid | P1 record 0, existing payload delivery, next=1 |
| After actual completion current=1, next=1, packet=2 | Reuse slot 0 after prior generation consumed |
| RUN current duplicate/late, consumed generation, overrun | Error/FAULT, no successful PCM return |
| current=0xffffffff, next=0xffffffff, packet=0 | Modulo +1, only empty corresponding slot accepted |
| Unregistered slot at ProcessPacket | FAULT; no inferred or skipped PCM |

This is static inspection of predicates and source diff, not verification of actual ACX ordering, compilation, concurrency or P1/P2 equality. The initial field cause cannot be identified precisely. If the same test still fails, minimal diagnosis of raw packet/current/next/running/slot/flags at the first PcmSubmit/PcmPublish failure using the existing synthetic test path is needed. No new instrumentation system or additional test was implemented.

## Incremental resume preparation
The script pins the current product and prior successful driver build 021614ae, preserving cache anchor 519c78c0. Abort on mismatched prior cache marker, driver manifest or file SHA-256; no fallback to a full build in a new cache. Compared 44 product path/blob/mode entries with successful user tools build 0deeed89: 40 identical; four driver-only changes pinned to exact old/new blobs (AudioCodec.vcxproj, PcmDelivery.cpp/.h, StreamEngine.cpp). Reuse only after verifying unchanged user inputs and original manifest/EXE hashes. Existing Release x64 synthetic /t:Build, comparison gate, naming, RC/sign/install/rollback procedures preserved. Local cache and Windows WDK/MSVC/PowerShell unavailable; actual build, execution and reuse not verified.

## Request
Independent reviewer to check the product/script diff, static transition and cache reuse contract before authorizing the existing single 72-frame test. Require nonempty complete P1/P2 equality, zero modification/missing/duplicate/reorder, original synthetic signal and normal termination. Preserve D-STEP04-04–08 PASS; D-STEP04-09/01 OPEN/HOLD, STEP04 HOLD, STEP05 not approved. Implementer performed no field installation, build or new experiment.
