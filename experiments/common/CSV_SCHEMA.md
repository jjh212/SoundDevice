# Common CSV schema v1 (E03–E07)

Frozen source schema; headers are identical for all candidates. The exact columns below are extracted from the common C++ source. Per-run identity in RunIdentity.json and CandidateConfig.json; per-trial name `E0x_f<frames>_r<trial>`. Results/Clock rows in trial order; Verdicts identifies frame/trial. Query mode produces Contract and header-only Results; no PCM sent. Clock/Results zeros in unanalyzed rows are placeholders, not measurements; analysis_complete=0 means all calculated quantities invalid. Clock/T01 on failed rows diagnostic only. Raw PCM and integrity files are generated only after successful trace reconstruction; originals kept locally until received. Driver skip fields NA when not observable or not analyzed; observed zero means no skip event in the captured trace, not proof of no loss beyond evidence. ETW event 1 = same 32-byte Head plus actual acquired bytes; event 2 = uint64 skipped frames, optional only when explicitly instrumented. Skip event observed is a nonpass even if PCM window matches; unobserved skip not treated as a measured zero. Existing E02 gate/clock and formulas preserved; no retroactive changes. Native block and supply stats use fully contained actual events, not request blocks; percentiles ceil(p*(N-1)), population SD, abs jitter |interval - actual allocated period|; T01 frame-weighted positional P0→P1, valid only on exact PCM with full matching. Drift=observed span elapsed minus span frames/48000; gap>2T or |drift|>2T nonpass. Bit-perfect uses exact position, no internal trim; duplicate/foreign/zero token observations are not causal classification. Verdicts final PASS/FAIL/HOLD/UNSUPPORTED, Results PCM/trace status PASS/HOLD_OR_FAIL. No new formula. A full block is stable only four PASS verdicts.

## integrity

```csv
marker_found,marker_offset_frames,captured_frames,window_frames,unseen_source_tokens,repeated_source_tokens,foreign_nonzero_words,unexpected_zero_words,earlier_token_wrong_position,discontinuity_runs
```

## native-events

```csv
seq,qpc,native_frames,signal_frames,first_signal_frame,interval_ms,first_frame_submit_to_acquire_ms,flags
```

## submissions

```csv
seed,qpc_frequency,first_frame,frame_count,submit_qpc
```

## Results

```csv
candidate,stage,requested_period_100ns,seconds,status,allocated_frames,allocated_buffer_ms,expected_frames,matched_frames,missing_tail_frames,wrong_position_frames,nonzero_outside_frames,sequence_gaps,malformed_events,trace_loss,flagged_events,native_events,initial_acquisition_ms,native_block_min_frames,native_block_p50_frames,native_block_max_frames,recurring_min_ms,recurring_p50_ms,recurring_p95_ms,recurring_p99_ms,recurring_max_ms,T01_min_ms,T01_p50_ms,T01_p95_ms,T01_p99_ms,T01_max_ms,recurring_mean_ms,recurring_sd_ms,abs_nominal_jitter_p95_ms,abs_nominal_jitter_p99_ms,abs_nominal_jitter_max_ms,gaps_over_2_nominal_periods,T01_mean_ms,T01_sample_count,driver_skip_events,driver_skipped_frames,analysis_complete,reason
```

## Contract

```csv
minimum_100ns,default_100ns
```

## Clock

```csv
frames,stage,trial,pcm_gate,clock_screen,span_frames,elapsed_ms,nominal_ms,drift_ms,effective_rate_hz,rate_error_ppm,jitter_p99_ms,max_gap_ms,gaps_over_2T
```

## Verdicts

```csv
frames,trial,seconds,verdict,reason
```

## D-COMMON-01 — negotiation error semantics

No CSV columns changed. Each attempted IsFormatSupported HRESULT (extensible and, only after explicit AUDCLNT_E_UNSUPPORTED_FORMAT, plain PCM) is written to Console.txt. A failed probe retains all attempted HRESULTs in Results/Verdicts reason. Only explicit format rejection of both forms, Initialize returning AUDCLNT_E_UNSUPPORTED_FORMAT or AUDCLNT_E_INVALID_DEVICE_PERIOD, or successful allocation differing from requested frames (no PCM sent) yields UNSUPPORTED. All other format/initialization HRESULTs and execution/measurement exceptions remain HOLD, including unexpected non-S_OK format probe results. Existing trace/PCM/clock gates and FAIL rules unchanged. No HRESULT substring matching. Endpoint ID supplied to the runner must first be verified against the actual installed candidate driver/device instance and package identity by the candidate installation step; friendly name alone is insufficient. The common runner does not establish this association itself.
