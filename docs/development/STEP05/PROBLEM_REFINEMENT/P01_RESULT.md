# P01 — Supply interruption test result and verification request
[한국어](P01_RESULT_KO.md) | English

**Status: NOT RUN / blank form.** Complete after actual test. [Directive](P01_DIRECTIVE.md). Full 30s TURN, cumulative P01.

## Actual change and test identity
Turn number / date / inherited SHA / candidate SHA / change and hypothesis / runner, tester, SYS/INF/CAT hashes / load, format, environment / raw location and hash: pending.

## 32 combinations
| Mode | kHz | frames | Actual s | PCM | Cumulative P verdict | Evidence/notes |
|---|---:|---:|---:|---|---|---|
| U | 44.1 | 48 | — | — | — | — |
| U | 48 | 52 | — | — | — | — |
| U | 88.2 | 96 | — | — | — | — |
| U | 96 | 104 | — | — | — | — |
| U | 176.4 | 191 | — | — | — | — |
| U | 192 | 208 | — | — | — | — |
| U | 352.8 | 382 | — | — | — | — |
| U | 384 | 416 | — | — | — | — |
| L | 44.1 | 66 | — | — | — | — |
| L | 48 | 72 | — | — | — | — |
| L | 88.2 | 132 | — | — | — | — |
| L | 96 | 144 | — | — | — | — |
| L | 176.4 | 265 | — | — | — | — |
| L | 192 | 288 | — | — | — | — |
| L | 352.8 | 529 | — | — | — | — |
| L | 384 | 576 | — | — | — | — |
| M | 44.1 | 441 | — | — | — | — |
| M | 48 | 480 | — | — | — | — |
| M | 88.2 | 882 | — | — | — | — |
| M | 96 | 960 | — | — | — | — |
| M | 176.4 | 1764 | — | — | — | — |
| M | 192 | 1920 | — | — | — | — |
| M | 352.8 | 3528 | — | — | — | — |
| M | 384 | 3840 | — | — | — | — |
| HQ | 44.1 | 4410 | — | — | — | — |
| HQ | 48 | 4800 | — | — | — | — |
| HQ | 88.2 | 8820 | — | — | — | — |
| HQ | 96 | 9600 | — | — | — | — |
| HQ | 176.4 | 17640 | — | — | — | — |
| HQ | 192 | 19200 | — | — | — | — |
| HQ | 352.8 | 35280 | — | — | — | — |
| HQ | 384 | 38400 | — | — | — | — |

## Cumulative decision and submission
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination — not judged
PCM/termination/recovery, 32/32, actual duration, later P metrics, failure/interruption/unexecuted, preservation of earlier methods, raw links, implementer conclusion and verification request: pending. Append turn records or preserve original links; never overwrite original observations.

## Verifier decision and follow-up directive
Not received/not judged. Record on request using actual evidence and link resulting directive.

## P01-D01 fault-boundary observation preparation (2026-12-12)

- Baseline 1cc792f2; reuse [Stage 3 causal evidence](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_SUPPLY_ROOT_CAUSE.md) and [C-S3-01 counterexample](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY.md). Original ZIP not directly accessible; no new raw verification claimed.
- B31 generation 158770 has an invalid slot and no B01/02 or successful producer submission record. B01 follows gLock and synthetic observation; producer CSV follows successful return, so absent callback cannot be distinguished from delayed registration. Do not apply C-S3-02 before evidence.
- P01-D01 is **diagnostic-build only**, not a product fix. Add two aligned atomic stamps per PcmSource at SetRenderPacket entry and immediately after PcmSubmit acquires gLock; reset with slots. Existing 26-word B59/B60 events immediately before B31 carry last raw entry/lock generation in flags and observation presence in eos_bytes (0/1). Reuse B31 flush. No changes to normal P1/P2, ABI, frames, timer, EOS, fault verdict or tester EXE. Excluded in non-diagnostic builds.
- Within the same source/epoch fault snapshot, B59 matching failed generation and B60 previous supports a race between callback entry and gLock; both matching calls for registration/observation analysis; both previous supports no observed callback entry but cannot establish producer wake/ReleaseBuffer/ACX delivery from existing records. Last snapshots alone have concurrency, reset, wrap and instrumentation overhead limitations. Diagnostic evidence only; no reproduction means unresolved.
- [Incremental build runner](Build_P01_Diagnostic.ps1) reuses B01 build flow and 44-source map, replaces only 3 blobs and preserves tester. No signing or installation. Windows build/sign/field test not performed. Diagnostic does not substitute for the 32×30s P01 acceptance turn; no added 180s gate. Never freeze diagnostic candidate as an accepted product.

