# Sound-Device upgrade STEP 02 — ASIO PCM at 705.6/768 kHz

English | [한국어](STEP02_ASIO_PCM_HIGH_RATES_DIRECTIVE_KO.md)

**December 18, 2026 KST · Authorized to start.** Use the [independent STEP 01 measurements](STEP01_ASIO_PCM_BASELINE_DIRECTIVE.md) on the currently registered DLL as the comparison baseline. The DLL identity of the prior Research captures remains unverified. Reuse the STEP 01 raw data and avoid repeating baseline trials under identical conditions. Include the receiver verdict and actual rate reporting fixes in this STEP's verification request.

## Objective and scope

Negotiate stereo PCM32LE at 705600 Hz and 768000 Hz over ASIO and preserve sample values and channel order. Extend `canSampleRate` and `setSampleRate` in `NativeDriver.cpp` and the allowed rate list in `CaptureCore.h` together. Reuse the existing buffer calculation and transport format. Round-half-up conversion from 32 frames at 48 kHz gives **470f at 705600 Hz** and **512f at 768000 Hz**. Keep `S=H` during normal delivery and verify buffer creation, queue capacity, and the last frame at normal stop. This change covers ASIO PCM and the necessary test tools.

The product change is limited to accepting the two rates through the existing ASIO negotiation path. Use the existing adaptive parameter selection, scheduling policies, and PCM transport. Reuse ASIO results from the same candidate and test conditions in the combined PCM verdict with the three Windows paths.

## Verification and submission

**Designer-approved scope: four additional live trials.** Match the candidate DLL SHA-256 to the execution record for the existing 32f-family trials. Use that same candidate for the 64f and 128f families. Record any gap in candidate identity in the verification request. Keep the existing product binary and reuse the 32f trials.

| Rate | 32f family · reuse | 64f family · new trial | 128f family · new trial |
| ---: | ---: | ---: | ---: |
| 705600 Hz | 470f | 941f | 1882f |
| 768000 Hz | 512f | 1024f | 2048f |

Capture at least **30 continuous seconds** of synthetic PCM after the independent receiver connects in each new trial, and assess the four items below separately. Reference the existing 32f results and regression evidence in the verification request.

1. **Negotiation.** Record requested and queried rates, minimum, preferred, requested, and actual H, stereo PCM32LE channel format, and buffer creation and start return values. Compare the rate in received records with the host negotiation. If WAV output is produced, write the actual rate to its header.
2. **S=H and data integrity.** Align to the first delivered record's position and sequence. Compare the actual H and S for every normal block. Verify zero channel value mismatches, missing frames, and duplicates and equal delivery and receive totals through normal stop. Record frames before connection and the terminal result.
3. **Adaptive operation.** These new combinations use the existing baseline adaptive path. Use existing instrumentation to check the selected path, timer observations and first-arm counts, applied lead, and its cap. Preserve existing selection conditions for targeted rate policies. Mark operation unverified if observations are insufficient.
4. **Measurement verdict.** Record a P01 lossless and continuous delivery verdict and P02–P06 measurements for clock and phase, supply intervals, jitter, latency, and CPU and memory per combination. Apply existing acceptance criteria and record unmeasured or undetermined items as such where the evidence is missing.

In the verification request, record the pinned source SHA, identifiers of the actual candidate DLL, receiver, and reference signal, the raw evidence hashes and four verdicts per combination, and recovery results where applicable. Record source, build, and run status separately. Give the verifier the request title and pinned GitHub link.
