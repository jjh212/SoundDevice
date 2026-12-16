# STEP 08 설치 직후 D3 진단 보강 — 독립 승인

**진단 보강 PASS. 승인된 격리 Windows 호스트에서 WASAPI 독점 48 kHz/32f 요청, 30초 조건을 한 번 재실행할 수 있다.** 이전 실행의 `HOLD / NOT_STARTED`와 후보 실측 `NOT_MEASURED`는 해당 실행의 기록이다.

- 실행기 리비전 `f308882b30832504f3a146b07e1920efa06ec586`, 상위 실행기 blob `748151c5e8f1bc9631a1b3f675682ed12e514924`, A06 blob `1ff72bf4618be2fd3d28e3b335a2798e748bc7ba`를 원격에서 확인했다. 기존 실행기와 비교해 예외 단계 표시, 조회 기록과 호출 위치 외 실행기 본문이 일치한다. 장치 수·온라인·유휴 관문 및 서명·설치·복구·Full 게시 코드가 유지된다. [실제 diff](https://github.com/jjh212/SoundDevice/commit/f308882b30832504f3a146b07e1920efa06ec586)
- 독립 메모리 모의 시험에서 정상 1건, 장치 상태 거부 5건, 조회 오류 3종을 확인했다. 거부 전 상태가 기록되고, 호출 오류는 단계·코드 기록 후 원래 예외가 전달된다. 원자 기록·7-Zip·활성 및 미활성 복구 모의 결과는 구현자 증거를 인수했다. 실제 D3 IOCTL, 서명, 설치, 30초 재생은 이번 검토에서 실행하지 않았다. [구현자 오프라인 결과](https://github.com/jjh212/SoundDevice/blob/184a9db0f9917f423707d96f862fe1c28c2e27c9/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_EVIDENCE.json)
- D3 관문이 다시 거부하면 `PostInstallD3.json`과 원복 기록을 포함한 고정 원격 Full 증거를 먼저 제출한다. 실제 계측이 실행됐으면 H/S와 P01 및 공급·원복 근거를 함께 제출한다. 게시만 실패하면 동일 Run ID의 게시를 재개한다.

## 승인 명령

```powershell
& {
    $case = 'Exclusive'
    $publishRun = ''  # Set PUBLISH_RUN here to retry publication only
    if ($case -and $publishRun) { throw 'Select a field case or a publish-only run ID' }
    $rev = 'f308882b30832504f3a146b07e1920efa06ec586'
    $dir = Join-Path $env:TEMP ('SoundDevice-Stage4Runner-' + [guid]::NewGuid().ToString('N'))
    $paths = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '748151c5e8f1bc9631a1b3f675682ed12e514924'
        'Invoke_STEP08_A06_Field.ps1' = '1ff72bf4618be2fd3d28e3b335a2798e748bc7ba'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $files = @($paths.Keys | ForEach-Object { "docs/development/STEP08/$_" })
    $zip = Join-Path $dir 'Runner.zip'
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @files
    if ($LASTEXITCODE) { throw 'Runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    $package = Join-Path $dir 'docs/development/STEP08'
    foreach ($name in $paths.Keys) {
        $actual = git hash-object --no-filters -- (Join-Path $package $name)
        if ($LASTEXITCODE -or $actual -cne $paths[$name]) { throw "Runner blob mismatch: $name" }
    }
    $script = Join-Path $package 'Invoke_STEP08_AdaptiveStage4Preflight.ps1'
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -PublishRun $publishRun }
    elseif ($case) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -FieldCase $case }
    else { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -CheckTransitions -CheckFieldInputs }
    if ($LASTEXITCODE) { throw "Stage 4 command exited with $LASTEXITCODE" }
}
```

## English decision

Diagnostic change approved for one isolated WASAPI-exclusive retry at a 48 kHz/32-frame request for 30 seconds. Verified both runner blobs and the limited source changes. Nine independent in-memory gate cases passed with a mocked D3 read and evidence writer. Archive and recovery fixture results are from the implementer. Live D3, candidate measurements and recovery remain to be verified from the resulting pinned remote Full evidence.