### P01-D01 incremental build result
- Submitted ZIP `SoundDevice_P01Diag_20261212-211707_398f627f_UnsignedBuild.zip`, 32334 bytes, SHA256 4D037B3BEC4876D0DBC52FEE2CA61CE6248173555AF5FDE3DDF9926CF0299321. Direct CRC 4/4, SYS/INF hashes match BuildIdentity; 44 unique source-map rows with 3 changed blobs matching the candidate. AMD64 PE32+ security directory (0,0), unsigned.
- Candidate c5da72b452fe0cfa792645ae4c311753dcb1cdac, SYS 57856 bytes 7B344AB0F0C2632B30C58D988D23A76A5B04914B74DDDC402FFE8195C58FA761, INF 4273 bytes 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3. BuildIdentity SHA256 76E184C871AAD3AF123D5501F56455ECC874506651046324C866B3B83A6483E6, SourceBlobs SHA256 E64AFB5DB8F95D566A7AE8938933D79A65BD5C3D42C91D86DB2F35E07029FF54.
- Submitted console shows successful x64 MSBuild compile/link without displayed errors or warnings. Detailed log/binlog absent from ZIP (retained on host, hashes in identity), not directly independently inspected. Initial duplicated runner generation corrected in c5da72b452fe0cfa792645ae4c311753dcb1cdac before successful actual build.
- [Signing runner](Sign_P01_Diagnostic.ps1) reuses B01 signing flow and existing certificate 0E68E3B06A37FF62454387597B7BB463242015CB. Retain 4-file pins, normalized SYS equivalence, CAT membership and trust checks. Signing/install/field not performed; 32-case P01 acceptance unresolved.

### P01-D01 signing result and fault-reproduction preparation
- Submitted `SoundDevice_P01Diag_20261212-212108_f6de49d4_LabSigned.zip`, 40463 bytes, SHA256 EB5158CEAFA9488D83F47DF094A97F3361135530422E7418BA4ECF77F0CCEF93, CRC 13/13. SYS 59704B 190F84D225CC4435040FF1A44686D07308F0C197CD9C68B5DA821EEBD011731D, INF 4273B 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3, CAT 2841B 8877A3B5F2D9E2913EC0AFFBE83FC2B3356ADEEEB0B1718243BA5FEF40C0ED31. Direct unsigned/signed prefix comparison excluding PE checksum/security directory matches; certificate table offset 57856/length 1848, normalized SHA256 7842AD79A0FC6F6AC8D1B1A5C61F80B963615739228F953C742EC11A91E83D76. SigningIdentity SHA256 04366F9E4DCF8DE436B454386962530F39DDBDBE41CC01CB0C2A99E5EC350976. Console SYS/CAT and catalog membership checks report zero errors/warnings; existing certificate expires 2026-12-19 01:43:22 KST. No independent Windows trust re-verification.
- [Runner](Run_P01_Diagnostic.ps1) reuses existing B01 field/recovery flow, identical EXE and rollback. Since the B31 incident occurred about 172s into the run, reproduce only A52 48k/16-bit stereo exclusive/event **one 180s run** under existing high load (DSD512 to separate physical DAC, browsing). Diagnostic only, not P01 acceptance or formal Stage3 entry; no new stage approval claimed. No extra confirmation, re-signing or one-use lock. Preserve B59/60/31 in existing Boundary.csv and derived P01FaultBoundary.csv, record other performance values only. Actual external load limited to operator declaration and process observations. Keep recovery, concurrent execution prevention and valid signing/install safety conditions. No reproduction means unresolved, not P01 PASS. Windows execution pending.
