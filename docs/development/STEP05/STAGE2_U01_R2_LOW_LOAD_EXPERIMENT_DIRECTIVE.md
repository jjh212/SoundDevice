# STEP05·06·07 — U01-R2 Stage2 low-load experiment directive (final)
[한국어](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE_KO.md)

## 1. Objective
**Perform one low-load experiment with identical Stage1 extended product/tester binaries and experimental logic, then compare results.**
The designer runs a low-load program. It is unrelated to PCM capture and only places a low load on the system. The implementer does not control, analyze or capture it.

## 2. Frozen binary acquisition
The designer's Explorer screenshot confirms the original ZIP exists with matching name and displayed size 363MB. Actual SHA256 is verified by the existing runner.
- Path: %USERPROFILE%\Downloads\SoundDeviceLab\STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip
- Original size 380663693 bytes, SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB.
- Existing runner verifies/extracts ZIP, checks994 manifest entries and source maps, reuses Diagnostic\AudioCodec.sys/.inf/.cat and PcmStep04Test.exe. No separate download, build, signing or product source modification.
- Driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. Do not substitute current development branch sources.
- SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

## 3. Experiment conditions
| Mode | Frames | Duration |
|---|---:|---:|
| Ultra | 52 | 180s |
| Low latency | 72 | 180s |
| Media | 480 | 180s |
| High quality | 4800 | 180s |
| Existing supplemental trials | 41 normal/3 controls | max180s |

48kHz PCM16 stereo exclusive/event, NORMAL,7 credits, existing B39 formats and C01×2; total45 normal/3 controls. Base720s + supplement max180s = planned max900s (15min, excluding installation/recovery etc.). Preserve all Stage1 extended sequence, measurement methods, acceptance criteria, safe stop and recovery procedures. Retain existing R6.2/R2 criteria, PCM exact100%, late0, >2T0. No separate load monitoring, proof, measurement, control or additional experiment. Interpret existing ValidBits reporting defect using Context.

## 4. Execution
Execute once under [existing rerun approval](STAGE2_U01_R2_LOW_LOAD_RERUN_APPROVAL.md) @ 981dbab53649867c9c0d4118741f11cdbd95356c. [Pinned runner](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1), blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. No runner changes.
Designer screenshot shows two earlier Stage2 result ZIPs and consumed marker. Confirm prior execution ended and original device restored from existing records; preserve previous results and original bytes of marker U01_R2_Long_S2_cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6.used separately, recording authorization linkage. Vacate marker path only for the one rerun under existing approval. No deletion/fabrication/repeated resets.
Use -Stage 2, -IndependentReview 981dbab53649867c9c0d4118741f11cdbd95356c, -ReviewedRunnerSHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93, existing ConfirmIsolatedTestHostAndRecovery and ConfirmExistingLabSignerAndDriverUpdate arguments. Preserve existing parser/12GiB/signer60min/identity/recovery gates. Proceed without another authorization request if existing gates pass. Actual file hash, prior recovery and signer validity remain unverified until existing preflight.

## 5. Results
Compare identical metrics with [Stage1 extended result](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT.md); submit actual BuildIdentity/RunStatus/raw. Preserve prior misses/HOLD. Stage3 remains locked. Verifier registers documents only.
