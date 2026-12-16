# Review request for A06-03 ASIO 48 kHz 32-frame field timing recovery

[한국어](STEP08_A06_03_ASIO_48K_PREFERRED_32_RECOVERY_REVIEW_REQUEST_KO.md)

**32-frame connection PASS · 30-second capture PASS · request to retain REVIEW_REQUIRED for supply stability.** In designated foobar2000 run `20261216-223318_b150f507`, the DLL reported a 32-frame minimum and preference at 48 kHz, the actual `createBuffers(32)` call succeeded, and one epoch contained 45,000 P2 records and 1,440,000 stereo 32-bit PCM frames at `H=S=32`. The capture ended with `COMPLETE_WINDOW`. Most observed timing excursions recovered. The record lacks the terminal scheduler debt measurement used in A04, and the audit found no clear instability that warrants starting a larger-H renegotiation test. [Independent field verdict](https://github.com/jjh212/SoundDevice/blob/f4f75f1f1750ed0427250c38418a7fe182766a06/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_INDEPENDENT_REVIEW_KO.md) · [Field runner](https://github.com/jjh212/SoundDevice/commit/7580feda8fd70be7cd72b21c87e63838822fcc30)

## Recomputed from the original capture

The analysis used the shared 10 MHz QPC and actual `T=32/48000`. The interval screen and phase offset screen both use 2T. Phase offset is elapsed QPC time since that boundary's first record minus nominal elapsed time for the same frame span. Recovery for each over-limit interval is the first subsequent record at or below the phase immediately before that interval. Recovery windows can overlap, so individual recovery durations were kept separate. [Analyzer, summary, and 440 boundary-event rows](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

| Metric | P1 | P2 |
| --- | ---: | ---: |
| Adjacent intervals | 44,999 | 44,999 |
| Intervals above 2T (1.3333 ms) | 203 | 237 |
| Maximum adjacent interval | 2.0310 ms | 2.0635 ms |
| Peak phase offset | +38.9614 ms | +38.9615 ms |
| Longest consecutive sampled phase run above 2T | 1,754.6731 ms | 1,754.6757 ms |
| Phase offset at last record | +0.9453 ms | +0.9646 ms |
| Return to pre-gap phase observed | 201/203 | 236/237 |
| Longest observed recovery | 1,073.8398 ms | 1,073.7713 ms |
| Observed effective frames per second | 47,998.4876 | 47,998.4567 |

Phase peaked about 25.763 seconds into the capture at both boundaries and fell by 38.0161 ms at P1 and 37.9969 ms at P2 by the final record. The two P1 intervals and one P2 interval with no observed return left only 1.1423–2.4982 ms of follow-up. Their end offsets relative to pre-gap phase were +1.2048/+0.4961 ms at P1 and +1.2296 ms at P2. Recovery beyond the window is unobserved. The same interval exceeded 2T at both boundaries 198 times, at P1 only five times, and at P2 only 39 times. In the P2-only intervals, the P2−P1 observation delay rose by 0.0007–0.3996 ms. The change identifies variation in the observed receive timing. Its cause remains unconfirmed. [Per-event audit](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

## Comparison with approved A04 recovery

The approved A04 48 kHz/32-frame adaptive test passed P01 with 109 P1 and 131 P2 intervals above 2T. It had complete exact synthetic PCM, normal termination, recovery to a reported 99.99984% supply rate, and measured terminal scheduler debt of zero. The later v1.1.0 rc.6 48 kHz case passed PCM and terminal checks but held timing recovery with measured terminal scheduler debt of +0.1629 ms. These precedents distinguish interval counts, capture completion, and evidence of cleared scheduler debt. Different hosts, builds, and observation windows limit comparison of the counts as a performance regression. [A04 independent approval](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · [A04 boundary metrics](https://github.com/jjh212/SoundDevice/blob/82ae9c3264082fd7357948de05d23b8fb6509a7d/docs/development/ASIO/A04_SH_ADAPTIVE30_RESULT_KO.md) · [rc.6 field measurements](https://github.com/jjh212/SoundDevice/blob/f7481d59d7f8b3c7143e3ba1068fa98d3c4a978e/docs/development/ASIO/A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_RESULT_KO.md) · [v1.1.0 closure verdict](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md)

The field record supports continuous 32-frame delivery and substantial timing recovery during capture. Separate original P1 PCM, internal terminal scheduler debt, and post-playback recovery after the final excursions remain unmeasured. `COMPLETE_WINDOW` establishes capture-window completion. **Please independently review retaining REVIEW_REQUIRED and leaving larger-H renegotiation unstarted.** The field trial and renegotiation were left unexecuted during this audit. [Original capture](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507) · [Derived audit](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

## Preservation and reproduction

All eight private Git files were fetched at the pinned commit and matched against the local original Git blobs. The analyzer checks those eight blob identities and records file lengths and SHA-256 digests. Two offline computations produced matching SHA-256 digests for each of the summary JSON and event CSV files. An authorized account can retrieve the files from private Git and run `Audit_A0603Preferred32Recovery.py <capture directory> <output directory>` with Python 3.12. [Private original capture](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507) · [Private analyzer and derived results](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)
