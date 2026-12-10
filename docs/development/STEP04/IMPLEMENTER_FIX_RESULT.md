# STEP04 Replacement Implementer — Minimal Submission Regression Fix
[한국어](IMPLEMENTER_FIX_RESULT_KO.md) | English

2026-12-10 KST. Repository jjh212/SoundDevice; branch codex/e02-product-development; inherited HEAD 3cff4e03628d775efcc1f03d72c5161deba7be21. Known-good STEP02 product 5cc243f9772d5d39210c4c414c0f359550d76cf8; failed field product 021614ae722d5e23dad35bc5f86e7248296d4587. This change is a source candidate, not a field-verified or independently approved product.

## Objective and grounded cause
The known-good E02 `CRenderStreamEngine::SetRenderPacket` reads the active render packet: `Packet <= currentPacket` is late, `Packet > currentPacket + 1` is overrun, and `Packet == currentPacket + 1` is admitted. `ProcessPacket` acquires the active packet from the ring and applies the first-packet offset. STEP04 replaced admission with `PcmSubmit`, which checks a separate `nextPacket` counter and unconditionally rejects `s->running && delta == 0`. After `PcmPublish` consumes N, `nextPacket=N+1`; a valid RUN-time submission N+1 can then be rejected as delta=0. This is a direct source-level incompatibility between the established acquisition boundary and the new delivery bookkeeping.

Field attempt 05 submitted 144 frames but reported P1/P2 0/0, ReasonSubmissionInvalid and fault_acx_packet 1. The original evidence does not establish the precise first failed predicate or exact callback ordering. This change removes a verified contract conflict consistent with the symptom, but is not proof of the field root cause or successful recovery.

## Source changes
1. In `Common/StreamEngine.cpp`, restore the existing E02 current-packet late/overrun admission check in `CRenderStreamEngine::SetRenderPacket` before invoking `PcmSubmit` for approved STEP03 delivery metadata. Preserve `ProcessPacket`, ACX timer/completion, offsets and existing ring allocation unchanged.
2. In `Common/PcmDelivery.cpp`, remove the blanket `s->running && delta == 0` rejection. Preserve generation range, duplicate `slot.valid`, flags, EOS, format/length, mapped bounds, protection/authorization, credit, request ownership and failure contracts. Delivery bookkeeping does not replace ACX packet admission.
3. Preserve the public ABI, fixed DSDPCM/Sound/Device identity, INF/RC/SYS version resources, consumer and existing test tools unchanged.

## Static self-check and limitations
Compared approved E02 admission rules with new slot bookkeeping; changed only the conflicting points. Code inspection confirms a valid RUN submission with `nextPacket=N+1` is not rejected solely for delta=0. Initial preroll, late/duplicate/overrun, EOS, protection and request gates remain. **No Windows WDK/MSVC compilation, driver execution, P1/P2 sequence comparison or latency measurement was performed.** No compile PASS, P1/P2 bit-perfect PASS or STEP04 completion is claimed.

## Independent review request
Incrementally build only the two changed Common source inputs using the existing STEP04 synthetic Release x64 cache. Reuse existing PcmReceiver.exe and PcmStep04Test.exe only if their build inputs and manifest/file hashes match; do not rebuild user-mode tools unnecessarily. After independent approval, resume only the existing isolated 48 kHz PCM16 stereo 72-frame test; require nonempty P1/P2 full sequence equality, zero modified/missing/duplicate/out-of-order frames, original synthetic stimulus gate and normal stream termination. Preserve original failure and recovery evidence. STEP04 remains HOLD; STEP05 is not approved.
