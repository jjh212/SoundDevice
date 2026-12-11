# STEP05·06·07 — U01-R2 Stage3 high-load preparation and independent execution approval request
[한국어](STAGE3_U01_R2_HIGH_LOAD_HANDOFF_KO.md)

## Objective
**Repeat the identical Stage1/2 experiment once under designer-provided high load and compare.** Actual foobar2000 DSD512 playback is solely external load, never a capture target. Capture only the same synthetic tester reference signal. No external application control, analysis, connection, capture or separate load monitoring, proof or measurement.

## Pinned identity
- [Updated directive](https://github.com/jjh212/SoundDevice/blob/45f6c12956e32f011337b61c1ded92a2f3c0893e/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_DIRECTIVE_KO.md), initial directive 17d93656dfe916b530e5e17902d53a7cf263b1ff.
- [Original Stage2 runner](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1), blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93, preserved.
- [Stage3 runner](Run_Integrated_U01_R2_Long_S3.ps1), pinned by this submission commit.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. Existing original ZIP and exact SYS/INF/CAT/EXE acquisition and verification preserved. EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. Zero product/tester source lines changed, builds or signing.

## Static self-review
Exactly 15 specified string substitutions; reversing all restored the original verbatim. Only Stage3 entry/approval identity, load declaration, recorded runner filename, Stage3-only marker and status metadata changed. Earlier approvals cannot be reused; Stage1/2 entry locked; Stage2 marker and results preserved. Existing dormant regression branch explicitly remains false (body preserved); comparisons only after collection. Stage2Authorized=false/Stage3Authorized=true describe this runner's approval scope, not a revision of historical Stage2 approval or closure. External approval input does not attest authenticity.
A52/72/480/4800 each180s, B39×3s and C01 twice×3s, 45 normal/3 controls, supplemental maximum180s; same order, tester calls, targets, verdicts, safe stop, recovery and raw evidence. Interpret existing ValidBits defect using Context. Preserve Stage1/2 misses and overall HOLD. No additional load control.
No Windows PowerShell parser or field execution performed; existing parser preflight, 12GiB, signer60-minute margin, identity and recovery gates preserved. Independent reviewer to verify pinned runner SHA256 and diff before approving one execution. Previously recorded signer expiry 2026-12-12 03:20:06 KST; actual remaining validity checked by existing field gate. No additional designer approval requested.
