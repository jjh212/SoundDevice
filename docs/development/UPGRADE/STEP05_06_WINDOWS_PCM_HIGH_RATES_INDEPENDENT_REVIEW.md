# Sound-Device upgrade STEP 05 and 06 — Independent Windows PCM verification

English | [한국어](STEP05_06_WINDOWS_PCM_HIGH_RATES_INDEPENDENT_REVIEW_KO.md)

December 18, 2026 KST. **STEP 05 exclusive: 2/2 PASS. STEP 06 shared capability assessment complete.** Both shared routes missed exact 705.6/768 kHz negotiation. Actual 44.1 kHz PCM delivery passed in all four trials. [Pinned review request and evidence manifest](https://github.com/jjh212/SoundDevice/blob/6a63ff65dfb76aff0ceb52bf90e0ba54ae636bfb/docs/development/UPGRADE/STEP05_06_WINDOWS_PCM_HIGH_RATES_REVIEW_REQUEST_KO.md)

| Route | Requested rate | Actual received format | H=S | Received frames and duration | Requested rate / actual delivery |
| --- | ---: | --- | ---: | --- | --- |
| WASAPI exclusive | 705600 Hz | 705600 Hz stereo PCM32LE | 1000 | 22,584,000 · 32.005477 s | PASS / PASS |
| WASAPI exclusive | 768000 Hz | 768000 Hz stereo PCM32LE | 1088 | 24,581,184 · 32.005251 s | PASS / PASS |
| App-selected shared | 705600 Hz | 44100 Hz stereo PCM16LE | 441 | 1,413,405 · 32.040320 s | Not met / PASS |
| App-selected shared | 768000 Hz | 44100 Hz stereo PCM16LE | 441 | 1,413,846 · 32.049355 s | Not met / PASS |
| Windows-default shared | 705600 Hz | 44100 Hz stereo PCM16LE | 441 | 1,413,846 · 32.049709 s | Not met / PASS |
| Windows-default shared | 768000 Hz | 44100 Hz stereo PCM16LE | 441 | 1,413,846 · 32.049576 s | Not met / PASS |

**384 kHz, 32-bit PCM is the highest demonstrated shared format in the tested set.** The earlier SH01 RC2 and SH02 R2 raw evidence shows successful shared initialization, 384000 Hz stereo device PCM with `H=S=256`, a complete 30-second window, and exact P1/P2 transfer. The SH02 R2 capture format was 32-bit float. The latest candidate showed 384000 Hz at the top of its default-format list and returned `S_FALSE` for both higher exact shared requests. Its live shared runs exercised 44100 Hz, so the 384 kHz result is carried forward from the earlier evidence. The result is specific to the tested setup.

All 75 raw evidence hashes and the candidate package and test-tool hashes match the pinned manifest. An independent offline check matched every P1 ETL and P2 record header and payload for all six trials, verified sequence, `S=H`, terminal counts, and more than 32 seconds of received data. Shared byte comparison starts after the mixer. The Windows mix was 44.1 kHz float32 and the observed device PCM was 44.1 kHz integer PCM16. The complete exclusive synthetic reference and first accepted zero block matched the received data. The final zero block of 1000 or 1088 frames was stopped before P1 accepted it.

**Source, build, and test package.** The pinned kernel diff adds the two rates at the two existing checks. The Release x64 build log and live package hashes match the submitted evidence. The local Authenticode test-catalog check verified the SYS and INF. The production Microsoft-root policy check rejected the test signature. Full existing-rate live regression on this candidate and cross-path ASIO operation remain untested. [Pinned kernel source](https://github.com/jjh212/SoundDevice/commit/7a451dde2989c084335dbb5d4ec3ff544bbb6abc)

**Recovery PASS.** The published INF `oem133.inf`, SYS/INF/CAT hashes, the three default output roles, and the saved formats match before and after. The Sound-Device endpoint ID was regenerated and its format was restored. The 44.1 kHz recovery smoke log reports an exact 132,300-frame synthetic reference. The final idle state was verified. No installation or live trial was repeated in this review.

**Next work authorized.** Carry forward these PCM results and begin [STEP 03 common ASIO Native DSD transport](STEP03_ASIO_NATIVE_DSD_DIRECTIVE.md).
