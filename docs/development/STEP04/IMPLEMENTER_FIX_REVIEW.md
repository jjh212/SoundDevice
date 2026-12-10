# STEP04 — Independent review and continuation directive for replacement implementer
[Korean](IMPLEMENTER_FIX_REVIEW_KO.md) | English

2026-12-10 KST. Reviewed eb24ab55a5c490761c9f7465c6cac94c87b08d0a, intake 3cff4e03628d775efcc1f03d72c5161deba7be21. [Implementation report](IMPLEMENTER_FIX_RESULT.md) · [Intake directive](NEW_IMPLEMENTER.md) · [Public contract §4](../STEP03/CONTRACT.md).

Actual diff: only two product files changed, PcmDelivery.cpp +5/-3, StreamEngine.cpp +5/-0. Other product files, ABI, naming, resources and tester unchanged. Minimal scope is appropriate. Exact first field-failure predicate unconfirmed; no field run.

**Independent HOLD — field rerun not approved.** D-STEP04-09 remains OPEN. Two blockers:

1. Directly compared StreamEngine.cpp 48,306,563–581,851–866 and PcmDelivery.cpp 543–546,571–634. currentPacket/nextPacket initialize to 0, slots initially invalid. Restored Packet <= currentPacket rejects registration of initial packet 0 in PcmSubmit. Even if only packet 1 is admitted, slot 0 remains invalid. When the first ProcessPacket(0) executes on the armed source, PcmPublish requires slot.valid and can FAULT before P1 acceptance. Existing E02 acquired actual ring payload after the same admission check without requiring slot.valid. Restoring admission alone is insufficient to preserve successful acquisition. Also, the report's 'after publish N, nextPacket=N+1, valid delta=0 submission' is rejected by restored admission once StreamPassCallback increments currentPacket to N+1. The interval between publish and increment is a distinct race; consider the actual field accepted_records=0. This explanation is not proof of the first field failure. Exact initial ACX callback order unknown. Preserve the approved 32-bit modulo wrap and invalid-submission FAULT reporting contracts (plain unsigned <= and +1 comparisons and early returns alone do not establish compliance).
2. Run_STEP04_Field.ps1 lines 12–16 remain pinned to previous sourceSha=021614ae..., previousDriverSourceSha=73266da... and previous run identities. No script change for the current candidate. Running it unchanged does not build the current fix. Verify actual prior cache manifest build identities and diff against current candidate to prepare incremental restart.

## Continuation directive
Objective: preserve successful direct PCM acquisition and complete lossless minimum-latency P1→P2 supply.

- Establish the meaning of initial pre-roll/first actual acquisition and ACX submission numbering from frozen E02 and approved STEP02 source; correctly connect the established acquisition boundary to delivery slot/generation state. Demonstrate a justified path from the first normal packet. No simplistic condition deletion, forced slot.valid, skipping initial packet, silence insertion, source modification or new measurement tool. Preserve approved STEP03 validity, EOS, wrap, error/protection/authorization/request lifetime contracts. Identify unproven callback ordering and report minimum diagnostic necessity only if existing evidence cannot resolve it.
- Preserve working product name DSDPCM Sound Device, Windows device name DSDPCM (Sound-Device), driver display name Sound-Device, manufacturer DSDPCM, internal identifiers, five resources, public ABI, existing tester/build/signing/recovery. Retain D-STEP04-04–08 PASS.
- Correct only necessary pinned identities and cache reuse prerequisites in the existing Field script for the actual current product SHA. Reuse successful user EXEs when inputs and hashes match. Prepare incremental build in existing cache and existing single 72-frame synthetic test. No full rebuild, separate normal product build or field rerun.
- Submit pinned product/script SHA, actual diff, evidence of state transitions from the first packet, self-check and incremental restart readiness; request independent review.

STEP04 HOLD, STEP05 not approved. Verifier did not modify product source, build or run field test. Do not claim exact failure predicate established.
