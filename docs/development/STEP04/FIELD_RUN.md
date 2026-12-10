# STEP04 — Integrated build and field execution preparation for reviewer
English | [한국어](FIELD_RUN_KO.md)

2026-12-10 KST.

**The reviewer disapproved this dual-build command. Do not execute. Retained as history. See [revised minimum test procedure](FIELD_MINIMUM.md). The revised command also requires reviewer approval before execution.**

 **Not yet executed. No Field mode before reviewer authorization.**

- Fixed product `05867ec1651afa35396be3f29621fb06ccf02fd5` · [Execution script](https://github.com/jjh212/SoundDevice/blob/784b4f8541a449aeff8dd31f02d643cd18468e1d/docs/development/STEP04/Run_STEP04_Field.ps1) · script blob `6938c87b1a47eeb08ff131e97fa7ed33d1a3aaf3`.
- Reuse existing [E02 build/install](../../../experiments/E01_E02/20261210/scripts/Prepare_1ms.ps1), [R20 identity/test](../../../experiments/E01_E02/20261210/scripts/Run_E02_R20_72.ps1), and existing E03 connected-adapter identity approach. No new candidate or long-duration test.

## Prerequisites
Reviewer first confirms source, script and execution authorization scope. Do not require repetitive designer actions. Requires previously approved isolated Windows x64 host and recovery procedure, VS/WDK 10.0.28000.0, existing SoundDeviceLab folder/R20 package, existing lab signing/trust/private key, and all other audio sources stopped. Do not run protected content, everyday audio or anti-cheat programs. No boot/security/trust/power/default output setting changes.

Default prior E02 R20 recovery package: `%USERPROFILE%\Downloads\SoundDeviceLab\E01_E02_1ms_20261210-035959\E02`. SYS SHA256 `E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C`. Require exactly one existing ROOT\AudioCodec device, Running service, SYS/published INF hashes matching recovery package, SYS/CAT signatures and catalog membership. If the existing installation differs, stop without update. The same package at a different location may be specified with -RollbackPackage. No automated devcon install on a fresh uninstalled environment.

## Single integrated invocation
Run the following once in administrator PowerShell after reviewer field authorization. The command is prepared, not executed. Verify the actual Git blob of the downloaded script. Execution policy bypass is limited to the child process as in the prior procedure. The three confirmation switches do not substitute for actual prerequisite confirmation.

```powershell
& {
    $rev = '784b4f8541a449aeff8dd31f02d643cd18468e1d'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '6938c87b1a47eeb08ff131e97fa7ed33d1a3aaf3') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

Default mode Build, or substitute -Mode Build in the command, for build-only (confirmation switches not needed). No signing/installation/playback in that mode. Do not require a separate preliminary Build run if both build and field execution are required.

## Operation and abort
1. Confirm existing environment/recovery identity. Git fetch/archive the fixed commit and verify every product blob in both build directories.
2. Separate normal product Release x64 WDK build (SdpcmSyntheticTrace=false) and synthetic-only Release x64 WDK build (true). Disable MSBuild node reuse. Preserve normal SYS/INF/CAT unsigned. Only Field mode signs/verifies synthetic SYS/CAT using the existing lab signer; no new certificate or trust changes.
3. Build PcmReceiver.exe and existing PcmStep04Test.exe from the same pinned source. Abort before installation on build/hash/signing failure.
4. Recheck prior installed identity; preserve Recovery.json and recovery package copy before update. Use previously approved devcon update for the exactly identified existing AudioCodec device only. Check installed SYS/INF file identity and PnP/service; do not claim loaded-memory attestation. Test also confirms connected adapter ID.
5. Existing 48kHz PCM16 stereo exclusive/event 72-frame negotiation, three-second synthetic stimulus and explicit tail, pre-ARM→RUN→STOP→completion drain. Preserve full P1/P2 comparison and QPC. No other candidates or automatic retry after failure.
6. In finally, attempt recovery of exact prior R20 package on success/failure, and check same device and SYS/INF file identity. If prior package remains intact, avoid unnecessary update. No automatic deletion of newly staged package. System crash/reboot requirement/recovery failure remains HOLD; no forced removal/reboot. Recovery preparation assumes functioning OS, not guaranteed automatic recovery across system failure. Use exact adapter, prior package and devcon in Recovery.json with the previously approved recovery procedure.

## Artifacts
Actual console RESULT_FOLDER, EVIDENCE_ZIP and SHA256. New SoundDeviceLab/STEP04_... directory: RunStatus.json, Context.json, SourceBlobs.csv, all build/signing/identity/install/recovery logs, Normal/Synthetic SYS/INF/CAT, UserTools EXEs, Recovery.json and previous package copy, Measurement/P1.etl, P2.bin, TerminalStatus.bin, Submissions.csv, P2_observations.csv, EndpointIdentity.txt, Context.txt, Results.txt or Failure.txt, FileHashes.csv. Do not claim uncreated evidence. Separate build scratch directory retained outside evidence ZIP. If ZIP creation fails, retain local raw files and console HOLD without ZIP hash. Result folder/ZIP can contain private paths and local test packages; share privately with reviewer, not as a public release.

A successful exit code is an execution-procedure result, not independent PASS. Reviewer determines actual equality, control and remediation. All actual evidence remains HOLD at this source/preparation stage.
