# Ultra/Low Latency FIX and four-mode definition (2026-12-11)
English | [한국어](MODE_FREEZE_AND_QUALITY_PLAN_KO.md)

Designer directive: freeze Ultra/Low Latency, determine and improve Media/High Quality. DSP ON/OFF below is designer-approved. DSP activation belongs to SoundEngine/SoundProcessor, while SoundDevice supplies bit-perfect PCM at the defined boundary in all modes. No new DSP/SRC/gain/physical output implementation. Preserve shared/exclusive accuracy boundaries. Final mode label High Quality.

| Mode / 모드 | Upsampling processing | EQ | Filter | Sound field | 48k frame reference |
|---|---|---|---|---|---|
| Ultra / 울트라 | OFF | OFF | OFF | OFF | 52 FIX |
| Low Latency / 저지연 | OFF | OFF | OFF | ON | 52 FIX |
| Media / 미디어 | OFF | ON | ON | ON | TBD |
| High Quality / 고음질 | ON | ON | ON | ON | TBD |

Frozen driver: 7b933bdb447f37055ef82d9d49b01ed0c0976ecb (R5.2), branch codex/fix-ultra-lowlatency-52-r52. SHA authoritative; do not advance frozen branch. Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70, INF 96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95, CAT BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43. R6.3 tester 517c6722aa15cd9c2731ca085bd98c90263e6b01 SHA256 35E525C96967A8636B6D7E326CF155637661C8FFEC776758AB1CDEDC8870976C, explicit NORMAL, worker0. 52 frames @48k PCM16 stereo = 1.083333ms nominal; guard 7500HNS, wake estimator cap4000HNS, EWMA1/8, T/8 debt repayment, 7 credits, Pro Audio/NORMAL, no artificial load.

R5.2 52 60s drift -.3846ms, phase4.9397ms, jitter P99/max .4839/1.2799ms, >2T2. R6.2 NORMAL 60s drift -.5546ms, phase4.0193ms, jitter .4859/.9529ms, >2T0, T02 P50/P99/max2.0832/2.7738/3.5080ms. R6.3 A1 10s T12 P50/P99/max .0058/.0384/.5323ms. R6.4 slow packets ReadyThread→switch-in mean376.73us (~86.9% of T12), empirical alignment, physical C-state cause unconfirmed. References R52_CLOCK_RESULT, R62_RECEIVER_RESULT, R63_LOAD52_RESULT, R64_TIMELINE_RESULT.

Research baseline freeze, not modification of original product f766e19df9a11219de8543c4594bd9d0513e76e5, integrated product approval or release. Do not force 52 frames at other formats. Multi-format/lifecycle/concurrent DSD512 and unmet existing integrated targets remain for verification; retain independent approval rules. Close descent/fine tuning; do not adopt HIGH or artificial load.

## Designer clarification — High Quality first, defer Media selection (2026-12-11)

Media has upsampling OFF; defer its capture frame selection until the High Quality results are available. Keep the approved Media DSP combination. Do not change the Ultra/Low Latency FIX.

High Quality objective: prioritize supply jitter, digital noise and clock accuracy/stability over latency. Bit-perfect and supply continuity are absolute requirements. Full PCM and metadata/sequence exactness at applicable P0/P1/P2 boundaries; zero modifications/missing/extra/duplicate/out-of-order frames or digital delivery defects. Digital residual must be zero for comparable identical PCM; pop-noise assessment is restricted to digital supply defects. Measure supply jitter P99/max, phase P-P, drift/ppm, effective rate, >2T gaps and long-term stability. Retain CPU/memory and T01/T12/T02 as secondary cost metrics. Do not equate delivery timing with physical DAC sample-clock jitter or analog sound-quality differences. Do not unilaterally relax existing integrated acceptance criteria or total latency ceilings; no new numerical High Quality acceptance values have been approved.

## High Quality candidate screen (implementer proposal, unconfirmed)
| Candidate | frames@48k | Nominal period | Evidence |
|---|---:|---:|---|
| FIX comparator | 52 | 1.083333ms | Existing R5.2/R6.x measurements |
| A | 72 | 1.5ms | R3 72 60s drift .0618ms, phase1.3521ms, jitter .5619/.9807ms, >2T0 |
| B | 144 | 3ms | Early E02 180s P1 8640000/8640000 exact, T01 P50/P99/max5.9408/6.4603/7.0633ms; not current P1/P2 evidence |
| C | 384 | 8ms | Upper end of prior handover screening range, unmeasured |

References [R3](R3_DESCENT_RESULT.md), [cumulative metrics](evidence/FRAME_AXIS_60S.csv), [3ms experiment](../../../experiments/E01_E02/20261210/3ms_results.csv), [handover](HANDOVER_20261211.md). Proposed same R5.2 basis/48k PCM16 stereo exclusive/event/NORMAL/7 credits/worker0, screen 72/144/384 for 10s each; only promising candidates for 60s and necessary sustained/actual-load verification. Reuse existing 52 evidence, add only if needed for comparable conditions. Stop at first mandatory gate failure; verify exact negotiation, full PCM/metadata/sequence/terminal/ETW/clock. Tester explicit-frame allowlist and driver synthetic slot observation exclude 144/384; review minimal diagnostic linkage on a separate research branch first; missing diagnostics are not PASS. Keep existing 16KiB payload/8-credit contract. Consider expansion above 384 only if measured quality improvements persist and actual contract/format bounds permit; stop expansion if quality does not improve. If quality is equivalent, prefer lower resource and latency costs. Ten seconds is screening, not approval. Select Media frames after High Quality results. No new runner/build/field measurement performed.
