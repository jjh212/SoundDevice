# STEP 03 — Public consumer contract selection result
English | [한국어](RESULT_KO.md)

2026-12-10 KST. Intake/approval `89d392678be0a3e698c964323f8d759d4cde3c8a`, product source `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [Contract v1](CONTRACT.md) · [Directive](DIRECTIVE.md) · [STEP02 review](../STEP02/REVIEW.md).
Question: what public ABI supplies unmodified PCM to an independent consumer at low latency/minimal cost while preserving normal P1? Reuse existing E02 normal path, tester and independent approval. No actual P2 performance evidence yet.

## Precedents inspected (2026-12-10 KST)
| ID | Directly inspected source | Fact/application |
|---|---|---|
| S1 | [MS ACX SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet) · [ACX streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) | Submission packet and valid EOS length (zero allowed); basis for issue 01 contract |
| S2 | [MS IOCTL buffer descriptions](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/buffer-descriptions-for-i-o-control-codes) · [Defining IOCTLs](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/defining-i-o-control-codes) | OUT_DIRECT output MDL, small BUFFERED controls, vendor code/access |
| S3 | [KMDF sample nonpnp.c 939–990](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/general/ioctl/kmdf/sys/nonpnp.c#L939-L990) (Blob a36c98c1898309bb3f6e4e316a8f0e699b292891) | IOCTL_NONPNP_METHOD_OUT_DIRECT uses RetrieveOutputBuffer and RtlCopyMemory. Do not blindly copy sample bounds/completion length. Zero source imported |
| S4 | [OSR Inverted Call Model in KMDF](https://www.osr.com/nt-insider/2013-issue1/inverted-call-model-kmdf/) · [WdfIoQueueRetrieveNextRequest](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueueretrievenextrequest) · [WdfRequestRetrieveOutputBuffer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfrequest/nf-wdfrequest-wdfrequestretrieveoutputbuffer) | Pending completion notification, maintain credits, dequeue ownership and buffer lifetime until completion |
| S5 | [Using Control Device Objects](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects) · [Driver security checklist](https://learn.microsoft.com/en-us/windows-hardware/drivers/driversecurity/driver-security-checklist) | Direct control device, least privilege, IOCTL bounds/access validation |
| S6 | [High-resolution timestamps](https://learn.microsoft.com/en-us/windows/desktop/SysInfo/acquiring-high-resolution-time-stamps) · [KeQueryPerformanceCounter](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-kequeryperformancecounter) | Kernel/user QPC interval measurement, preserve R20 boundary |
| S7 | [Existing STEP02 actual source evidence](../STEP02/RESULT.md), [Actual R20 results](../../../experiments/E01_E02/20261210/R20_originals/Results.csv) | Only normal full-packet P1 measured, ETW/file/capture not P2 |

## Candidate judgment and decision
| Candidate | Feasibility | Objective judgment |
|---|---|---|
| Direct I/O + inverted call | Documented and actual sample precedent | Selected candidate: one payload copy target, preposted credits, explicit completion/lifetime/error. No RT wait/intermediate FIFO; actual request/MDL/scheduling cost unmeasured |
| Shared-memory ring | Technically feasible, additional mapping/lifetime/access/index synchronization design | Held: potential direct-copy/shared-memory benefits, additional implementation/security/recovery complexity and unmeasured latency advantage. Reevaluate on evidence if needed |
| Buffered I/O | Supported | Not data path (system buffer and possible extra copy); control only |
| Existing ETW/file | Existing instrumentation/sample | Not P2: event loss/ignored result/file path, not real-time lossless contract |
| Virtual microphone/Loopback | Existing capture residue/prior research | Excluded by scope/objective |
Documented feasibility is not measured performance. No equal-condition verified minimum latency or global optimum claim. Zero new experiments/source imports/builds/installs. Actual optimization/measurement STEP04/05; preserve successful P1.

## Self-check and handoff
Contract covers P1/P2, discovery/access, IOCTL/fixed byte layout, actual format/sequence/valid EOS, ownership/lifetime, synchronization/credit bounds, QPC, errors/normal termination/recovery, both DSDPCM and independent consumers, measurement boundaries. ABI details, single consumer/source/instance, one handle per epoch, no-credit terminal fault, minimum two credits and separate control device are implementer decisions for review. Actual max payload/pending/locked budget values derived from real formats/allocation and reported by STEP04 GET_CAPS; reviewer checks. No unlimited-backlog lossless guarantee. D-STEP02-01/02 reflected in contract, 03 excluded/exposure removal later; actual code remediation remains OPEN. Preserve STEP01 OPEN. Artifacts are this bilingual result and contract with actual precedent/existing evidence links, no new binary/measurements. Actual Windows implementation/compilation/performance unverified. Total elapsed not separately instrumented. STEP03 design completion candidate; request independent review and STEP04 start decision.
