# E000 — Integrated objective-screening experiment plan

English | [한국어](E000_EXPERIMENT_PLAN_KO.md)

2026-12-10 KST. Input: 4f2a0206aa8342079beb6e1f21cc8c12af2c7372; [R002 feasibility](../research/R002_FEASIBILITY.md), [pinned evidence](../research/R002_SOURCES.md), [constitution §§3,7,8](../AGENTS.md).
Status: revised per designer instruction: test all seven and select the top two; no experiment code, build, execution or measurements. The candidate scope and repetition durations below are fixed screening conditions, not final product technology, format or production-signing approval.

## 1. Objective and overview
Mandatory: exact PCM at the agreed boundaries, zero altered, missing or duplicate samples. Optimize acquisition/delivery latency. Shared/exclusive modes are means. Group objective-screening and actual testing into one work package but distinguish their verdicts. Do not repeat established research. Hypothesis: at least one eligible path may deliver exact PCM and measured latency may vary with buffer/notification configuration. Test it.

## 2. Candidates and screening scope
All seven R002 PASS candidates enter actual third-stage testing. No preselection of two candidates before measurement. Preserve existing experiment IDs and assign the remaining four.

| Experiment | Candidate | Experimental path |
|---|---|---|
| E01 | C01 SimpleAudioSample | WaveRT render buffer → local consumer |
| E02 | C04 Microsoft ACX AudioCodec | ACX render packet → local consumer; official Microsoft base only |
| E03 | C06 Cableloom | Existing WaveRT render→integer queue→capture→consumer |
| E04 | C02 SysVAD | WaveRT render buffer → local consumer |
| E05 | C03 SdcaVad | ACX/SDCA render packet → local consumer |
| E06 | C07 Virtual Audio Driver | WaveRT render buffer → local consumer; endpoint foundation |
| E07 | C11 DeckX | WaveRT render buffer → local consumer; endpoint foundation only, known lossy transfer excluded |

Reuse common sender, consumer, measurement and comparison tools and applicable lawfully reusable transport code. For the six foundation candidates implement only the minimum experimental acquisition/delivery adaptation, not six complete products. Record actual paths, copies and notification methods; transport choice is not predetermined. E03's existing recording endpoint is permitted solely for isolated comparison; any adapted direct transport is a separate configuration. Do not copy C05's overlay without established rights or retest C11's known lossy transfer as an eligible path. Do not circumvent protected-content restrictions. Confirm source rights and Windows/WDK build feasibility before import. A candidate without a valid test result remains HOLD or UNSUPPORTED with evidence; do not silently omit it or infer performance from another candidate in the same framework family. The four R002 HOLD candidates remain outside this seven-candidate screening.
After initial exactness and latency tests, provisionally select up to two qualifying candidates by measured latency, reconfirm them, and select up to two finalists. If a provisional finalist fails, preserve the failed result and reconfirm the next-ranked eligible candidate if available. Do not force two selections when fewer than two qualify.

## 3. Boundaries
Common path: deterministic PCM sender (P0) → Windows render path → PCM actually accepted by candidate driver (P1) → candidate delivery path → independent user-mode receiver (P2). Exclude DAC, DSP and file persistence delay; record instrumentation in memory and persist after the run, not with real-time file I/O.
- P1→P2: mandatory bit-perfect against device-input format, sequence and sample values. Obtain P1 raw evidence or verifiable exact comparison. P0→P2 equality alone does not establish separately observed P1 evidence.
- P0→P2: separately determine source PCM identity and total acquisition/delivery latency. Shared mixer alterations mean source-bit-perfect failure or insufficient evidence, not P1→P2 failure by definition. Do not qualify source-failing paths for use cases requiring source identity.
- Record actual negotiated format and API in shared/exclusive modes. Report noncomparable formats/modes separately; do not combine different boundaries into one ranking.

## 4. Common environment and stimuli
Use an isolated Windows x64 test environment. Record host/OS build/VM settings/SDK-WDK-VS versions/power policy/load/priority/instrumentation versions. Do not weaken production system security. Designer-approved test signing, installation, removal and recovery only. Preserve candidate source SHA, patch, license, build commands/logs, binary hashes, endpoint IDs and format negotiation.
Reuse a common sender, receiver and comparison script. Use redistributable deterministic synthetic PCM: synchronization markers allowing frame-ID recovery, independent channel PRNG patterns, LSB/sign/min/max/silence regions and distinct L/R. For float32 use finite normal values, sign and precision boundaries; special values separately. Pin generator algorithm/seed/frame count/format/input SHA-256. Compare all samples, not markers alone.
Initial comparison: 48 kHz stereo integer PCM16, packed PCM24 and PCM32 where actually supported in common; start at 48 kHz/16-bit. Test supported shared/exclusive combinations. Extension: 44.1/96/192 kHz, float32, 24-in-32 and actual supported formats. These are proposed tests, not final product support. Record unsupported as UNSUPPORTED, unverified as HOLD, not zero or success. No hidden precision/channel/format conversion to create common conditions.
After fixed baseline, optimize each candidate's actual supported buffers/periods. Record requested and allocated sizes, negotiated period, queue target and observed peak occupancy, notifications.

