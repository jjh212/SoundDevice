# STEP05–07 — B01 incremental build success and existing signer preparation
[한국어](U01_B01_BUILD_RESULT_KO.md)

2026-12-12 KST. [Independent experiment directive](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW.md). Product 6453b2a1876d1ed5f639b869f18f1edad36ec951, builder fc0ca6e7dd0f0ef57cecf44008046932a3753442. Actual console MSBuild18.10.1, WDK10.0.28000.0, Release x64 compile/link succeeded; DriverVer=12/12/2026,20.6.13.283. Submitted SoundDevice_PhaseB01_20261212-200557_4ef014be_UnsignedBuild.zip 32498B actual SHA256 A838F23D09A1C505C6A0935DB4121DBC821FFEB301C43865637AF8E139FB78C2 matches console. Four entries CRC valid. AMD64 PE32+ SYS security directory (0,0), unsigned. BuildIdentity SYS/INF hashes match actual files. Submitted source map44 rows, two changed blobs match; all44 builder candidate map entries match Git tree. Detailed MSBuild log/binlog retained on host, not received.

|Artifact|Bytes|SHA256|
|---|---:|---|
|AudioCodec.sys|57856|AD86F7A80365747B1DD47E93D05D3858C237303CA2D515F9C4F616ED2625DA37|
|AudioCodec.inf|4272|E94784AA98F783B6BE5D42082F2229BD52A22B55CE6463E4535CAD84774C9EF9|
|BuildIdentity.json|994|2F7F3D89A30A51EA839E3A3E974936C16A5869233FCD7FCF8046EA6A7BB00CAC|
|SourceBlobs.csv|6215|DFE702B975DAC6470456BBDE5042CABA7F3C374C6B10340F805A256ACD68CD16|

Reuse [signing runner](Sign_R2_MappedArmLabPackage.ps1) changing only candidate, ZIP/member hashes and output names. Existing certificate 0E68E3B06A37FF62454387597B7BB463242015CB, normalized PE equivalence and catalog verification preserved. After signing, only authorized single A52 180s experiment. No new tester, causal tracing or full Test2 repeat. Freeze D01 and baseline. Signing/install/performance/PCM unverified. Test2 FAIL; Test3/STEP08 prohibited.
