# R11 result — E02 67-frame stability baseline revalidation failed (2026-12-10 KST)
English | [한국어](R11_RESULT_KO.md) | [Plan](R11_BASELINE_DESCENT.md)

## Verdict
E02 ACX, existing R05 1ms package, 48kHz PCM16 stereo exclusive event-driven. 67 frames: all three 10s PCM and provisional clock screens PASS; 60s 2,879,933/2,880,000 exact, 67 wrong-position frames, zero missing tail/outside/sequence gaps/malformed/loss/flagged. Mandatory PCM gate FAIL. Preserve original tool HOLD_OR_FAIL and clock_screen HOLD. R11_LOWEST_SCREENED_FRAMES=0, TEST_EXIT=1. 66/65 not run. Preserve historical R05 67-frame PASS but withdraw any claim of established repeatable stability. Not eligible for product adoption.

| Trial | Drift ms | Effective Hz | PCM |
|---|---:|---:|---|
| 10s 1 | +0.136433 | 47999.345021 | PASS |
| 10s 2 | -0.077367 | 48000.371424 | PASS |
| 10s 3 | +0.285233 | 47998.630694 | PASS |
| 60s | +0.077300 | 47999.938159 | FAIL |

60s: nominal 1.395833ms, supply interval min/mean/P50/P99/max=0.0159/1.395835/1.5118/1.9443/2.4689ms, jitter P99=0.582667ms, T01 min/P50/P99/max=1.5707/2.6769/3.3074/3.8111ms. Zero gaps >2T. Effective error -1.288364ppm; numerical drift within provisional 2T bound but screen HOLD due to PCM failure. One block's worth of wrong-position frames and an unusually short interval may be consistent with R08 immediate successive processing, but error locations, actual packet identity, payload and temporal correlation are unverified. Do not assert contiguous 67-frame corruption or identical cause. Final clock specification and physical pop-free output unverified.

## Proposed next step (not approved)
Preserve designer direction to establish a stable baseline first. Retain the failed 67-frame ETL and analyze offline without playback if needed. Propose R12 upward search from 68 frames using the existing driver; agree further scope and cost before expansion if it fails. Hold 66/65 and clock changes. No new trial performed.

## Evidence
Execution commit [e5909dad](https://github.com/jjh212/SoundDevice/commit/e5909dad608cf55efe63064168a5b40fa77054f8), run PCM_R11_Descending_20261210-052753, VS Developer Command Prompt 18.10.3; user-mode tester build and execution reported complete. Script makes no driver rebuild/install/system changes. Installed binary hash unverified. [Console transcription](R11_console.txt), [results CSV transcription](R11_results.csv), [clock CSV transcription](R11_clock.csv). Personal paths redacted from supplied console; original byte identity unverified. ETL/event/submission CSV, actual Results.csv/Clock.csv, Build.log, generated source and EXE, original Console.txt and hashes remain local, not received/registered. Review publication suitability before registration; raw evidence preservation incomplete. Not independent approval.
