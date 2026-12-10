# STEP 03 — Independent review and STEP 04 progression approval
English | [한국어](REVIEW_KO.md)

2026-12-10 KST. Contract/result target `96b1ccb16471b8bf931f23958a1993d7c7871fd3`, prior approval `89d392678be0a3e698c964323f8d759d4cde3c8a`, existing product source `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [Contract](CONTRACT.md) · [Selection rationale](RESULT.md) · [Directive](DIRECTIVE.md).

**STEP03 design PASS — STEP04 authorized.** Retain v1 limitations and implementation checks below. Actual delivery/performance/build/install remain unverified.

## Direct review
- Read Korean/English contract and selection report. Directly checked Microsoft [IOCTL buffer contract](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/buffer-descriptions-for-i-o-control-codes), [ACX submission/EOS](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [Control Device](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects), and [OSR Inverted Call](https://www.osr.com/nt-insider/2013-issue1/inverted-call-model-kmdf/). OUT_DIRECT MDL and pending IOCTL completion fit; ACX EOS 0x200 and valid-byte contract agree. Not measured minimum latency evidence.
- Independent CTL_CODE calculation matches 5/5: 0x80006000, 0x80006004, 0x8000E008, 0x8000600E, 0x8000E010. Input 16B, GET_CAPS 48B, RECEIVE fixed header 96B, GET_STATUS 104B; offsets/type widths contiguous and nonoverlapping (variable PCM separate). Static ABI assertions and actual interchange in STEP04.
- Native PCM bytes, negotiated format, frames/sequence/EOS, bounded credits, explicit failures, MDL/request ownership/cancellation, P1/P2 QPC and independent public consumer are suitably defined. v1 supports either product individually, not simultaneous consumption. Single source/epoch and pre-ARM may limit real application support; do not waive STEP08 compatibility.
- Direct bidirectional comparison of nontruncated Git trees: product/e02/ 38/38 paths/blobs/modes unchanged; all eight changed files are docs/development records. Existing E02 preservation PASS.
- D-STEP02-01/02/03 contract coverage PASS, actual resolution OPEN. Prior STEP01 preservation OPEN remains.

## STEP04 implementation checks (application of existing contract)
1. Preserve actual P1 submission validity, slot/generation, EOS and 32-bit wrap handling; only valid prefix during concurrent termination. Distinguish observed completion order from logical PCM consumption order. Validate header, length, format, sequence and state; explicitly report failures.
2. Check actual pre-mapped MDLs, finite request/memory limits, ownership and exactly-once completion. Permission check and synchronized protection state must precede writing PCM; user buffers may be accessible before completion, so failed completion/discard alone is not protection.
3. Control device has no inherent PnP/power management: explicitly tie its lifecycle to actual ACX removal/power/lifetime, drain requests and prevent stale references. STOP waits must not block RT or locks/serialized queues needed for completion. Observe IRQL/nonpaged constraints. Distinguish literal Win32 device path from C string escaping. Verify least-privilege authorized ordinary consumer access at subsequent install.
4. Preserve existing working path and frozen originals. Remove/isolate unnecessary PCM file saving and remove virtual microphone exposure, retain protection restrictions. Actual independent receiver and full P1/P2 comparison using existing tester where applicable. No broad new research.
5. Establish GET_CAPS limits and credit selection in STEP04 from actual allocation/resources; performance/latency STEP05, additional formats STEP06, stability/transitions/recovery STEP07, app compatibility STEP08. Report actual required changes to verifier; do not narrow objective.

## Approval
Authorize STEP04 under delegated verifier authority. These checks apply the existing contract/defect requirements and do not mandate a new technology, ABI change or separate research. [STEP04 directive](../STEP04/DIRECTIVE.md). No new product-source modification, experiment, build or installation.
