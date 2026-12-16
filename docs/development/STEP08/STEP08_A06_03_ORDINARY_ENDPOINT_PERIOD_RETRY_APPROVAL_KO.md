# STEP 08 일반 A06-03 주기 조회 보완 독립 판정

**보완 PASS. 현장 A06-03 재실행 1회 승인.** 격리 Windows 시험 호스트의 64비트 관리자 PowerShell에서 아래 승인본을 사용한다. 08.1의 일반 SYS·INF·ASIO DLL과 비공개 입력 8개는 앞서 독립 확인한 고정 입력을 사용한다.

- 기존 R3와 같은 `ReadPeriod` 구현을 확인했다. 설치 바인딩과 대상 엔드포인트 확인 뒤 정확한 엔드포인트에서 장치 주기를 한 번 읽고 COM 참조를 해제한다. 스트림 초기화·재생 호출 없이 `PostInstallEndpointPeriod.json`을 남긴 뒤 별도 D3 스냅샷을 기록한다. [수정 실행기](https://github.com/jjh212/SoundDevice/blob/d6b1c11498521c5fd9d39b70e8c96db358184167/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L899) · [R3 원본](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/docs/development/ASIO/Run_A06_02_R3_H32_Recovery30.ps1#L224)
- `Devices=1, Online=1` 및 유휴·점유·회수 조건과 기존 원복 관문을 유지한다. 주기 조회에 실패하거나 D3가 거부하면 ASIO 등록과 재생 전에 중단하고 기존 원복·Full 게시 경로로 간다. 주기 조회가 실제 Online 상태에 미치는 영향은 현장 미측정이다. [D3 관문](https://github.com/jjh212/SoundDevice/blob/d6b1c11498521c5fd9d39b70e8c96db358184167/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L86)
- 한영 고정 명령의 일치, 원격 실행기 두 blob과 모의 검증기 blob, 입력 핀, A06-03 및 Recover 무설치 제출 기록을 대조했다. 주기 실패+D3 온라인 및 주기 성공+D3 오프라인의 거부, 두 기록의 Full 보존을 제출 근거에서 확인했다. 이 독립 검토는 소스와 제출 결과를 대조했으며 현장 실행이나 Windows 모의 재실행을 수행하지 않았다. [제출 검증 근거](https://github.com/jjh212/SoundDevice/blob/437f157354f96e0dc9c75fee2471513588042875/docs/development/STEP08/STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RECHECK_EVIDENCE.json)

설계자 운용 경로는 x64 `D:\11.Music\foobar2000-DarkOne\foobar2000.exe`와 이미 로드한 `Downloads\Stage4-48k-stereo.wav`다. 실행기가 안내할 때까지 재생을 정지한다. 안내가 뜨면 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고 이미 로드한 WAV를 반복 재생한다. 결과는 `REMOTE_EVIDENCE`로 확인한다. 재생 전 중단이면 주기 조회·D3·원복을, 재생에 도달하면 실제 H/S·30초 공급·정상 종료·원복을 판정한다.

## 현장 승인 명령

제출된 한영 고정 명령에서 `$runField`만 승인에 따라 `$true`로 설정했다.

```powershell
& {
    $runField = $true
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

## English summary

One ordinary A06-03 retry is approved. The exact installed endpoint is queried once for its device period and the COM references are released before the unchanged D3 gate. Both observations are preserved. The approved command only changes the submitted field switch to true. No field outcome is claimed.
