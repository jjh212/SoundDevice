# STEP04 — SYS version resource connection correction and independent recheck request
English | [한국어](RESOURCE_BUILD_FIX_RESULT_KO.md)

2026-12-10 KST. [Directive](RESOURCE_BUILD_FIX.md). Intake `ce7fd96c197abfaee5262697f3913b91890dd70e`. **D-STEP04-08 source correction and incremental restart prepared. OPEN pending actual verification / STEP04 HOLD.**

- Amended product [`021614ae722d5e23dad35bc5f86e7248296d4587`](https://github.com/jjh212/SoundDevice/commit/021614ae722d5e23dad35bc5f86e7248296d4587).
- Restart script [`9ea0b400a6d5b1eb9d3479df32af9171dead56f0`](https://github.com/jjh212/SoundDevice/blob/9ea0b400a6d5b1eb9d3479df32af9171dead56f0/docs/development/STEP04/Run_STEP04_Field.ps1), blob `c96c8fe86f9754cf4c172cf6098fea8e296deb6e`.
- Previously successful user EXE build product `0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`.
- Directive records field 201544_64f45cbf successful driver/user builds and installation, verified PnP device/service/manufacturer/provider names. D-STEP04-07 PASS retained. DISPLAY_IDENTITY stopped because prior SYS PE resource RVA/size=0 and five version strings null; no P1/P2 trial, prior installation recovery confirmed. Implementer did not reproduce or perform a new field measurement.

## Correction
Add one ItemGroup registering existing Resources.rc as unconditional ResourceCompile in AudioCodec.vcxproj. Use standard MSBuild C++ resource compiler/link flow; no separate generator or link command. Resources.rc, INF, internal identifiers, PCM source, public ABI, test gate, warning policy and toolchain files unchanged. Existing project filters are not actual build inputs and remain unchanged.

## Actual self-check
Bidirectional untruncated product/e02 Git path/blob/mode comparison: previous tree `8735c560cb1e1513092189c93a13262de5c04220`, amended `da69c512599434bc815e1c8edc0cd43dd37a31e1`. 44/44 files, one changed (AudioCodec.vcxproj), 43 identical, zero added/deleted. Project blob `6121501b5ba734ef7842c4a0d395d3da55fb5b12` → `e7717306aff68f7deee398502cf089de9569b58a`. Removing added ItemGroup yields identical prior project string. Resources.rc and all user-build inputs unchanged.

19/19 static conditions on registered source/script: exact project change, single ResourceCompile item, source pin, cache anchor, existing raw restoration path, two-tree difference gate, original user manifest verification/actual copied hashes/preservation, unchanged CheckCache, single executable MSBuild /t:Build (comment prohibits Rebuild, not a call), PE resource directory, five version values, .res and log evidence paths, unsigned/signed prechecks, unchanged installed name check, unchanged install/test/recovery region, single trial invocation. Static checks only; actual WDK RC/LINK execution and results not verified.

## Minimum restart procedure
1. Preserve cache anchor `519c78c05c3fd7150df8f7b303c9487e4e9e4275` and tool/config identity. Recompare 44-file successful user product and current trees; all 43 non-project entries must match. Restore only differing raw blobs, preserving driver intermediates.
2. USER_REUSE: require original UserArtifacts_0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b.json, both EXEs from its revision-specific UserTools, original source SHA/config/tool identity/actual SHA256. Abort on mismatch, no user compiler call. Read/copy original manifest only; new manifest records BuiltSourceSha, original manifest hash/path, two actual file hashes, reuse basis and UserBuildPerformed=false. Preserve UserReuse.json, OriginalUserArtifacts.json and both copied EXEs in actual restart evidence.
3. SYNTHETIC_BUILD: same cache, /t:Build, Release x64, SdpcmSyntheticTrace=true only. No Clean/Rebuild or normal product build. MSBuild determines resource and required link/dependency work; actual recompilation count determined by build log. Reuse verified current-SHA cache if present. Save new SYS/INF manifest after resource precheck. Preserve previous field evidence and manifests.
4. RESOURCE_PRECHECK: require one Resources.res in Release x64 path, record path/hash and actual SYS path/hash in ResourceBuildIdentity.json. If actual WDK output location differs, abort safely for reviewer judgment. Review Synthetic_MSBuild.log for RC/LINK inputs/outputs. Require actual unsigned AMD64 PE32+ SYS resource directory nonzero RVA/size and exact FileVersionInfo strings: FileDescription=Sound-Device, CompanyName=DSDPCM, ProductName=DSDPCM Sound Device, InternalName=AudioCodec.sys, OriginalFilename=AudioCodec.sys. Record Unsigned_SysVersion.json. Mismatch aborts before signing/installation.
5. Preserve verified unsigned SYS/INF copies. Generate required test signature/CAT for changed SYS (reuse verified current-SHA matching signed cache if present). Recheck actual signed install target PE resource/five strings (Signed_SysVersion.json), signature and CAT membership. No device update on failure.
6. Preserve previously approved Field installation, actual naming, single P1/P2 trial and recovery path. Keep all safety/signing/isolation/rollback identity and abort conditions; no weakened installed naming gate. Evidence includes actual RC/link logs, .res/SYS hashes, original user manifest and EXEs, unsigned/signed binaries and version evidence, existing measurement/recovery data. RunStatus DriverBuildPerformed indicates MSBuild invocation, not a success verdict.

## Reviewer restart command
After reviewer review, designer/reviewer executes once under existing approved isolated host/recovery/test-signing conditions. Replace previous command with this pinned script.

```powershell
& {
    $rev = '9ea0b400a6d5b1eb9d3479df32af9171dead56f0'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne 'c96c8fe86f9754cf4c172cf6098fea8e296deb6e') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

Implementer has not performed Windows build, PowerShell execution/syntax validation, actual SYS resource/EXE hash verification, installation or trial. Reviewer determines D-STEP04-08 actual resolution from RC/LINK logs and five actual resource values. Prior PASS D-STEP04-04/05/06/07 retained; STEP04 HOLD and STEP05 nonapproval retained. STEP09 final integrated build retained.
