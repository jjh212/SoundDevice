# SoundDevice — R10 closeout and successor handover

English | [한국어](R10_HANDOVER_KO.md)

- Closeout scope: R01–R10 research and experimental records. R11 onward belongs to the successor. No new experiment or driver modification in this handover.
- Date: 2026-12-10 KST.
- Repository: `jjh212/SoundDevice`, branch `main`.
- Result baseline: [6e27847bf459f260f07d669a95d4b645c94ebf3e](https://github.com/jjh212/SoundDevice/commit/6e27847bf459f260f07d669a95d4b645c94ebf3e).
- R10 execution script commit: [d04d2b1614789b2d3eae5a94bd3f914e64b8458c](https://github.com/jjh212/SoundDevice/commit/d04d2b1614789b2d3eae5a94bd3f914e64b8458c).
- Pinned Microsoft source: [bc620750290b6bd463a8168ade5e54255ab9cac7](https://github.com/microsoft/Windows-driver-samples/tree/bc620750290b6bd463a8168ade5e54255ab9cac7).
- Final product selection, independent approval and production distribution: incomplete.

## 1. Objective and absolute rules

Acquire Windows Mixer PCM directly at an independent virtual render endpoint and deliver it unchanged to an independent consumer. No dependency on a DAC, Realtek, physical output device or its clock. The previous Windows Mixer acquisition method was unsuitable for the latency requirement, motivating this research; do not regress to it. This is not a claim that every possible mixer acquisition method is universally impossible.

Absolute invariant: bit-perfect 100%, preserved order/format/channels, zero missing/duplicate/modified frames. Correct real-time sample rate and stable supply are mandatory; minimize digital pop causes and supply jitter. Latency minimization is conditional on these requirements. Around 1ms is the research objective; 48 frames/1ms, 32/0.667ms and 24/0.5ms are challenges, not guaranteed capabilities. Distinguish physical output pops and DAC sample-clock jitter from software supply jitter. Never manufacture PASS by interpolation, fades, silence insertion, packet deletion, forced error acceptance or slowing the sample rate. Do not use buffer enlargement/additional priming as a workaround. Final numerical jitter/drift limits are unset pending designer agreement.

Read [role constitution](../../../AGENTS.md), [E000 integrated plan](../../E000_EXPERIMENT_PLAN.md), [B000 baseline build](../../B000_BASELINE_BUILD.md). The designer's simplified acquisition optimization procedure uses 10s×3 and a final 60s test rather than the original E000 final 30s×3 confirmation; do not interpret this as completion of full E000 product validation. Separate roles/approvals, bilingual documentation, preserve working code. Explain purpose, scope, trial count, user-side execution cost and stop conditions beforehand; do not repeat established work or expand scope without approval. Provide specific questions for Astra if requested, but external review is not runtime verification.

## 2. Candidates and measurement boundary

E01 Microsoft SimpleAudioSample (PortCls/WaveRT), E02 Microsoft AudioCodec (KMDF/ACX). E03–E07 excluded from selection trials, not performance failures. No final base technology selected. Focus on E02 scheduler while preserving E01 and 67-frame reference.

P0=sender QPC immediately before ReleaseBuffer, P1=actual driver acquisition observation, P2=independent consumer receipt. T01=(P1-P0)/QPC frequency. Separate acquisition/completion QPC, nominal buffer duration N/Fs, recurring supply intervals and consumer receipt. Current experiments use 48kHz PCM16 stereo exclusive event-driven WASAPI synthetic signals. **Direct shared Mixer PCM acquisition and P1→P2 measurement remain incomplete.** Pre-mixer source identity and mixer output identity differ. Superiority to ASIO 1.4ms on equivalent measured boundaries unproven.

## 3. Research history and reusable results

| ID | Finding | Caution |
|---|---|---|
| B000/preparation | Seven baseline builds recorded PASS; x86 MSBuild validation failure resolved with x64 | Test signing is not production approval |
| R01/R02 | E01 initially zero events (HOLD); save-data protection setting identified, temporarily adjusted and restored; E01/E02 each 8,640,000/8,640,000 exact at 3ms for 180s | E01 occasional 48-frame block is not minimum stable size |
| R03/R04 | Original sub-3ms negotiation failed; packet constraint change allowed E01 48/E02 49 allocation | E02 exclusive 48 failed negotiation, reported min 1.0204ms; do not merely change frame request |
| R05 | E01 48 FAIL; E02 49/58/62 FAIL, 63 1/3, 64 3/3 but 60s FAIL, 67 3/3 and 60s PASS | 65/66 untested; 67 is smallest tested 60s PASS, not absolute minimum |
| R06 | 49 frames, MMCSS Critical, pre-generated PCM, copy optimization and affinity: 6/6 FAIL | Do not repeat same user-mode tuning; CPU19 affinity is not isolation |
| R07/R07-A | Six existing ETLs: all 186 mismatches exactly -98 frames (two packets), 9,114 frames | Consistent with stale same-slot generation; kernel internals not fully observed |
| R08/R08-A | Dual submission/timer observation: 30 bad timer packets, 29 linked to immediate catch-up, one nonrecursive short interval; 30 in-stream +1 IDs equal mismatch ID set | Immediate acquisition alone failed. All six late-rejected IDs had exact timer PCM. Startup ID offset separate |
| R09 | Remove recursion, relative rearm floor 0.8T: 49-frame timer PCM exact, effective 43767 Hz | Real-time FAIL, not adoptable |
| R10 | Anchor floor to previous actual completion QPC, add timing decomposition: 49-frame timer PCM exact, effective 43617.2 Hz | Real-time FAIL, not adoptable; closeout point |

Evidence: [R01–06 report](REPORT.md), [R07](R07_OFFLINE_DIAGNOSIS.md), [R07-A](R07_A_STALE_OFFSET.md), [R08](R08_RESULT.md), [R08-A](R08_A_TIMING_ANALYSIS.md), [R09](R09_RESULT.md), [R10](R10_RESULT.md). [Scripts](scripts/) includes the prior 11 and added R10 script.

## 4. Quantitative reference

67 frames / 48kHz = nominal 1.395833ms. R05 60s 2,880,000/2,880,000 exact; block min/P50/max=67/67/67. Initial 1.8935ms, T01 min/P50/P95/P99/max=1.4964/2.6910/3.1562/3.3211/3.6448ms. Supply interval mean/P50/P99/max=1.395835/1.5093/1.9697/2.4074ms; absolute nominal deviation P99=0.613733ms. Not proof of final jitter acceptance, pop-free output or production success.

| 49-frame metric (one nominal 10s trial each) | R08 | R09 | R10 |
|---|---:|---:|---:|
| Exact timer frames /480000 | 478530 | 480000 | 480000 |
| In-stream ID discrepancies | 30 | 0 | 0 |
| Rejected submissions | 6 | 0 | 0 |
| T01 min/P50/P99 (ms) | 0.8858/2.0228/2.6246 | 1.3168/2.1028/2.9713 | 1.2922/2.1099/2.9486 |
| Recurring mean (ms) | 1.021196 | 1.119576 | 1.123402 |
| Supply jitter P99 (ms) | 0.644367 | 0.564267 | 0.562267 |
| Max gap (ms) | 2.0149 | 1.9308 | 1.9775 |
| Cumulative phase difference (ms) | +3.5628 | +967.064 | +1004.74 |
| Effective rate (Hz, approx.) | 47983 | 43767 | 43617.2 |
| Overall | FAIL | FAIL | FAIL |

R10 timing decomposition: wake excess P50/P99/max=249.4/764.9/1159.8μs, entry-to-complete P50/P99=2.3/11.4μs, complete-to-rearm P50/P99=3.0/12.3μs. 0.8T=816.7μs, nominal remaining margin about 204.2μs; median wake excess exceeds that margin. Includes invocation overhead, not only internal WDF wake; summing medians does not give mean cost. ETW overhead unisolated. Actual completion jitter P99=0.563067ms, 9796/9796 completion records, minimum interval 0.8207ms. One pre-roll ID offset, one submission duplicate and 49 observed wrong submission frames remain.

## 5. Technical handover and research candidates after R10

Pinned [StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp): CStreamEngine::ScheduleNextPass, StreamPassCallback, CRenderStreamEngine::SetRenderPacket, ProcessPacket. MAX_PACKET_COUNT=2 in [StreamEngine.h](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.h); actual PacketCount=2 observed in R08–10. Already uses WDF high-resolution one-shot timer. Stock deadline catch-up causes recursive completions. R09/R10 spacing policies associated with restored PCM integrity but unacceptable rate reduction. 0.8T is an experimental comparison setting, not final specification.

Successor's primary research question: can independent virtual clock sustain correct average 48kHz, bit-perfect PCM and low supply jitter simultaneously? First inspect existing R10 completion_clock CSV, dual_packets, submissions and ETL for deadline/arm/requested wait/entry/completion distributions and correlation. Analyze wake excess versus requested wait, phase slope, effective margin and instrumentation overhead. Select the next single change based on evidence and designer approval. Independent high-precision scheduling, wake compensation and timer alternatives are untested candidates, not approved designs. PLL/early arming/API replacement alone does not guarantee improvement. Do not arbitrarily introduce busy waiting, prolonged DPC occupancy, security changes or physical DAC feedback.

[SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [NotifyPacketComplete](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete), [ACX streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming), [WdfTimerStart](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstart), [high-resolution timers](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers). Keep submission and render IDs distinct, report actual completion QPC, preserve slot lifetime/ownership, pre-roll/EOS/Pause/Resume/Stop/DRM. Immediate submission acquisition is conditional; R08 does not qualify it as product path. Use QPC submission windows; do not interpret negative latency from ID-only joins. Submission matched_frames can include duplicates and is not unique-sequence accuracy.

## 6. Successor trial order and stop conditions

- One isolated change under same 49-frame conditions, one 10s feasibility/causal trial. Record failures and decide next design; no broad rewrite or unlimited parameter sweep.
- Report in order: 0 bit-perfect 100%, 1 minimum stable acquisition frames, 2 minimum actual T01, 3 sustained acquisition frames, 4 sustained acquisition timing and effective rate/phase/jitter, 5 final 60s continuity. Expand to 10s×3 and 60s only for qualified candidates. Check correct average rate, nondivergent phase, interval distribution/max gap and zero discontinuities together. Numerical jitter/drift limits need designer agreement.
- Only after integrity and correct clock coexist at 49 frames, investigate smaller negotiation and actual allocation/instrumentation guards. 48/32/24 not qualified.
- Shared Mixer direct PCM acquisition, P1→P2 independent delivery and compatibility are subsequent separately approved stages. No work on them is performed at R10 closeout.

## 7. Local environment, recovery and evidence

Designer selected local Windows, not an isolated VM. VS2026 Community x64 MSBuild 18.10.1, WDK/SDK 10.0.28000.0. Do not repeat initial x86 tool failure. Default physical output unchanged. Local root `%USERPROFILE%\Downloads\SoundDeviceLab`, pinned source `Microsoft`. E01 ROOT MEDIA 0001, E02 ROOT MEDIA 0002 reported installed. Do not publish private absolute paths or signing secrets.

Preserve `TestPackages_20261210-032006` (original test packages), `E01_E02_Acquisition_20261210-032631` (3ms), `E01_E02_1ms_20261210-035959` (67-frame reference; E02 INF/SYS/CAT), `E02_DualObservation_20261210-044758`, `E02_R09_BoundedClock_20261210-050252`, `E02_R10_CompletionClock_20261210-051643`. Last R10 console reports original source restored and prior 1ms E02 package reinstalled/running; no 67-frame runtime retest. Baseline pointer `E01_E02_Latest.txt` reported unchanged. Verify device/source SHA/package hashes/environment before reproduction. Test certificate and testsigning were active; full final teardown/security restoration unconfirmed. No further security changes without designer approval. Remove test devices/certificate and restore testsigning via approved cleanup procedure. Automatic recovery cannot be guaranteed after system failure.

[Evidence register](EVIDENCE_INDEX.md), [hash register](EVIDENCE_HASHES.csv). Preserve successes and failures. Pending originals: R08_Detail.zip, per-run ETLs, detailed event/submission/dual/clock/completion CSV, R07 per-packet diagnosis, patches/full build logs/package hashes. R10 raw folder `E02_R10_CompletionClock_20261210-051643\PCM_R10_CompletionClock`; patch/build log/PackageHashes.csv in parent. Do not delete originals. Review publication suitability; link larger files to stable versioned artifacts and hashes. Never publish private information, signing secrets or protected media.

**Prior-record verification limitation:** R01 240/480/960-frame rows and detailed 3s probe timing fields in early [3ms_results.csv](3ms_results.csv) have not been exhaustively reconciled against original console/CSV at handover. Do not elevate existing numbers to independently confirmed values; obtain originals and issue a separate correction if needed. Preserve previous files/commits. Do not claim complete raw-evidence registration. This handover is not independent approval.

## 8. Closeout

The outgoing researcher stops at R10 and this handover. No R11 code, build, trial or final design decision was performed. The successor inherits working reference packages, full documented research history, unresolved defects and scope constraints, then agrees the next isolated trial with the designer.
