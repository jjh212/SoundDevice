# Reverification request for the A06-03 foobar2000 ASIO 48 kHz preferred-32 candidate and field commands

[한국어](STEP08_A06_03_ASIO_48K_PREFERRED_32_VERIFICATION_REQUEST_KO.md)

The corrected command blocks are identical in both languages. The pinned bootstrap passed in check-only mode with matching existing DLL and recovery journal hashes before and after.

Please verify whether the 32-frame preference produces a 32-frame connection in the designated portable foobar2000 DarkOne using `ASIO+DSD : DSDPCM (Sound-Device)`. Field execution follows independent approval. Carry forward the successful 48 kHz, 30-second `H=S=128f` baseline. [Corrected designer directive](https://github.com/jjh212/SoundDevice/blob/a0aa5aff6b1e5ef629154b78998655e73965603f/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_VALIDATION_ORDER_KO.md) · [128-frame baseline verdict](https://github.com/jjh212/SoundDevice/blob/dbe7456c9850151fcf9623a0ace5f2dcda3a9bac/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

## Pinned candidate and implementer checks

- Public runner `7580feda8fd70be7cd72b21c87e63838822fcc30` and private source `69986038c10e650b687e7f1f7deb63a7a7fddb2e`. Built Release x64 with MSVC 19.51.36260.0, Windows SDK 10.0.28000.0 and the existing hash-pinned ASIO SDK 2.3.5. At 48 kHz the candidate reports a 32-frame minimum and preference and accepts valid host-selected H. ETW records reported buffer limits, `createBuffers` requests and return values, and start results in the DLL-owning process. [Public runner](https://github.com/jjh212/SoundDevice/commit/7580feda8fd70be7cd72b21c87e63838822fcc30) · [Private candidate source](https://github.com/jjh212/SoundDevice-Evidence/commit/69986038c10e650b687e7f1f7deb63a7a7fddb2e) · [Binary manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)
- An unregistered DLL test confirmed the minimum and preference of 32 frames at 48 kHz, accepted requests for 32 and 128 frames, rejected 31, and retained the 128-frame preference at 96 kHz. Six candidate and six baseline replacement mocks, 13 producer-selection cases, synthetic supply and transport tests, and ETW start, stop, and decode passed. Synthetic P2 distinguished a 32-frame 30-second window, host selection of 128 frames, early stream end, and discontinuity. Existing DLL and recovery journal hashes matched before and after the remote-input check. [Private implementer evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/0ea1a64f11ed25d6fdd0a17a94c9fc52f948e474/step08/a06-03/preferred32/offline)
- Field DLL replacement, designer WAV playback, foobar2000 negotiation, 30-second P2 stability and conditional renegotiation remain unexecuted.

## Candidate DLL preparation and designer playback

After independent approval, close the designated foobar2000 and its ASIO host normally and run the block in **64-bit administrator Windows PowerShell**. Set `$checkOnly = $true` for the no-install verification. Field preparation uses the existing SYS, INF, and CAT binding and registry path. It backs up the user-mode DLL, replaces it at the same path, and starts the negotiation trace. The existing stage 1 driver installation carries forward.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $revision = '7580feda8fd70be7cd72b21c87e63838822fcc30'
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        "$base/A0603Preferred32.ps1" = '815b745b4ec641d4cbe8ccfd0b5c66ceae0a13b9'
        "$base/Prepare_STEP08_A0603Preferred32.ps1" = '58ee4e09fe4ff6744b5d81158ed13a346788e58a'
        "$base/Invoke_STEP08_A06_Field.ps1" = '8fd7e22898770fc225f519ef1227c2d0505e7b1d'
        "$base/Invoke_STEP08_A0603LiveCapture.ps1" = 'fe17f751939b91133057e186682c3ac706577fa4'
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
    if ((Get-FileHash -LiteralPath $entry).Hash -cne '3D071E7551905128A49B550352F69D720890C3C6F284FCE45783B890370D671C' -or
        (Get-FileHash -LiteralPath $helper).Hash -cne '3E77F2416ECD48D50B09D1A351CDD533A0F1EC6651F77C0479BC94318B78296C') {
        throw 'Candidate capture runner identity mismatch'
    }
    $captureArgs = @('-RunRoot', $run, '-Preferred32')
    if ($playbackFailed) { $captureArgs += '-PlaybackFailed' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry @captureArgs
    if ($LASTEXITCODE) { throw "Candidate capture exited with $LASTEXITCODE" }
}
```

## Verdicts from the same capture

`Preferred32Result.json` and console output record `ConnectionStatus`, `CaptureStatus`, and `SupplyStability`. The collector's `CAPTURE=PASS` describes its capture result. The corrected classifier reproduces the independent 5-second fault with 45,000 sequential records and 1,440,000 frames. It records `CONNECTED_32F`, `COMPLETE_WINDOW`, and `UNSTABLE`, with 5,000.6667 ms maximum spacing and 5,000 ms end lag at both boundaries. [Independent HOLD](https://github.com/jjh212/SoundDevice/blob/8b4907648d7f3ade20f44c715fc3fbff6d4130c6/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_INDEPENDENT_REVIEW_KO.md)

- `CONNECTED_32F` requires the verified DLL owner's 48 kHz minimum and preference of 32f, actual successful `createBuffers(32)`, and the matching P2 epoch and H/S. A different negotiated H is `HOST_SELECTED_OTHER_H`. Its capture and timing verdicts are still recorded.
- `COMPLETE_WINDOW` at 32f requires the normal complete-window indication and 45,000 sequential P2 records totaling 1,440,000 frames in one epoch at `H=S=32f`. A normal early end yields `INCOMPLETE_WINDOW`. Abnormal termination yields `CAPTURE_FAILED`.
- The diagnostic timing screen uses the existing 2T interval and span-drift rules with actual `T=H/48000`. It records P1/P2 counts strictly above 2T, maximum gaps, QPC bounds and signed end offsets. End offset is elapsed first-to-last QPC time minus the nominal time for the same frame span. A completed window within the screen is `STABLE_WINDOW`. A temporary overrun with recovery is `REVIEW_REQUIRED`, consistent with prior ASIO approval of recovered excursions. Positive end lag above 2T in a complete window or an abnormal terminal yields `UNSTABLE`. A normal short window yields `NOT_ESTABLISHED`. The offset is an observed timing measurement. Internal scheduler debt and fault attribution require their own evidence. [Clock screen definition](https://github.com/jjh212/SoundDevice/blob/7bf4eadc11b0f15514c4ecea338a3488fa5fc634/experiments/common/CSV_SCHEMA.md#clock) · [A04 ASIO approval with recovery](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · [A05 application timing](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A05_30S_INTEGRATED_RESULT_KO.md)
- `PASS_32F_WINDOW` requires a verified 32f connection, complete capture, and `STABLE_WINDOW`. `LargerHostPeriodReview=true` requires a verified 32f connection and observed instability. The command leaves `Renegotiation=NOT_REQUESTED`. A later reinitialization request, host response and actual new `createBuffers`, epoch and P2 H/S each require evidence.

Eight Windows PowerShell synthetic cases passed, including exact 2T, one QPC tick over 2T with recovery, a P2-only gap, the 5-second interruption, early and abnormal termination, and stable and unstable 128f. [Pinned regression test](https://github.com/jjh212/SoundDevice/blob/7580feda8fd70be7cd72b21c87e63838822fcc30/docs/development/STEP08/Test_STEP08_A0603Preferred32Result.ps1) · [Private synthetic results](https://github.com/jjh212/SoundDevice-Evidence/blob/7039141952ad12b10f60aed67edbb89756047ba6/step08/a06-03/preferred32/offline/TimingVerdictRegression.json)

After the field run, record the verdict and pinned links in public product Git. Preserve PCM, P2, negotiation ETL and CSV, PID identity and result files from `RESULT_DIR` in the approved private SoundDevice-Evidence repository.
