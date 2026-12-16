# STEP 08 일반 A06-03 현장 실행 독립 승인

2026-12-16 KST. **08.1 종료. 일반 A06-03 현장 1회 승인.** 격리 Windows 시험 호스트의 64비트 관리자 PowerShell에서 아래 명령을 사용한다. 현장 실행기에 포함된 인증서·시험 서명·기존 바인딩·유휴·D3 및 원복 관문을 적용한다. 기존 WPR 시험과 같은 호스트에서 동시에 시작하지 않는다.

08.1 입력 8개를 원격 Git에서 직접 읽어 길이와 SHA-256을 독립 확인했다. 원격 실행기 커밋과 두 blob, 입력 커밋 및 manifest 핀을 대조했다. 제출된 한영 명령 블록이 일치하고 무설치 실행 기록의 A06-03·Recover 검사와 8개 입력 검증이 확인됐다. 아래 블록은 그 명령에서 `$runField`만 `$true`로 설정한 승인본이다. 이 검토에서 Windows 무설치 명령을 별도 재실행하거나 현장 서명·설치·재생을 수행하지 않았다. [08.1 독립 판정](https://github.com/jjh212/SoundDevice/blob/9d3da5ce86d257adcd78665d70bd4612cef3c76b/docs/development/STEP08/STEP08_1_ORDINARY_CANDIDATE_CLOSURE_KO.md) · [제출 사전검사 증거](https://github.com/jjh212/SoundDevice/blob/83156a8cdae614b9f9a9be854c905c0d56c508e9/docs/development/STEP08/STEP08_A06_03_ORDINARY_REMOTE_PREFLIGHT_EVIDENCE.json)

현장 분기는 고정 일반 R3와 ASIO v1.1.0/D3를 사용한다. 설치 직전 상태를 다시 확인하고 저널을 쓴 뒤 설치한다. 설치 신원과 실제 D3 스냅샷을 남기며 D3 관문에 실패하면 ASIO 등록과 재생에 앞서 중단하고 원복한다. 일반 30초 관찰은 foobar2000·고정 DLL·PID·D3 세대를 확인하므로 실행기 안내 후 생성된 48 kHz 스테레오 PCM을 실제 앱에서 반복 재생한다. 앱이 제공하는 경우 32f를 요청하고 실제 H와 S를 근거로 판정한다. 이 시험의 관찰 범위는 실제 일반 ASIO 공급과 P2 증거다. P0 독립 비교는 별도 검증 범위다. [설치·D3·원복](https://github.com/jjh212/SoundDevice/blob/3dd97d2d8236c2390db1611c4d58a3801cb4481a/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L814) · [일반 디스패치와 게시](https://github.com/jjh212/SoundDevice/blob/3dd97d2d8236c2390db1611c4d58a3801cb4481a/docs/development/STEP08/Invoke_STEP08_AdaptiveStage4Preflight.ps1#L309)

현장 원자료는 승인된 비공개 Git의 `step08/a06-03/results` Full로 게시하며 원격 읽기 후 크기와 해시를 확인한다. 게시만 실패하면 `$runField = $false`와 출력된 `PUBLISH_RUN` ID를 사용한다. 현장 재생, 공급, 원복에 대한 최종 판정은 원격 실행 기록을 검토한 뒤 내린다.

## 현장 승인 명령

```powershell
& {
    $runField = $true      # Set true only after ordinary A06-03 field approval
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

## English summary

STEP 08.1 is closed. One ordinary A06-03 run is approved on the isolated Windows lab host with existing signing, binding, D3 and restoration gates. All eight pinned remote inputs were independently byte-verified. The bilingual command, the two runner blob pins and the submitted read-only results were checked. The command above only changes the approved field switch to true. Actual field playback and restoration remain unmeasured until the published run is reviewed.
