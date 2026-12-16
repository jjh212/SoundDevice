# STEP 08 ordinary A06-03 endpoint period recheck request

English | [한국어](STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RECHECK_KO.md)

The first ordinary A06-03 run `A06-03_20261216-194009_04f44119` verified the installed candidate and stopped at the D3 gate with `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`. ASIO registration and playback were not reached. The independent review confirmed the original binding, endpoint role and format restoration, exact recovery PCM across 144,072 frames, a normal terminal and a cleared journal. [Independent field decision](https://github.com/jjh212/SoundDevice/blob/f893e12947b5615e60dd427021d07995a776bc5b/docs/development/STEP08/STEP08_A06_03_ORDINARY_FIELD_D3_REVIEW_KO.md)

The historical R3 run verified the installed binding, identified the exact candidate endpoint, then read its period through `IAudioClient` and released the interfaces before the idle check. R3's first D3 sample was online. Later R3 samples included offline values, and its idle check treated Online as informational. The effect of the period query on the candidate's online state remains unverified. [R3 source](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/docs/development/ASIO/Run_A06_02_R3_H32_Recovery30.ps1#L523) · [R3 sequence and evidence](https://github.com/jjh212/SoundDevice/blob/25e063b5fc9ec8ea6588f8ba2ba2f1261274550f/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE.md)

The ordinary A06-03 runner now calls that existing `ReadPeriod` helper once on the verified endpoint immediately before D3. The helper reads the default and minimum periods and releases the client and endpoint without initializing or starting a stream. The runner preserves endpoint ID, UTC/QPC bounds, the periods in 100 ns units or the call error in `PostInstallEndpointPeriod.json`. D3 still writes its own record and applies the sole-online, idle, ownership and revocation checks. Either rejection prevents ASIO registration and playback and enters the existing rollback and Full publication path. Signing, identity checks and the eight approved input bytes are unchanged. The pinned R3 source is `40c1af2506a141348081195d11a6f4a7741f7967`. [Runner diff](https://github.com/jjh212/SoundDevice/commit/d6b1c11498521c5fd9d39b70e8c96db358184167) · [Approved input manifest](https://github.com/jjh212/SoundDevice-Evidence/tree/ff70b7f54fbea642a0aa137177ff65d5227bc1b9/step08/a06-03/inputs)

The Windows offline check compiled the endpoint helper without a COM call and exercised the live gate block with mocks. A successful period query still rejected offline D3. A period error rejected admission even with healthy D3. Both source records survived the rollback and Full archive fixture. Fresh remote no-install checks passed for A06-03 and Recover. No candidate install, ASIO registration or playback occurred for this revision. [Pinned fixture](https://github.com/jjh212/SoundDevice/blob/d6b1c11498521c5fd9d39b70e8c96db358184167/docs/development/STEP08/Test_STEP08_PostInstallD3Evidence.ps1) · [Windows evidence](STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RECHECK_EVIDENCE.json)

## Pinned command

The command defaults to no-install preflight. After a new independent field approval, the designer may set `$runField = $true` for one isolated-host run using the existing 30-second foobar2000 and test WAV procedure. If publication alone fails, keep `$runField = $false` and set `$publishRun` to the original ID. The requested field evidence is the private Full link with both post-install records and recovery evidence. If playback is reached, include the actual loaded DLL, foobar2000 PID, D3 generation, H/S, P2 sequence and terminal.

```powershell
& {
    $runField = $false
    $publishRun = ''
    if ($runField -and $publishRun) { throw 'Choose one field run or publish-only retry' }
    $rev = 'd6b1c11498521c5fd9d39b70e8c96db358184167'
    $dir = Join-Path $env:TEMP ('SDA0603-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = 'f87284d8df9f63f8c2b92ce84a85fe36746a6021'
        'Invoke_STEP08_A06_Field.ps1' = '9eb42573ebb77844583e6e4a96bdb34910c60814'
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
        $actual = git hash-object --no-filters -- (Join-Path $dir "$base/$name")
        if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -PublishRun $publishRun }
    elseif ($runField) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 }
    else { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 -CheckFieldInputs }
    if ($LASTEXITCODE) { throw "Ordinary A06-03 command exited with $LASTEXITCODE" }
}
```
