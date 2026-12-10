# STEP04 — User-mode compilation correction and independent recheck request
English | [한국어](USER_BUILD_FIX_RESULT_KO.md)

2026-12-10 KST. [Directive](USER_BUILD_FIX.md). Intake `67115cdf1b25efccbc0853c197526649f5c13306`. **D-STEP04-07 source correction and user-build restart prepared. OPEN pending actual compilation; STEP04 HOLD.**

- Actual successful driver build product `73266da35bff3eb7caa43dc8e16f58c2a69b961a`.
- Amended product [`0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`](https://github.com/jjh212/SoundDevice/commit/0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b).
- Restart script [`68505bc6c483400f80f53bbcd42a8e34d1c210d2`](https://github.com/jjh212/SoundDevice/blob/68505bc6c483400f80f53bbcd42a8e34d1c210d2/docs/development/STEP04/Run_STEP04_Field.ps1), blob `42b5f7b1cc84e17d7afaba4eca3e76bf5959740e`.
- Directive records field 200254_25c3f5db Release x64 driver success, 8.70 s, zero errors/warnings. Retain field PASS D-STEP04-04/05/06. Three user C2872 errors stopped before signing/install/test; prior installation preserved. Actual successful driver bytes were absent from the prior ZIP and must be checked in the field cache.

## Change and actual static verification
Qualify only two Unknown references on PcmClient.h line 130 and one on line 272 as sdpcm::Unknown. Candidate resolves ambiguity with _MEDIA_TYPE Unknown in Windows SDK winioctl.h. No changed comparison value, branch, behavior, ABI or test gate. Previous blob `c261788320a388c5224caef116fa4b290fb10b7c` → `8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed`.

Bidirectional untruncated product/e02 path/blob/mode comparison of actual successful-build tree `e78cd0b104c883b04181fbc8ad92b47b0584ed6e` and amended tree `8735c560cb1e1513092189c93a13262de5c04220`: 44/44 files, one changed (PcmClient.h), 43 identical, zero added/deleted. All driver build inputs, INF/RC, public ABI, receiver/tester .cpp and comparison gate identical. Amended header is not a driver build input.

15/15 static checks on registered blobs: exact three qualifications, no driver build path, original tool identity, unchanged CheckCache, both tree counts, 43-file comparison gate, no modification of original manifest, reuse provenance, evidence before user build, unchanged user compilation commands, unchanged field install/run/recovery region, cache anchor, single USER_BUILD, single source restore, new SHA pin. Static comparison does not establish actual Windows compilation or actual binary verification.

## Successful driver reuse (no rebuild)
- Retain original cache anchor 519c78c05c3fd7150df8f7b303c9487e4e9e4275 and tool/config identity, accept successful product marker 73266da3 and new marker.
- Recompare both fixed product trees on host. Require designated old/current client blobs and matching other 43 path/blob/mode entries. Verify all 44 current raw blobs, restore only necessary files, preserve existing sources/intermediates.
- Require original DriverArtifacts_73266da35bff3eb7caa43dc8e16f58c2a69b961a.json and actual cached SYS/INF. Verify original SourceSha, original Release|x64|SdpcmSyntheticTrace=true configuration, matching tool identity, two file hashes and original BuildEvidencePath. Abort at DRIVER_REUSE if absent or mismatch. Driver MSBuild invocation and automatic rebuild fallback removed.
- Original manifest read/copied only. New revision DriverArtifacts_<new SHA>.json separates current SourceSha from actual BuiltSourceSha and records original manifest SHA256/path, original BuildEvidencePath, 43/44 tree basis, file hashes and DriverBuildPerformed=false. Preserve original manifest and unsigned SYS/INF in run-local OriginalDriverArtifacts.json/ReusedDriver, verify copy hashes. Write DriverReuse.json before user build so evidence survives a user compilation failure.
- Compile only PcmReceiver.exe and PcmStep04Test.exe using existing commands (reuse matching new-revision cache if valid). Then retain approved Field sequence: required test signing/CAT only, reuse verified matching signed cache if available, PnP identity/naming/72-frame synthetic P1/P2 and safe recovery. Sign run-local copies; original unsigned driver unchanged. Prior field 03 never reached signing.
- Record actual built source SHA and no driver rebuild in BuildIdentity.json / RunStatus.json. Retain previous failure records/raw evidence and safety conditions.

## Reviewer restart command
After reviewer approval, designer/reviewer runs once on existing isolated host with original R20 recovery package, lab signing and other audio stopped. Retain [field scope](FIELD_MINIMUM.md) and approval prerequisites. Use this pinned script instead of the previous SHA invocation.

```powershell
& {
    $rev = '68505bc6c483400f80f53bbcd42a8e34d1c210d2'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '42b5f7b1cc84e17d7afaba4eca3e76bf5959740e') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

Implementer has not performed actual Windows/PowerShell compilation or execution, actual cached SYS/INF hash validation, signing/installation/measurement. Reviewer confirms actual C2872 resolution and both EXEs, successful driver identity and subsequent test. D-STEP04-07 OPEN and STEP04 HOLD; previous D-STEP04-04/05/06 PASS retained. No STEP05 start. STEP09 final build retained.
