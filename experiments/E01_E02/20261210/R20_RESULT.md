# R20 result — E02 72 frames
English | [한국어](R20_RESULT_KO.md) | [Plan](R20_DESCENT_72.md)

2026-12-10 KST, PCM_R20_72_20261210-062925, execution ed31851209b8510d23b9042e39fb852799a97c33. Existing E02 1ms package SHA E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C installed file matched; reported minimum 10204hns, default 100000hns, Balanced. Test tool built; actual 72-frame allocation 4/4. PCM/provisional clock PASS 10s x3 and 60s x1, 4320000/4320000 exact. Missing/wrong position/outside/sequence gaps/malformed/loss/flagged all zero. TEST_EXIT=0. Not product or independent approval.

60s: nominal 1.5ms, supply min/mean/P50/P99/max=0.5081/1.500000/1.5606/1.9872/2.4853ms. SD 0.232042ms, absolute jitter P95/P99/max=0.4648/0.5522/0.9919ms. T01 min/P50/P99/max=1.8986/3.0421/3.4749/4.0785ms. Effective 47999.992480Hz, -0.156671ppm, drift +0.0094ms, no gaps >2T.

Versus R01-A 144-frame 180s reference: P95 +7.54%, P99 +1.94%, max -10.56%, T01 P50 -48.79%. Versus R19 80-frame 60s: P99 -14.68%, T01 P50 -7.02%, P95 +10.37%, SD increased. Three 10s trials P99 0.5483/0.5562/0.5531ms, 60s 0.5522ms. Across-trial P99 range 0.0079ms, narrower than 80 frames; do not generalize to long duration or other loads. Final jitter limit unset; smooth-tone residual and analog pop unmeasured. 72-frame provisional stable candidate, further tests not approved/executed. Preserve R11 67-frame final failure and R12 68-frame initial failure; minimum stable boundary not established. Next candidate is designer decision.

[Results transcription](R20_results.csv), [clock transcription](R20_clock.csv), [23 file hashes](R20_file_hashes.csv), [console excerpt](R20_console.txt), [cumulative comparison](E02_FRAME_COMPARISON.csv). Transcribed from designer console, actual ETL/CSV/binaries not received or independently hash-verified. File hash is not loaded-image identity. Preserve local originals.
