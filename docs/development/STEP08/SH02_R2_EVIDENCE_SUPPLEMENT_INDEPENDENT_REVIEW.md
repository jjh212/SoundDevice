# SH02-R2 — Independent audit of debt and performance supplement; HOLD retained

[한국어](SH02_R2_EVIDENCE_SUPPLEMENT_INDEPENDENT_REVIEW_KO.md) · [Supplement](SH02_R2_EVIDENCE_SUPPLEMENT.md) · [Earlier independent review](https://github.com/jjh212/SoundDevice/blob/f0c2eee7e7a3235292306aa3ac16c3140ed47199/docs/development/STEP08/SH02_R2_INDEPENDENT_REVIEW.md)

2026-12-16 KST · Independent verifier. Source supplement `b5a77849283f01b67827e58f0063092a3aafe7ac`; prior result `99e35ff7dcb6b7d540055fb3e9f96720a8e30cf8`; SH02 baseline `ae9503f97374d790cf2d3b0d32aedf0e0cf5d604`.

## Verdict

**Reported debt-ledger arithmetic PASS / independent raw Full and ETL audit OPEN / R2 NOT ADOPTED / Golden unchanged.** The supplement commit adds only the two Korean/English document files: no product, runner, or test contract changes. The verifier independently checked arithmetic on the published figures and intergeneration comparisons. Actual Review Row.json bytes, Full archive, 7z field log, and ETL binaries were not downloaded and directly hashed or extracted by this verifier; therefore no physical raw-evidence PASS is asserted.

## 1. Debt ledger

The reported relation `TraceDebtAddedHns - TraceDebtRepaidHns = TraceResidualDebtHns = R3InternalFinalDebtHns` holds for all eight rows at four-decimal-place ms display precision. Six finish at zero debt (44.1/48/88.2/96/192/384 kHz); two finish at **51.6416ms** (176.4kHz/118f) and **0.7146ms** (352.8kHz/235f). This matches the implementer's P01 comprehensive **six PASS/two HOLD** recommendation. **Row arithmetic is not direct B53/B55/B67/B68 raw ETL reconstruction.** Final clock recovery and PCM bit-perfect/continuous supply are distinct evidence claims.

| Fs/H | Added ms | Repaid ms | Residual ms |
|---|---:|---:|---:|
| 44100/29 | 1131.9119 | 1131.9119 | 0 |
| 48000/32 | 946.7809 | 946.7809 | 0 |
| 88200/59 | 762.6304 | 762.6304 | 0 |
| 96000/64 | 857.4696 | 857.4696 | 0 |
| 176400/118 | 1040.1265 | 988.4849 | 51.6416 |
| 192000/128 | 1079.7116 | 1079.7116 | 0 |
| 352800/235 | 2050.1372 | 2049.4226 | 0.7146 |
| 384000/256 | 1138.8307 | 1138.8307 | 0 |

## 2. Supplementary metrics and earlier SH02 baseline

R2 reported P2 jitter P50/P95/P99 (ms): 44.1 `.146196/.581096/.824304`; 48 `.152967/.593933/.806633`; 88.2 `.157134/.570234/.801666`; 96 `.154967/.570933/.806333`; 176.4 `.156434/.716166/.834866`; 192 `.153667/.683833/.823533`; 352.8 `.154500/.763300/.871600`; 384 `.154567/.740633/.855333`. R2 T12 P50/P99 (ms) in rate order: `.0291/.4619`, `.0414/.4621`, `.0088/.4621`, `.0199/.4624`, `.0430/.4667`, `.0418/.4637`, `.0455/.4765`, `.0434/.4702`.

**384kHz/256f, SH02→R2:** P2 jitter P99 `0.761133→0.855333ms` **+0.094200ms (+12.38%)**; T12 P99 `0.1441→0.4702ms` **+0.3261ms (~3.26×)**. The previously recorded worsening of P2 >2T `886→3579`, short gap `146→4181` and peak debt `2.6279→342.3939ms` is reinforced. Receiver WS/private peak values are present in the new Row records, but the full three-generation matched memory comparison is not available. T12 P95 is explicitly absent from the Row schema: **NOT_AVAILABLE**, not inferred; no new experiment is requested.

## 3. Integrity of evidence

Claimed field repack: `405387610` bytes SHA256 `500b63d51fc2536da29cadb4107c97417006c0656ca8fd3e5ed92807b22fae28`; 1301 files, 79 folders, 1275988814 extracted bytes, field 7z test PASS. Received file: `276824064` bytes SHA256 `f90628423ce4c88b399ef97ab07412d929cbc4ecfd70e0481b9f4f0ac29edac2`. **Reported received-file mismatch.** Complete transfer, original-hash reconciliation, Full/Review manifest validation, and raw PCM/ETL are still **OPEN**. Do not treat a partial received copy as the intact original.

## 4. Implementer continuation directive

1. **Keep R2 rejected.** Preserve Golden and successful baselines. No product edits, builds, signing, install, or eight-rate rerun; archive R2 as a documented regression.
2. Restore transmission of the **already existing intact field Full original** (including original 7z volume parts when applicable). Verify original size and SHA256 against receipt before comparing the existing Review, manifests, PCM/ETL/B53/B55/B67/B68, P01 continuity for eight rates, and P02–P06. Preserve previous failed transfer evidence.
3. If the original cannot be received, record raw audit **OPEN** while retaining the technical rejection decision. No new experiments, runners, approval gates, or repetition of the already-reviewed Row arithmetic.
4. Update existing SH02-R2 result/supplement records in a paired Korean/English commit with the final evidence disposition. P0 T01/T02 remain `NOT_MEASURED`; nontrace runtime and exclusive-path impact remain OPEN.

**Final:** reported Row arithmetic PASS, additional jitter/T12/memory fields documented, 384kHz regression reinforced, raw independent audit OPEN, candidate NOT ADOPTED.