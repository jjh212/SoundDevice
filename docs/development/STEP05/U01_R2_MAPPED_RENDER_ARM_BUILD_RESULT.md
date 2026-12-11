# Mapped render arm candidate Windows build receipt
[한국어](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT_KO.md) | English

2026-12-12 KST. Designer ran the Release x64 incremental Build for candidate e2a0cb67 with WDK 10.0.28000.0 and synthetic trace enabled. The submitted console shows compilation of SamplesCommon (including StreamEngine.cpp) and link of AudioCodec.sys. The build tool's reported version is MSBuild 18.10.1. The full log and binlog were retained by the designer; this review checked the console excerpt and independently checked the ZIP contents.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Unsigned build ZIP | 32215 | 063FBCAAE1413FB211C097EF3DBAC92F95D9E111364CF3E37414AC3E208A75A1 |
| AudioCodec.sys | 57856 | 6CC8050EF33140736E285003FBA0F862FBA7A0E8D53F210CCECFC9027F6C4834 |
| AudioCodec.inf | 4272 | 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018 |
| BuildIdentity.json | 994 | 4BBFD53357C030B68FBF26A73E97C16A094052FAA37A5C24B76B84DA7FC41845 |
| SourceBlobs.csv | 6215 | D366FE168B5C860AC0449791B3B63648A88198EA3E99F8003EDDE4F430BA6E81 |

All four members passed CRC; the SYS is PE32+ AMD64 with an empty embedded certificate table. The complete 44-entry path/blob map matches the Git trees of 1cc792f2 and e2a0cb67. Two product files differ, StreamEngine.cpp and StreamEngine.h. The packaged INF differs from its template by the WDK's DriverVer stamp (12/12/2026,5.25.19.691), amd64 and KMDF 1.31 substitutions plus trailing newline formatting. No catalog was generated.

**Build and package identity verified.** No signing, installation or playback was performed in this submission. No measured improvement, Stage 2 acceptance or Stage 3 authorization. The [candidate scope](U01_R2_MAPPED_RENDER_ARM_CANDIDATE.md) covers mapped normal render modes; it does not address the A52 expiration tail or the high-load B31 missing-generation failure. Preserve the unsigned artifact for later candidate verification. Do not promote it to a deployable package on the basis of this receipt.
