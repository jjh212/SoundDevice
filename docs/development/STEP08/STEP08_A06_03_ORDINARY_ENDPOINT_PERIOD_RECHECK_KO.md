# STEP 08 일반 A06-03 엔드포인트 주기 조회 보완 검증요청서

[English](STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RECHECK.md) | 한국어

첫 일반 A06-03 실행 `A06-03_20261216-194009_04f44119`는 후보 설치 신원을 확인한 뒤 D3 `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`에서 중단됐다. ASIO 등록과 재생은 미실행이다. 독립 검증에서 기존 바인딩·기본 역할·포맷 복구, 복구 PCM 144,072프레임 전량 일치, 정상 terminal, 저널 해제를 확인했다. [첫 현장 독립 판정](https://github.com/jjh212/SoundDevice/blob/f893e12947b5615e60dd427021d07995a776bc5b/docs/development/STEP08/STEP08_A06_03_ORDINARY_FIELD_D3_REVIEW_KO.md)

기존 R3 실행기는 설치된 바인딩을 검증하고 정확한 후보 엔드포인트를 식별한 뒤 `IAudioClient`로 장치 주기를 조회하고 인터페이스를 해제한 다음 유휴 상태를 확인했다. R3 최초 D3는 온라인이었고 후속 표본에는 오프라인 값도 있었다. R3 유휴 관문에서 온라인 값은 참고 항목이었다. 주기 조회가 후보 장치 온라인 상태에 미치는 영향은 미확인이다. [R3 소스](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/docs/development/ASIO/Run_A06_02_R3_H32_Recovery30.ps1#L523) · [R3 순서·근거 대조](https://github.com/jjh212/SoundDevice/blob/25e063b5fc9ec8ea6588f8ba2ba2f1261274550f/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE.md)

일반 A06-03 실행기는 검증된 후보 엔드포인트에 기존 `ReadPeriod`를 한 번 호출한 직후 D3를 조회한다. 이 함수는 스트림을 초기화하거나 시작하지 않고 기본·최소 주기를 읽은 뒤 클라이언트와 장치 인터페이스를 해제한다. `PostInstallEndpointPeriod.json`에 엔드포인트 ID, UTC/QPC 시각, 주기(100ns 단위) 또는 호출 오류를 저장한다. D3는 별도 원자료를 남기며 단일 온라인 장치·유휴·점유·회수 조건을 그대로 적용한다. 한쪽이라도 거부되면 ASIO 등록·재생 전에 중단하고 기존 원복·Full 게시 경로로 이어진다. 서명, 후보 신원 검사, 승인 입력 8개의 바이트를 유지했다. 일반 R3 소스 기준은 `40c1af2506a141348081195d11a6f4a7741f7967`이다. [실행기 실제 diff](https://github.com/jjh212/SoundDevice/commit/d6b1c11498521c5fd9d39b70e8c96db358184167) · [승인 입력 manifest](https://github.com/jjh212/SoundDevice-Evidence/tree/ff70b7f54fbea642a0aa137177ff65d5227bc1b9/step08/a06-03/inputs)

Windows 오프라인 검증에서 실제 COM 호출 없이 주기 조회 헬퍼를 컴파일하고, 실행기의 관문을 모의 입력으로 시험했다. 주기 조회 성공 후에도 D3 오프라인은 거부됐고, D3가 정상이어도 주기 조회 오류는 거부됐다. 모의 원복 후 Full을 풀어 두 원자료의 바이트를 확인했다. 원격에서 새로 가져온 A06-03과 Recover는 무설치 사전검사를 통과했다. 이 리비전의 후보 설치·ASIO 등록·재생은 미실행이다. [고정 검증기](https://github.com/jjh212/SoundDevice/blob/d6b1c11498521c5fd9d39b70e8c96db358184167/docs/development/STEP08/Test_STEP08_PostInstallD3Evidence.ps1) · [Windows 확인 기록](STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RECHECK_EVIDENCE.json)

## 고정 명령

기본값은 무설치 사전검사다. 신규 독립 승인 후 설계자가 격리 호스트에서 `$runField = $true`로 바꿔 기존 foobar2000·시험 WAV의 30초 절차를 한 번 실행한다. 게시만 실패하면 `$runField = $false` 상태에서 `$publishRun`에 원래 실행 ID를 지정한다. 현장 인계에는 비공개 Full 링크와 설치 후 두 조회 기록, 원복 근거를 포함한다. 재생에 도달하면 실제 로드 DLL, foobar2000 PID, D3 세대, H/S, P2 시퀀스와 terminal을 함께 제출한다.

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
