# Sound-Device upgrade STEP 02 — ASIO PCM at 705.6/768 kHz

English | [한국어](STEP02_ASIO_PCM_HIGH_RATES_DIRECTIVE_KO.md)

**December 18, 2026 KST · Authorized to start.** Use the [independent STEP 01 measurements](STEP01_ASIO_PCM_BASELINE_DIRECTIVE.md) on the currently registered DLL as the comparison baseline. The DLL identity of the prior Research captures remains unverified. Reuse the STEP 01 raw data and avoid repeating baseline trials under identical conditions. Include the receiver verdict and actual rate reporting fixes in this STEP's verification request.

## Objective and scope

Negotiate stereo PCM32LE at 705600 Hz and 768000 Hz over ASIO and preserve sample values and channel order. Extend `canSampleRate` and `setSampleRate` in `NativeDriver.cpp` and the allowed rate list in `CaptureCore.h` together. Reuse the existing buffer calculation and transport format. Round-half-up conversion from 32 frames at 48 kHz gives **470f at 705600 Hz** and **512f at 768000 Hz**. Keep `S=H` during normal delivery and verify buffer creation, queue capacity, and the last frame at normal stop. This change covers ASIO PCM and the necessary test tools.

The product change is limited to accepting the two rates through the existing ASIO negotiation path. Use the existing adaptive parameter selection, scheduling policies, and PCM transport. Reuse ASIO results from the same candidate and test conditions in the combined PCM verdict with the three Windows paths.

## Verification and submission

1. Record the requested and actual `getSampleRate` values, the minimum, preferred, and actual H, and the channel format at each new rate. Have the independent receiver verify and record the actual record rate and use that rate in any WAV header. Base the receiver's verdict on the first delivered record's actual position and sequence. Check start, stop, restart, and session boundaries.
2. At each new rate, compare at least **30 continuous seconds** of synthetic PCM after receiver connection against the producer reference. Require zero channel value mismatches, missing frames, and duplicates, `S=H`, and matching delivery and receive totals through normal stop. Align the comparison to the first received position and record frames before connection. Compare the candidate regression results at 44.1/48/352.8/384 kHz with the approved baseline and reuse valid evidence for the same candidate.
3. In the verification request, record the pinned source SHA, candidate DLL, independent receiver, and reference signal identifiers, raw data hashes and observation scope by rate, and recovery results if installation or registration was tested. Record source, build, and live test verdicts separately. Give the verifier the request title and pinned GitHub link.
