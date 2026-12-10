# STEP01 — Actual artifacts and sharing status
English | [한국어](EVIDENCE_KO.md)

| Item | Actual preservation/sharing |
|---|---|
| 36 baseline files | [Git source](../../../product/e02/) |
| Actual E02 patch | [Original slice](../../../product/e02/provenance/E02_Acquisition_1ms.patch) and [Blob ledger](../../../product/e02/provenance/source_blobs.csv) |
| Five R20 originals | [Actual files](../../../experiments/E01_E02/20261210/R20_originals/) — Results, Clock, DriverIdentity, FileHashes, SdLabTest.cpp; submitted Blob match |
| 23 R20 originals | 23/23 match [hash ledger](../../../experiments/E01_E02/20261210/R20_originals/FileHashes.csv). Four ETLs, eight timing CSVs and other actual files not all registered on GitHub |
| SYS/INF/CAT, full patch, build log | Submitted original ZIP, [receipt hashes](received_artifacts.csv); actual package not registered on GitHub |
| Eight timing CSV ZIP | R20_original_timing_CSVs.zip, 1,486,094 bytes, SHA256 654970da9a591432847ed03b447c2f5bc64e582673b29aeb0e34190836b4351b; conversation copy, no stable GitHub link |

Preserve designer original ZIP and conversation attachment. [Receipt ledger](received_artifacts.csv) records hashes/sizes. Do not publish originals containing private paths before disclosure review. Large-file upload tool limitation remains a defect. Do not regenerate originals. Preserve existing successes/failures in [historical ledger](../../../experiments/E01_E02/20261210/EVIDENCE_INDEX.md).

## Artifact preservation follow-up after independent review 02 (2026-12-10)
Based on [review 02](REVIEW_02.md) and [progression authorization](PROGRESSION.md). Preserve development-basis PASS and STEP02 authorization. Artifact preservation remains separately OPEN.

- Submitted original ZIP: 22,821,392 bytes, SHA256 df0b07ff634ebb06710dee808473b0190c0d0b67dfb073f1f5522ebead83ac6c, CRC PASS. All 23 R20 original lengths/SHA256 and existing SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C match. Implementer check, not independent rehash.
- Register actual [build.cmd](../../../experiments/E01_E02/20261210/R20_originals/build.cmd), [Build.log](../../../experiments/E01_E02/20261210/R20_originals/Build.log), [PowerCondition.txt](../../../experiments/E01_E02/20261210/R20_originals/PowerCondition.txt). Original bytes and Git Blob SHAs match. Eight actual Git files including prior five (7/23 listed originals plus ledger itself).
- Existing timing ZIP: 1,486,094 bytes, SHA256 654970da9a591432847ed03b447c2f5bc64e582673b29aeb0e34190836b4351b. CRC PASS; all eight entries byte-identical to originals; 120,002 numeric-only data rows. Supply existing disclosure-safe ZIP unchanged; GitHub upload incomplete. After upload, 15/23 listed originals publicly accessible.
- Actual SYS, four ETLs, Console.txt, SdLabTest.obj and E02_build.log contain private local paths. Endpoints.txt contains per-device identifiers. Do not modify or publish these originals. Preserve SYS/INF/CAT and all evidence in original ZIP held by designer and conversation attachment. Stable restricted-access storage and independent reviewer access remain incomplete.
- Current GitHub connector lacks large-file/release upload. Designer UI upload for public timing ZIP and restricted storage plus direct reviewer handoff of existing complete ZIP required. Zero regenerated evidence, new trials, builds, installs or product source changes.
