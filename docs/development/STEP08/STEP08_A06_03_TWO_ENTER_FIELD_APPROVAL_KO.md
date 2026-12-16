# 일반 A06-03 두 번 Enter 현장 독립 승인

**무설치 독립 검증 PASS. 일반 A06-03 현장 1회 승인.** 실행기 리비전 `a025c1c2d094597eb05a34bcd2daf4dfd2522e2c`에 한정한다. 제출 한영 블록과 원격 파일 네 개의 Git blob, 08.1 입력 핀, 현장 Downloads WAV의 SHA-256과 활성 복구 저널 부재를 확인했다. 제출된 A06-03·Recover 무설치 결과를 대조했다. 고정 Git 바이트로 Windows 무설치 검증기 두 개를 별도로 실행해 앱 대기 14건 및 D3·원복 29건을 확인했다. 시험 관리자 드라이버 설치, 실제 재생·Stop·원복·현장 게시의 결과는 이 검토에서 얻지 않았다. [구현 제출 기록](https://github.com/jjh212/SoundDevice/blob/f29cf658a7086913fe7d2fd2daef325acee8e324/docs/development/STEP08/STEP08_A06_03_APP_WAIT_IMPLEMENTATION_EVIDENCE.json) · [이전 HOLD의 수정 diff](https://github.com/jjh212/SoundDevice/commit/a025c1c2d094597eb05a34bcd2daf4dfd2522e2c)

1. `1/2` 안내가 나오면 지정 푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고 콘솔 Enter를 한 번 누른다. 이 단계에서는 재생하지 않는다.
2. `2/2` 안내가 나오면 Downloads에 이미 준비한 60초 WAV를 처음부터 **한 번 재생한 다음** 콘솔 Enter를 누른다. 실행기는 같은 Enter를 최대 10초 유지한다. Enter 이전 PCM은 관측 창에 포함하지 않는다. 이후 정해진 세션과 실제 48 kHz 공급을 확인하면 30초 창을 한 번 연다.

30초 종료 시 해당 시험 세션만 정상 Stop 대상으로 확인한 뒤 기존 원복 및 Full 게시를 실행한다. 정상 흐름은 세 번째 Enter를 요구하지 않는다. 모의에서 다른 세션에는 Stop을 보내지 않고, 복구 관문 실패 시 저널을 보존했다. 실제 성공 판정은 원격 Full의 30초 PCM, 시퀀스·종료, 원래 바인딩과 합성 PCM, 저널 해제 및 게시 확인에 근거한다.

## 현장 승인 명령

격리 시험 호스트의 64비트 관리자 PowerShell에 한 번 붙여넣는다. 제출 블록에서 `$runField`만 `$true`로 설정했다.

```powershell
& {
    $runField = $true
    $recover = $false
    $publishRun = ''
    if (($runField -and $recover) -or ($publishRun -and ($runField -or $recover))) { throw 'Choose one field, recovery or publish-only operation' }
    $rev = 'a025c1c2d094597eb05a34bcd2daf4dfd2522e2c'
    $dir = Join-Path $env:TEMP ('SDA0603-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = 'f8c62dc51581866c35f1abd1c30d58c21e029a03'
        'Invoke_STEP08_A06_Field.ps1' = 'a6b5afea12d28b3c14c324b3d0658c5a358a1b26'
        'Test_STEP08_A0603AppWait.ps1' = '50f667a3041e22116782bc4a301a6436075015af'
        'Test_STEP08_PostInstallD3Evidence.ps1' = '46befb7a5fc56b745f48db578aa93060fa35f479'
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
        if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $blobs[$name] -or $LASTEXITCODE) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -PublishRun $publishRun }
    elseif ($recover) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase Recover }
    elseif ($runField) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 }
    else {
        foreach ($caseName in 'A06-03','Recover') {
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase $caseName -CheckFieldInputs -OutputRoot (Join-Path $dir "Inputs-$caseName")
            if ($LASTEXITCODE) { throw "$caseName no-install staging failed" }
        }
        foreach ($name in 'Test_STEP08_A0603AppWait.ps1','Test_STEP08_PostInstallD3Evidence.ps1') {
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/$name") -OutputRoot (Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($name)))
            if ($LASTEXITCODE) { throw "No-install fixture failed: $name" }
        }
        Write-Host "NO_INSTALL_EVIDENCE=$dir"
    }
    if ($LASTEXITCODE) { throw "Ordinary A06-03 command exited with $LASTEXITCODE" }
}
```

## English summary

One pinned ordinary A06-03 field run is approved after independent execution of both no-install fixtures. Select the output and press Enter, then play the WAV once and press Enter. The runner confirms actual 48 kHz PCM before one 30-second window, then attempts scoped Stop, guarded restoration, and private publication. Live results are pending.
