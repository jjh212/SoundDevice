# SoundDevice — 2026-12-10 day close and handover (R21)
English | [한국어](DAY_CLOSE_R21_KO.md)

## 1. Stop decision
Designer ended today's experiments after R21 64-frame result recording. No additional field experiment/build/install/settings change. Await new instruction before further tests. Register plan, execute, analyze, register data and bilingual reports/evidence index/cumulative comparison before deciding next step. Preserve failures and stops.

## 2. Objective and boundary
Bit-perfect PCM acquisition and unchanged delivery is the absolute constraint. E02 ACX tests use 48kHz PCM16 stereo WASAPI exclusive event-driven, P0 (sender QPC before ReleaseBuffer) to P1 (driver ETW acquisition). Independent P1→P2 consumer delivery and actual Windows Mixer shared PCM acquisition are unverified. Distinguish nominal frame period and T01. Physical DAC jitter/audible pop outside current measurement. ASIO superiority unproven.

## 3. Original 3ms reference and restoration attempts
R04 registered render-interface Constraints2 in E02 Device.cpp; reported minimum changed 3ms to 1.0204ms. R15/R15-A/B/C/R16 attempted original package recovery. Corrected GUID error, deleted exact property, matched original SYS file hash, yet actual negotiation of 67/96 frames succeeded; original contract restoration failed. Cause unconfirmed. Stop repeated restoration; preserve prior 1ms file/property recovery records. [R16](R16_RESULT.md). Concurrent independent clean device instance not proven; no execution without new approval.
R01-A recovered the original 3ms supply jitter reference from existing 180s CSVs: P95/P99/max 0.4322/0.5417/1.1090ms. PCM exact 8640000/8640000 relies on R01 prior measurement. [R01-A](R01A_OFFLINE_REFERENCE.md). ETL revalidation and smooth-tone reference incomplete. R17/R18 smooth-tone reference/comparison not executed.

## 4. Cumulative results
| Run | Frames | Nominal ms | Duration | PCM/provisional clock | Jitter P95/P99/Max ms | T01 P50/P99/Max ms |
|---|---:|---:|---:|---|---|---|
| R01-A |144|3|180s|PCM PASS, prior record|0.4322/0.5417/1.1090|5.9408/6.4603/7.0633|
| R13 |96|2|60s|4/4 PASS|0.3994/0.4884/1.1326|3.9503/4.4548/4.9966|
| R14 |88|1.833333|60s|4/4 PASS|0.380567/0.533667/0.986233|3.6123/4.1278/4.8162|
| R19 |80|1.666667|60s|4/4 PASS|0.421133/0.647167/1.119567|3.2719/3.9057/4.4174|
| R20 |72|1.5|60s|4/4 PASS|0.4648/0.5522/0.9919|3.0421/3.4749/4.0785|
| R21 |64|1.333333|10s failed trial|2/3 PASS, overall FAIL|0.437267/0.661667/1.330733|2.5839/3.2108/3.6044|

4/4 means 10s x3 plus 60s x1 provisional screen. 64 did not run the 60s trial. 72 is lowest provisional stable candidate in current descent, not global minimum/product approval. Against 144, 72 T01 P50 decreases ~48.79%, jitter P99 increases ~1.94%, max decreases ~10.56%; duration/load equivalence unconfirmed. R21 failed trial: 64 wrong-position frames, minimum interval 2.6us, trace loss 0. Causality unconfirmed. Preserve R05 64 sustained failure, R11 67 sustained failure, R12 68 initial failure and R07–R10 diagnoses. 65/66 and 69–71 unresolved. [Cumulative CSV](E02_FRAME_COMPARISON.csv).

## 5. Field state and resumption
Last R21: prior package file SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C matched; minimum 10204hns, Balanced plan, Optimal overlay designer-reported. Existing E02 1ms contract retained. No driver/system changes R19–R21 (user-mode test builds only). No new product/driver source changes. Final cleanup of test devices/certificate/test-signing environment unverified; no automatic changes.
Preserve 72 candidate; reviewing 64 failed raw evidence or testing 69–71 boundary are proposals only and need fresh approval. Final jitter tolerance, pop-related reference, P1→P2 and shared mixer path verification incomplete. Define scope, user cost and abort gates first. Preserve R01–R21 records and [evidence index](EVIDENCE_INDEX.md); distinguish transcriptions and missing originals. R21 only 20 original-file hashes received. Originals local, public suitability of ETL requires review. Independent verification incomplete.

## 6. Key records
[R10 handover](R10_HANDOVER_KO.md) / [R14](R14_RESULT.md) / [R19](R19_RESULT.md) / [R20](R20_RESULT.md) / [R21](R21_RESULT.md) / [constitution](../../../AGENTS_KO.md).
