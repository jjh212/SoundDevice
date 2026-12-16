# 일반 A06-03 앱 대기·두 번의 Enter 구현 검증요청서

[English](STEP08_A06_03_APP_WAIT_IMPLEMENTATION.md) | 한국어

일반 A06-03 앱 대기에서만 장치·경로·예약·D3·PCM 증거가 모두 유휴를 가리키는 오프라인 상태를 기록하고 대기한다. 호출 오류, 장치 수 불일치, 회수, 경쟁 또는 모순은 중단한다. 새 재생 Enter 이후에만 단일 온라인 D3, 유효 ASIO 세대, 지정 플레이어의 전체 경로와 실제 PID, 고정 DLL, 동일 epoch/session의 신선한 48 kHz P2를 확인하고 `GateQpc`를 한 번 연다. 두 번째 Enter 직후 유효한 시작 대기 상태라면 같은 Enter를 유지해 최대 10초 동안 기술 관문을 다시 표본화한다. 지연 도달한 신선한 P2는 새 조작 없이 같은 창에 진입하고, 제한 시간 초과는 관측 미개시로 종료한다. 32f 요청 근거가 없으면 미관측으로 두고 실제 H/S를 남긴다. [최종 구현 지시](https://github.com/jjh212/SoundDevice/blob/740ae6354bc9b534ab0b09abc2f64714ed43ea47/docs/development/STEP08/STEP08_A06_03_APP_WAIT_PROCEDURE_INDEPENDENT_REVIEW_KO.md#설계자-안내와-enter-확인) · [실제 diff](https://github.com/jjh212/SoundDevice/commit/a025c1c2d094597eb05a34bcd2daf4dfd2522e2c)

30초 관측이 완료되거나 관측이 중단되면 실행기가 확인된 시험에만 정상 Stop을 보낸다. 대상 푸바 한 인스턴스의 전체 경로·PID·Windows 세션과 현재 D3 세대, ASIO epoch/session 및 신선한 P2가 다시 일치해야 같은 실행 파일의 `/stop`을 호출한다. 예약 해제를 짧게 확인한 뒤 기존 원복·Full 게시가 이어진다. 확인된 재생이 이미 끝났다면 Stop을 보내지 않는다. 세션이 바뀌거나 안전한 원복 관문을 충족하지 못하면 HOLD 및 저널을 남긴다. 30초 미완료는 미완료로 기록하고 WAV를 다시 재생하지 않는다. [foobar2000 Stop 명령](https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3ACommandline_Guide)

새 실행의 저널에는 같은 실행의 설치 후보 바인딩, 토폴로지 엔드포인트와 처음 임시 등록에 사용한 고정 DLL 경로가 남는다. 자동 원복과 이 리비전의 Recover는 해당 저널의 후보·등록 소유권·서명·경로 유휴를 확인한다. 정상 정지 후 엔드포인트 주기를 한 번 조회·해제하고 엄격한 단일 온라인 D3·유휴·예약 관문을 다시 통과해야 원래 바인딩으로 되돌린다. 원복 영수증·합성 PCM·저널 해제는 기존 경로에서 확인한다. 이 리비전의 새 실행 전용이며 이전 실행의 일회 승인 명령을 사용하지 않는다. [이전 독립 복구 PASS](https://github.com/jjh212/SoundDevice/blob/a5ae480f37bfafcdba5e95a90fb0286d8abbda40/docs/development/STEP08/STEP08_A06_03_ORDINARY_RECOVERY_PASS_KO.md)

무설치 검증에서 두 단계의 무입력 대기와 이전 Enter 배제, 같은 Enter 이후 지연된 정상 P2의 1회 관측 진입, 시작 대기 제한 시간 초과와 기술 관문 실패 시 관측 0회, Q 취소, 세션 변경 및 조기 완료 중단, 정상 30초 완료 후 지정 Stop 1회와 이후 원복·게시 호출 순서를 확인했다. 원복 모의에서 오프라인이면 기존 등록·바인딩과 저널이 보존됐고 온라인 유휴 관문 통과 시에만 기존 복구 PCM·최종 바인딩·저널 해제에 도달했다. 실제 설치·재생·Stop·원복은 이 변경에서 실행하지 않았다. 지정 앱의 현장 Stop 전달과 후보 30초 H/S·P2·terminal은 다음 독립 승인 실행에서 확인한다. [무설치 기록](STEP08_A06_03_APP_WAIT_IMPLEMENTATION_EVIDENCE.json)

## 현장 조작 두 단계

격리 호스트의 x64 관리자 PowerShell에서 아래 명령을 사용한다. 이미 로드한 Downloads의 `Stage4-48k-stereo.wav`는 준비된 60초 48 kHz stereo PCM이다. 실행기가 원격 준비 WAV와 같은 해시인지 확인한다. 준비된 플레이어 상태는 PCM 변환 DSP 비활성 및 반복 재생 꺼짐이다.

1. 임시 등록 뒤 **1/2** 안내가 뜨면 `D:\11.Music\foobar2000-DarkOne\foobar2000.exe`의 **Preferences → Playback → Output**에서 **ASIO+DSD : DSDPCM (Sound-Device)**를 선택하고 적용한다. 재생은 정지 상태로 유지하고 관리자 PowerShell 창에서 **Enter**를 한 번 누른다.
2. **2/2** 안내가 뜨면 푸바 재생 목록에 있는 Downloads WAV를 처음부터 **한 번** 재생하고 관리자 PowerShell 창에서 **Enter**를 한 번 누른다. 오류가 보이면 Enter 대신 콘솔에서 Q 또는 X로 중단한다. 이후 실행기가 30초 관측, 확인된 시험 재생의 정상 정지, 원복 및 Full 게시를 처리한다. 추가 Enter나 수동 타이머는 없다.

## 고정 명령

기본값은 무설치 확인이다. 새 독립 현장 승인 후 `$runField = $true`를 한 번 사용한다. 같은 리비전의 새 활성 저널이 원복 HOLD로 남으면 승인된 복구에만 `$recover = $true`를 사용한다. 게시만 실패하면 두 스위치를 false로 두고 `$publishRun`에 같은 실행 ID를 지정한다.

```powershell
& {
    $runField = $false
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
