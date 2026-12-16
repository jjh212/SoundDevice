# Verification request for the A06-03 foobar2000 ASIO 48 kHz preferred-32 candidate and field commands

[한국어](STEP08_A06_03_ASIO_48K_PREFERRED_32_VERIFICATION_REQUEST_KO.md)

Please verify whether the 32-frame preference produces a 32-frame connection in the designated portable foobar2000 DarkOne using `ASIO+DSD : DSDPCM (Sound-Device)`. Field execution follows independent approval. Carry forward the successful 48 kHz, 30-second `H=S=128f` baseline. [Corrected designer directive](https://github.com/jjh212/SoundDevice/blob/a0aa5aff6b1e5ef629154b78998655e73965603f/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_VALIDATION_ORDER_KO.md) · [128-frame baseline verdict](https://github.com/jjh212/SoundDevice/blob/dbe7456c9850151fcf9623a0ace5f2dcda3a9bac/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

## Pinned candidate and implementer checks

- Public runner `52209571c24f4a0f825fb621c63f233bba86f8ab` and private source `69986038c10e650b687e7f1f7deb63a7a7fddb2e`. Built Release x64 with MSVC 19.51.36260.0, Windows SDK 10.0.28000.0 and the existing hash-pinned ASIO SDK 2.3.5. At 48 kHz the candidate reports a 32-frame minimum and preference and accepts valid host-selected H. ETW records reported buffer limits, `createBuffers` requests and return values, and start results in the DLL-owning process. [Public runner](https://github.com/jjh212/SoundDevice/commit/52209571c24f4a0f825fb621c63f233bba86f8ab) · [Private candidate source](https://github.com/jjh212/SoundDevice-Evidence/commit/69986038c10e650b687e7f1f7deb63a7a7fddb2e) · [Binary manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)
- An unregistered DLL test confirmed the minimum and preference of 32 frames at 48 kHz, accepted requests for 32 and 128 frames, rejected 31, and retained the 128-frame preference at 96 kHz. Six candidate and six baseline replacement mocks, 13 producer-selection cases, synthetic supply and transport tests, and ETW start, stop, and decode passed. Synthetic P2 distinguished a 32-frame 30-second window, host selection of 128 frames, early stream end, and discontinuity. Existing DLL and recovery journal hashes matched before and after the remote-input check. [Private implementer evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/0ea1a64f11ed25d6fdd0a17a94c9fc52f948e474/step08/a06-03/preferred32/offline)
- Field DLL replacement, designer WAV playback, foobar2000 negotiation, 30-second P2 stability and conditional renegotiation remain unexecuted.

## Candidate DLL preparation and designer playback

After independent approval, close the designated foobar2000 and its ASIO host normally and run the block in **64-bit administrator Windows PowerShell**. Set `$checkOnly = $true` for the no-install verification. Field preparation uses the existing SYS, INF, and CAT binding and registry path. It backs up the user-mode DLL, replaces it at the same path, and starts the negotiation trace. The existing stage 1 driver installation carries forward.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $revision = '52209571c24f4a0f825fb621c63f233bba86f8ab'
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        "$base/A0603Preferred32.ps1" = '3f697f05f3838542885bfccbb0f40ba6a6f12cf1'
        "$base/Prepare_STEP08_A0603Preferred32.ps1" = '58ee4e09fe4ff6744b5d81158ed13a346788e58a'
        "$base/Invoke_STEP08_A06_Field.ps1" = '8fd7e22898770fc225f519ef1227c2d0505e7b1d'
        "$base/Invoke_STEP08_A0603LiveCapture.ps1" = 'ac86f87ace72452d3f465065d06e802715a1d046'
    }
    function GitPinned {
        & git.exe @args
        if ($LASTEXITCODE) { throw 'Pinned Git operation failed' }
    }
    $root = Join-Path $env:TEMP ('SDA0603Runner-' + [guid]::NewGuid().ToString('N'))
    GitPinned init --quiet $root
    GitPinned -C $root fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
    if ((GitPinned -C $root rev-parse FETCH_HEAD) -cne $revision) { throw 'Unexpected runner commit' }
    $paths = @($blobs.Keys)
    GitPinned -C $root -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
    foreach ($path in $paths) {
        if ((GitPinned hash-object --no-filters -- (Join-Path $root $path)) -cne $blobs[$path]) {
            throw "Runner blob mismatch: $path"
        }
    }
    $runner = Join-Path $root "$base/Prepare_STEP08_A0603Preferred32.ps1"
    $runnerArgs = @()
    if ($checkOnly) { $runnerArgs += '-CheckOnly' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @runnerArgs
    if ($LASTEXITCODE) { throw "Candidate preparation exited with $LASTEXITCODE" }
}
```

After `PREFERRED32=READY`, the designer reopens the designated foobar2000, selects the designated ASIO+DSD output and plays `Stage4-48k-stereo.wav` from Downloads once from the beginning.

## Stage 2 during playback

Run this separate block in **64-bit administrator Windows PowerShell** in the same Windows user session. If playback fails to start, set `$playbackFailed = $true` to stop and preserve the negotiation trace without starting capture.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $playbackFailed = $false
    $run = 'D:\SoundDeviceLab\STEP08_A06_Field\Runs\A06-03_20261216-212517_dc0bd594'
    $support = Join-Path $run 'Preferred32Support'
    $entry = Join-Path $support 'Invoke_STEP08_A0603LiveCapture.ps1'
    $helper = Join-Path $support 'A0603Preferred32.ps1'
    if ((Get-FileHash -LiteralPath $entry).Hash -cne '5D8C471269FE5643D9A4160BD87694CA7067A9413B245BAF0693B8A6F7FDD039' -or
        (Get-FileHash -LiteralPath $helper).Hash -cne '920E9AD6D3D02B8EAF0BA4C410B3AD16C1781312AD68A509970C4F157FCDEE3F') {
        throw 'Candidate capture runner identity mismatch'
    }
    $captureArgs = @('-RunRoot', $run, '-Preferred32')
    if ($playbackFailed) { $captureArgs += '-PlaybackFailed' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry @captureArgs
    if ($LASTEXITCODE) { throw "Candidate capture exited with $LASTEXITCODE" }
}
```

`PREFERRED32=PASS_32F_WINDOW` requires a 32-frame minimum and preference at 48 kHz from the DLL-owning PID, a successful actual `createBuffers(32)`, 45,000 continuous P2 records and 1,440,000 frames with `H=S=32f` throughout the same supply epoch, and a normally completed capture window. Maximum P1 and P2 record gaps are reported. If the host picks a different H, record the request, result and actual P2 H/S. Check whether the host can renegotiate a larger H only after observed 32-frame selection and unstable supply. Record the reinitialization request and actual new `createBuffers`, epoch, and P2 H/S as separate evidence. Variable `kH` is outside this candidate's scope.

After the field run, record the verdict and pinned links in public product Git. Preserve PCM, P2, negotiation ETL and CSV, PID identity and result files from `RESULT_DIR` in the approved private SoundDevice-Evidence repository.
