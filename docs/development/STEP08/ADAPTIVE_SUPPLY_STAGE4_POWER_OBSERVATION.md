# STEP 08 WPR Power pre-playback observation review request

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_KO.md)

`D0-Diagnostic` prepares one installation observation of the same Exclusive candidate. The existing package and D3 device-count, online, idle and ownership predicates are retained. Field execution awaits approval. [Independent findings and correction](https://github.com/jjh212/SoundDevice/blob/546cf871dd35063b0001c6be15ab0876332431ec/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_INDEPENDENT_REVIEW_KO.md) · [Pinned correction diff](https://github.com/jjh212/SoundDevice/commit/e70b293af2d6c1bb205dc82795d9e9c2e521ffa5) · [Offline evidence](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_EVIDENCE.json)

1. Check existing WPR and potentially conflicting kernel sessions. A conflict or unverified session state blocks installation. After starting the uniquely named Power recording and writing its first marker, recheck binding, active sessions, default output roles, format, ASIO ownership and ASIO registration. A failed recheck blocks the install journal and the candidate update. Only that run's recording is stopped. [WPR status and instance options](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options#instancename)
2. Record installation request and return, binding and endpoint confirmation, and D3 query and decision using UTC and QPC in `PowerTimeline.csv`. Record WPR trace start and pre-rollback anchors with UTC and QPC. Retain the installed identity, endpoint topology and `PostInstallD3.json`. The observation branch has no candidate playback, ASIO registration or PCM session call.
3. After installation starts, the existing rollback runs regardless of the gate decision, identity failure, trace failure or timeout. Each WPR client call is bounded. The 180-second observation limit is checked between stages. Installation or rollback operations already in flight run to completion. The existing synthetic PCM verification runs on the restored package. A recovery hold retains its journal and error.
4. Publish the private Full archive with any available `Power.etl`, timeline, target identity and rollback evidence. Record `EtlPreserved`, start and end marker status, collector verification, and final ETL header loss separately. A failed end marker or unverified collector counts gives `CAPTURED_UNVERIFIED` even with zero header loss. The cause stays `INCONCLUSIVE` pending target Device Dstate correlation.

The 26 mocked scenarios passed. Seven post-trace readiness failures covered binding, active sessions, default roles, format, ASIO ownership, ASIO registration and a failed settings read. Each stopped its own trace with zero installation or rollback calls. Failed end marker, failed collector status and missing collector counts each preserved the ETL, recorded `CAPTURED_UNVERIFIED` and retained rollback and Full archive evidence after installation. Temporary Git publication and fresh checkout verified 22 originals across the active-session change, end-marker failure and collector-query failure. The 12 existing D3 fixtures passed, as did read-only preflight for 21 inputs and eight dispatches.

## Pinned command

The default runs the offline fixture and input checks. After independent approval, set `$runObservation = $true` in an elevated PowerShell on the isolated host and execute once. If publication alone fails, keep `$runObservation = $false` and set `$publishRun` to the existing run ID.

```powershell
& {
    $runObservation = $false  # After independent approval, set to $true for one diagnosis
    $publishRun = ''          # After a publication failure, use the same PUBLISH_RUN ID
    if ($runObservation -and $publishRun) { throw 'Choose one diagnosis or publish-only retry' }
    $rev = 'e70b293af2d6c1bb205dc82795d9e9c2e521ffa5'
    $dir = Join-Path $env:TEMP ('SDD0Runner-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '860d4c868c44ffa9e3f14739030199d2b89622f9'
        'Invoke_STEP08_A06_Field.ps1' = 'd1be8743bc43addbcd9ea501b97bd43f0ab891b8'
        'Stage4PowerObservation.ps1' = '2c77e0a982f9fb08af94144cf752945377145b9f'
        'Test_STEP08_Stage4PowerObservation.ps1' = '657ed8de54080623f6650716da666e1a4cf2efb0'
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
