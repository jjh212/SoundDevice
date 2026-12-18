# Verification request — Sound-Device upgrade STEP 02 ASIO PCM 64f and 128f field trials

English | [한국어](STEP02_ASIO_PCM_HIGH_RATES_REVIEW_REQUEST_KO.md)

December 18, 2026 KST · Implementer self-check. [Updated directive](STEP02_ASIO_PCM_HIGH_RATES_DIRECTIVE.md)

## Candidate and test scope

- **Source PASS.** Restricted [candidate source commit](https://github.com/jjh212/SoundDevice-Evidence/commit/f6b1ad7337f6dfe1745ce7c6400b6b902ea4f4ce) `f6b1ad7337f6dfe1745ce7c6400b6b902ea4f4ce`. Relative to `e1b762d519d80899764cbf3a61e9560b0f25cef4`, product changes add the two rates to ASIO negotiation and the acquisition allowlist. The existing adaptive scheduler and PCM transport are reused. The tools open the passed candidate DLL directly, log the first received record's actual position, sequence, and rate, and compare with the corresponding P1 interval.
- **Build PASS.** MSVC 19.51.36260, Windows SDK 10.0.28000.0, ASIO SDK 2.3.5, x64 Release, `SoundDeviceA0603LateCapture=ON`, `SoundDeviceA0603Preferred32=ON`, `SoundDeviceA0603StopEvidence=ON`. `RateAdaptiveContractTest` matched 214,272 frames in 60 synthetic cases. `DirectSupplyTest` passed 60 supported and 20 below-minimum combinations, 5,415,620 valid frames, and fault and recovery checks. `A0603Preferred32Test` verified that 48 kHz accepts 32f and 128f, rejects 31f, and that 96 kHz still prefers 128f.
- **DLL identity confirmed.** The command record immediately before the prior 32f trials logged SHA-256 `6498C33FA00DE631CFC0A0615920A1EDDFF48B21920C5D284108990CF6631879` for the DLL at the same path. The successful 32f run passed that path for direct loading. The hash matched before and after all four additional trials. The same host and receiver were used. The [evidence manifest](STEP02_ASIO_PCM_HIGH_RATES_EVIDENCE.json) records artifact hashes and the stimulus identifier.
- **Field PASS 4/4.** The existing test device was exercised by loading the candidate DLL directly. No registration or installation operation was performed. Within each pair, the same driver object restarted after normal stop and buffer disposal. Both pairs observed receiver epoch 1→2, and the test processes exited. The first ordinary-context 705600/470 attempt negotiated and created buffers, then Start returned `ASE_HWMalfunction (-999)`. Both 32f cases succeeded when retried in a context with test-device access. The failed run is retained.

## Four combination results

Every row matched the requested, queried, and received rate. Stereo PCM32LE, 4096f maximum, 1f granularity, and return code 0 for buffer creation, start, normal stop, and disposal were verified. All received records had `S=H`. Each channel had zero mismatches, with zero missing and duplicate frames. The entire received byte stream matched the producer through its final frame, and final scheduling debt was zero. Receive duration is the elapsed receiver QPC time from the first record to the last.

| Requested, queried, received Hz | Min and preferred f | Requested and actual H=S | Epoch · first seq | Before connection f | Received f | Produced f | Receive seconds | Negotiation / PCM and stop / adaptive / P01 |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 705600 | 470 | 941 | 1 · 28 | 26,348 | 24,674,902 | 24,701,250 | 34.968527 | PASS / PASS / PASS / PASS |
| 768000 | 512 | 1024 | 2 · 30 | 30,720 | 26,857,472 | 26,888,192 | 34.969380 | PASS / PASS / PASS / PASS |
| 705600 | 470 | 1882 | 1 · 20 | 37,640 | 24,663,610 | 24,701,250 | 34.951053 | PASS / PASS / PASS / PASS |
| 768000 | 512 | 2048 | 2 · 17 | 34,816 | 26,855,424 | 26,890,240 | 34.964900 | PASS / PASS / PASS / PASS |

All four combinations showed baseline adaptive T/8 behavior, inactive special recovery targets, and applied lead within the cap. QPC frequency was 10 MHz.

| Hz / H | First arms | Timer observations | Compensated arms | Peak lead µs | Cap µs |
| --- | ---: | ---: | ---: | ---: | ---: |
| 705600 / 941 | 26,249 | 26,248 | 26,241 | 490.7 | 500 |
| 768000 / 1024 | 26,257 | 26,256 | 26,251 | 493.3 | 500 |
| 705600 / 1882 | 13,124 | 13,124 | 10,580 | 463.5 | 500 |
| 768000 / 2048 | 13,129 | 13,128 | 10,439 | 454.4 | 500 |

### P02–P06 measurements

Pairs are P1/P2 or producer/receiver. Clock rates are fitted from QPC over the corresponding receive interval. Phase is end error relative to the first observation. The gap threshold is `2T`, where `T=H/Fs`. Jitter is P99 absolute error of adjacent record intervals. P05 measures the P1-to-P2 boundary. CPU is normalized across 20 logical processors and memory is maximum sampled working set. Existing criteria use P02–P06 for comparison without separate numeric gates. Resource measurements include test-tool preallocation. [Prior acceptance criteria](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE.md)

| Hz / H | P02 fitted Hz · end phase ms | P03 gaps >2T | P04 P99 µs | P05 P50/P99 ms | P06 CPU % · working set MiB |
| --- | --- | ---: | ---: | ---: | --- |
| 705600 / 941 | 705600.208/705600.216 · −0.232/−0.238 | 0/0 | 665.9/705.6 | 0.0186/0.1177 | 0.362/0.027 · 256.4/251.0 |
| 768000 / 1024 | 767999.830/767999.547 · 0.005/0.046 | 3/2 | 669.6/702.5 | 0.0159/0.1103 | 0.382/0.031 · 277.9/272.5 |
| 705600 / 1882 | 705599.547/705599.837 · −0.373/−0.376 | 0/0 | 596.8/610.0 | 0.0178/0.1264 | 0.181/0.033 · 254.8/249.9 |
| 768000 / 2048 | 768000.257/768000.415 · −0.428/−0.433 | 0/0 | 608.8/625.0 | 0.0176/0.1224 | 0.161/0.022 · 276.4/271.4 |

## Reused evidence and reproduction

Reanalysis of the same candidate's existing 32f runs confirmed 24,672,180f at 705600/470 and 26,860,544f at 768000/512, both with normal termination and P01 PASS. Regression evidence for the candidate covers synthetic 44.1/48/352.8/384 kHz cases and the 48 kHz DLL negotiation probe. The field references are STEP 01 at 352.8/384 kHz and v1.1.0 at 44.1/48 kHz, measured on separate DLLs. No new full-path field regression at those four legacy rates was run with this candidate. [STEP 01 baseline](STEP01_ASIO_PCM_BASELINE_DIRECTIVE.md) · [v1.1.0 field evidence](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE.md)

Run each command from an empty working directory in a Windows test environment with access to the test device. Create each second-run directory first and pass absolute paths.

```text
MeasureHost.exe <candidate.dll> <MeasureConsumer.exe> 705600 941 35 768000 1024 <second-run-directory>
MeasureHost.exe <candidate.dll> <MeasureConsumer.exe> 705600 1882 35 768000 2048 <second-run-directory>
python analyze_step02.py <additional-run-root>
```

The shared workspace `tmp/Upgrade-STEP02/` retains P0/P1/P2, terminal, scheduler, and resource evidence for each combination in `Additional-20261218-144234`. `Run-20261218-142654` holds the reused 32f success cases and `Run-20261218-142613` holds the first failed attempt. The workspace copy of `analyze_step02.py` rechecks records, channels, contiguous positions, the final frame, and all PCM. Review the restricted originals in the shared workspace. The public manifest records per-file SHA-256, measurement distributions, and the tested artifact identifiers. [Evidence manifest](STEP02_ASIO_PCM_HIGH_RATES_EVIDENCE.json)

**Independent verification request.** Review the source, build, and field results for the four new combinations, including their P01 and baseline adaptive verdicts. Record the P02–P06 comparisons and the scope of legacy-rate field regression in the verification decision.
