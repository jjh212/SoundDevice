# Sound-Device upgrade STEP 01 — ASIO PCM baseline verdict

English | [한국어](STEP01_ASIO_PCM_BASELINE_DIRECTIVE_KO.md)

December 18, 2026 KST. This review examined existing reports and capture data. No new live trials were run.

| Prior record | Verified conditions |
| --- | --- |
| DSDPCM Research HQPlayer and OXP comparison | Both apps used 44.1 kHz stereo PCM32 input and were captured via ASIO at 352.8 kHz stereo PCM32. H=S=235. The records show more than 30 seconds of received data and normal termination. The comparison does not record the loaded DLL hash or include a 384 kHz ASIO capture. |
| ASIO v1.1.0 closure | The 352.8 kHz/235-frame case passed P01 on rc.1 and the 384 kHz/256-frame case passed on rc.4. Both DLL hashes differ from the current registration. |

[Pinned ASIO v1.1.0 closure](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE.md)

## Independent results on the current registered DLL

Previously retained independent trials used synthetic PCM. The current registered DLL hash matches the DLL verified in those trials. The comparison below covers the interval from receiver connection through the final producer frame.

| Negotiated ASIO rate | H=S | Received frames | Capture length | Mismatches / missing / duplicates |
| ---: | ---: | ---: | ---: | ---: |
| 352800 Hz | 235 | 12,337,500 | 34.970 s | 0 / 0 / 0 |
| 384000 Hz | 256 | 13,427,456 | 34.967 s | 0 / 0 / 0 |

Both streams stopped normally. The results use an offline comparison of existing producer and receiver data aligned by position. The legacy receiver flagged failure because it expects the first frame at position zero and did not separately persist the actual rate of each received record.

**The designer authorized STEP 02 to start using the independent results on the current registered DLL as its baseline.** The prior player captures and historical ASIO passes alone do not establish a matching 352.8/384 kHz baseline pair on the current DLL. The STEP 02 verification request will address the receiver's own verdict and actual receive rate reporting. [STEP 02 directive](STEP02_ASIO_PCM_HIGH_RATES_DIRECTIVE.md)
