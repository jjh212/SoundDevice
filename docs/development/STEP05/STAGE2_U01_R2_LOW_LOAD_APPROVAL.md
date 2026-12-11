# STEP05·06·07 — U01-R2 Stage2 low-load independent review and execution authorization
[한국어](STAGE2_U01_R2_LOW_LOAD_APPROVAL_KO.md)

**Independent static review PASS. Authorize one Stage2 low-load field execution.**

[Revised directive](https://github.com/jjh212/SoundDevice/blob/cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6/docs/development/STEP05/STAGE2_U01_R2_LOAD_DIRECTIVE.md) and [submission](STAGE2_U01_R2_LOW_LOAD_HANDOFF.md) @ 17591b0ae626293ce76407cc4d3f7ba65cca7f82.

## Independent checks
- Actual submission HEAD 17591b0ae626293ce76407cc4d3f7ba65cca7f82, research HEAD 4928a8f135ff8ed27a0f4427d29ddd605bf57448. Changes from cb6b951e revised directive are only S2 runner and two bilingual submission documents. Development product/e02 tree unchanged44/44; research HEAD and frozen driver1cc792f2c234e2e0985143571127f1b17b3d6677 tree44/44 identical.
- [Stage1 runner](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1) original blob601a423c2aa9c4e97604a31200c0b7a944729a1d, actual base64-decoded bytes SHA256 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16 (63199B).
- [Stage2 runner](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1) blob c1d21c1611d9bb807b70174251f309c199346889, actual 63688B, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. Full line diff checked: only Stage2 identification, approval/runner hash input, environment wording, existing evidence path, separate one-use marker, dormant regression branch kept inactive, status metadata changed. A/B/C trials/gates, tester calls, same signed package/tester reuse through original 60s archive, 12GiB/signer60min/identity/recovery unchanged. Stage1/3 execution blocked; Stage1 and overall HOLD preserved. Approval SHA records external authorization, not self-attestation of authenticity.
- Windows parser not independently run. Existing actual pre-execution parser0 and all existing preflight gates are conditions of authorization. Actual execution/measurements unverified.

## Implementer execution directive
Designer runs a low-load program. It is unrelated to PCM capture and only places a low load on the system. Execute the same Stage1 experiment once (A4 each180s, supplement max180s, 45 normal/3 controls). No separate load monitoring, proof, measurement or control. No product/tester/original runner modification, rebuild or resigning.
Use the pinned Stage2 runner above, -Stage 2, -IndependentReview this approval document's registration commit SHA, -ReviewedRunnerSHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93, and existing isolation/recovery and update confirmation parameters. Do not reuse the directive-based marker. Safe stop as before on actual parser/preflight failure. Preserve existing targets and adjudication, interpret ValidBits defect using Context. Submit results and raw evidence. Stage3 locked, overall HOLD. No verifier execution/source changes.
