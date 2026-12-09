# R19 result — E02 80 frames
English | [한국어](R19_RESULT_KO.md) | [Plan](R19_DESCENT_80.md)

2026-12-10 KST, PCM_R19_80_20261210-062331, execution e15d2255c07c4774b38728d52fb30810f68b1c4c. Existing E02 1ms package SHA E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C installed file matched; reported minimum 10204hns, default 100000hns, Balanced. Test tool built; actual 80-frame allocation 4/4. PCM/provisional clock PASS 10s x3 and 60s x1, 4320000/4320000 exact. Missing/wrong position/outside/sequence gaps/malformed/loss/flagged all zero. TEST_EXIT=0. Not product or independent approval.

60s: nominal 1.666667ms, supply min/mean/P50/P99/max=0.5471/1.666671/1.6352/2.2020/2.6749ms. SD 0.203395ms, absolute jitter P95/P99/max=0.421133/0.647167/1.119567ms. T01 min/P50/P99/max=2.0190/3.2719/3.9057/4.4174ms. Effective 47999.871143Hz, -2.684512ppm, drift +0.161067ms, no gaps >2T.

Versus R01-A 144-frame 180s reference: P95 down approx 2.56%, P99 up 19.47%, max up 0.95%, T01 P50 down 44.93%. Versus R14 88-frame 60s: P99 up 21.27%, T01 P50 down 9.42%. P99 across three 10s trials 0.417133/0.431533/0.613367ms and 60s 0.647167ms. Cause and load equivalence unconfirmed; do not infer time-dependent degradation. Final jitter limit unset; smooth-tone residual and audible analog pop unmeasured. 80-frame provisional candidate; 72 or lower not approved/executed.

[Results transcription](R19_results.csv), [clock transcription](R19_clock.csv), [23 file hashes](R19_file_hashes.csv), [console excerpt](R19_console.txt), [cumulative comparison](E02_FRAME_COMPARISON.csv). Transcribed from designer console, actual ETL/CSV/binaries not received or independently hash-verified. File hash is not loaded-image identity. Preserve local originals.
