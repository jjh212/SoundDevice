# STEP05·06·07 — U01-R2 Stage3 high-load independent review and execution authorization
[한국어](STAGE3_U01_R2_HIGH_LOAD_APPROVAL_KO.md)

**Independent static review PASS. Authorize one Stage3 high-load field run.**
[Final directive](https://github.com/jjh212/SoundDevice/blob/45f6c12956e32f011337b61c1ded92a2f3c0893e/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_DIRECTIVE.md), [submission](STAGE3_U01_R2_HIGH_LOAD_HANDOFF.md) @ dd150db28f2b5e57653cf0d8994ad9fc65681fc5.

## Independent verification
- 45f6c129→submission adds only Stage3 runner and two bilingual handoff docs. From Stage2 approval17591b0a to submission all44/44 product/e02 Git blobs identical (nontruncated trees). Stage2 runner blob c1d21c1611d9bb807b70174251f309c199346889 preserved.
- Compared entire Stage2/3 runners:807 lines each including final empty line,793 matching,14 replaced each. Only stage/authorization/records/marker and keeping dormant comparison branch false. Trial body, binary acquisition/hash checks, tester invocation, adjudication and recovery identical. No separate load feature.
- [Pinned Stage3 runner](https://github.com/jjh212/SoundDevice/blob/dd150db28f2b5e57653cf0d8994ad9fc65681fc5/docs/development/STEP05/Run_Integrated_U01_R2_Long_S3.ps1) blob d097834df55af3cff01e701120fef2e53cd9f9be, SHA256 directly computed from original Git base64 bytes,63929B / 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB.
- Reuse original ZIP STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip and identical SYS/INF/CAT/EXE. Tester EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. Zero product/tester source edits, no rebuild/resigning. Actual field binary identity/Windows parser/signer validity checked by existing preflight. Reported signer expiry 2026-12-12 03:20:06 KST; if unchanged, existing60min margin fails from 02:20:06 KST. No security bypass.

## Execution
Designer actually plays foobar2000 DSD512. **foobar2000 is solely a high-load workload, not an audio capture target.** Capture only existing tester synthetic reference. Same A4 each180s/supplement max180s,45 normal/3 controls, identical measurement/targets/adjudication as Stage1/2. No separate load monitoring/proof/control/analysis or extra trial.
Use pinned runner -Stage 3 -IndependentReview this approval registration commit SHA -ReviewedRunnerSHA256 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB and existing isolation/recovery/update confirmation arguments. Separate Stage3 marker, preserve Stage1/2 markers/results. Execute once without further authorization if existing preflight passes; existing safe stop/recovery if not. Submit result/raw and three-stage comparison. Preserve prior performance misses and overall HOLD; final integrated decision after Stage3 result review. Verifier registers documents only.
