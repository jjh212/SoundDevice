# R13 result — E02 96-frame stable candidate established (2026-12-10 KST)
English | [한국어](R13_RESULT_KO.md) | [Plan](R13_BASELINE_96.md)

## Verdict
Designer-selected 96 frames, R05 E02 ACX 1ms package, 48kHz PCM16 stereo exclusive event-driven, P0→P1. All three 10s and one 60s PCM and provisional clock screens PASS. Total 4,320,000/4,320,000 exact. Zero missing tail/wrong-position/outside/sequence gaps/malformed/loss/flagged in every trial. R13_SCREENED_FRAMES=96, TEST_EXIT=0, NOT_PRODUCT_APPROVAL. Stable candidate, not global minimum, guaranteed long-term error-free operation or product approval.

60s: nominal 2ms, supply interval min/mean/P50/P99/max=0.8674/2.000003/2.0018/2.4649/3.0333ms, jitter P99=0.4884ms, T01 min/P50/P99/max=2.1641/3.9503/4.4548/4.9966ms. Zero gaps >2T. Effective 47999.922398Hz, error -1.616718ppm, drift +0.097ms. All allocated/acquisition blocks 96. Final jitter/clock limits unapproved. Unlike R11 67 and R12 68 failures, no extremely short intervals observed; different durations and independent trials, monotonicity not established.

## Acquisition boundary clarification
Designer confirms D2R is the default playback device. The tester explicitly selects the active AudioCodec virtual render endpoint rather than the default endpoint, sends exclusive-mode synthetic PCM, and compares driver ETW acquisition. D2R output and physical clock are not directly in the test path. Indirect system load influence not excluded. General application acquisition and P1→P2 delivery unverified.

## Proposed next step
Preserve 96 candidate. Propose R14 single 88-frame descending trial (10s×3+60s, stop at first nonpass, max nominal 90s). If pass consider 80; if fail consider between 88 and 96. Subsequent test not approved or executed.

## Evidence and limits
Execution commit [cf29e560](https://github.com/jjh212/SoundDevice/commit/cf29e560e1988409b212745c6f2c59ddd47ed775), run PCM_R13_96_20261210-053615, VS Developer Command Prompt 18.10.3. Driver file SHA-256 matches R12: E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C; loaded memory image not verified. [Results CSV transcription](R13_results.csv), [clock CSV transcription](R13_clock.csv), [console transcription](R13_console.txt), [driver hash](R13_driver_identity.csv), [22 raw artifact hashes transcribed](R13_file_hashes.csv). Original ETLs, CSVs, build/console, source/EXE/OBJ not received; original bytes/hashes not independently verified. Register originals after public-suitability review. R11/R12 originals also outstanding. Not independent approval.
