# A06-03 ASIO 2번 독립 승인

**캡처 지원 DLL 1회 교체와 별도 재생 중 캡처 1회 승인.** 대상은 설치 실행 `A06-03_20261216-212517_dc0bd594`에 한정한다. 고정 한영 명령, 원격 실행기 세 blob, 캡처 입력 두 개의 실제 바이트 길이와 SHA-256, 본 호스트 저널 해시와 제출 무설치 검증을 확인했다. 합성 수신은 먼저 공급이 시작된 같은 epoch에서 34,464프레임·275,712바이트 일치였다. 지정 푸바의 새 DLL 실측은 이번 검토에서 하지 않았다. [제출 명령과 범위](https://github.com/jjh212/SoundDevice/blob/8d5e2276e43bed17a6d1cbf26a596bf6270e06b8/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_KO.md)

교체는 푸바 종료 뒤 관리자 PowerShell로 한 번 실행한다. 기존 SYS·INF·CAT 바인딩, 복구 저널, 등록 경로를 유지하고 기존 DLL을 백업한다. `CAPTURE_SUPPORT=READY`가 나오면 지정 푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`로 WAV를 한 번 재생한다. 재생이 시작된 뒤에만 2번을 실행한다. 캡처 명령은 앱·장치 상태를 조작하지 않고 실제 프레임 수와 파일을 반환한다. 결과가 `COMPLETE_AT_STREAM_END`이면 실제 길이를 보고하며 30초 완료는 별도 판정한다. `CAPTURE=PASS/FAIL`과 `RESULT_DIR`을 근거로 후속 검증 및 비공개 Git 등록을 한다.

최초 현장 호출은 PowerShell 실행 정책에 의해 준비 스크립트 로드 전에 차단됐다. 고정 blob 3개와 기존 DLL 해시를 재확인했고 교체 영수증은 생성되지 않았다. 아래 명령은 각 호출을 새 Windows PowerShell 프로세스에서 실행한다.

## DLL 준비 명령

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

## 2번 캡처 명령

```powershell
$run = 'D:\SoundDeviceLab\STEP08_A06_Field\Runs\A06-03_20261216-212517_dc0bd594'
$script = Join-Path $run 'CaptureSupport\Invoke_STEP08_A0603LiveCapture.ps1'
if ((Get-FileHash -LiteralPath $script -ErrorAction Stop).Hash -cne '0C9F2D918E85090503C6CFFF2AD9C76B995B83CE6D0752AC083E59CC12AA0DF4') { throw 'Capture launcher identity mismatch' }
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -RunRoot $run
```

## 현장 판정

실행 `A06-03_20261216-212517_dc0bd594`에서 준비 명령은 `CAPTURE_SUPPORT=READY`를 반환했다. 설계자 화면에서 지정 ASIO+DSD 출력, 48 kHz WAV 재생 진행과 피크미터를 확인했다. 2번은 `CAPTURE=FAIL FRAMES=0 FILE=NONE REASON=CAPTURE_CAPABLE_ASIO_MODULE_NOT_LOADED`로 종료했다. 실행기에서 이 분기는 지정 푸바 PID의 모듈 이름과 경로를 검사한 직후이며 수신기를 시작하기 전이다. 교체 영수증과 HKLM 64비트 ASIO 등록의 InprocServer32 경로를 확인했다. 실패 시 실제 모듈 목록은 기록되지 않았고 사후 확인 시 푸바 프로세스는 없었다. DLL이 당시 어디에 로드됐는지는 미확정이다. 1번 재생 확인을 유지하며 2번은 HOLD다.

## 수정 명령 독립 승인

고정 리비전 `0412ef15bd4dfe4a93e8afa004df280ce3355248`의 인라인 명령과 실행기 blob을 대조했다. Windows PowerShell에서 프로세스 확인 및 소유자 선택 13건을 다시 실행해 통과했다. 설치 DLL, 수신기, 활성 복구 저널, 지정 푸바와 ASIO 호스트의 SHA-256을 확인했다. 기존 설치에서 재생 중인 WAV에 연결하는 2번 캡처 한 번을 승인한다. 지정 푸바 또는 고정 전용 호스트 하나와 동일 수신기 PID 확인을 요구한다. 현장 재생 세션의 실제 로드 주체와 PCM은 승인 시점에 미측정이다. [고정 명령](https://github.com/jjh212/SoundDevice/blob/0412ef15bd4dfe4a93e8afa004df280ce3355248/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_COMMAND.md)

## 현장 최종 판정

수정 명령 `0412ef15`의 현장 실행 `20261216-215753_19d491d8`은 `PASS / COMPLETE_WINDOW`다. 48 kHz 스테레오 PCM 1,440,000프레임(30초)을 저장했다. P2 11,250개 전부에서 epoch 1, 연속 시퀀스·프레임·세대와 단조 증가 P2 QPC, `H=S=128f`를 확인했다. WAV 헤더는 32-bit integer PCM stereo, 48 kHz다. 푸바 본체 PID 22712의 모듈 목록에는 DLL이 없었고, 그 프로세스가 직접 시작한 `ASIOhost64.exe` PID 24344가 검증된 DLL을 로드했다. 같은 PID의 수신기 종료 코드는 0이다. 최초 실패는 수신 시작 전 차단으로 보존한다.

**2번 30초 캡처 PASS.** 이번 실행의 실측 주기는 128f다. 이 실행으로 32f나 적응형 정책을 판정하지 않는다. [비공개 원자료 4개](https://github.com/jjh212/SoundDevice-Evidence/tree/3240ade8a2dcfceacf98fb26345eaf425822e110/step08/a06-03/live-capture/results/20261216-215753_19d491d8)

## English summary

One playback-install-bound capture DLL update and one separate live PCM capture are approved. The user starts WAV playback before the capture command. The first capture attempt stopped before receiver startup. The corrected field run captured 1,440,000 frames at 48 kHz with H=S=128 frames.
