# SH03 — Independent verdict and correction directive for source export line endings

[한국어](SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE_KO.md) · 2026-12-16 KST · Run `20261216-160859_86f01f8f`

**Disposition — runner preflight FAIL. Driver build, signing, installation and field measurement did not run.** The field `RunStatus.json` records `Phase=PREFLIGHT`, `ExitCode=2`, `Finalized=0`, `DriverBuildPerformed=false`, `DriverSigningPerformed=false`, `ActiveRecoveryJournal=false` and `Recovery=NOT_NEEDED`. The submitted console records 7-Zip checks of the preflight failure evidence packages.

## Directly confirmed cause

The `ProductSource.zip` produced by `git archive` already contained seven CRLF line endings in place of LF in `product/e02/Directory.Build.props`. The ZIP entry and extracted file both contain 1,358 bytes and have Git blob hash `d330f394a0f0ed6ddcdfef293b6078b6da0776d3`. The 1,351 bytes with LF match pinned product `738b55692537c565b2b4f29f31c242e8235dc2e9` blob `7687e392c1f72c2c94fc8edf59ebb6470cdfdddb`. Of 62 extracted product files, one matched directly and the other 61 differed only in line endings. An isolated Windows Git fixture reproduced CRLF in the archive with `core.autocrlf=true` and preserved the original LF with `false`. The provenance of the field Git setting was not established. [Failing builder](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Build_SH03_Diagnostic.ps1#L38-L53) · [Tester source export](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Run_SH03_Diagnostic.ps1#L757-L775)

## Assigned correction

1. Make a minimal runner-only change to export the original pinned Git blob bytes for **both the driver builder and tester** independent of the user's global Git line-ending configuration. Retain `hash-object --no-filters` verification of the original bytes. Do not accept normalized mismatches or change global user Git settings.
2. Preserve product SHA `738b5569`, the pinned SH02 tester, signing, rollback, evidence retention and the single 48 kHz float32 stereo H=S=32f 30-second condition. Product source changes are outside this correction.
3. Reproduce original blob equality for the 62 driver source files and tester support sources in a fresh temporary Windows checkout with `core.autocrlf=true`, using the pinned-revision fetch pattern from the field command. Submit a pinned bilingual verification request with updated runner commit and blob, actual diff and check results, and the revised single field command. Preserve this failed run record. Product installation and measurement follow independent review of the revised runner and the existing field procedure.
