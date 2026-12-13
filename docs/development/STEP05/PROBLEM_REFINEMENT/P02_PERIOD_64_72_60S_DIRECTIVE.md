# P02 — Ultra 64f / Low-latency 72f: 60-second per-rate comparison plan and implementation directive
[한국어](P02_PERIOD_64_72_60S_DIRECTIVE_KO.md) | English

2026-12-13 KST. Follow-up experiment issued on direct designer approval.
Repository: jjh212/SoundDevice; branch: codex/step05-07-problem-refinement.
Intake HEAD: `76751be01a18f900be3ba554c8f58d7978b09390`.
[Constitution](../../../../AGENTS.md) · [Overall directive](../../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../../E02_DEVELOPMENT_SCHEDULE.md) · [Refinement plan](../STEP05_07_PROBLEM_REFINEMENT_PLAN.md) · [P02 directive](P02_DIRECTIVE.md) · [15-second results](P02_RESULT.md) · [80-combination metrics](P02_PERIOD_EXPLORE15_METRICS.csv).

## 1. Objective
Measure each of the 64f Ultra and 72f Low-latency candidates for 60 seconds at eight rates. Compare supply stability, clock, phase, jitter, acquisition/delivery latency and resource costs for stable lossless ultra-low-latency PCM acquisition. Establish persistence of the 15-second observations and evidence for candidate selection; not new algorithm refinement, formal P Series qualification or a mode specification change.

In the 15-second measurements both candidates achieved P01/P03 8/8. For 64f, the 20ppm/2ms/joint counts were 8/8, 4/8, 4/8; for 72f, 4/8, 7/8, 3/8. 64f had lower acquisition latency and 72f lower P99 jitter. Assess the 60-second results without pooling passes from the 15-second trials.

## 2. Roles
- Implementation: implementer. Reuse existing runner/tester, make only necessary test-scope changes, self-check, provide one field command, register actual results and failures/recoveries on GitHub and request verification.
- Execution: designer. Execute the provided command in the actual Windows test environment and deliver the evidence.
- Verification: designer and verifier jointly review actual results, candidate suitability and next direction. The verifier does not modify product code. The designer retains final mode specification authority.

## 3. Fixed identities and conditions
- Successful P01 baseline product SHA `1cc792f2c234e2e0985143571127f1b17b3d6677`. No C01/C02/C03. Reuse the existing valid signed package (SYS SHA256 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450). No product rebuild, re-signing or product code change. Preserve actual identity and required safety/recovery conditions.
- Prefer reuse of final 15-second runner revision `3a637b51fa703c08e4f0fda9f8b30be986c50b35`, exploration tester source `5039909e6c825c74fbffade5cf269afc9003c974`, existing EXE SHA256 C4E7E0B8BC20A2CB319F7575122460C79BBB0CFF165D1DE669416A89CF59C722. Check 60-second admission; only if unsupported, minimally extend duration/mapping admission in a separate exploration clone and self-check. Do not overwrite formal tester or 15-second original, or change measurement formulas, PCM comparison, boundaries or verdict semantics.
- PCM16 stereo integer, exclusive/event, 1ms declaration, NORMAL/Pro Audio/7 credits. No prescribed external load; record actual environment. No system/power/timer-resolution changes. Acquire synthetic PCM only.
- Preserve product scheduler, protection, clock recovery, ABI and P0/P1/P2 boundaries and actual paths. Record negotiated frames/rate/path. Supply period T=actual frames/rate, distinct from 1ms declaration.

## 4. Matrix
Round-half-up mapping from 48kHz reference frames. 60 seconds per combination, 16 combinations (16 minutes of signal measurement). One run per combination under the same product/tester/conditions; measure P01–P06 together.

| Hz | 64f candidate | 72f candidate |
|---:|---:|---:|
| 44100 | 59 | 66 |
| 48000 | 64 | 72 |
| 88200 | 118 | 132 |
| 96000 | 128 | 144 |
| 176400 | 235 | 265 |
| 192000 | 256 | 288 |
| 352800 | 470 | 529 |
| 384000 | 512 | 576 |

## 5. Evaluation and candidate selection
| Item | Criterion |
|---|---|
| P01 | PCM/format/order 100%; zero interruptions/B31/normal FAULT/timeout/late; normal termination/recovery |
| P02 | Common exploration targets abs ppm ≤20, phase P-P ≤2ms |
| P03 | Zero actual supply intervals >2T |
| P04 | Jitter P99/max against existing U ≤0.486/0.953ms and L ≤0.6/1.0ms separately |
| P05 | T01/T12/T02 P50/P99/max against existing role targets below; record actual T and T01−2T/T02−2T as reference |
| P06 | Actual CPU time/core-normalized utilization/working set/private bytes comparison; no new absolute limits |

| Latency (ms), P50/P99/max | Existing U target | Existing L target |
|---|---|---|
| T01 | 2.04/2.66/3.48 | 3.1/3.5/4.1 |
| T12 | 0.036/0.451/0.758 | 0.10/0.50/1.0 |
| T02 | 2.09/2.78/3.51 | 3.2/4.0/5.1 |

From the same 60-second evidence report all eight rates per candidate, joint P01–P03 counts, U/L P04/P05 and cumulative counts, worst values, failing rates and actual latency/resource costs. Compare with the earlier 15-second results while distinguishing durations. Prefer P01–P03 8/8, then lowest acquisition latency and role-specific performance/stability margin. Exclude candidates with T01 MAX >10ms from recommendation. Distinguish structural latency of the new period from implementation overhead; do not redefine existing role P05 targets. Record shortfalls as such; no final specification, long-term stability or formal P qualification claim. Other frames, additional repetitions, 180-second tests and resuming C03 are outside this instruction.

## 6. Execution and evidence preservation
Preserve per-combination immediate saving, atomic completion marker, resumption after interruption, failed attempts, automated self-recovery, original ZIP/Review ZIP and automatic splitting above 400MiB (7-Zip -t7z -mx=0 -v400m). Use a new persistent root separate from 15-second results (under D:/SoundDeviceLab recommended; do not modify existing data). Do not repeat valid completed 60-second combinations; only incomplete ones in new attempts. Record performance failures and continue; actual safety/PCM failure stops the affected test, then self-recover and continue safely. No separate approval gate after confirmed normal recovery; report inability to recover or unmet mandatory safety/function conditions. Reuse valid certificates and retain safety/recovery rules. Avoid the known File.Replace, storage-path and slot-whitelist issues from the 15-second run. Account for increased 60-second evidence volume when checking actual available storage, without unsupported new gates. Do not repeat measurements because of compression or transfer failure.

## 7. Submission and verification
Implementer registers runner/tester/package identities, changes/self-checks, all 16 actual results, all failures/interruptions/recoveries, comparison table, raw evidence/manifest/SHA256 and retrieval location linked from the existing bilingual P02 result report on GitHub. Provide one copyable command for designer execution. After actual measurement, send the verification request title and pinned commit link. Designer and verifier jointly verify results. This authorizes experiment implementation/execution, not a performance pass, product specification change, P02 completion or STEP08 entry.
