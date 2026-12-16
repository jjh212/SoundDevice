# Ordinary A06-03 recovery-only review request

English | [한국어](STEP08_A06_03_RECOVERY_ONLY_PERIOD_REVIEW_KO.md)

The fixed Recover attempt for `A06-03_20261216-195417_650f8656` verified the rollback package signature and catalog and stopped at the post-activation ownership guard. The original package update and recovery PCM checks did not run. The journal and the temporary ASIO registration remain. A separate elevated read-only D3 query returned `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`. The reservation event was absent in that Windows session. The existing guard rejects that offline snapshot. [Fixed recovery decision and Full](https://github.com/jjh212/SoundDevice/blob/294a11cbdcda2d5993ffe2ba51a7a60c888d925d/docs/development/STEP08/STEP08_A06_03_PINNED_RECOVER_HOLD_KO.md)

The command pins the specific run, the active journal hash, the installed candidate SYS/INF/CAT, endpoint topology and the original staged DLL recorded by the temporary registration. After foobar2000 and the observers close normally, the runner requires an idle route snapshot, the journal-owned registration and no ASIO reservation. It reuses the R3 endpoint period read and immediate release directly ahead of D3. A successful period read, exactly one online device, `Active=Running=Revoked=0` and no reservation are required before the existing registration cleanup and rollback. An offline device or a failed or unverifiable check stops before the driver update. The existing recovery code clears the journal only after verification of the restored binding, roles, format, synthetic PCM and recovery receipt. Actual app routing and exclusive priority remain separate decisions. [Recovery-only diff](https://github.com/jjh212/SoundDevice/commit/4fe392751cb6fd1273f277ca855cc3ee7584b921)

The fresh fixed command verified the remote runner and original staged bytes without installation. Mock checks rejected an offline device, wrong device count, active owner, running stream, revocation, period call error, surviving process or reservation, and a changed registration path. Whether the period call allows this host to pass the online gate remains unverified. The live recovery branch awaits independent approval. Candidate playback was not run. [No-install evidence](STEP08_A06_03_RECOVERY_ONLY_PERIOD_REVIEW_EVIDENCE.json)

After recovery, review app-selection wait separately from 30-second admission. Log idle offline wait snapshots with UTC/QPC and every D3 field. Keep hard rejection for ambiguous device count, failed D3, contradictory ownership or revocation. Admit the 30-second window only with online state, valid ASIO generation, no running WASAPI, the fixed DLL and foobar2000 PID, and fresh P2 frames. Use the existing window, terminal and rollback checks. This follow-on change is outside the recovery-only diff.

## Pinned recovery command

The default is a no-install check. After independent approval, the designer may set `$runRecovery = $true` once from elevated x64 PowerShell on the isolated host after closing foobar2000 and the observers normally. Publish the resulting Full for the same `PUBLISH_RUN` through the existing `-OrdinaryA0603 -PublishRun` branch. Retry publication alone if it fails.

```powershell
& {
    $runRecovery = $false
    $ErrorActionPreference = 'Stop'
    $rev = '4fe392751cb6fd1273f277ca855cc3ee7584b921'
    $base = 'docs/development/STEP08'
    $pins = [ordered]@{
        'Invoke_STEP08_A06_Field.ps1' = 'd4ced88edb04319061c4ef09cac52f3463b23415'
        'Test_STEP08_PostInstallD3Evidence.ps1' = '12a808975a60ed0b7144b4ea292e8a13e99f3d6e'
    }
    $lab = 'D:\SoundDeviceLab\STEP08_A06_Field'
    $journal = Join-Path $lab 'ActiveRecovery.json'
    if ((Get-FileHash -LiteralPath $journal).Hash -cne '0C4F0703F90BA982ED1B0D9907AD3FD465722C30C087DD3084C84DDFA773128B') { throw 'Active journal differs from the fixed run' }
    $cls = 'HKLM:\SOFTWARE\Classes\CLSID\{81482BB3-3A83-46DF-92E9-39D0526A6FA1}\InprocServer32'
    $dll = (Get-Item -LiteralPath $cls).GetValue('')
    $inputs = Split-Path -Parent $dll
    $manifest = Join-Path $inputs 'Manifest.json'
    if ((git hash-object --no-filters -- $manifest) -cne '1465f25b1954dcccdec996be438c8656acf856cc' -or $LASTEXITCODE) { throw 'Original staging manifest mismatch' }
    $rows = (Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json).Files
    foreach ($item in $rows) {
        $file = Join-Path $inputs $item.Path
        if ((Get-Item -LiteralPath $file).Length -ne $item.Bytes -or (Get-FileHash -LiteralPath $file).Hash -cne $item.SHA256) { throw "Original staging identity differs: $($item.Path)" }
    }
    $dir = Join-Path $env:TEMP ('SDA0603Recovery-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned recovery fetch failed' }
    $zip = Join-Path $dir 'Recovery.zip'
    $paths = @($pins.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Recovery export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $pins.Keys) {
        if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $pins[$name] -or $LASTEXITCODE) { throw "Recovery blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_A06_Field.ps1"
    $options = @('-Case','Recover','-OrdinaryA0603RecoveryPeriod','-OrdinaryA0603Tree',$inputs,'-OutputRoot',$lab)
    if ($runRecovery) {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @options -AdaptiveReceiptPointer (Join-Path $dir 'RecoveryPointer.json')
        if ($LASTEXITCODE) { throw "Recovery exited with $LASTEXITCODE. Preserve the journal and publish the same RunId." }
    } else {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @options -AdaptiveCheckOnly
        if ($LASTEXITCODE) { throw 'No-install recovery input check failed' }
        $fixture = Join-Path $dir "$base/Test_STEP08_PostInstallD3Evidence.ps1"
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $fixture -OutputRoot (Join-Path $dir 'OfflineEvidence')
        if ($LASTEXITCODE) { throw 'No-install recovery fixture failed' }
        Write-Host "RECOVERY_PREFLIGHT=$dir"
    }
}
```
