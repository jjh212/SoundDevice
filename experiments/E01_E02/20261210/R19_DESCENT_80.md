# R19 — E02 80-frame descent on existing 1ms contract
English | [한국어](R19_DESCENT_80_KO.md)

Designer approved. Preserve R13 96 and R14 88-frame candidates. Use original 3ms 180s absolute scheduling jitter reference recovered in R01-A. R17/R18 separate smooth-tone tests remain unexecuted; R19 avoids reusing those IDs. Only 80 frames, no 72 or lower.

Reuse R14 test and existing E02 ACX 1ms signed package, P0→P1, 48kHz PCM16 stereo exclusive event-driven synthetic PCM. Nominal period 1.666667ms. 10s x3 then 60s if all pass; stop on first PCM/provisional clock nonpass. Maximum nominal stimulus 90s, user-mode test compilation/analysis/hashes separate. PCM 100%, missing/wrong position/nonzero outside/sequence errors/ETW loss/flagged zero; existing provisional clock screen (absolute drift ≤2T, no intervals >2T). Record jitter P95/P99/max, SD, T01, effective rate/drift. Compare R01-A absolute jitter P95/P99/max=0.4322/0.5417/1.1090ms and R13/R14. Observed reference, not a new final acceptance limit. Token PCM integrity indicates digital errors; no smooth-tone residual or analog audible-pop measurement.

Require existing driver file SHA match, Balanced power plan, reported minimum 10204hns. Power overlay is prior designer report, not independently confirmed. Check actual allocation of 80 frames. No driver build/install/property changes or power/security/device changes. R14 modifications limited to target/run ID, read-only reported minimum and power guard, nonpass logging. Windows compile/runtime unverified. Not product or independent approval.

[Execution script](scripts/Run_E02_R19_80.ps1), [R14 result](R14_RESULT.md), [R01-A reference](R01A_OFFLINE_REFERENCE.md).
