# STEP05/06/07 — All-mode 68f FIX and final 180-second continuous supply test
[한국어](P01_FINAL_68F_180S_DIRECTIVE_KO.md)

2026-12-13 KST. Direct designer decision and execution instruction. Repository jjh212/SoundDevice, branch codex/step05-07-problem-refinement, intake HEAD `f300d8b8f0ff27bd2cab9d04e0f4c8b6f80da386`.

## 1. Design decision
All four modes (Ultra, Low-latency, Media, High-quality) FIX 68f at 48kHz (1.416667ms), preserving time-based rounded mappings and 1ms declaration contract. Downstream Sound Processor owns mode-specific DSP and buffering. FIX successful P01 product algorithm `1cc792f2c234e2e0985143571127f1b17b3d6677`; no C01/C02/C03. End separate sequential P02–P06 refinement; P01 sole functional gate; measure all six P items. Designer adopts 68f based on [30-second independent review](P01_PERIOD_SELECTION_30S_RESULT.md): P01 8/8, zero >2T and best combined supply stability. This decision supersedes conflicting former 52/72/480/4800 mode periods and separate P gates; preserve other STEP mandatory functional contracts and historical evidence. Design adoption is distinct from final measured pass.

## 2. Objective
Verify 100% lossless and uninterrupted PCM supply for each of eight rates for 180 continuous seconds. No concatenation of interrupted/partial/restarted segments as normal completion. One turn, eight cases, 24 minutes signal time; no repetition per mode.

## 3. Identity and conditions
Reuse identical valid P01 package/certificate, SYS SHA256 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450. No product source/scheduler/protection/clock recovery/ABI changes, driver rebuild or re-signing for this test.
Previous 30s tester `66cda367e8d3f67fa57ce90ba0306ece7a6c4c12`, product/e02/tools/PcmPeriodSelect30Test.cpp, blob b4be65cde3f8f0e602864361b7b3a35709c37298, EXE SHA256 617B88397E8F3785138EF21E2F4FCB90C3512843DBFF12ED300FC7541D7B3BF0. Configure admits new candidates for 30s only. In separate clone add only 68f mapped 180s PCM16 stereo/load0 admission; preserve original source/EXE, existing admissions and post-configure measurement/PCM comparison/verdict logic. Record minimal diff and new EXE identity.
Same PCM16 stereo integer, exclusive/event, NORMAL/Pro Audio/7 credits, internal load0. No additional external load prescribed; record actual environment. No arbitrary power/system/timer-resolution changes. Record negotiated format/frames and algorithm path. Downstream HQ DSP integration load outside scope.

## 4. Matrix
| Hz | Frames | Seconds |
|---:|---:|---:|
|44100|62|180|
|48000|68|180|
|88200|125|180|
|96000|136|180|
|176400|250|180|
|192000|272|180|
|352800|500|180|
|384000|544|180|
| Total | 8 cases | 1440 |

## 5. Qualification and measurements
P01 sole gate as in regular test: PCM/format/order 100%, zero alteration/loss/insertion/duplication/reordering/interruption/FAULT/timeout/late/B11/B13/B31/trace loss/malformed; normal termination and full continuous 180s. All eight must pass. Proven clock-only composite exit failure is not P01 failure; unexplained error or missing required evidence is not PASS.
P02 effective supply rate, signed/abs ppm, drift, phase P-P and recovery; P03 intervals, >2T counts/excess/max and recovery; P04 jitter P99/MAX; P05 T01/T12/T02 P50/P99/MAX; P06 CPU time, one-core-normalized utilization, peak working set/private bytes. Measure all using existing logic. Numerical P02–P06 shortfalls alone neither disqualify nor stop test. Compare with 30s results. No inference of indefinite reliability, full format-matrix or downstream DSP validation.

## 6. Execution and submission
Reuse saving/resumption/recovery/splitting from [previous runner](Run_P01_PeriodSelect30.ps1). Separate root, immediate per-case saving, preserve all failed attempts, no rerun of valid completed cases. Record affected functional/safety failure and safely self-recover before continuing; report if impossible. No erasure of P01 failure by retry. No intermediate approvals, one-time lock or new certificate. Retain raw ZIP, Review ZIP, SHA256/manifest and automatic 400MiB splitting; no remeasurement due to transfer failure.
Implementer provides one execution command; designer executes; designer/verifier jointly verify. Register bilingual GitHub report of all eight P01–P06 measurements, identities, failure/recovery evidence, and pinned link. After final measured verdict, organize consistent propagation of fixed 68f to relevant product settings/docs. This directive confirms design and authorizes testing, not source modification or a final measured pass.
