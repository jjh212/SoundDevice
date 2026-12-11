# STEP05·06·07 — U01-R2 Stage2 completion decision and Stage3 high-load experiment directive
[한국어](STAGE3_U01_R2_HIGH_LOAD_DIRECTIVE_KO.md)

## 1. Verifier decision
**Stage2 experimental objective met and closed. Approve progression to Stage3.**
[Stage2 independent review](STAGE2_U01_R2_LOW_LOAD_REVIEW.md) @ 2841209cdea76e2cf9fc79b86177ef5d35963b2b. Tester PCM45/45, normal screen44/45, controls3/3, continuity excesses3→1, overall delay and clock targets4/4. Preserve comprehensive R2 performance1/4, R6.2 A52 numeric5/13, one continuity miss. Stage completion is not overall product PASS. Remaining independent review due to Stage2 raw-access limits uses existing evidence and does not block Stage3. No separate designer progression decision required. This directive supersedes the previous Stage3 lock.

## 2. Objective
**Run the identical Stage1/2 experiment once under high load from actual foobar2000 DSD512 playback and compare all three stages.**

**foobar2000 is solely a high-load workload. This is explicitly NOT an experiment to capture foobar2000 audio.** The designer plays DSD512 through the existing output route. Playback is unrelated to the PCM capture under test. The capture target remains the identical synthetic reference signal from the existing Stage1/2 tester. The implementer must not capture, control, analyze or connect to foobar2000 audio. No additional load monitoring, proof or measurement features.

## 3. Conditions
Identical to the [Stage2 final directive](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE.md).
|Mode|Frames|Duration|
|---|---:|---:|
|Ultra|52|180s|
|Low latency|72|180s|
|Media|480|180s|
|High quality|4800|180s|
|Existing supplement|41 normal/3 controls|max180s|
48kHz PCM16 stereo exclusive/event NORMAL7 credits, existing B39×3s and C01×2×3s,45 normal/3 controls. Base720s+supplement max180s (planned max15min excluding ancillary work). Identical sequence, tester, targets, adjudication, safe stop and recovery. Preserve PCM exact100%, late0, >2T0 and R6.2/R2. Interpret existing ValidBits reporting defect using Context.

## 4. Identical binaries and runner
[Approved Stage2 runner](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1), blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. Preserve original, change only stage, authorization, records and one-use marker in separate Stage3 copy. Keep Stage2 inactive regression branch inactive in Stage3; compare during result analysis. No trial body, tester invocation or adjudication changes.
Reuse original ZIP %USERPROFILE%\Downloads\SoundDeviceLab\STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip, 380663693 bytes, SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB and existing acquisition path. Driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. Keep pinned SYS/INF/CAT/EXE hashes. No substitution from development branch, rebuild or resigning. Preserve existing parser/12GiB/signer60min/identity/recovery gates. Actual signer validity checked through existing preflight; existing safe stop if failed.

The designer's Explorer selection confirms the original ZIP above (displayed 363MB). **Reuse its PcmStep04Test.exe byte-for-byte, without modification.** Pinned EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E, INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304, CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D. Zero tester source lines changed, zero recompilations, zero test-function changes. Only outer runner identification and records may change, not experimental logic. Use a distinct Stage3 marker and preserve Stage2 marker/results. Screenshot confirms presence/name/displayed size; existing checks verify actual hash.

## 5. Implementer directive
Submit pinned minimally changed runner SHA and diff; verifier checks equivalence and authorizes one execution. No separate designer approval. Submit Stage3 result/raw and identical-metric comparison of all three stages. No extra experiment/refinement/product/tester change. Preserve prior defects and overall HOLD; final integrated decision after Stage3 verification. Verifier registers documents only.
