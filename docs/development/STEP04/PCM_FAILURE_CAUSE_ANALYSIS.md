# DSDPCM Sound Device — STEP04 PCM Supply Failure Analysis and Minimal Diagnostic Proposal
[한국어](PCM_FAILURE_CAUSE_ANALYSIS_KO.md) | English

2026-12-10 KST. Repository jjh212/SoundDevice, branch codex/e02-product-development. Inherited HEAD 313af1ab343ee0850b08b741fcc078c5a3a7427f, failed product ec2de8585764fe0dda6428db65776081ca561548, known-good product 5cc243f9772d5d39210c4c414c0f359550d76cf8. [Field 06 failure and stop](FIELD_ATTEMPT06_REVIEW.md) · [Field 05](HANDOVER.md) · [STEP03 contract §4](../STEP03/CONTRACT.md).

Objective: preserve known-good E02 PCM acquisition and deliver PCM losslessly with minimum latency from P1 to P2. **Exact first failing predicate remains unknown. Stop speculative product changes and additional builds/field runs.**

## 1. Reanalysis of existing evidence
Used the independent reviewer's recorded observations from the actual ZIPs; the implementer did not independently rehash the original ZIPs or decode their ETLs in this analysis. QPC frequency 10 MHz.
| Observation | 05 | 06 |
|---|---:|---:|
| User-submitted frames | 144 | 144 |
| First submit QPC | 88054573168 | 107392067756 |
| Second submit QPC | 88054575910 | 107392071100 |
| Terminal QPC | 88054575960 | 107392071149 |
| First→second submit | 274.2 us | 334.4 us |
| Second submit→terminal | 5.0 us | 4.9 us |
| Accepted/published frames | 0/0 | 0/0 |
| State/reason/fault packet | 6/6/1 | 6/6/1 |

Submit interval is shorter than nominal 72/48000=1.5 ms. QPC precedes the ReleaseBuffer call; it is not a callback timestamp. Neither first timer nor ACX callback ordering is established. Temporal proximity motivates examining submission branches first; it is not proof of the cause. Original E02 R20 SdLabTest.cpp uses pre-roll ReleaseBuffer→Start→event→ReleaseBuffer. Four runs matching 4,320,000/4,320,000 frames are existing evidence of successful acquisition, not proof of raw ACX callback arguments or order.

## 2. Actual source branches
- Known-good StreamEngine.cpp SetRenderPacket(819–846) returns late/overrun based on raw current; ProcessPacket(851–869) acquires actual payload via ring index and offset. Current RenderCircuit.cpp 799–815 forwards Packet/Flags/EosPacketLength unchanged.
- Current StreamEngine.cpp 802–812 calls PcmStartSource before base Run; 851–872 passes actual current snapshot to PcmSubmit and derives the original ring/offset payload in ProcessPacket. Timer completion follows ProcessPacket, current increment and AcxRtStreamNotifyPacketComplete.
- Current PcmDelivery.cpp 422–426, 571–612, 614–641: candidates for ReasonSubmissionInvalid with known packet 1 include PcmSubmit invalid state/already EOS, late (ahead/delta/running current), overrun, duplicate slot, flags, non-EOS length, and PcmPublish invalid generation/slot or latched submissionFault. Status does not distinguish predicates. PcmStartSource's prior submissionFault uses packet=Unknown, inconsistent with the observed first terminal packet.
- Assuming ordinary single source registered in ARMED and processing continuously from ProcessPacket(0), first PcmPublish(1) failure alone cannot explain accepted=0: successful packet 0 would increment accepted, invalid packet 0 would latch fault packet 0. Actual source/epoch and callback ordering are not observed, so PcmPublish(1) is not absolutely excluded.
- P1 accepted count increments before credit dequeue/copy/completion. Zero accepted and reason 6 are inconsistent with no-credit, consumer delay, P2 copy, protection or mapping/format fault as the direct first terminal cause. Naming/build/install success is not delivery evidence.
- Static normal path (pre-roll 0→RUN→submit 1→publish 0) exists, but actual callbacks need not have been observed in that order. User submissions cannot be assumed one-to-one with raw ACX packet numbers. Duplicate raw packet 1/slot, unexpected current/next/running, or flags are priorities to examine; evidence cannot rank them conclusively or justify deleting gates.

Official sources (consulted 2026-12-10): [EVT_ACX_STREAM_SET_RENDER_PACKET](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming). Zero-based packet, pre-roll, normal current+1, packet numbering affected by completion, flags 0/0x200 and EOS length. Documentation does not provide field callback values.

## 3. Minimal diagnostic proposal (not implemented or run)
Reuse existing SDPCM_SYNTHETIC_TRACE build and P1 ETL provider/session; preserve P1 event ID 2, PCM comparison and gate. Add a separate metadata-only event (e.g. ID 3) to the same provider, compiled out of normal builds with existing macro. No PCM content, addresses or personal data.
- PcmSubmit entry and accept/reject, PcmStartSource registration outcome, initial PcmPublish check/fault, and initial reset boundary if needed. Record approximately first eight transitions and first fault regardless of limit.
- Under existing gLock record sequence/QPC, phase/distinct branch ID, raw packet, current snapshot, nextPacket, running, packetCount, slot index/valid/raw generation, flags, eosBytes, packetBytes, blockAlign, eosSubmitted/submissionFault, session ID, accepted count, reason and return NTSTATUS. Use explicit sentinel if slot unavailable, never index invalid memory; capture pre-update PcmPublish state.
- Preserve raw data in existing P1.etl. First use existing ETL tools to decode metadata. If unavailable, seek separate authorization for a minimal ID3 output extension to existing PcmStep04Test ETL callback only. No new tester or changed comparison gate. Normal product, ABI and delivery behavior unchanged.
- One existing 48k PCM16 stereo 72-frame test would identify the actual first failure branch and initial transitions. No cause claim on missing diagnostic data or trace loss. Diagnostic build is not final latency evidence. Only then decide a minimal cause-specific fix.

## 4. Implementer checks and progression
Product source/script changes 0, new instrumentation/tester 0, additional build/install/run 0. Preserve current product/script identity. Keep fixed DSDPCM Sound Device / DSDPCM (Sound-Device) / Sound-Device / DSDPCM, internal identifiers, ABI, naming/resources, successful EXEs/cache/recovery. Designer's latest role instruction: implementer and designer handle builds and build fixes directly; independent reviewer handles verification only. This document does not lift the existing stop or authorize field execution. D-STEP04-09 FAIL/OPEN, D-STEP04-01 HOLD, STEP04 HOLD, STEP05 not approved. Request independent review of narrowed cause and minimal diagnostic scope.
