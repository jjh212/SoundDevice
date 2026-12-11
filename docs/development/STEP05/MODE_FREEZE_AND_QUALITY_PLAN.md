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

## Media/High Quality candidate screen (implementer proposal, unconfirmed)
| Purpose | frames@48k | Nominal period | Evidence |
|---|---:|---:|---|
| Media baseline candidate | 72 | 1.5ms | R3 72 60s drift .0618ms, phase1.3521ms, jitter .5619/.9807ms, >2T0 |
| High Quality A | 144 | 3ms | Early E02 180s P1 8640000/8640000 exact, T01 P50/P99/max5.9408/6.4603/7.0633ms; not current P1/P2 evidence |
| High Quality B | 384 | 8ms | Upper end of prior handover screening range, unmeasured |

References [R3](R3_DESCENT_RESULT.md), [cumulative metrics](evidence/FRAME_AXIS_60S.csv), [3ms experiment](../../../experiments/E01_E02/20261210/3ms_results.csv), [handover](HANDOVER_20261211.md). Distinguish higher-level DSDPCM 2026-12-09 Media total latency <100ms and Music <1000ms from SoundDevice nominal period/measured T02. DSP activation alone does not require larger capture frames. Compare with 52 baseline; do not adopt larger frames without improvement evidence. First screen 72/144/384 for 10s each using same R5.2 driver/48k PCM16 stereo exclusive/event/NORMAL/7 credits/worker0, then only promising candidates for 60s. Reuse 52 evidence; include it if equivalent comparison requires. Stop on first mandatory gate failure; verify exact negotiation, full PCM/metadata/sequence/terminal/ETW/clock. Existing tester explicit frame allowlist and driver synthetic slot observation do not include 144/384: review evidence gate linkage before execution; do not convert missing diagnostics to PASS. Do not modify frozen branch; review minimal necessary changes on separate research branch. Runner not yet prepared; no build or field measurement performed.

Media retains existing integrated T01/T12/T02/jitter targets. High Quality compares jitter P99/max (aim <=.6/1ms), phase p-p, drift ppm, long-term continuity, zero >2T gaps, CPU/memory and measured latency cost with equal bit-perfect accuracy. Do not presume larger frames improve sound or analog DAC jitter. Prefer shorter candidate unless larger one materially improves stability. Preserve existing 16KiB payload/8-credit contract. Ten seconds is screening, not acceptance. Determine new mode frames by results; retain existing approval process.
