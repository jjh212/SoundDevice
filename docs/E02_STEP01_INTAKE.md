# SoundDevice — STEP 01 intake status (HOLD)

English | [한국어](E02_STEP01_INTAKE_KO.md)

2026-12-10 KST. Intake main SHA `8283c144175595870567e6b5ca8a51adfeb9f86b`; product branch `codex/e02-product-development`. Reviewed [schedule](E02_DEVELOPMENT_SCHEDULE.md), [constitution](../AGENTS.md), [handover](E02_SHARED_PCM_HANDOVER.md), [research closure](../research/R003_E02_64_CLOSURE.md), [R20 result](../experiments/E01_E02/20261210/R20_RESULT.md). Objective: acquire actual successful implementation; no renewed research.

## Checked and frozen
- Main and new product branch start at the specified SHA. Main unchanged.
- Confirmed Microsoft Windows-driver-samples upstream bc620750290b6bd463a8168ade5e54255ab9cac7, LICENSE, AudioCodec.sln/vcxproj, five modified-target files and WIL gitlink 3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928.
- Run_E02_R20_72.ps1 at R20 execution ed31851209b8510d23b9042e39fb852799a97c33 has identical blob 4809ecdbabb314e4793602704bde4f83d9df1b49 at intake HEAD. 48kHz PCM16 stereo exclusive, 72 frames, 1.5ms, 4,320,000/4,320,000, 4/4 PASS, T01 P50/P99/max 3.0421/3.4749/4.0785ms, supply jitter P99 0.5522ms. Historical reported results, not shared-mode verification.
- Existing SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. Actual bytes not received.
- Intake Git tree 246 files: no product source/patch/SYS/INF/CAT/ETL originals; existing common tester, experimental scripts, transcriptions and hashes present. Actions artifacts 0, releases 0. Library search did not locate originals. Do not change existing records.

## Intake blocker and consolidated request
[Prepare_1ms.ps1](../experiments/E01_E02/20261210/scripts/Prepare_1ms.ps1) saves Acquisition_1ms.patch after modification and restores original source after E02 package build/signing. Thus the current Microsoft original source alone is not evidence of successful implementation intake. Actual modified targets: audio/Acx/Samples/AudioCodec/Driver/{Driver.cpp,Device.cpp}, audio/Acx/Samples/Common/{StreamEngine.cpp,SaveData.h,SaveData.cpp}. Do not introduce E01 changes into the product.

Request together from existing folder %USERPROFILE%/Downloads/SoundDeviceLab/E01_E02_1ms_20261210-035959/: Acquisition_1ms.patch, E02/AudioCodec.{sys,inf,cat}, E02_build.log and PCM_R20_72_20261210-062925/ originals. Link R20 originals to the [23-file hash ledger](../experiments/E01_E02/20261210/R20_file_hashes.csv). Do not request signing secrets/private keys. After receipt, check applicability of the E02-only patch to pinned upstream and establish provenance/license and successful code/artifact identity. No retest, rebuild, reinstall or new tester. Preserve other experiment originals at existing locations and hashes; do not regenerate. No public disclosure of local originals before suitability review.

## Verdict
Branch configured; existing Git records preserved; actual source/artifact intake and development foundation HOLD. Do not start STEP 02 or request completion review before actual intake is complete. New performance trials/builds/installations/user field runs: zero. Actual elapsed time not instrumented; do not invent a duration. This is a blocker record, not a completion or approval report.
