# STEP 08 WPR Power pre-playback observation review request

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_KO.md)

`D0-Diagnostic` prepares one installation observation of the same Exclusive candidate. The candidate package and existing D3 device-count, online, idle and ownership predicates are retained. This submission covers runner preparation and offline verification. [Independent instruction](https://github.com/jjh212/SoundDevice/blob/58f410adf074b76fd5aaca9e66ae23ac53e47f67/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE_INDEPENDENT_REVIEW_KO.md) · [Pinned runner diff](https://github.com/jjh212/SoundDevice/commit/a8f192951f031a86a88b9fc6847799af0c29d00c) · [Offline evidence](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_EVIDENCE.json)

1. Check existing WPR and potentially conflicting kernel sessions. A conflict or unverified session state blocks installation. Start Power recording to a file under a unique name. Stop and cancel requests target that instance. [WPR status and instance options](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options#instancename)
2. Record installation request and return, binding and endpoint confirmation, and D3 query and decision using UTC and QPC in `PowerTimeline.csv`. Record WPR trace start and pre-rollback anchors with UTC and QPC. Retain the installed identity, endpoint topology and `PostInstallD3.json`. The observation branch has no candidate playback, ASIO registration or PCM session call.
3. After installation starts, the existing rollback runs regardless of the gate decision, identity failure, trace failure or timeout. Each WPR client call is bounded. The 180-second observation limit is checked between stages. Installation or rollback operations already in flight run to completion. The existing synthetic PCM verification runs on the restored package. A recovery hold retains its journal and error.
4. Publish the private Full archive with any available `Power.etl`, trace status, loss counts, timeline, target identity and rollback evidence. The runner checks collector counters and the final ETL header and distinguishes missing, lost and unverifiable trace data. The cause stays `INCONCLUSIVE` pending target Device Dstate correlation.

Sixteen mocked scenarios covered normal and rejected gates, identity and timeout failures, loss, missing ETL, stop failure and recovery hold. Default and named trace conflicts, unverified status, start failure, partial start and missing start marker blocked installation. Full archive contents were checked in every scenario. A temporary Git publication and fresh checkout reproduced six diagnostic and recovery files. The 12 existing D3 fixtures passed, as did read-only preflight for 21 inputs and eight dispatches.

## Pinned command

The default runs the offline fixture and input checks. After independent approval, set `$runObservation = $true` in an elevated PowerShell on the isolated host and execute once. If publication alone fails, keep `$runObservation = $false` and set `$publishRun` to the existing run ID.

```powershell
& {
    $runObservation = $false  # After independent approval, set to $true for one diagnosis
    $publishRun = ''          # After a publication failure, use the same PUBLISH_RUN ID
    if ($runObservation -and $publishRun) { throw 'Choose one diagnosis or publish-only retry' }
    $rev = 'a8f192951f031a86a88b9fc6847799af0c29d00c'
    $dir = Join-Path $env:TEMP ('SDD0Runner-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '860d4c868c44ffa9e3f14739030199d2b89622f9'
        'Invoke_STEP08_A06_Field.ps1' = '42eed5ec1c08461ae412f56df72aa1131e9748ae'
        'Stage4PowerObservation.ps1' = '2497bcb342db7736cbbfab2050583200774d6c71'
        'Test_STEP08_Stage4PowerObservation.ps1' = '4835a3d36e2cb03117ab55089c84eff720dee0ae'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $zip = Join-Path $dir 'Runner.zip'
    $paths = @($blobs.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Raw runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $blobs.Keys) {
        $actual = git hash-object --no-filters -- (Join-Path $dir "$base/$name")
        if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -PublishRun $publishRun }
    elseif ($runObservation) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -FieldCase D0-Diagnostic }
    else {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/Test_STEP08_Stage4PowerObservation.ps1")
        if ($LASTEXITCODE) { throw 'Power observation offline tests failed' }
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -FieldCase D0-Diagnostic -CheckFieldInputs
    }
    if ($LASTEXITCODE) { throw "Power observation command exited with $LASTEXITCODE" }
}
```
