# STEP 08 A06-03 ASIO capture during playback

Stage 1 passed in run `A06-03_20261216-212517_dc0bd594`. The designated portable foobar2000 showed 48.0 kHz PCM and both channel peaks when playing `Stage4-48k-stereo.wav` through **ASIO+DSD : DSDPCM (Sound-Device)**. Stage 2 passed independent review. [Designer decision and stage 1 verdict](https://github.com/jjh212/SoundDevice/blob/b4b4cc9b42775a62819ca9b74bce2b62df958a79/docs/development/STEP08/SOUND_DEVICE_INSTALL_THEN_LIVE_CAPTURE_POLICY_KO.md)

## One-time capture DLL update

Close the designated player and observers once for the approved DLL update, then run the block in 64-bit administrator PowerShell. Set `$applyCaptureDll = $false` for the no-install input check. The execution policy setting applies to the new Windows PowerShell process only. When `CAPTURE_SUPPORT=READY` appears, start playback in the designated player. The updater verifies the candidate binding, ASIO registration, recovery journal, endpoint and ownership, and backs up the existing DLL. The separately approved `Recover` operation recognizes both pinned DLLs for this journal. [Independent approval and execution policy correction](https://github.com/jjh212/SoundDevice/blob/4bf236bb5ab4a036ba6110f98c864faa8a0f2fe0/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $applyCaptureDll = $true
    $rev = '493cf933acf3d2faab6a6f1533b3525a0dfa2a4f'
    $docs = 'docs/development/STEP08'
    $files = [ordered]@{
        "$docs/Invoke_STEP08_AdaptiveStage4Preflight.ps1" = '60bee063f81716c869611502d058a11757287efd'
        "$docs/Invoke_STEP08_A06_Field.ps1" = '0b008e3c4a5169d08d20bfaef8ab702e932f6fbc'
        "$docs/Invoke_STEP08_A0603LiveCapture.ps1" = '98a132178d3b6cfc81a714d853022ed9441cfd7c'
    }
    $root = Join-Path $env:TEMP ('SoundDevice-A0603-Capture-' + [guid]::NewGuid().ToString('N'))
    function Git { & git.exe @args; if ($LASTEXITCODE) { throw 'Git operation failed' } }
    Git init --quiet $root
    Git -C $root fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ((Git -C $root rev-parse FETCH_HEAD) -cne $rev) { throw 'Runner commit mismatch' }
    $zip = Join-Path $root 'runner.zip'
    $paths = @($files.Keys)
    Git -C $root -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    $tree = Join-Path $root 'runner'
    Expand-Archive -LiteralPath $zip -DestinationPath $tree
    foreach ($path in $files.Keys) {
        if ((Git hash-object --no-filters -- (Join-Path $tree $path)) -cne $files[$path]) { throw "Runner blob mismatch $path" }
    }
    $runner = Join-Path $tree "$docs/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    $preflight = Join-Path $root 'preflight'
    $runnerArgs = @('-OrdinaryA0603', '-FieldCase', 'A06-03-CaptureDll', '-OutputRoot', $preflight)
    if (-not $applyCaptureDll) { $runnerArgs += '-CheckFieldInputs' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @runnerArgs
    if ($LASTEXITCODE) { throw "Capture DLL preparation exited with $LASTEXITCODE" }
    Get-Content -LiteralPath (Join-Path $preflight 'PreflightReceipt.json')
}
```

## Stage 2 command

Select the ASIO output above in the designated player. Play the 60-second WAV from Downloads once from the beginning. As soon as playback has started, run the block in 64-bit PowerShell in the same Windows session. It checks the designated PID and its loaded ASIO DLL and attaches to the PCM session already supplying frames. The command prints the result and exits without installing components or operating the player. If playback fails to start, leave stage 2 unrun and report the playback failure to the verifier.

```powershell
$run = 'D:\SoundDeviceLab\STEP08_A06_Field\Runs\A06-03_20261216-212517_dc0bd594'
$script = Join-Path $run 'CaptureSupport\Invoke_STEP08_A0603LiveCapture.ps1'
if ((Get-FileHash -LiteralPath $script -ErrorAction Stop).Hash -cne '0C9F2D918E85090503C6CFFF2AD9C76B995B83CE6D0752AC083E59CC12AA0DF4') { throw 'Capture launcher identity mismatch' }
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -RunRoot $run
```

The command prints `CAPTURE=PASS` or `CAPTURE=FAIL`, the actual `FRAMES`, and an absolute `FILE` path or `NONE`. The receiver targets 30 seconds or the same stream's normal end. An earlier normal end reports `COMPLETE_AT_STREAM_END` and the actual frame count. Zero frames or a stream or file validation failure reports failure. Partial output is kept when available. The run directory under `Downloads\SoundDevice-A06-03-Capture` contains the WAV, a CSV of per-record H/S, sequence, generation and P1/P2 QPC, and the receipt. Frames supplied before attachment are outside the capture interval.

## Pinned evidence

- The ASIO build source is `a05192a37960883f0504f0b3661bce3aa234b553`. It uses the D3 wake and ownership path verified in stage 1 and opens the optional receiver after the first completed PCM block. The package pins the DLL and standalone receiver sizes and SHA-256. [Pinned source and diff](https://github.com/jjh212/SoundDevice-Evidence/commit/a05192a37960883f0504f0b3661bce3aa234b553) · [Package manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/input/Manifest.json) · [Build and test logs](https://github.com/jjh212/SoundDevice-Evidence/tree/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/offline)
- A real receiver binary reported zero frames and failure before synthetic supply. It then attached to epoch 42 at frame 736, received 34,464 frames at H=S=32, and matched all 275,712 PCM bytes through the normal terminal. The schedule, format and supply regression tests passed. [Synthetic-host receiver receipt](https://github.com/jjh212/SoundDevice-Evidence/blob/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/offline/FixtureReceipt.json)
- The no-install run verified three fixed inputs, five tools and two capture inputs from remote Git. The installed DLL and journal hashes matched before and after. Temporary-file tests rejected a running player, an active endpoint, a reservation at the last recheck, active D3 and a wrong journal. They also checked idle replacement, retry and recovery identity. Live playback and capture with the new DLL await field results. [Pinned runner and diff](https://github.com/jjh212/SoundDevice/commit/493cf933acf3d2faab6a6f1533b3525a0dfa2a4f) · [No-install evidence](STEP08_A06_03_ASIO_LIVE_CAPTURE_OFFLINE.json)

The same install, confirm playback, and capture structure will apply to WASAPI exclusive, app-direct shared, and Windows default shared. This submission covers A06-03 ASIO.
