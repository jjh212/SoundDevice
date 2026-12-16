# STEP 08.2 A06-03 Program 2 measurement verification request

[한국어](STEP08_2_A06_03_PROGRAM2_MEASUREMENT_VERIFICATION_REQUEST_KO.md)

Please independently verify Program 2 for the designated foobar2000 ASIO+DSD session at 48 kHz and `H=S=32f`. It collects at least ten seconds of P1/P2 and PCM and correlates the actual producer terminal, active ASIO Stop result, and final scheduler debt with that stream. Field execution remains unapproved and unexecuted. The existing exact 30-second PCM result carries forward. [Designer directive](https://github.com/jjh212/SoundDevice/blob/815c44fd04579f54b9a607377181ae31d82fbee7/docs/development/STEP08/STEP08_2_A06_03_PROGRAM2_MEASUREMENT_DIRECTIVE.md) · [Public runner](https://github.com/jjh212/SoundDevice/commit/e5878ed683915f834312f809d543503c1966ae14)

Program 2 verifies the designated child ASIO host's PID, executable, and registered DLL at invocation and starts ETW and reception. It reports `MEASUREMENT_START` on the first actual PCM. An ETW event after attachment correlates the PID, instance, epoch, and first received sequence. The output retains the actual `schedule_.stats().debt` at scheduler exit, QPC frequency, raw normal-terminal counters, and active ASIO Stop result. Destructor cleanup and idle Stop are excluded from active Stop evidence. A five-second wait following terminal classifies missing shutdown evidence. Ten seconds and the previous 30- or 37-second limits do not terminate active capture.

## Program 1 before playback

After independent approval, close foobar2000 and its child ASIO host, then run in **64-bit administrator Windows PowerShell**. The installer backs up the previous 32-frame DLL as `SoundDeviceAsio.PreStopEvidence.dll` and stages the instrumented DLL and two tools. It exits upon completion. The public runner is cached for the same Windows user before playback. Use `$checkOnly = $true` for no-install verification.

```powershell
& {
 $ErrorActionPreference = 'Stop'
 $checkOnly = $false
 $env:GIT_TERMINAL_PROMPT = '0'
 $env:GCM_INTERACTIVE = 'never'
 $revision = 'e5878ed683915f834312f809d543503c1966ae14'
 $base = 'docs/development/STEP08'
 $blobs = [ordered]@{
  "$base/Install_STEP08_2_A0603Meter.ps1" = '532e4d12e3fb4d7fe3d261fb7729e1314bc5a321'
  "$base/A0603StopEvidenceKit.ps1" = '8f1a8916ef951167267ae8be3a3f79771a88c3da'
  "$base/A0603StopEvidenceResult.ps1" = '1e054ed961a4319b59dd46f9bea9f08553bd021a'
  "$base/Invoke_STEP08_2_A0603Measurement.ps1" = '1698390cee8e44237332faf4aca28169b2b7d3ee'
 }
 function GitPinned {
  & git.exe @args
  if ($LASTEXITCODE) { throw "Git failed (exit $LASTEXITCODE)" }
 }
 $checkout = Join-Path $env:LOCALAPPDATA "SoundDevice\A0603-Program2\$revision"
 if ($checkOnly) { $checkout = Join-Path $env:TEMP ('SDA0603KitCheck-' + [guid]::NewGuid().ToString('N')) }
 GitPinned init --quiet $checkout
 GitPinned -C $checkout fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
 if ((GitPinned -C $checkout rev-parse FETCH_HEAD) -cne $revision) { throw 'Wrong program revision' }
 $paths = @($blobs.Keys)
 GitPinned -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
 foreach ($path in $paths) {
  if ((GitPinned hash-object --no-filters -- (Join-Path $checkout $path)) -cne $blobs[$path]) {
   throw "Program blob mismatch: $path"
  }
 }
 $file = Join-Path $checkout "$base/Install_STEP08_2_A0603Meter.ps1"
 $options = @('-StopEvidence')
 if ($checkOnly) { $options += '-CheckOnly' }
 powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $file @options
 if ($LASTEXITCODE) { throw "Program 1 failed (exit $LASTEXITCODE)" }
}
```

## Program 2 during WAV playback

After Program 1 completes, select `ASIO+DSD : DSDPCM (Sound-Device)` in the designated foobar2000 and play the existing `Stage4-48k-stereo.wav` once from the beginning. Run the block during playback in **64-bit administrator Windows PowerShell** under the same Windows user. At least ten seconds after `MEASUREMENT_START`, press Stop once in foobar2000. Program 2 saves the shutdown evidence and returns without further console input. Check its status and `RESULT_DIR`.

```powershell
& {
 $ErrorActionPreference = 'Stop'
 $revision = 'e5878ed683915f834312f809d543503c1966ae14'
 $root = Join-Path $env:LOCALAPPDATA "SoundDevice\A0603-Program2\$revision\docs\development\STEP08"
 $blobs = [ordered]@{
  'A0603StopEvidenceKit.ps1' = '8f1a8916ef951167267ae8be3a3f79771a88c3da'
  'A0603StopEvidenceResult.ps1' = '1e054ed961a4319b59dd46f9bea9f08553bd021a'
  'Invoke_STEP08_2_A0603Measurement.ps1' = '1698390cee8e44237332faf4aca28169b2b7d3ee'
 }
 foreach ($name in $blobs.Keys) {
  $path = Join-Path $root $name
  $actual = & git.exe hash-object --no-filters -- $path
  if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Measurement file missing or mismatched: $name" }
 }
 powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File (Join-Path $root 'Invoke_STEP08_2_A0603Measurement.ps1')
 if ($LASTEXITCODE) { throw "Program 2 did not produce complete evidence (exit $LASTEXITCODE)" }
}
```

## Pinned artifacts and preflight

Private instrumentation source `e1b762d519d80899764cbf3a61e9560b0f25cef4`, binary commit `049cd5ef8eeae995e80d0bbe18be8b981a24e6a6`. The setup uses the existing SYS, INF, CAT and scheduling policy. [Private binary manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/049cd5ef8eeae995e80d0bbe18be8b981a24e6a6/step08/a06-03/program2/input/Manifest.json)

| File | SHA-256 |
| --- | --- |
| `SoundDeviceAsio.dll` | `1C52C97A225244D47B2CF9AAB5F8CDA3C8848A2816AEF2D26FC2DA5F3DF6C634` |
| `A0603StopCapture.exe` | `EF8F6C6313423A56BD24252F05160C7CC0E6F059EB0C2705C6D4B5A4D6D7EE42` |
| `Read_A0603StartupTrace.exe` | `E4F8BF1E76482C7BBF8C5C15552A8315D7A60592D10C60B8861B8AA2157C4D82` |

- In the separate no-kernel ASIO fixture, Program 2 started after playback. The 11.5563- and 39.5296-second P1 observations both recorded a normal terminal, active Stop success, measured zero debt, and `EVIDENCE_COMPLETE`. All child processes returned with standard input held open.
- The 2.5168-second early Stop, a real abnormal terminal, and real destructor cleanup each produced `HOLD`. Ten modified-evidence cases also produced `HOLD`, including missing or positive debt, wrong host or epoch, an unresolved final gap over 2T, failed or missing Stop, and a missing terminal. The fixture DLL omits the kernel lease and exercises the existing scheduler, adapter, transport, and ETW paths with the deployment collector and decoder. [Reproducible checks](https://github.com/jjh212/SoundDevice/blob/e5878ed683915f834312f809d543503c1966ae14/docs/development/STEP08/Test_STEP08_2_A0603Measurement.ps1) · [Private preflight evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/3e7dd0467581e5672ee4d167a4a3b71f1fcd698b/step08/a06-03/program2/offline)
- The pinned Program 1 package check and temporary cold replacement, backup, and reuse checks passed. All checked hashes for 18 field files matched before and after. Final adjudication for the designated foobar2000 session belongs to independent field verification. [Private installer and verification evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/3e7dd0467581e5672ee4d167a4a3b71f1fcd698b/step08/a06-03/program2/offline)

- When a DLL replacement is required, Program 1 acquires the guard before writing the support path and releases it when installation finishes. Four fixtures modeled an open host or a failed lock with and without a support directory. DLL, backup, and support paths matched before and after each failure. The replacement held and released the guard, and the seven original Program 1 cases passed. Stop in actual foobar2000 remains unmeasured. [Guard regression log](https://github.com/jjh212/SoundDevice-Evidence/blob/5260a62ed6849de8bca8ea24c9690bfea2a7e8d8/step08/a06-03/program2/offline/ColdGuardRegression.log)
