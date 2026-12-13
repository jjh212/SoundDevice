# P01 — Integrated 30-second period selection experiment and implementation directive: 52/56/60/64/68f
[한국어](P01_PERIOD_SELECTION_30S_DIRECTIVE_KO.md)

2026-12-13 KST. Issued on direct designer decision. Repository jjh212/SoundDevice; branch codex/step05-07-problem-refinement; intake HEAD `2680a6383382b398b6c7708d5bd62431e4a356f0`.

## 1. Objective
Use the successful P01 baseline to qualify candidates with 100% lossless PCM and uninterrupted supply, then select the best supply stability for sound preservation and overall performance. Ultra and Low-latency may share one period. **P01 alone determines qualification; measure all P01–P06 for every combination.** P02–P06 numerical shortfalls are not disqualifying; use them for selection and diagnosis. No separate sequential P optimization/pass gates in this experiment. This authorizes candidate selection testing, not final frame specification or changes to other STEP functional contracts.

## 2. Roles
Implementation — implementer. Execution — designer. Verification — designer and verifier jointly. Implementer self-checks, provides one execution command, registers actual results on GitHub and requests verification. Verifier does not modify product source.

## 3. Identity and conditions
- Successful P01 product baseline `1cc792f2c234e2e0985143571127f1b17b3d6677`; no C01/C02/C03. Reuse valid identical product package and certificate. No product source, scheduler, protection, clock recovery or ABI changes, driver rebuild or re-signing.
- **Original P01 regular first-turn tester source** `637af9e72fbe23c1374cc9c8f3d969055d920351`, product/e02/tools/PcmPSeriesTest.cpp, blob a8923a17a68449ced2aad3f538230d22200de9da, original EXE SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Original configure admits 30-second mapped 52/72/480/4800 only. In a separate clone, minimally add admission for these five reference frames for 30-second PCM16 stereo/load0. Preserve original source/EXE and admissions. No change to measurement, PCM comparison or verdict logic after configure. Record minimal diff and new EXE identity.
- PCM16 stereo integer, exclusive/event, 1ms declaration, NORMAL/Pro Audio/7 credits, internal load0. No prescribed external load; record actual environment. No system/power/timer-resolution changes. Record P0/P1/P2 boundaries, actual negotiated format/frames and algorithm path.
- Refer to [original P01 result](P01_RESULT.md) and [original runner](Run_P01_Turn01.ps1). Do not pool verdicts with earlier 15/60-second experiments.

## 4. Matrix
Round-half-up mapping from 48kHz: frames=floor((ref*rate+24000)/48000). Each combination 30 seconds; eight rates per candidate, four minutes; five candidates, 40 combinations, 20 minutes of signal measurement. One turn under identical conditions.
| Hz | 52f | 56f | 60f | 64f | 68f |
|---:|---:|---:|---:|---:|---:|
|44100|48|51|55|59|62|
|48000|52|56|60|64|68|
|88200|96|103|110|118|125|
|96000|104|112|120|128|136|
|176400|191|206|221|235|250|
|192000|208|224|240|256|272|
|352800|382|412|441|470|500|
|384000|416|448|480|512|544|

## 5. Qualification and measurement
| Item | Measurement/verdict |
|---|---|
| P01 | Sole functional gate. PCM/format/order 100%; zero alteration/loss/insertion/duplication/reordering/normal FAULT/timeout/late/interruption/B11/B13/B31/trace loss/malformed; normal termination. 8/8 per candidate required. |
| P02 | Effective supply rate, signed/absolute ppm, drift, phase P-P and recovery observations |
| P03 | Actual T=frames/rate, supply intervals, >2T count/excess/max interval, recovery and accumulated impact |
| P04 | Original supply jitter metrics including P99/MAX |
| P05 | T01/T12/T02 P50/P99/MAX |
| P06 | Original resource metrics including CPU time, core-normalized utilization, peak working set/private bytes |

Judge P01 independently using PCM, error and termination evidence as in the original regular turn. Proven clock-only composite exit failure (e.g. >2T) is not a P01 failure. Unexplained exit or missing required evidence is not PASS. P02–P06 numerical shortfalls alone do not stop or disqualify a trial. Preserve mandatory safety and recovery conditions.

## 6. Selection
Compare all P02–P06 measurements among P01 8/8 candidates. Evaluate clock, phase, supply intervals and jitter jointly for downstream buffering risk and supply stability; compare acquisition/delivery latency and resource efficiency among candidates with good stability. Record differences from existing targets as references, not gates. No arbitrary weights or new numerical targets. Supply jitter of identical PCM is not DAC sampling jitter or a direct sound quality difference. This test alone does not prove actual downstream playback sound quality or long-term uninterrupted operation. Final selection belongs to designer and verifier jointly.

## 7. Execution, evidence and submission
Reuse original P01 execution flow and proven saving/resumption/recovery/splitting from recent runner. New result root, immediate per-case saving, valid completion markers, resume incomplete cases, preserve all failed attempts. No repeat of valid completed cases. Actual functional/safety failure stops affected case; record and safely self-recover before continuing; report if recovery impossible. No intermediate approval, one-time lock or new certificate. Preserve raw ZIP, Review ZIP, manifest/SHA256 and automatic splitting above 400MiB. No repeat measurements due to compression/transfer failure.
Implementer submits bilingual GitHub report with identities/minimal diff/self-check, P01 verdict and all P01–P06 actual metrics for 40 combinations, eight-rate per-candidate comparison, failures/recovery, evidence location and hashes. Provide one execution command to designer and verification request title/pinned commit link after measurement. This authorizes implementation/execution, not a measured pass or final frame selection.
