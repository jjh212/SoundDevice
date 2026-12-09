# R09 result — PCM success, real-time clock failure (2026-12-10 KST)
English | [한국어](R09_RESULT_KO.md) | [Plan](R09_BOUNDED_CLOCK.md)

## Invariant and overall verdict
49 frames/48kHz PCM16 stereo/exclusive event-driven, one nominal 10 s trial. Timer PCM 480000/480000 exact; zero missing tail, wrong position, nonzero outside, sequence gaps, trace loss or flagged events. Preserve the tool's original exactness verdict PASS_10S_ONLY. However, effective rate 43767 Hz (-8.81865%) and +967.064ms cumulative clock error violate real-time 48kHz operation. **Overall FAIL / not eligible for adoption**. One pre-roll submission ID offset also remains unresolved. No 60 s or 10s×3 trials. Preserve prior 67-frame baseline PASS.

## Measurements
[Console](R09_console.txt), [results CSV](R09_results.csv). R08 comparison from [detailed analysis](R08_A_TIMING_ANALYSIS.md).
| Metric | R08 | R09 |
|---|---:|---:|
| Timer exact frames | 478530/480000 | 480000/480000 |
| In-stream ID offset | 30 | 0 |
| Rejected submissions | 6 | 0 |
| GlitchAdjust changes | 29 | 0 |
| T01 min/P50/P99 ms | 0.8858/2.0228/2.6246 | 1.3168/2.1028/2.9713 |
| Timer recurring mean ms | 1.021196 | 1.119576 |
| Timer interval SD ms | 0.237962 | 0.145291 |
| Timer abs nominal jitter P99 ms | 0.644367 | 0.564267 |
| Max supply gap ms | 2.0149 | 1.9308 |
| First-last signal span ms | 10002.6253 | 10966.1 |
| Nominal signal span ms | 9999.0625 | 9999.06 |
| Cumulative phase error ms | +3.5628 | +967.064 |
| Effective rate error ppm | -356.19 | -88186.5 |


R09 minimum timer interval 0.828ms, zero intervals below 0.75T and gaps above 2T. 9798 submission observations, 9797 timer observations, 19595 total; zero trace loss, malformed, sequence gap, timer unlink or PacketCount mismatch. 9796 expected signal submissions, 9796 accepted, 9795 unique IDs, 1 duplicate and 49 observed wrong frames (separate startup ID offset). Submission matched_frames 479951 is an aggregate that can include duplicates, not unique PCM accuracy. One pre-roll ID offset, zero in-stream ID offsets and callback-window errors. Sender jitter P99 0.609067ms and submission callback absolute interval deviation P99 0.611967ms. Timer exactness is not equivalent to pop-free physical output; no physical-output test.

## Conclusion and next steps
Eliminating immediate recursive completions together with a minimum relative delay of 0.8T showed the possibility of suppressing errors in this trial, but severely reduced real-time throughput. The 80% floor is experimental, not a final specification. Further isolate clock delay (actual timer wake error and execution time), then improve scheduling consistent with the nominal clock. Hold 48/24-frame search and adoption until integrity, correct throughput and low supply jitter coexist. Current evidence does not prove causation across all conditions.

## Execution and limits
E02_R09_BoundedClock_20261210-050252/PCM_R09_BoundedClock. DriverVer 12/10/2026,5.2.57.837. E02 incremental build/test signing/CAT/installation and test tool compilation succeeded. Original source restored; previous E02 1ms package reinstalled and reported running. No 67-frame runtime retest. No system settings changed. [Original script](scripts/Run_E02_R09_BoundedClock.ps1) Git blob 35193e5560eea2e45159f22ac81f73981c390eb0, SHA-256 475bee4b8a86686e3f9cd8881ca8fa8637a692c4a6590fd03487e3aebaff3177. Console transcribed from designer-provided text (personal home path redacted); ETL, detailed clock/dual/submission CSVs, patch, complete build log and binary hashes remain local. Not independent verification or final product approval.
