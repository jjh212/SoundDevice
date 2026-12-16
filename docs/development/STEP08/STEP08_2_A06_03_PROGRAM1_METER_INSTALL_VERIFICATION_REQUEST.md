# STEP 08.2 A06-03 Program 1 meter installer verification request

[한국어](STEP08_2_A06_03_PROGRAM1_METER_INSTALL_VERIFICATION_REQUEST_KO.md)

Please independently verify **Program 1**, the measurement tools installer for the existing 32-frame ASIO configuration of A06-03 run `A06-03_20261216-212517_dc0bd594`. It verifies the registered DLL, backups and recovery journal and installs the two pinned measurement binaries into `Preferred32Support`. It reuses files that already match and returns failure before overwriting unexpected destination bytes. It uses the registered 32-frame candidate. If the candidate differs, the installer reports failure. [Pinned designer directive](https://github.com/jjh212/SoundDevice/blob/f165f5e0efa0fdf3f017f76af6df1395594c6610/docs/development/STEP08/STEP08_2_A06_03_STOP_EVIDENCE_DIRECTIVE.md) · [Installer and test source](https://github.com/jjh212/SoundDevice/commit/d146ff16bd8d78808b5ce9eb454de407c271cb62)

Program 1 reports completion and exits without waiting for input or invoking playback or stop detection, ETW, reception, or measurement. Program 2 and the suspended closure-instrumentation draft are outside this change. The installer uses the existing SYS, INF, CAT and ASIO registration.

## Pinned installation command

After field approval, run in **64-bit Windows PowerShell** with write access to the existing installation. Set `$checkOnly = $true` for independent no-install verification. Program 1 returns `PROGRAM1_INSTALL=PASS` and exit code 0 on success, or `PROGRAM1_INSTALL=FAIL REASON=...` and exit code 1 on failure.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $env:GIT_TERMINAL_PROMPT = '0'
    $env:GCM_INTERACTIVE = 'never'
    $revision = 'd146ff16bd8d78808b5ce9eb454de407c271cb62'
    $path = 'docs/development/STEP08/Install_STEP08_2_A0603Meter.ps1'
    $blob = 'a3ef9da99669ff543aa04ac7b16438f8566f4d03'
    $checkout = Join-Path $env:TEMP ('SDA0603Program1-' + [guid]::NewGuid().ToString('N'))
    function Invoke-PinnedGit {
        & git.exe @args
        if ($LASTEXITCODE) { throw "Git failed (exit $LASTEXITCODE)" }
    }
    Invoke-PinnedGit init --quiet $checkout
    Invoke-PinnedGit -C $checkout fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
    if ((Invoke-PinnedGit -C $checkout rev-parse FETCH_HEAD) -cne $revision) { throw 'Wrong installer revision' }
    Invoke-PinnedGit -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- $path
    $installer = Join-Path $checkout $path
    if ((Invoke-PinnedGit hash-object --no-filters -- $installer) -cne $blob) { throw 'Wrong installer blob' }
    $installerArgs = @()
    if ($checkOnly) { $installerArgs += '-CheckOnly' }
    powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer @installerArgs
    if ($LASTEXITCODE) { throw "Program 1 failed (exit $LASTEXITCODE)" }
}
```

## Identity and no-install verification

The private candidate source is `69986038c10e650b687e7f1f7deb63a7a7fddb2e` and the input commit is `9750747baf9c866dee7a196616f30f9f59de7eb4`. [Private artifact manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)

| Artifact | SHA-256 |
| --- | --- |
| Registered `SoundDeviceAsio.dll` | `3D14BE801635A21D0269E57FD3DC8AD846AE20DC1BCD09F54E07E842302EE44B` |
| `A0603Capture.exe` | `8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C` |
| `Read_A0603StartupTrace.exe` | `852BC5D288658BA40E5E97714CD7169464C002A556014AF1E9EEECB2FF00C950` |

- The pinned no-install command returned `PROGRAM1_CHECK=PASS MISSING=0`. The SHA-256 digests of all 18 checked files matched before and after, including the existing DLL, two backups, recovery journal and capture support files.
- Seven temporary-directory cases passed in Windows PowerShell 5.1. Installing two files, reusing both files, filling one missing file, and checking without installation returned exit code 0. Unexpected destination bytes, a modified input, and a registration mismatch returned exit code 1. The real install functions used the pinned remote artifacts. The temporary test substituted only the run lookup and package location. Standard input remained open and every child exited without input.
- Field installation remains unexecuted. The verification log is pinned in private Git. [Verification log](https://github.com/jjh212/SoundDevice-Evidence/blob/e22d028c1ad900741a65e02e9bb66513184a938b/step08/a06-03/program1-meter-install/offline/InstallerChecks.json)