## 5. Procedure
1. Preparation: review existing code, license and build feasibility, establish minimal route. Register executable commands, reproducibility procedure and actual environment identity under each experiment ID before its first run. Self-check frame logging, matching and analyzer using known 1-LSB changes, missing, duplicated and reordered frames; do not confuse self-checks with actual device data.
2. Operation: enumerate endpoint, open stream, negotiate format, start/stop, drain, check errors and recovery.
3. Initial Bit-perfect: for all seven candidates, 3 independent 10-second runs per supported combination with conservative settings. Record accuracy, continuity and latency together. Compare every frame between unique start/end markers. Record prefill/drain outside explicit boundaries; never trim internal loss or inserted silence. Preserve source silence. Check prior-session leakage on start/stop/restart.
4. Latency search: for qualifying configurations reduce actual supported buffer/period sizes from larger to smaller. At each selected setting perform 3 independent 10-second combined accuracy, continuity and latency runs. Record failures; examine adjacent settings only as needed. Requested period is not measured latency. Record search bounds and stopping reason.
5. Provisional top-two selection and reconfirmation: after step 4 rank eligible candidates under equivalent conditions by worst p99 of the three 10-second runs and provisionally select up to two. Perform 3 independent 30-second runs at each provisional finalist's lowest-latency eligible setting under identical idle conditions. Restart streams between runs; all three runs must satisfy mandatory criteria. Additional tests only for ambiguous, close or invalid measurements, with reasons and all failures recorded. Defer the 10-minute extended continuity run, deliberate system-load tests and real-app compatibility tests to product validation. Within-run continuity remains mandatory. Freeze conditions before results; no post-hoc favorable changes. No anti-cheat games with test-signed drivers or protected-content circumvention.
6. Decide: publish all seven candidates' measurements, failures and unknowns; select up to two reconfirmed eligible finalists. If a finalist fails, reconfirm the next-ranked eligible candidate if available. Noncomparable or unstable repeat results require HOLD/retest or condition-specific rationale.

## 6. Accuracy and timing
Accuracy: compare frame count, channel count, sample rate, valid bits/container, channel mask, order and sample values against P1/P0 sequence. For identical representations compare complete bytes and SHA-256. Different containers with equal valid bits require separate format-preservation verdict; numerical equality does not conceal a format change. Matching samples / expected samples = 100%; altered, missing, duplicate, reordered samples/frames = 0; discontinuities, overrun, underrun and unexplained insertion within the measured window = 0. Any configuration failing exactness is ineligible for latency ranking. Unequal frame counts fail independently of matching ratio.
Timing: same-system QueryPerformanceCounter (QPC), KeQueryPerformanceCounter where needed. Verify frequency and units before starting. Record raw QPC immediately before/after ReleaseBuffer and original frame range. Record actual P1 acquisition timestamp/range and P2 timestamp when matching frames become available to the receiver (read/GetBuffer return or shared-memory acquire, before further DSP/analysis). Match frame IDs and sequence; disclose ambiguous matches and HOLD. 
T02 = (QPC_P2 - QPC_P0_before) / frequency × 1000 ms, a conservative full-path latency from sender submission-call start. Record ReleaseBuffer duration and after-call bound for start uncertainty. T12 = (QPC_P2 - QPC_P1) / frequency × 1000 ms, actual driver acceptance to consumer. Define equivalent acceptance/commit completion at P1; do not directly compare T12 across mismatched semantics. Report sender/receiver packet sizes, ranges, timestamps and instrumentation overhead. Frames made available in one packet share the packet return timestamp. WASAPI GetBuffer QPCPosition is not raw QPC; do not subtract unlike units.
Report all valid frame-weighted latencies (one weight per frame), count, min, median, mean, p95, p99, max, repeat-level values, uncertainty and actual conditions; record identical idle conditions and individual run results. Do not pass a corrupted/incomplete run by selecting only successful windows. If evidence instrumentation affects timing, use equivalent instrumentation or a separate measurement and document limitations.

## 7. Selection
- Mandatory: P1→P2 exactness and continuity 100% under predeclared conditions; independent consumer reception. Separately label P0→P2 source identity, mandatory for source-preservation use cases.
- Optimization: among comparable eligible paths prioritize T02 p99 and diagnose bottlenecks using T12; also publish p50/p95/max and repeat variation. Rank by the largest p99 of the three final runs under identical idle conditions and publish each run. Use p50 and targeted retest for ties or differences within measurement uncertainty. Report different conditions separately. Provisionally select the top two under comparable conditions and confirm by retest. If the second-place boundary is tied within uncertainty, reconfirm only the necessary candidates under equivalent conditions. p99 is a proposed latency comparison statistic, not a fixed ms target or relaxation of bit-perfect.
- PASS: mandatory conditions and valid measurement. FAIL: altered/missing/duplicate or other mandatory violation. HOLD: insufficient evidence, rights, environment or measurement. UNSUPPORTED: unsupported format/mode. No adoption if none passes. All required repetitions must pass for a configuration to qualify. Short-run screening does not establish extended stability or application compatibility.
- Final product selection also needs a lawful production signing route requiring no business registration and cost optimization, assessed separately. Test signing is not production approval.

## 8. Public evidence
For each E01–E07 and extra configuration assign unique run IDs. Preserve environment, source, build, reproduction commands, settings, input/output raw evidence or verifiable full comparison, frame/packet QPC logs, errors, statistics and all PASS/FAIL/HOLD reports. Large evidence: stable versioned artifact, SHA-256, retrieval instructions. Korean/English reports and shared raw evidence. No protected content, private data or signing secrets. Measurements registered only after actual execution.

## 9. References (search accessed 2026-12-10)
- [Microsoft: Acquiring high-resolution time stamps](https://learn.microsoft.com/en-us/windows/desktop/SysInfo/acquiring-high-resolution-time-stamps) — same-system QPC, units and cross-thread uncertainty.
- [Microsoft: IAudioRenderClient::ReleaseBuffer](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudiorenderclient-releasebuffer) — submission boundary.
- [Microsoft: IAudioCaptureClient::GetBuffer](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudiocaptureclient-getbuffer) — reception, QPCPosition units.
- [R001](../research/R001_SOURCES.md) and [R002](../research/R002_SOURCES.md) — existing implementation/source evidence.
