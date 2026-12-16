# STEP 08.1 ordinary A06-03 remote preflight review request

English | [한국어](STEP08_A06_03_ORDINARY_REMOTE_PREFLIGHT_KO.md)

The ordinary A06-03 path stages the independently verified R3 SYS and INF with the fixed ASIO v1.1.0/D3 DLL. It verifies Git blobs, lengths, and SHA-256 for the three product artifacts and five reused tools from the approved private remote. The ordinary runtime uses the endpoint probe, actual ASIO observer and rollback PCM checker. The existing D3Watch and shared-period tool bytes are pinned in the same manifest. [08.1 independent decision](https://github.com/jjh212/SoundDevice/blob/9d3da5ce86d257adcd78665d70bd4612cef3c76b/docs/development/STEP08/STEP08_1_ORDINARY_CANDIDATE_CLOSURE_KO.md) · [Remote byte manifest](https://github.com/jjh212/SoundDevice-Evidence/tree/ff70b7f54fbea642a0aa137177ff65d5227bc1b9/step08/a06-03/inputs) · [Runner diff](https://github.com/jjh212/SoundDevice/commit/3dd97d2d8236c2390db1611c4d58a3801cb4481a)

| General candidate | Pinned SHA-256 |
|---|---|
| Unsigned SYS | `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542` |
| INF | `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` |
| ASIO DLL | `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` |

- A fresh staging directory verified all eight remote inputs. Ordinary A06-03 and recovery input checks passed with no installation, signing, registration or playback. Offline probes rejected a changed DLL byte, the wrong player, module or PID, and a revoked owner. A fresh checkout after mock local Git publication verified five original Full files. [Offline evidence](STEP08_A06_03_ORDINARY_REMOTE_PREFLIGHT_EVIDENCE.json)
- Live execution retains the binding, idle, role, format and ASIO checks, signing and catalog verification, D3 admission and rollback journal. A rejected D3 query preserves individual values or the query error. The shared driver-update lock serializes the main case and the separate WPR observation on the same host.
- After approval, loop the generated 48 kHz stereo PCM in foobar2000 using **ASIO+DSD : DSDPCM (Sound-Device)**. Ask for 32 frames if the host exposes the control. The 30-second gate observes the fixed DLL, foobar2000, producer PID and D3 generation, then checks actual H/S, sequence, terminal and rollback evidence from the original files in the private Full. An unavailable client request remains unobserved. Independent host P0 comparison is outside the actual observer’s scope.

## Pinned command

The default is read-only preflight. After independent A06-03 field approval, set `$runField = $true` in an elevated PowerShell. If publication alone fails, use the existing ID in `$publishRun` and leave `$runField = $false`. Use `-OrdinaryA0603 -FieldCase Recover` under the existing recovery procedure if the original run retained a journal.

```powershell
& {
    $runField = $false     # Set true only after ordinary A06-03 field approval
    $publishRun = ''       # Same A06-03 PUBLISH_RUN ID, if only publication failed
    if ($runField -and $publishRun) { throw 'Choose one field run or publish-only retry' }
    $rev = '3dd97d2d8236c2390db1611c4d58a3801cb4481a'
    $dir = Join-Path $env:TEMP ('SDA0603-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = 'f87284d8df9f63f8c2b92ce84a85fe36746a6021'
        'Invoke_STEP08_A06_Field.ps1' = '564f6df2daa4d5c1abd24f186f67a654e2848a35'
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
