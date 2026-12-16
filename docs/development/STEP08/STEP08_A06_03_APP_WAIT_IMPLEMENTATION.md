# Ordinary A06-03 app-wait and two-Enter implementation review

English | [한국어](STEP08_A06_03_APP_WAIT_IMPLEMENTATION_KO.md)

Only the ordinary A06-03 app wait may continue when the device, route, reservation, D3 and PCM evidence all establish idle offline state. Call errors, device-count mismatch, revocation, competing ownership and contradictions are rejected. After the new playback Enter, the runner opens `GateQpc` once when the sole device is online and the D3 ASIO generation, designated full player path and observed PID, loaded pinned DLL, and fresh 48 kHz P2 from the same epoch/session are verified. If startup is still valid after the second Enter, retain that Enter and sample the technical gates for up to 10 seconds. Late fresh P2 can admit the same window without another action. A timeout ends the attempt without opening the window. Keep the 32-frame request unobserved when there is no request evidence and record the actual H/S. [Final instruction](https://github.com/jjh212/SoundDevice/blob/740ae6354bc9b534ab0b09abc2f64714ed43ea47/docs/development/STEP08/STEP08_A06_03_APP_WAIT_PROCEDURE_INDEPENDENT_REVIEW_KO.md#설계자-안내와-enter-확인) · [Actual diff](https://github.com/jjh212/SoundDevice/commit/a025c1c2d094597eb05a34bcd2daf4dfd2522e2c)

When the 30-second window finishes or is interrupted, the runner sends a normal Stop only to confirmed test playback. The single foobar2000 instance must still match the full path, PID and Windows session. The current D3 generation, ASIO epoch/session and fresh P2 must match the test before invoking the same executable with `/stop`. The existing rollback and Full publication follow a short reservation release check. Already ended playback receives no Stop. A changed session or failure of a recovery guard retains HOLD and the journal. A short window is recorded as incomplete and the WAV is never replayed. [foobar2000 Stop command](https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3ACommandline_Guide)

The journal for a new run records its installed candidate binding, topology-matched endpoint and the pinned DLL path originally used for its temporary registration. Automatic rollback and Recover from this revision verify that journal's candidate, registration ownership, signing and route idle state. After normal Stop, the runner reads and releases the endpoint period once and rechecks the strict sole-online D3, idle and reservation gates before restoring the original binding. The existing path checks the recovery receipt, synthetic PCM and journal release. Use this path for a new run of this revision. The previous run's one-time recovery command is pinned to that previous journal. [Prior independent recovery PASS](https://github.com/jjh212/SoundDevice/blob/a5ae480f37bfafcdba5e95a90fb0286d8abbda40/docs/development/STEP08/STEP08_A06_03_ORDINARY_RECOVERY_PASS_KO.md)

The no-install check covered both idle input waits, discarding buffered Enter, one admission for late P2 after the same Enter, zero admissions on startup timeout or failed technical checks, Q cancellation, rejection on session change and early completion, one targeted Stop after a completed mock 30-second window, and source order through restore and publication. The mock rollback retained the journal and registration with offline D3 and reached PCM, final binding and journal clearance with valid online idle state. This revision did not install, play, send a live Stop or restore a live driver. Field command delivery to the player and candidate H/S, P2 and terminal remain to be confirmed on a new approved run. [No-install evidence](STEP08_A06_03_APP_WAIT_IMPLEMENTATION_EVIDENCE.json)

## Two field actions

Use the command below in elevated x64 PowerShell on the isolated host. The already loaded Downloads `Stage4-48k-stereo.wav` is the prepared 60-second 48 kHz stereo PCM file. The runner checks its hash against the generated test fixture. The prepared player has conversion DSP and repeat disabled.

1. When prompt **1/2** appears after temporary registration, choose and apply **ASIO+DSD : DSDPCM (Sound-Device)** in **Preferences → Playback → Output** of `D:\11.Music\foobar2000-DarkOne\foobar2000.exe`. Leave playback stopped and press **Enter** once in the elevated PowerShell window.
2. At prompt **2/2**, play the prepared Downloads WAV from the beginning **once**, then press **Enter** once in PowerShell. On a player error use Q or X to abort. The runner handles measurement, verified Stop, rollback and Full publication. There is no further confirmation or manual timer.

## Pinned command

The default is a no-install verification. Set `$runField = $true` once after new independent field approval. If a new journal from this revision remains on recovery HOLD, set `$recover = $true` only for the approved recovery. If publication alone fails, keep both flags false and set `$publishRun` to the same run ID.

```powershell
& {
    $runField = $false
    $recover = $false
    $publishRun = ''
    if (($runField -and $recover) -or ($publishRun -and ($runField -or $recover))) { throw 'Choose one field, recovery or publish-only operation' }
    $rev = 'a025c1c2d094597eb05a34bcd2daf4dfd2522e2c'
    $dir = Join-Path $env:TEMP ('SDA0603-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = 'f8c62dc51581866c35f1abd1c30d58c21e029a03'
        'Invoke_STEP08_A06_Field.ps1' = 'a6b5afea12d28b3c14c324b3d0658c5a358a1b26'
        'Test_STEP08_A0603AppWait.ps1' = '50f667a3041e22116782bc4a301a6436075015af'
        'Test_STEP08_PostInstallD3Evidence.ps1' = '46befb7a5fc56b745f48db578aa93060fa35f479'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $zip = Join-Path $dir 'Runner.zip'
    $paths = @($blobs.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $blobs.Keys) {
        if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $blobs[$name] -or $LASTEXITCODE) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -PublishRun $publishRun }
    elseif ($recover) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase Recover }
    elseif ($runField) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 }
    else {
        foreach ($caseName in 'A06-03','Recover') {
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase $caseName -CheckFieldInputs -OutputRoot (Join-Path $dir "Inputs-$caseName")
            if ($LASTEXITCODE) { throw "$caseName no-install staging failed" }
        }
        foreach ($name in 'Test_STEP08_A0603AppWait.ps1','Test_STEP08_PostInstallD3Evidence.ps1') {
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/$name") -OutputRoot (Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($name)))
            if ($LASTEXITCODE) { throw "No-install fixture failed: $name" }
        }
        Write-Host "NO_INSTALL_EVIDENCE=$dir"
    }
    if ($LASTEXITCODE) { throw "Ordinary A06-03 command exited with $LASTEXITCODE" }
}
```
