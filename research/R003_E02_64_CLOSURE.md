# R003 — Closure of preliminary research on E02 64-frame refinement

English | [한국어](R003_E02_64_CLOSURE_KO.md)

2026-12-10 KST. Designer's closure decision. Repository intake SHA `391fd8cccb6c7263b576422c11af4c737e5da9b7`. Research question: Is there evidence for a minimal change that achieves both PCM integrity and real-time delivery at 64 frames while preserving the successful 72-frame implementation?

## 1. Binding decision
- Freeze the successful E02 R20 72-frame configuration and adopt it as the acquisition basis for the next development stage. This is not final product approval or proof of a global minimum period.
- Close 64-frame refinement research. No new modifications, builds, installations, experiments or lower-bound search. Preserve R21 FAIL.
- E03–E07 research on HOLD; not a performance failure verdict, no automatic resumption. Preserve E03 preparation, installation and interrupted field-entry records. Preserve E01 records without retesting.
- Next objective: directly acquire Windows Mixer shared PCM and deliver it losslessly at low latency to a consumer program. [Development handover](../docs/E02_SHARED_PCM_HANDOVER.md).

## 2. Prior-art review (checked 2026-12-10)
1. [Microsoft EVT_ACX_STREAM_SET_RENDER_PACKET](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet): submitted packet ID, acceptance/late/overrun according to current packet and buffer capacity, preroll and EOS contract. Do not conflate submission and playback progress IDs.
2. [AcxRtStreamNotifyPacketComplete](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming): report actual completed packet and QPC near actual completion, linked to client buffer reuse. Acquisition, packet progress, completion notification and buffer lifetime must be consistent.
3. [AudioCodec StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp#L558-L868), SHA bc620750290b6bd463a8168ade5e54255ab9cac7: StreamPassCallback executes ProcessPacket → increment CurrentPacket → QPC → completion notification → ScheduleNextPass. When overdue, GlitchAdjust increases and StreamPassCallback is called immediately (L619–630). ProcessPacket selects currentPacket % m_PacketsCount without a separate accepted-slot-generation check. Stale PCM following consecutive processing is a hypothesis, not proof of the R21 cause.
4. [Cableloom FrameClock](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/core.hpp#L48-L63), [Adapter::tick](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/adapter.cpp#L66-L105), [core_tests](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/tests/core_tests.cpp#L59-L67): convert elapsed QPC with 48000/frequency and carry integer remainder. 2.6 μs adds 0.1248 frames, at most one whole frame with carry (excluding prior unprocessed backlog). PortCls/WaveRT progression precedent, not the ACX completion contract. Work-limit overrun can cause discontinuity, queue reset and silence; do not adopt as a bit-perfect solution. Live performance is unproven.

## 3. Existing failure evidence
| Run | Recorded result | Meaning/limit |
|---|---|---|
| [R07/A](../experiments/E01_E02/20261210/R07_A_STALE_OFFSET.md) | 49 frames; 186/186 mismatches offset -98 frames (2 packets) | Consistent with stale slot generation; actual race unproven |
| [R08/A](../experiments/E01_E02/20261210/R08_A_TIMING_ANALYSIS.md) | 30 wrong packets; 29 GlitchAdjust increases followed by 29/29 wrong packets; intervals 2.1–17.6 μs | 30 in-stream +1 submission IDs match wrong-ID set; one error without increase; based on existing detailed analysis |
| [R09](../experiments/E01_E02/20261210/R09_RESULT.md) | 480000/480000 PCM, 43767 Hz, +967.064 ms | Minimum-wait method overall FAIL |
| [R10](../experiments/E01_E02/20261210/R10_RESULT.md) | 480000/480000 PCM, 43617.2 Hz, +1004.74 ms | Completion-clock change overall FAIL |
| [R12](../experiments/E01_E02/20261210/R12_RESULT.md) | 68 wrong-position frames, minimum 2.5 μs | Temporal causality unproven |
| [R21](../experiments/E01_E02/20261210/R21_RESULT.md) | 64 wrong-position frames, minimum 2.6 μs, third 10s trial FAIL | Same-trial observation only; relation to exact wrong packet unproven |

R08-A first in-stream anomaly: timer 370 → timer 371 (6.7 μs, GlitchAdjust increase) → user 372 accepted as kernel ID373 → user 373 also accepted as ID373 → timer372 wrong 49/49 frames. Six submission rejections were STATUS_DATA_LATE_ERROR, with corresponding timer PCM matching. Do not repeat R09/R10 minimum-wait or completion-clock changes.

## 4. R21 raw evidence limitations
[Hash ledger](../experiments/E01_E02/20261210/R21_file_hashes.csv) lists 20 files; Git has transcribed results and hashes, not the original bytes. E02_f64_r3.etl (34,603,008 bytes), E02_f64_r3_events.csv (403,368 bytes), E02_f64_r3_submissions.csv (328,316 bytes) are recorded as retained locally, not received or rehashed in this research. The [test source](../experiments/E01_E02/20261210/scripts/Run_E02_R21_64.ps1) does not export per-packet exactness in events CSV; submissions CSV records only pre-ReleaseBuffer QPC. Without ETL PCM reanalysis, exact wrong packet, its relation to 2.6 μs and possible -128-frame offset are unknown. Unlike R08, no dual kernel submission-acceptance/completion observations are available, so even ETL receipt may not reconstruct the whole lifetime. Research closes by designer decision with these questions unresolved. Further analysis or trials are not prerequisites for closure.

## 5. Cost versus benefit and closure rationale
48 kHz PCM16 stereo exclusive event-driven, P0→P1; compare R20 successful 60s trial with R21 failed 10s trial (unequal durations).
| Metric | 72 frames | 64 frames |
|---|---:|---:|
| Nominal period ms | 1.500000 | 1.333333 |
| T01 P50/P99 ms | 3.0421 / 3.4749 | 2.5839 / 3.2108 |
| Supply jitter P99/max ms | 0.5522 / 0.9919 | 0.661667 / 1.330733 |
| PCM and provisional clock | 4/4 PASS | 2/3 PASS, final FAIL |

Nominal reduction 0.166667 ms (11.11%); observed T01 median difference 0.4582 ms; supply jitter P99 about 19.8% higher. Do not treat failed-candidate latency as eligible performance. Checking accepted packet generations is a possible direction, but waiting for unavailable data may recreate R09/R10 clock delays. Insufficient evidence for a minimal change that preserves both bit-perfect and real-time behavior. Designer-approved closure without submitting a change proposal. Zero new product source changes, trials, builds, installations or system changes. Actual shared PCM and P1→P2 remain unverified.

## 6. Preservation
Keep [existing evidence index](../experiments/E01_E02/20261210/EVIDENCE_INDEX.md), [comparison](../experiments/E01_E02/20261210/E02_FRAME_COMPARISON.csv), [R20 hashes](../experiments/E01_E02/20261210/R20_file_hashes.csv), [R21 hashes](../experiments/E01_E02/20261210/R21_file_hashes.csv), [E03 evidence](../experiments/E03/20261210/EVIDENCE_INDEX.md), [E03 field interruption](../experiments/E03/20261210/FIELD_ATTEMPT_151128.md) intact. Do not delete, overwrite or regenerate raw data, run records, build logs, packages or hashes. Local originals remain a preservation obligation; this environment cannot verify their Windows existence/backup or copy their binary bytes to Git. Existing registered records and artifacts are preserved. Retain original bytes and SHA-256 for unregistered artifacts; do not publish before disclosure review.
