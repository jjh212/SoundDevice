# STEP 08 post-install D3 diagnostics review request

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_DIAGNOSTIC_KO.md)

The first Exclusive run remains `HOLD / NOT_STARTED`. After verifying installation and the candidate endpoint, the revised runner atomically writes `PostInstallD3.json` before the activation guard. A response records device count, online and running state, active ownership, last generation, revocation and driver QPC. The record includes caller UTC, QPC bounds and QPC frequency. A failed query is recorded as `CALL_ERROR` with the open, IOCTL or response-layout stage, exception details and any applicable Win32 code. The original failure still propagates. [Independent instruction](https://github.com/jjh212/SoundDevice/blob/5a4cfe9db9102026ca002f9f0c8044b3a2fc0847/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_INDEPENDENT_REVIEW_KO.md) · [Exact runner diff](https://github.com/jjh212/SoundDevice/commit/f308882b30832504f3a146b07e1920efa06ec586)

The existing device-count, online and idle checks still apply. Signing, installation identity and recovery checks retain their existing conditions. The existing post-recovery Full archive includes the new file and its raw hash. The rejected snapshot from the first field run remains unavailable, so its power state remains unproven.

| Offline condition | Result |
|---|---|
| Healthy sole online device | Snapshot retained and existing guard passed. |
| Count, online, ownership, running and revocation mismatches | Each state was retained before the existing rejection. |
| Control-open, IOCTL and response-layout errors | Recorded separately and rethrown. |
| Recovery without activation and hold after activation | Mock inactive recovery cleared the journal after format and synthetic PCM checks. Failed ownership lookup after activation retained the existing hold and journal. |
| Full archive | Checked the volume against the publication receipt, then published to a temporary local Git repository. The fresh checkout's extracted D3 file matched the original bytes and raw manifest. |

The pinned command runs only the offline fixture. Read-only preflight also passed for 21 pinned inputs and all seven dispatches. Field rerun and live D3 observation await independent review. [Offline evidence](ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_EVIDENCE.json)

```powershell
& {
    $rev = 'f308882b30832504f3a146b07e1920efa06ec586'
    $dir = Join-Path $env:TEMP ('SDD3Runner-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '748151c5e8f1bc9631a1b3f675682ed12e514924'
        'Invoke_STEP08_A06_Field.ps1' = '1ff72bf4618be2fd3d28e3b335a2798e748bc7ba'
        'Test_STEP08_PostInstallD3Evidence.ps1' = 'e440ddd5c1ba203faae9898e5b60e7685bb85d22'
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
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/Test_STEP08_PostInstallD3Evidence.ps1")
    if ($LASTEXITCODE) { throw 'D3 offline fixture failed' }
}
```
