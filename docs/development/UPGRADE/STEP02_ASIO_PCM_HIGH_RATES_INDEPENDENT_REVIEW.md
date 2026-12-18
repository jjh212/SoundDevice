# Sound-Device upgrade STEP 02 — Independent ASIO PCM verification

English | [한국어](STEP02_ASIO_PCM_HIGH_RATES_INDEPENDENT_REVIEW_KO.md)

December 18, 2026 KST · **STEP 02 PASS.** Candidate DLL SHA-256 `6498C33FA00DE631CFC0A0615920A1EDDFF48B21920C5D284108990CF6631879`. This verdict covers ASIO stereo PCM32LE synthetic input, two reused 32f-family trials, and four added 64f/128f-family trials. [Pinned implementation review request and evidence manifest](https://github.com/jjh212/SoundDevice/blob/43e8a4b8f08d0e391f8b54f81f94db14384f40e1/docs/development/UPGRADE/STEP02_ASIO_PCM_HIGH_RATES_REVIEW_REQUEST.md)

## Source and build

- **Source PASS.** The pinned product changes add 705600/768000 Hz to the negotiation ceiling and allowed rate list. They reuse the existing scheduling, adaptive policy, and PCM transport. The test host instantiates the driver from the specified module's class factory. The tools verify the receiver's actual starting position and record rate.
- **Build PASS.** An independent Release x64 build of the pinned source succeeded with the same platform and flags. The 60 synthetic contract cases with 214,272 frames, the 60 normal and 20 below-minimum transport cases with 5,415,620 frames, and the preferred-buffer checks at 48/96 kHz passed. The independently rebuilt DLL has a different hash from the live candidate. This verdict uses live data from the submitted DLL whose hash matches the manifest and the before/after records.

## Live evidence and verdict

The independent analysis matched raw file hashes to the pinned manifest, regenerated the synthetic reference, and verified every stereo PCM byte in the received interval, H/S, positions and sequences, actual record rate, restart epochs, and terminal counts. All combinations had zero mismatches, missing frames, and duplicate frames after receiver connection and received through the final producer frame. All four added combinations passed negotiation, `S=H`, baseline adaptive operation, and P01. Duration is QPC elapsed time between the first and last received records.

| Rate / H=S | Received frames | Received seconds | Timer observations | Peak lead / cap µs | `>2T` P1/P2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 705600 Hz / 941f | 24,674,902 | 34.968527 | 26,248 | 490.7 / 500 | 0 / 0 |
| 768000 Hz / 1024f | 26,857,472 | 34.969380 | 26,256 | 493.3 / 500 | 3 / 2 |
| 705600 Hz / 1882f | 24,663,610 | 34.951053 | 13,124 | 463.5 / 500 | 0 / 0 |
| 768000 Hz / 2048f | 26,855,424 | 34.964900 | 13,128 | 454.4 / 500 | 0 / 0 |

The reused 32f-family data from the same candidate also matched exactly through normal termination. 705600 Hz/470f received 24,672,180 frames and 768000 Hz/512f received 26,860,544 frames. Their `>2T` counts were 151/189 and 297/314 at P1/P2, respectively. The four added trials used the baseline adaptive cap, kept targeted recovery inactive, and ended with zero scheduling debt. All `>2T` observations remain as comparison metrics.

P02–P06 were recalculated from raw data and matched the submission. P1-to-P2 latency P99 ranged from 0.1103 to 0.1264 ms across the four added trials. P05 verification covers P1 to P2. CPU and memory figures include test instrumentation. Existing product criteria treat P02–P06 as comparison metrics. Regression coverage for 44.1/48/352.8/384 kHz consists of the candidate's synthetic tests, plus DLL negotiation checks at 48/96 kHz. Full-path live regression at the prior rates on this candidate remains unrun. No 32f or additional live trials were repeated for this review. SHA-256 of the independent analysis JSON: `8B51D9F12B444FB5549DD80DB7457B7A743576B9FFA4FD2A305DAB11BA175DE2`.

**Next work authorized.** Pin the ASIO result for the combined PCM verification and proceed with [Windows high-rate PCM STEP 05 and 06](STEP05_06_WINDOWS_PCM_HIGH_RATES_DIRECTIVE.md).
