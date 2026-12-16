# SH02-R2 — Independent field-result review and decision to withhold adoption

[한국어](SH02_R2_INDEPENDENT_REVIEW_KO.md) · [Implementer field result](SH02_R2_SELECTIVE_LEAD_RESULT.md) · [SH02 baseline](SH02_H32_STABILITY_REFINEMENT_RESULT.md) · [Original directive](https://github.com/jjh212/SoundDevice/blob/2ad23afd46989015ff35888e49f3370c0a37fc59/docs/development/STEP08/SH02_R2_SELECTIVE_LEAD_DIRECTIVE.md)

2026-12-16 KST · Independent verifier. Review target `99e35ff7dcb6b7d540055fb3e9f96720a8e30cf8`; product `ce4635901ed3ca9a9a0f64b36d9e86b8909491a3`; runner `ff22696a608cc3c1f4ef6860029c5f4bf878adc8`; SH02 baseline `ae9503f97374d790cf2d3b0d32aedf0e0cf5d604`.

## 1. Evidence scope and independent decision

**HOLD adoption of SH02-R2; do not promote to Golden.** Independently read submitted Korean/English reports, SH01/SH02 historical reports, source/build/runner diffs, and constitution, and checked the reported aggregates and static conditions. Windows execution, builds, signing, installation, restore, and internal Review Row.json validation are **implementer-reported**, not independently recomputed from actual artifact bytes by the verifier. The received Full archive SHA256 differs from the recorded field original; full raw PCM/ETL and manifest independent audits remain OPEN. No claim of independently validated 8/8 bit-perfect, total sequence continuity, or 8/8 P01 PASS.

- **Static policy PASS:** Expanded `leadLimit` is limited to active H32 Fs=384000, packet=256×blockAlign and positive `m_GlitchAdjust`. Others retain SH01 `T/8`; `returned/healthy/slack/EWMA` gates, 88.2kHz T/4 debt repayment, FIFO/format behavior remain unchanged. RAW does not discriminate shared versus exclusive; candidate stays isolated from Golden. One focused product-file branch modification.
- **Reported P01:** 8/8 PCM exact with normal terminal and B70=0, but only six have final B67/B68 internal debt=0. 176400/118 ends with **51.6416ms** debt and 352800/235 with **0.7146ms**. Implementer recommends six PASS/two HOLD. This is not an eight-condition final P01 PASS. Distinguish exact samples, continuity, terminal, and recovered clock debt.
- **Reported restore:** Ordinary/instrumented builds, signature, install success. Initial recovery terminal unavailable, successful same-runner resume without new measurement: PCM 144072/144072, restored min10204hns, exit0; actual route/exclusive priority still unverified. Physical binary and recovery evidence not independently rechecked.
- **Artifact integrity:** Review 10,891,683 B SHA256 `9350b48e127940a6a9f15114cbdefc8498cf8574d538ff510fb63764d00bc8c3` and 1,330 entries successfully read **per implementer**. Full original 405,387,634 B SHA256 `2a588d121fb298ecaf6d4856cc5ca41cae8aec47145071f5d3226ebdc3ab94f1`; received 156,745,728 B SHA256 `f575a2e5c08ab63ea7c1716fa8d368a47edf4a9b85d7108598d2b3521b2d06dd`: **mismatch**. Re-obtain intact original Full before raw validation. A transfer/archive issue is not grounds to rerun the eight device measurements.

## 2. Reported matched eight-cell comparisons

| Metric (eight-cell total, unless mean specified) | SH01 | SH02 | SH02-R2 | R2 vs SH01 |
|---|---:|---:|---:|---:|
| P1 gap >2T | 4325 | 5585 | 7267 | +68.0% |
| P2 gap >2T | 9468 | 10794 | 19966 | +110.9% |
| P2 short gaps | 8951 | 7870 | 21226 | +137.1% |
| P2 excess ms | 988.829838 | 1225.424932 | 2311.467956 | +133.8% |
| Receiver CPU %, equal-weight rate mean | 9.266065 | 7.686250 | 6.693260 | -27.8% |

R2 P2 >2T increases **85.0%** over SH02; short-gap occurrences increase **169.7%**. Reduced CPU cost does not compensate for significantly degraded delivery stability. Full P02–P06 jitter P50/P95/P99, T12 distributions and memory comparisons are absent from the publicly submitted R2 result; independently comparing these remains OPEN, without invented values.

| Fs/H | P2 >2T SH01 → SH02 → R2 | R2 final debt ms | Reported P01 |
|---|---|---:|---|
| 44100/29 | 930 → 2151 → 1837 | 0 | PASS |
| 48000/32 | 1365 → 2258 → 1653 | 0 | PASS |
| 88200/59 | 809 → 1545 → 1581 | 0 | PASS |
| 96000/64 | 1303 → 1000 → 1702 | 0 | PASS |
| 176400/118 | 1120 → 876 → 2932 | 51.6416 | HOLD |
| 192000/128 | 1229 → 867 → 2389 | 0 | PASS |
| 352800/235 | 1373 → 1211 → 4293 | 0.7146 | HOLD |
| 384000/256 | 1339 → 886 → 3579 | 0 | PASS |

**All seven non-target rates are worse than SH01 on P2 >2T.** Static restoration of the T/8 cap is not evidence of measured stabilization.

## 3. Target hypothesis at 384kHz

SH02 → R2 (384000/256): P2 >2T **886→3579 (+304.0%)**, short **146→4181 (+2763.7%)**, peak debt **2.6279→342.3939ms (~130.3×)**, receiver CPU **5.49587→8.45003%**. Normal terminal and final zero debt do not establish steady real-time delivery quality. The reported SH02 improvements were not reproduced. **Do not adopt R2** against the sound-delivery objective. Causation is not established from isolated runs.

## 4. Implementer follow-up directive

1. **Do not adopt R2 or modify Golden.** Preserve all SH01/SH02 success and failure evidence, existing exclusive/ASIO/68f Golden and recovery records, without overwriting failed trials.
2. **No product changes, new builds, signing, installs or eight-condition retests requested.** The regression suffices to decide R2 adoption.
3. Using the **existing intact field Full original only**, validate size and SHA256 against the original, then cross-audit current Review/Full manifest, Row, ETL/P1–P2 sequences, B67/B68 and remaining P02–P06 reported metrics. Do not relabel a mismatched received Full as the intact original. If unavailable, explicitly document this as OPEN/HOLD. File transfer or compression trouble must not cause new product experiments.
4. Add findings and evidence scope to the existing reports as a **paired Korean/English supplement in one commit**. Adaptive policies, more buffer-frame candidates and strength tuning are out of scope for this phase; further development requires appropriate approved scope.
5. P0 T01/T02 **NOT_MEASURED**; exclusive impact and nontrace field runtime remain OPEN. Never relabel missing evidence as PASS.

**Final:** static implementation PASS / reported 8/8 PCM exact / reported P01 six PASS and two HOLD / documented stability regression / R2 NOT ADOPTED / independent raw Full validation OPEN.