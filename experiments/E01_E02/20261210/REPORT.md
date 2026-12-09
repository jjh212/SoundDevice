# E01/E02 — PCM acquisition success and failure record (2026-12-10 KST)

English | [한국어](REPORT_KO.md)

## 0. Absolute invariant and status

Bit-perfect 100% is mandatory. Measured boundary P0→P1, 48 kHz/16-bit/stereo/exclusive event-driven WASAPI. E01 SimpleAudioSample (PortCls/WaveRT), E02 AudioCodec (KMDF/ACX). Both passed the original 144 frames/3 ms configuration, 8,640,000/8,640,000 exact frames over 180 s. After the 1 ms constraint change E01 at 48 frames failed, 336/480000 exact, 479664 wrong-position, 100512 nonzero-outside, one flagged event; tool reported HOLD_OR_FAIL and stopped search. E02 at 67 frames passed 10 s 3/3 and 60 s 2,880,000/2,880,000. Global minimum stable size and final candidate selection remain HOLD. Independent P1→P2 consumer/delivery and shared-mode PCM measurements incomplete. No demonstrated advantage over ASIO 1.4 ms at an equivalent boundary. Nominal PCM duration is not T01.

## 1. Environment, preparation and failure history

- Pinned Microsoft Windows-driver-samples bc620750290b6bd463a8168ade5e54255ab9cac7. B000 environment ([record](../../B000_BASELINE_BUILD.md)): Windows 11 Pro x64, VS2026 Community MSBuild 18.10.1, SDK/WDK 10.0.28000.0. Actual execution on designer-selected local Windows, not an isolated VM. Secure Boot/VBS/HVCI/BitLocker previously OFF; Test Signing enabled and verified after reboot. Not production signing. Removal of test devices/certificate and restoration of Test Signing not verified.
- Initial non-elevated queries failed (permissions and BCDEdit argument); elevated query resolved them. Original E01/E02 SYS/CAT test signing and generation PASS; E01 install/run PASS (TestPackages_20261210-032006).
- Prepare.ps1 E01 compiled/linked and generated SYS, then INF verification x86 InfVerif.dll 0x8007007E and ApiValidator aitstatic exit 193 / MSB3721 failed. Original source restored. Prepare_R2.ps1 used x64 MSBuild, both validation/build/sign/install PASS (E01_E02_Acquisition_20261210-032631). E02 endpoint initially absent from listing, later confirmed active.
- R01 E01 144/240/480/960 frames, 3 s each: zero events and matches. HOLD due to invalid measurement, not a driver performance rejection. Original adapter.cpp g_DoNotCreateDataFiles defaults to 1 and gates ReadBytes. R02 temporarily set DoNotCreateDataFiles=0 and restarted device, 144 frames 3 s and 180 s PASS; parameter restoration and restart reported.
- R03 sub-3 ms negotiation rejected. R04 registered 1 ms packet constraints, preserved existing instrumentation, incremental build/sign/install PASS for both, preserved original 3 ms packages. LF→CRLF warnings not build failures.
- Designer revised conditions: 10 s × three independent trials for minimum search, 60 s final stability, minimum supported setting first then binary search if needed, target around 1 ms, attention to pop noise and jitter. Not a claim of full E000 compliance. Corrects earlier reporting that treated the first passing 144-frame setting as the minimum.

## 2. Run evidence and results
| ID | Run ID / local folder basename | Script | Evidence |
|---|---|---|---|
| R01 | PCM_Test_20261210-033328 | Run_Acquisition.ps1 | [3ms_results.csv](3ms_results.csv) rows 1–6 |
| R02 | PCM_E01_Retest_20261210-034025 | Run_E01_Retry.ps1 | same CSV rows 7–8 |
| R03 | PCM_Sub3ms_Capability_20261210-035322 | Probe_Sub3ms.ps1 | negotiation table below |
| R04 | E01_E02_1ms_20261210-035959 / PCM_Sub3ms_Capability_20261210-040020 | Prepare_1ms.ps1 | negotiation table below |
| R05 | PCM_1ms_Search_20261210-040341 | Run_1ms_Search.ps1 | [console](1ms_search_console.txt), [CSV](1ms_search_results.csv) |
| R06 | PCM_E02_49_Tuned_20261210-042019 | Run_E02_49_Tuned.ps1 | [console](49frame_tuned_console.txt), [CSV](49frame_tuned_results.csv), [sender timing](49frame_sender_stats.txt) |

