# DSDPCM Sound Device — STEP04 new implementer intake and continuation directive
[Korean](NEW_IMPLEMENTER_KO.md) | English

2026-12-10 KST. By designer instruction, terminate the previous implementer's assignment and hand it to a new implementer. This directive supersedes the execution instructions in PCM_REGRESSION_FIX.md. Preserve prior independent decisions and failure records.

## 1. Objective
**Preserve the already verified direct PCM acquisition and deliver acquired PCM to an independent consumer losslessly with minimum latency.**
STEP04 is not acquisition redevelopment.

## 2. Fixed identity
- Repository jjh212/SoundDevice / branch codex/e02-product-development.
- Pre-intake HEAD c5ea25bfa35a7e12e9ccca249088acf85b0f57d0; inherit the commit registering this directive.
- Existing successful STEP02 product 5cc243f9772d5d39210c4c414c0f359550d76cf8, independent approval 89d392678be0a3e698c964323f8d759d4cde3c8a.
- Frozen successful E02 source e9f17440b470903353c3358d7d1b35f9d2e2d28f.
- STEP03 approval be596949562260d6947472737d87f31089c17123.
- Current tested product 021614ae722d5e23dad35bc5f86e7248296d4587; D-STEP04-09 OPEN.

## 3. Mandatory reading
[Constitution](../../../AGENTS.md) · [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [STEP04](DIRECTIVE.md) · [STEP03 public contract](../STEP03/CONTRACT.md) · [Handover](HANDOVER.md) · [First failure and source comparison](PCM_REGRESSION_FIX.md).

## 4. Fixed product information (FIXED)
Brand DSDPCM / lineup Sound / product Device / full name DSDPCM Sound Device / Windows device name DSDPCM (Sound-Device) / driver display name Sound-Device / manufacturer DSDPCM. Retain internal AudioCodec service, ROOT\\AudioCodec, AudioCodec.sys/inf/cat, GUID, public ABI and signer. Preserve working naming and all five SYS resource fields.

## 5. Intake and implementation
- Treat successful STEP02 source as the acquisition baseline. Compare existing CRenderStreamEngine::SetRenderPacket and ProcessPacket ACX packet numbering, actual buffer/offset/acquisition timing and completion notification with current source. Reuse existing successful R20 48 kHz PCM16 stereo 72-frame acquisition evidence first.
- Initial STEP04 introduced 124 additions/138 deletions in StreamEngine.cpp, 687 new lines in PcmDelivery.cpp, and replacement of acquisition functions with PcmSubmit/PcmPublish. Field 05: 144 frames submitted, valid P1/P2 0/0, StateFault/ReasonSubmissionInvalid, fault packet 1. Exact failing predicate unconfirmed. First determine why new delivery affects previously working acquisition.
- Preserve/restore the successful acquisition logic as closely as possible and connect actually acquired PCM to existing delivery under the approved consumer contract. Retain or minimally correct validity, length, EOS, protection, request lifetime, authorization and error handling as necessary. No simplistic gate removal, concealed errors, silence insertion, data deletion or arbitrary renumbering. Do not blindly roll back the entire product. Preserve working naming/build/delivery/control portions.
- Reuse existing PcmReceiver.exe, PcmStep04Test.exe and build cache. Reuse successful EXEs when user build inputs are unchanged and hashes/manifest identities verified. Prepare changed-input incremental build only. Preserve signing/install/recovery procedures and actual evidence. No field rerun before verifier approval.
- No new acquisition device, measurement tool or verification system, public ABI change, DSP, forced shared mode, E01/E03–07 retest, 64-frame search, full rebuild or premature subsequent STEP work.

## 6. Completion and independent review
Submit pinned SHA, actual diff against existing acquisition code, regression evidence and uncertainties, self-check and readiness for the existing single test. Actual STEP04 completion requires the same 72-frame synthetic test with nonempty P1/P2, full sequence exact identity 100%, zero modified/missing/duplicate/out-of-order frames, normal stream control and existing synthetic-signal gate PASS. STEP04 HOLD; STEP05 not approved. Final build STEP09. Verifier does not modify product source.
