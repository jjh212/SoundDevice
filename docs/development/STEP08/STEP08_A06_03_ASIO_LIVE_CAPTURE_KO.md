# STEP 08 A06-03 ASIO 재생 중 캡처

1번은 `A06-03_20261216-212517_dc0bd594`에서 통과했습니다. 지정 포터블 foobar2000의 **ASIO+DSD : DSDPCM (Sound-Device)** 출력에서 `Stage4-48k-stereo.wav`를 재생해 화면에 PCM 48.0 kHz와 좌우 피크가 표시됐습니다. 2번은 독립 검토를 통과했습니다. [설계자 결정과 1번 판정](https://github.com/jjh212/SoundDevice/blob/b4b4cc9b42775a62819ca9b74bce2b62df958a79/docs/development/STEP08/SOUND_DEVICE_INSTALL_THEN_LIVE_CAPTURE_POLICY_KO.md)

## 캡처 지원 DLL 1회 교체

현장 승인된 DLL 교체 때만 지정 푸바와 관찰기를 한 번 종료하고 64비트 관리자 PowerShell에서 아래 블록을 실행합니다. 무설치 입력 확인만 할 때는 `$applyCaptureDll = $false`로 설정합니다. 호출은 실행 정책을 새 Windows PowerShell 프로세스에만 적용합니다. `CAPTURE_SUPPORT=READY`가 나오면 지정 푸바에서 재생을 시작합니다. 교체 전 후보 바인딩, ASIO 등록, 복구 저널, 엔드포인트와 점유를 확인하고, 기존 DLL을 백업합니다. 별도 승인된 `Recover`는 해당 저널에 고정된 두 DLL을 모두 인식합니다. [독립 승인과 실행 정책 정정](https://github.com/jjh212/SoundDevice/blob/4bf236bb5ab4a036ba6110f98c864faa8a0f2fe0/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $applyCaptureDll = $true
    $rev = '493cf933acf3d2faab6a6f1533b3525a0dfa2a4f'
    $docs = 'docs/development/STEP08'
    $files = [ordered]@{
        "$docs/Invoke_STEP08_AdaptiveStage4Preflight.ps1" = '60bee063f81716c869611502d058a11757287efd'
        "$docs/Invoke_STEP08_A06_Field.ps1" = '0b008e3c4a5169d08d20bfaef8ab702e932f6fbc'
        "$docs/Invoke_STEP08_A0603LiveCapture.ps1" = '98a132178d3b6cfc81a714d853022ed9441cfd7c'
    }
    $root = Join-Path $env:TEMP ('SoundDevice-A0603-Capture-' + [guid]::NewGuid().ToString('N'))
    function Git { & git.exe @args; if ($LASTEXITCODE) { throw 'Git operation failed' } }
    Git init --quiet $root
    Git -C $root fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ((Git -C $root rev-parse FETCH_HEAD) -cne $rev) { throw 'Runner commit mismatch' }
    $zip = Join-Path $root 'runner.zip'
    $paths = @($files.Keys)
    Git -C $root -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    $tree = Join-Path $root 'runner'
    Expand-Archive -LiteralPath $zip -DestinationPath $tree
    foreach ($path in $files.Keys) {
        if ((Git hash-object --no-filters -- (Join-Path $tree $path)) -cne $files[$path]) { throw "Runner blob mismatch $path" }
    }
    $runner = Join-Path $tree "$docs/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    $preflight = Join-Path $root 'preflight'
    $runnerArgs = @('-OrdinaryA0603', '-FieldCase', 'A06-03-CaptureDll', '-OutputRoot', $preflight)
    if (-not $applyCaptureDll) { $runnerArgs += '-CheckFieldInputs' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @runnerArgs
    if ($LASTEXITCODE) { throw "Capture DLL preparation exited with $LASTEXITCODE" }
    Get-Content -LiteralPath (Join-Path $preflight 'PreflightReceipt.json')
}
```

## 2번 명령

지정 푸바에서 위 ASIO 출력을 선택합니다. Downloads의 60초 WAV를 처음부터 한 번 재생합니다. 실제 재생이 시작되면 같은 Windows 세션의 64비트 PowerShell에서 바로 실행합니다. 이 명령은 실행 중인 지정 PID와 그 PID에 로드된 등록 DLL을 대조한 뒤 이미 공급 중인 같은 PCM 세션에 붙습니다. 설치와 앱 조작 없이 결과를 출력하고 종료합니다. 재생이 시작되지 않으면 2번을 실행하지 않고 검증자에게 알립니다.

```powershell
$run = 'D:\SoundDeviceLab\STEP08_A06_Field\Runs\A06-03_20261216-212517_dc0bd594'
$script = Join-Path $run 'CaptureSupport\Invoke_STEP08_A0603LiveCapture.ps1'
if ((Get-FileHash -LiteralPath $script -ErrorAction Stop).Hash -cne '0C9F2D918E85090503C6CFFF2AD9C76B995B83CE6D0752AC083E59CC12AA0DF4') { throw 'Capture launcher identity mismatch' }
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -RunRoot $run
```

결과는 `CAPTURE=PASS` 또는 `CAPTURE=FAIL`과 실제 `FRAMES`, 절대 `FILE` 경로 또는 `NONE`입니다. 수신 구간은 30초 목표 또는 같은 재생의 정상 종료까지입니다. 정상 종료가 먼저 오면 `COMPLETE_AT_STREAM_END`와 실제 프레임 수를 보고합니다. 프레임이 없거나 스트림·파일 검증이 실패하면 실패입니다. 수신된 부분 파일이 있으면 보존합니다. `Downloads\SoundDevice-A06-03-Capture` 아래 실행 폴더에 WAV, 레코드별 H/S·시퀀스·세대·P1/P2 QPC CSV 및 결과 파일이 생성됩니다. 캡처 전에 공급된 프레임은 수신 범위 밖입니다.

## 고정 근거

- ASIO 빌드 소스는 `a05192a37960883f0504f0b3661bce3aa234b553`입니다. 1번에서 확인한 D3 깨우기·점유 경로를 사용하고, 첫 완료 PCM 이후에만 선택적 수신 연결을 엽니다. 패키지에는 캡처용 DLL과 독립 수신 EXE의 크기·SHA-256 및 빌드 근거가 포함됩니다. [고정 소스와 diff](https://github.com/jjh212/SoundDevice-Evidence/commit/a05192a37960883f0504f0b3661bce3aa234b553) · [패키지 manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/input/Manifest.json) · [빌드 및 시험 기록](https://github.com/jjh212/SoundDevice-Evidence/tree/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/offline)
- 외부 수신기 실물 시험에서 공급 전 호출은 0프레임 실패였습니다. 첫 공급 이후 연결은 epoch 42의 프레임 736부터 34,464프레임(H=S=32)을 수신했고 정상 종료까지 275,712 PCM 바이트를 전량 대조했습니다. 스케줄·포맷·공급 회귀 시험도 통과했습니다. [합성 호스트 수신 영수증](https://github.com/jjh212/SoundDevice-Evidence/blob/5d38c4e507bfce9027dbf2d29dba0efc301ded3c/step08/a06-03/live-capture/offline/FixtureReceipt.json)
- 무설치 검증은 원격 기존 입력 3개·도구 5개·캡처 입력 2개를 확인했습니다. 실제 호스트의 설치 DLL과 저널 해시는 전후 일치했습니다. 임시 파일 모의에서 실행 중인 앱, 엔드포인트 점유, 마지막 재확인 예약, D3 활성 및 잘못된 저널을 차단하고 유휴 시 교체·재시도·원복 신원을 확인했습니다. 새 DLL의 실제 푸바 재생과 캡처는 현장 결과로 확인합니다. [실행기와 실제 diff](https://github.com/jjh212/SoundDevice/commit/493cf933acf3d2faab6a6f1533b3525a0dfa2a4f) · [무설치 확인 기록](STEP08_A06_03_ASIO_LIVE_CAPTURE_OFFLINE.json)

향후 WASAPI 독점, 앱 직접 공유, Windows 기본 공유에도 같은 설치·재생 확인 후 실행 중 캡처 절차를 적용합니다. 이번 제출의 구현과 근거는 A06-03 ASIO 범위입니다.
