# STEP05–07 — D01 incremental build success and existing signer preparation
[한국어](U01_D01_BUILD_RESULT_KO.md)

2026-12-12 KST. Designer approved experimental scheduler implementation, [direction](U01_R2_INTEGRATED_TIMING_TECHNICAL_INDEPENDENT_REVIEW.md), [compile fix](U01_D01_BUILD_HEADER_FIX.md). Product SHA 8e067ed7f3dce4b82b91557686fde1c46fcb7b15, builder a3067952fef8eac457f60bc5824feecfd61bba36. Actual console MSBuild18.10.1, WDK10.0.28000.0, Release x64 incremental compile/link succeeded. DriverVer 12/12/2026,19.31.17.149. Prior C3861 resolved. Submitted ZIP 33457 bytes, actual SHA256 43976A33431D2B983FF743564A5BD3CCD5BF0984E38C619E1C6561A0553FFF59 matches, CRC valid, four members. SYS AMD64 PE32+, security directory (0,0), unsigned. BuildIdentity JSON matches actual SYS/INF SHA; source map44 and two changed files match. Detailed MSBuild log/binlog retained at host, not directly received/inspected. Performance, lifecycle, exactness and installation unverified.

|Artifact|Bytes|SHA256|
|---|---:|---|
|AudioCodec.sys|60928|058E93F4E39FDE38F24DB28E9336EC7658BB3D081B4C1CB56A5D226C3D30D9BC|
|AudioCodec.inf|4273|5260B006A1D9C8421A48844AD0BAC2559AA70BC86E28BCF18576929F08295AA7|
|BuildIdentity.json|994|BD37597260315A95F37454DCA806CD9DADE8BE21AACF4A46CCF833B7FBDF55F1|
|SourceBlobs.csv|6215|BF2AB43720E2F262A7CAE0BAA6E6F3E71AECD8CD16F2A146F236A09E26197C52|

Reuse existing [signing runner](Sign_R2_MappedArmLabPackage.ps1) changing only candidate, ZIP/member hashes and output names. Existing signer 0E68E3B06A37FF62454387597B7BB463242015CB, normalized PE equivalence and catalog verification preserved. No certificate reissue, rebuild or install. Under existing autonomy obtain actual signed SYS/INF/CAT identity then execute Test2. No signed output yet. Test2 FAIL; Test3/STEP08 prohibited.
