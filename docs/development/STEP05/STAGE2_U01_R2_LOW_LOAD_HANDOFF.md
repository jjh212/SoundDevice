# STEP05·06·07 — U01-R2 Stage2 low-load collection preparation and independent execution review request
[한국어](STAGE2_U01_R2_LOW_LOAD_HANDOFF_KO.md)

## Objective
**Repeat the identical Stage1 long experiment once under low load and compare with its result.** The designer runs a low-load program unrelated to PCM capture; the implementer does not control, analyze or capture it.

## Identity
- [Revised directive](https://github.com/jjh212/SoundDevice/blob/cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6/docs/development/STEP05/STAGE2_U01_R2_LOAD_DIRECTIVE_KO.md).
- [Original Stage1 runner](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1), blob 601a423c2aa9c4e97604a31200c0b7a944729a1d, SHA256 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16, preserved.
- [Stage2 runner](Run_Integrated_U01_R2_Long_S2.ps1), pinned by this submission commit. Driver 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, identical existing SYS/INF/CAT/EXE hashes and provenance checks preserved.
- [Stage1 long result](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md), [independent evidence review](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW.md).

## Self-review
Exactly 14 specified string substitutions; reversing all changes restored the original verbatim. Changes are limited to Stage2 identification, external independent approval revision and reviewed runner SHA256 inputs, separate existing one-use marker, result paths and metadata. The old Stage>1 regression branch dormant in Stage1 remains inactive for Stage2 (Stage3-only, entry itself locked); this adds no evaluation or stop rule. Existing environment snapshot method and targets unchanged. Marker keyed by the fixed revised directive prevents repeat execution even with a different approval revision. Original Stage1 evidence and Stage=1 checks unchanged. The approval revision and reviewed runner hash record external approval, not independent proof of its authenticity; follow the reviewer's pinned approval and execution command.

A52/72/480/4800 180 seconds each, B39 and C01 twice, 45 normal/3 control cases, supplemental maximum 180 seconds, same order, instruments, targets, verdicts, safe stop, recovery and raw evidence. No load generation, monitoring, proof, extra instrumentation or experiment. Preserve known ValidBits reporting defect and interpret using Context as established by independent review. Preserve A52/B05 continuity violations, other performance misses and overall HOLD; compare like metrics after Stage2. Stage3 locked. No product/tester modifications, build, signing or field run.

**Limitation:** Windows PowerShell parser not available in current environment; no syntax-parser or field execution claim. Existing runner parser preflight preserved. Independent reviewer to inspect this pinned commit and diff, establish approval revision and runner SHA256, then permit a single run under existing isolation/recovery conditions. No execution before independent approval; no additional designer approval request.
