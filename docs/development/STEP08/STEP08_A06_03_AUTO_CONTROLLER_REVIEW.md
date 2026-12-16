# Ordinary A06-03 desktop-assisted automation review

English | [한국어](STEP08_A06_03_AUTO_CONTROLLER_REVIEW_KO.md)

This is a separate automatic path for one ordinary A06-03 run. It pins the indicated foobar2000-DarkOne 2.25.8 executable and the prepared 60-second Downloads WAV. Existing eight-rate evidence is inherited. The existing two-Enter field approval belongs to the manual revision. The field runner retains the approved SYS/INF/DLL and helpers and opens one 30-second window only after verifying online ASIO ownership and fresh 48 kHz P2. [Manual approval](https://github.com/jjh212/SoundDevice/blob/f3c5cd34431ad04683c7a24ab5f1aa91aa812b3e/docs/development/STEP08/STEP08_A06_03_TWO_ENTER_FIELD_APPROVAL_KO.md) · [Automation diff](https://github.com/jjh212/SoundDevice/commit/7fdace1d1da82f1f036a76794f124468455267be)

### Administrator and desktop boundary

- The command defaults to no-install. Start the x64 administrator process once, only after a separate automatic field approval and a working Windows app-control probe. Use the approved CLI elevation route or user-assisted elevation if needed. The GUI actuator does not operate the terminal or elevation prompt.
- Codex reads the `A0603_AUTO_CONTROL` and `A0603_AUTO_ACTOR` paths from command output and uses Computer Use on the designated player in the interactive user session. Inspect returned UI state and refresh after each action. End or abort if the app state is ambiguous.
- The field runner writes the run ID, stage, nonce, player and WAV to `Request.json`. After inspecting the app, Codex records the observation with the pinned responder. That script writes a file. The field runner independently verifies the unique designated player and PID in the same Windows session. Each unanswered stage has a 120-second limit. Invalid responses are rejected and stage requests and responses are included in Full.

| Request | Codex app action and response |
| --- | --- |
| `CONTROLLER_READY` | Confirm the app-control backend and target Windows session before invoking the field command. After the request appears, open the designated player in the user session if necessary, verify its one target window, stopped state and prepared WAV, and respond `STOPPED`. The existing installation checks run only after this stage. |
| `OUTPUT_WAV_READY` | After temporary registration, choose and apply the exact **ASIO+DSD : DSDPCM (Sound-Device)** output under **Preferences → Playback → Output**. Reobserve the setting. Verify the stopped state, the prepared WAV as the sole item in a test playlist, disabled conversion DSP and repeat off. Preserve the user's existing playlists. Respond with the observed output and `STOPPED`. |
| `PLAYBACK_READY` | Play the prepared WAV from the beginning once and observe active playback. Acknowledge the output and WAV with `PLAYING_ONCE`. No user Enter is required. The runner retains the existing 10-second launch allowance and the ASIO/PCM gates. |

The responder accepts `-ControlRoot -Step -Nonce -PlayerPid -ObservedOutput -ObservedWav -Playback`. If the app action cannot be verified, acknowledge the same request with `-Status ABORT`. At measurement end the existing runner sends Stop only to the verified test session in the unique designated player. Cancel and failure follow guarded recovery and Full publication. If ownership or another safety gate cannot be established, preserve the journal and hold. Recover uses the existing path for the active journal from this revision. Retry publication alone with the original run ID.

### Verification scope

The no-install run checked the pinned remote runners, approved private inputs, designated executable and WAV, pre-install controller readiness, stale response rejection, output/WAV/PID identity, timeout, cancel and the existing mock ASIO admission, Stop and rollback. The implementer's Computer Use session returned `failed to write kernel assets (os error 3)` on both attempts. The independent reviewer reported successful `@oai/sky` initialization and window enumeration in a separate session. The designated player was closed at that check. Use the working controller session for the app after separate approval. Live output selection, playback, installation, Stop and rollback were not performed. [No-install evidence](STEP08_A06_03_AUTO_CONTROLLER_REVIEW_EVIDENCE.json)

## Pinned automatic command

The default verifies without installation. Use `$autoField = $true` only after automatic-field approval and a working app-control probe, with Codex operating the app in parallel. The prior manual field command does not need to be run.

```powershell
& {
    $autoField = $false
    $recover = $false
    $publishRun = ''
    if (($autoField -and $recover) -or ($publishRun -and ($autoField -or $recover))) { throw 'Choose one operation' }
    $rev = '7fdace1d1da82f1f036a76794f124468455267be'
    $base = 'docs/development/STEP08'
    $dir = Join-Path $env:TEMP ('SDA0603Auto-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $pins = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '0024fd1423bd9a0be2a520ae97234a2b96dd4e90'
        'Invoke_STEP08_A06_Field.ps1' = '7d8f9548a3163cf02fa0a00c8ce2bef7eb653b0a'
        'Confirm_STEP08_A0603AutoAction.ps1' = '1440a4b96678073297f8e334a160d40e2067ba35'
        'Test_STEP08_A0603AutoControl.ps1' = '8b1cd0d0929774d7d46cba7b1486ed928473a2c3'
        'Test_STEP08_A0603AppWait.ps1' = 'be823f3e4cc91beffdc3a40d247163dfd88b4c9e'
        'Test_STEP08_PostInstallD3Evidence.ps1' = '46befb7a5fc56b745f48db578aa93060fa35f479'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $zip = Join-Path $dir 'Runner.zip'
    $paths = @($pins.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Pinned export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $pins.Keys) {
        if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $pins[$name] -or $LASTEXITCODE) { throw "Git blob mismatch: $name" }
    }
    $launcher = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    $control = Join-Path $dir 'AutoControl'
    $null = New-Item -ItemType Directory -Path $control
    if ($publishRun) {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher -OrdinaryA0603 -PublishRun $publishRun
    } elseif ($recover) {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher -OrdinaryA0603 -FieldCase Recover
    } elseif ($autoField) {
        Write-Host "A0603_AUTO_CONTROL=$control"
        Write-Host "A0603_AUTO_ACTOR=$(Join-Path $dir "$base/Confirm_STEP08_A0603AutoAction.ps1")"
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher -OrdinaryA0603 -FieldCase A06-03 -A0603AutoControl $control
    } else {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher -OrdinaryA0603 -FieldCase A06-03 -A0603AutoControl $control -CheckFieldInputs -OutputRoot (Join-Path $dir 'Inputs-A06-03')
        if ($LASTEXITCODE) { throw 'Automatic no-install staging failed' }
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher -OrdinaryA0603 -FieldCase Recover -CheckFieldInputs -OutputRoot (Join-Path $dir 'Inputs-Recover')
        if ($LASTEXITCODE) { throw 'Recovery no-install staging failed' }
        foreach ($name in 'Test_STEP08_A0603AutoControl.ps1','Test_STEP08_A0603AppWait.ps1','Test_STEP08_PostInstallD3Evidence.ps1') {
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/$name") -OutputRoot (Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($name)))
            if ($LASTEXITCODE) { throw "No-install fixture failed: $name" }
        }
        Write-Host "NO_INSTALL_EVIDENCE=$dir"
    }
    if ($LASTEXITCODE) { throw "Ordinary A06-03 command exited with $LASTEXITCODE" }
}
```
