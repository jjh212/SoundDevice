# STEP 08 Stage 4 field preflight review request

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_FIELD_PREPARATION_KO.md)

The Stage 3 candidate binaries and matching build logs are pinned in the approved private repository. Candidate product sources, SYS files and DLLs retain their Stage 3 identities. This request covers the runner, offline checks and field comparison scope. Signing, installation and playback have not run. [Independent instruction](https://github.com/jjh212/SoundDevice/blob/ed402122340627fc07252d5a814cac8c58e3f996/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_INDEPENDENT_REVIEW.md) · [Binaries, INF files, original build logs and hashes](https://github.com/jjh212/SoundDevice-Evidence/tree/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4/inputs) · [Pinned observers and recovery tools](https://github.com/jjh212/SoundDevice-Evidence/tree/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4/helpers) · [Preflight evidence](ADAPTIVE_SUPPLY_STAGE4_PREFLIGHT_EVIDENCE.json)

Independent review verified all 21 input identities. The revised runner puts WASAPI P1 ETL and P2 binary data, ASIO host and independent consumer PCM, available P0 and metadata in the lossless Full archive. Shared cases also preserve the generated WAV. [Independent follow-up](https://github.com/jjh212/SoundDevice/blob/e6ecb6a76fe734d6e5ee5b53c0401d14f1afcfee/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_INDEPENDENT_PREFLIGHT_REVIEW.md)

| Field case | Candidate and 30-second test | Comparable reference |
|---|---|---|
| `ASIO` | Fixed R3 kernel and ASIO ON DLL. The established controlled host requests 48 kHz/32 frames and compares generated PCM, P1, independent P2 and normal terminal. It records final scheduling debt after stopping. | The paired `ASIO-Fixed` control uses the same host and kernel with the OFF DLL where needed. Prior A04 eight-rate passes carry forward. |
| `Exclusive` | Exclusive candidate SYS, 48 kHz/32-frame request, and the established R3 synthetic PCM, P1/P2 and terminal checks. | Use the equivalent interval in the approved R3 evidence. The paired `Exclusive-Fixed` build is available to resolve a comparison gap. |
| `Shared-App` | Shared candidate SYS. Keep Windows default output on another device and select Sound Device explicitly in foobar2000 shared output. Loop the runner's generated PCM and record actual routing, engine period before and after, and P1/P2. | Inherit the SH01 common-engine and SH03 48/32 evidence. Changes in observed boundary, actual H or load limit direct comparison. |
| `Shared-Windows` | Same shared candidate SYS and clip. Chrome follows the Windows default output to Sound Device. Record the actual client session and Windows roles. | Inherit the common-engine passing evidence. Keep the improvement decision `OPEN` if a comparable Windows default-output fixed run is unavailable. |

[Prior passing evidence](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md) · [SH03 independent field result](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) · [Candidate source and exact changes](ADAPTIVE_SUPPLY_STAGE3_RESULT.md)

The reference remains a 32-frame minimum at 48 kHz with proportional scaling and S=H for the supplied H. Request the scaled target when the host exposes that control and keep the period the host supplies. A controlled host rejection with no actual host period is recorded as unsupported. Shared client request, Windows engine period, P1 and delivered record length require their own observations. Mark an invisible client request `HOST_REQUEST_NOT_OBSERVED`. Existing passing conditions carry forward without a separate repeat suite.

This candidate evaluates adaptive debt repayment and advance wake at actual S=H. The newer exclusive policy prioritizes renegotiation and uses variable S=kH if renegotiation is unavailable. The newer shared policy selects the connection period using adaptive trials. Those connection policies require separate implementation and validation evidence. The shared `--sh-capability` call reports the current period. [Current connection policy](https://github.com/jjh212/SoundDevice/blob/a754bef4252746ac9c02ccc4050938c90a976612/README_KO.md#목적함수-및-우선순위)

## Evidence and review

- The pinned source scenarios exercise both WASAPI versions of the same controller and the real ASIO scheduler. They distinguish multipliers 2, 2, 2 and 1 over consecutive qualified observations, fixed fallback after rejection, renewed limitation, and a new epoch. The ASIO scenario covers both T/8 and T/4, safety and reset. This establishes the fixed scenario sequence.
- Join sampled WASAPI B90 to B55 repayment and B62 advance wake by generation and packet where available. The ASIO controlled host records real P1/P2 cadence and driver debt at stop. Runtime transitions that these sampled or aggregate diagnostics cannot distinguish remain `NOT_MEASURED`. The shared candidate predates R3 D3 queries, so the shared route gate uses verified sessions and the PCM observer.
- Evaluate P01 first with complete PCM, format, frame counts, sequence, continuity and normal terminal. Keep startup, transition, shutdown and final scheduling debt visible. Reconstruct WASAPI debt from complete B53 additions and B55 repayments through shutdown. Read ASIO debt from `R3Stats.txt` for the same controlled host session. Keep PCM equality `OPEN` at any boundary without independent source bytes.
- Within each uninterrupted epoch use adjacent QPC differences at P1 and P2, with the previous actual block's expected period T=H/rate. Report sample count, p50/p95/p99, maximum interval, absolute deviation from T and counts below 0.5T and above 1.5T. These bins describe the result. Compare CPU and peak working set/private bytes at the same boundary and window. Mark P0-dependent values `NOT_MEASURED` when P0 is unavailable.

## Pinned command

An empty case checks remote bytes, fixed transitions and all seven dispatch input sets with no signing, installation or playback. After independent preflight approval, select one case and use the same block in elevated PowerShell. The two shared cases use the generated WAV and the route guidance. The runner verifies the signer, package and catalog, uses the existing driver lock and recovery journal, then verifies the restored binding, routes and format. If a recovery remains open, run `Recover` with the same field root. The shared candidate requires a verified inactive route before rollback.

```powershell
& {
    $case = ''  # ASIO, Exclusive, Shared-App, Shared-Windows; controls: ASIO-Fixed, Exclusive-Fixed; recovery: Recover
    $publishRun = ''  # Set PUBLISH_RUN here to retry publication only
    if ($case -and $publishRun) { throw 'Select a field case or a publish-only run ID' }
    $rev = 'a7b9cd94797b857e486382e5a3f73cc8005caac9'
    $dir = Join-Path $env:TEMP ('SoundDevice-Stage4Runner-' + [guid]::NewGuid().ToString('N'))
    $paths = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '748151c5e8f1bc9631a1b3f675682ed12e514924'
        'Invoke_STEP08_A06_Field.ps1' = '98f3f85e14863071fe53eaa39af313ac7dac5f65'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $files = @($paths.Keys | ForEach-Object { "docs/development/STEP08/$_" })
    $zip = Join-Path $dir 'Runner.zip'
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @files
    if ($LASTEXITCODE) { throw 'Runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    $package = Join-Path $dir 'docs/development/STEP08'
    foreach ($name in $paths.Keys) {
        $actual = git hash-object --no-filters -- (Join-Path $package $name)
        if ($LASTEXITCODE -or $actual -cne $paths[$name]) { throw "Runner blob mismatch: $name" }
    }
    $script = Join-Path $package 'Invoke_STEP08_AdaptiveStage4Preflight.ps1'
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -PublishRun $publishRun }
    elseif ($case) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -FieldCase $case }
    else { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -CheckTransitions -CheckFieldInputs }
    if ($LASTEXITCODE) { throw "Stage 4 command exited with $LASTEXITCODE" }
}
```

The field command publishes the Full archive in parts of up to 48 MiB to the approved private Git remote. It fetches the result into a fresh checkout and verifies every part, raw file list and status file, then prints the verified `REMOTE_EVIDENCE` commit link. Extract starting at `Full.7z.001` and use `Full.7z.Files.csv` to verify the raw P01 files before analysis.

After a publication interruption, use the same field host. Enter the printed `PUBLISH_RUN` ID in `$publishRun` and leave `$case` empty. The publish-only path uses the retained snapshot and its recovery state, verifies existing parts and sends the missing parts. It needs no repeated field trial or manual file transfer.

The mock upload was interrupted after the first batch. The publish-only retry and another call with the same ID returned the same final commit. All 15 remote archive parts were fetched, and all six extracted source files matched their sizes and hashes. Live signing, installation and playback await independent preflight approval. [Private mock Full evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/470d7018f7f123283e747a5d53cdef1f63796925/step08/adaptive-stage4/results/MockP01_20261216-192000_91c2d8a5/4a4b67a83e5fe2eb) · [Mock verification record](ADAPTIVE_SUPPLY_STAGE4_REMOTE_P01_EVIDENCE.json)
