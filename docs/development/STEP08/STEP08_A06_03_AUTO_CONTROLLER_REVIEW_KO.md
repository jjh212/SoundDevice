# 일반 A06-03 자동 진행 경로 검증요청서

[English](STEP08_A06_03_AUTO_CONTROLLER_REVIEW.md) | 한국어

일반 A06-03 한 건을 위한 별도 자동 경로다. 지정 foobar2000-DarkOne 2.25.8 실행 파일과 Downloads의 60초 WAV를 SHA-256으로 고정한다. 기존 8주파수 결과를 재사용한다. 기존 수동 두 Enter의 독립 승인은 수동 리비전에 한정된다. 기존 A06 실행기는 동일 승인 SYS·INF·DLL·도구를 사용하고 실제 온라인·ASIO 소유권·48 kHz 신선한 P2가 확인된 뒤에만 30초 창을 한 번 연다. [수동 경로 독립 승인](https://github.com/jjh212/SoundDevice/blob/f3c5cd34431ad04683c7a24ab5f1aa91aa812b3e/docs/development/STEP08/STEP08_A06_03_TWO_ENTER_FIELD_APPROVAL_KO.md) · [자동 경로 diff](https://github.com/jjh212/SoundDevice/commit/7fdace1d1da82f1f036a76794f124468455267be)

### 관리자 및 사용자 앱 경계

- 아래 고정 명령은 기본값이 무설치다. 자동 현장이 독립 승인되고 Windows 앱 제어가 동작하는 상태에서만 같은 격리 호스트의 x64 관리자 프로세스를 한 번 시작한다. 권한 상승이 필요한 경우 기존 승인된 CLI 경로 또는 사용자 승인을 사용한다. Windows 터미널과 권한 승격 화면에는 UI 입력을 보내지 않는다.
- Codex가 실행기의 `A0603_AUTO_CONTROL`과 `A0603_AUTO_ACTOR` 경로를 읽는다. 사용자 세션에서 지정 푸바만 Computer Use로 조작한다. 승인된 UI 도구로 푸바 상태를 읽고 각 변경 직후 새 상태를 확인한다. 피할 수 없는 오류나 명확하지 않은 화면은 다음 요청을 진행시키지 않는다.
- 실행기가 `Request.json`에 RunId·단계·일회 값·앱·WAV를 쓴다. Codex는 실제 화면 확인 후 고정 응답기에 해당 단계·일회 값·PID·관찰 상태를 넘긴다. 응답기는 파일만 기록한다. 실행기가 같은 Windows 세션의 유일한 지정 프로세스와 PID를 재확인한다. 무응답은 단계마다 최대 120초 뒤 중단하고, 잘못된 응답은 거부한다. 단계별 요청·응답은 기존 Full에 포함된다.

| 실행기 요청 | Codex의 앱 작업과 응답 |
| --- | --- |
| `CONTROLLER_READY` | 설치 명령 호출 전에 앱 제어 도구가 동작하고 대상 Windows 세션을 읽을 수 있는지 확인한다. 요청 게시 후 필요하면 지정 경로의 푸바만 사용자 권한에서 열고, 작업 창 하나와 정지 상태 및 지정 WAV를 확인한다. `STOPPED`로 응답해야 실행기가 기존 사전검사로 진행한다. |
| `OUTPUT_WAV_READY` | 임시 등록 뒤 **Preferences → Playback → Output**에서 표시 이름 **ASIO+DSD : DSDPCM (Sound-Device)**를 정확히 선택·적용하고 화면을 다시 읽는다. 재생은 정지 상태로 유지한다. 지정 WAV 한 곡만 담은 시험용 재생목록과 변환 DSP 비활성, 반복 꺼짐을 확인한다. 기존 재생목록을 지우거나 덮어쓰지 않는다. `STOPPED`와 실제 출력 이름을 응답한다. |
| `PLAYBACK_READY` | 시험용 재생목록의 해당 WAV를 처음부터 한 번 재생한다. 실제 재생 중임을 확인한 직후 `PLAYING_ONCE`, 출력과 WAV를 응답한다. 사용자 Enter는 없다. 이후 실행기가 기존 10초 시작 한도와 ASIO/PCM 관문을 적용한다. |

응답기는 `-ControlRoot -Step -Nonce -PlayerPid -ObservedOutput -ObservedWav -Playback` 인수를 받는다. 대상을 유일하게 확인할 수 없거나 앱에 오류가 보이면 동일 요청으로 `-Status ABORT`를 보낸다. PCM 관측 종료 뒤에는 기존 실행기가 유일한 지정 앱과 일치하는 시험 세션에만 Stop을 보낸다. 취소 또는 실패 시 원복 관문을 먼저 확인하며, 안전 조건을 입증하지 못하면 드라이버를 교체하지 않고 저널을 남긴다. 같은 리비전의 `Recover`는 기존 원복 안전 절차를 사용한다. 게시만 실패하면 원래 RunId로 게시만 다시 실행한다.

### 확인 범위

무설치에서 원격 실행기와 승인 비공개 입력, 지정 실행 파일과 WAV의 핀, 사전 준비 응답이 없으면 진행하지 않는 조건, 단계·일회 값 재사용 거부, 출력·WAV·PID 검증, 무응답과 취소, 기존 PCM 진입·Stop·복구 모의를 확인했다. 구현자 앱 제어 세션은 초기화와 재시도 모두 `failed to write kernel assets (os error 3)`을 반환했다. 검증자는 별도 세션에서 `@oai/sky` 초기화와 창 열거 성공을 보고했다. 당시 지정 푸바는 열려 있지 않았다. 승인 후 동작이 확인된 세션에서 앱을 제어할 수 있다. 실제 출력 선택·WAV 재생·설치·자동 정지·원복은 미실행이다. [무설치 확인 기록](STEP08_A06_03_AUTO_CONTROLLER_REVIEW_EVIDENCE.json)

## 고정 자동 경로 명령

기본값은 무설치다. 자동 현장 승인과 UI 제어 확인 후에만 `$autoField = $true`와 동시 Codex 앱 제어를 사용한다. 기존 수동 실행 명령을 대신 실행할 필요는 없다.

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
