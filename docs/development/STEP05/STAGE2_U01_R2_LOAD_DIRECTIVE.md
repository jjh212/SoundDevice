# STEP05·06·07 — U01-R2 Stage2 low-load field test revised directive
[한국어](STAGE2_U01_R2_LOAD_DIRECTIVE_KO.md)

## Objective
**Conduct the same experiment as the Stage1 extended integrated field test in a low-load environment and compare the results.**

The designer runs a low-load program. This program has nothing to do with PCM capture; it only places a low load on the system. The implementer must not control, analyze or capture PCM from this program.

This revised directive supersedes the previous Stage2 preparation directive.

## Implementation instructions
- Reuse the [Stage1 extended runner](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1). Preserve the original and change only the necessary Stage2 identification, approval identifier, one-use marker and result paths.
- As in the [Stage1 extended directive](STAGE1_ULTRA_R52_R2_LONG_DIRECTIVE.md), retain A52/72/480/4800 each180s, supplement maximum180s, 45 normal and 3 control trials. Keep identical trial sequence, measurement methods, targets, adjudication, safe stop and recovery conditions. Apply the Stage1 extended supplement cap of 180s to this Stage2 trial.
- Change only the environment to low load. Do not create a separate load generator, monitoring or proof system, additional measuring tool, additional test, or new acceptance or stop conditions. Use existing environment records only.
- Reuse driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e and identical Stage1 extended binaries. No product/tester modification, rebuild or resigning. Preserve existing safety, identity and recovery procedures.
- Compare with the [Stage1 extended results](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT.md). Preserve prior misses and HOLD. Interpret the reporting metadata defect according to the existing independent verification record; do not add separate corrective work for this trial.
- Submit pinned minimally changed runner SHA and self-check results. After independent execution authorization, execute once and submit results and raw evidence as before. Keep Stage3 locked.

Stage1 and Stage2 experiments are identical. The only difference is low load from the program run by the designer. No additional refinement or repeated experiment is directed. The verifier does not change the product or runner.
