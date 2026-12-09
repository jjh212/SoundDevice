# R20 — E02 72-frame descent on existing 1ms contract
English | [한국어](R20_DESCENT_72_KO.md)

Designer approved. Preserve R19 80-frame PCM/provisional clock 4/4 PASS. Supply jitter P99 of 0.647167ms exceeds the R01-A original 3ms reference 0.5417ms and R14 88-frame 0.533667ms; final jitter limit remains unset. Test only 72 frames; subsequent descent is a separate decision.

Reuse R19 test tool and existing E02 ACX 1ms signed package. P0→P1, 48kHz PCM16 stereo exclusive event-driven synthetic PCM. Nominal period 1.500000ms. 10s x3 then 60s x1 only if all pass; stop on first PCM/provisional clock nonpass. Maximum nominal stimulus 90s, user-mode tool compilation/analysis/hashing separate. PCM 100%, missing/wrong position/nonzero outside/sequence errors/ETW loss/flagged zero. Maintain provisional clock screen (absolute drift ≤2T, no intervals >2T). Compare jitter P95/P99/max, SD, T01, effective rate and drift with R01-A/R13/R14/R19. Observed jitter references are not final acceptance limits. Smooth-tone residual and analog pop unmeasured.

Require existing driver file SHA match, Balanced plan, reported minimum 10204hns and actual 72-frame allocation. Power overlay is prior designer report. No driver rebuild/install/property changes or power/security/device changes. Only target frames and run ID differ from R19. Windows compile/runtime unverified. Register result, measurement CSVs, console transcription, raw-file hashes, cumulative comparison and bilingual evidence index before deciding next experiment. Original files require separate acquisition and public suitability review. Not product or independent approval.

[Execution script](scripts/Run_E02_R20_72.ps1), [R19 result](R19_RESULT.md), [cumulative comparison](E02_FRAME_COMPARISON.csv).