| Configuration | E01 exclusive min | E02 exclusive min | E01 shared mix | E02 shared mix | Requests at 48kHz exclusive |
|---|---:|---:|---|---|---|
| Before R04 | 3 ms | 3 ms | 480/480 fundamental, 48k/32/2 | 441/441 fundamental, 44.1k/32/2 | Both 1,48,67,96 rejected 0x88890020; 144 opened |
| After R04 | 1 ms | 1.0204 ms | min 48, fundamental 1 | min 45, fundamental 1 | E01 48,67,96,144 opened, 1 rejected; E02 48,1 rejected, 67,96,144 opened; R05 49 opened |

| E02 frames | 10 s PASS | 60 s | Position mismatches per failed trial |
|---:|---:|---|---|
|49|0/3|not run|1666,1519,1176|
|58|0/3|not run|638,348,928|
|62|0/3|not run|124,62,62|
|63|1/3|not run|63,63|
|64|3/3|FAIL|64 (60 s)|
|65,66|not run|not run|—|
|67|3/3|PASS|0|
|49 tuned|0/3|not run|1568,1029,1323|
|49 tuned + affinity|0/3|not run|1715,1813,1666|

| Metric (E02 67 frames, 60 s) | Value |
|---|---:|
| Matched/expected frames | 2880000/2880000 |
| Native block min/P50/max | 67/67/67 |
| Initial acquisition ms | 1.8935 |
| T01 min/P50/P95/P99/max ms | 1.4964/2.6910/3.1562/3.3211/3.6448 |
| Recurring min/mean/P50/P95/P99/max ms | 0.4551/1.395835/1.5093/1.7994/1.9697/2.4074 |
| Recurring SD ms | 0.270971 |
| Absolute nominal jitter P95/P99/max ms | 0.444767/0.613733/1.011567 |
| Gaps > 2 periods / trace loss | 0/0 |


## 3. Failure analysis and open issues

R05 E01 at 48 frames: 10010 events, block min/P50/max 48/48/144, mean interval 1.207479 ms. 336 matched frames do not establish that the stream stopped. R05 E02 wrong-position counts are integer multiples of packet size; missing_tail=0 and trace_loss=0. Drop/duplicate/overwrite mechanisms not yet distinguished. 64 frames failed 60 s by one packet; 65/66 and other smaller settings untested. Binary search monotonicity unproven. 67 is the smallest tested 60 s PASS, not an absolute minimum.

R06 no driver changes: required successful MMCSS Pro Audio/Critical, pre-generated PCM/bulk copy, console separated. Affinity pinned logical CPU19, not isolated. 49 frames failed 6/6; prior 67 PASS preserved. Sender wake_to_submit P99 0.0120–0.0128 ms, ReleaseBuffer P99 0.0693–0.0716 ms; submission absolute nominal jitter P99 tuned 0.883333–0.906433 ms, affinity 0.900467–0.912133 ms; native acquisition jitter P99 tuned 0.609367–0.625067 ms, affinity 0.670667–0.682767 ms. Pinning did not improve results. Native intervals around 0.002 ms observed. Possible relationship to immediate StreamPassCallback reentry on late scheduling in [ACX StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp#L595-L638) is a hypothesis, not demonstrated causation. Correlate existing submission/native timestamps and mismatched packets first. No new test or driver change authorized by this record.

## 4. Evidence limits

3 ms CSV transcribed from designer-supplied console CSV values (numeric formatting normalized). Full supplied 1 ms and tuned console text preserved with only user home path redacted; CSV and sender stats extracted from those consoles. R03/R04 negotiation transcribed from chat logs. Actual ETL, per-frame records, submission/native-event CSV, original scripts and SHA, patches, full build logs and binary SHA remain local and are not included/verified here. QPC instrumentation overhead and comparator self-test not separately demonstrated. Pop noise evidence limited to digital discontinuity risk; analog pops and DAC clock jitter unmeasured. No private certificate secrets or personal paths published. Not independent verification approval.
