# R21 — E02 64-frame descent on existing 1ms contract
English | [한국어](R21_DESCENT_64_KO.md)

Designer directed a direct descent to 64 frames instead of the proposed 70. Preserve R20 72-frame PCM/provisional clock 4/4 PASS. Preserve previous R05 64-frame short 3/3 PASS and 60s FAIL, R11 67-frame sustained failure and R12 68-frame initial failure. R21 is a designer-directed retest, not a deletion of prior failures or an assumption of stability. Test only 64 frames.

Reuse R20 test tool and existing E02 ACX 1ms signed package. P0→P1, 48kHz PCM16 stereo exclusive event-driven synthetic PCM. Nominal period 1.333333ms. 10s x3 then 60s x1 only if all pass; stop on first PCM/provisional clock nonpass. Maximum nominal stimulus 90s, user-mode tool compilation/analysis/hashing separate. PCM 100%, missing/wrong position/nonzero outside/sequence errors/ETW loss/flagged zero. Maintain provisional clock screen (absolute drift ≤2T, no intervals >2T). Compare jitter P95/P99/max, SD, T01, effective rate and drift with R01-A/R13/R14/R19/R20. Observed jitter references are not final acceptance limits. Smooth-tone residual and analog pop unmeasured.

Require existing driver file SHA match, Balanced plan, reported minimum 10204hns and actual 64-frame allocation. Power overlay is prior designer report. No driver rebuild/install/property changes or power/security/device changes. Only target frames and run ID differ from R20. Windows compile/runtime unverified. Register result, measurement CSVs, console transcription, raw-file hashes, cumulative comparison and bilingual evidence index before deciding next experiment. Original files require separate acquisition and public suitability review. Not product or independent approval.

[Execution script](scripts/Run_E02_R21_64.ps1), [R20 result](R20_RESULT.md), [prior R05 record](REPORT.md), [cumulative comparison](E02_FRAME_COMPARISON.csv).
