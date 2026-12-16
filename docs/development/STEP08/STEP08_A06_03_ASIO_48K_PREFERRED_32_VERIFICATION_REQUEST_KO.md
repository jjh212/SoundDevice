# A06-03 푸바 ASIO 48 kHz 권장 32f 후보 및 현장 명령 검증요청서

[English](STEP08_A06_03_ASIO_48K_PREFERRED_32_VERIFICATION_REQUEST.md)

지정 포터블 foobar2000 DarkOne의 `ASIO+DSD : DSDPCM (Sound-Device)`에서 권장 32f가 실제 32f 연결로 이어지는지 검증을 요청합니다. 현장 실행은 독립 승인 후 진행합니다. 기존 48 kHz 30초 `H=S=128f` PASS를 기준으로 계승합니다. [설계자 정정 지시](https://github.com/jjh212/SoundDevice/blob/a0aa5aff6b1e5ef629154b78998655e73965603f/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_VALIDATION_ORDER_KO.md) · [128f 기준 판정](https://github.com/jjh212/SoundDevice/blob/dbe7456c9850151fcf9623a0ace5f2dcda3a9bac/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

## 고정 후보와 자체 확인

- 공개 실행기 `52209571c24f4a0f825fb621c63f233bba86f8ab`, 비공개 소스 `69986038c10e650b687e7f1f7deb63a7a7fddb2e`. Release x64, MSVC 19.51.36260.0, Windows SDK 10.0.28000.0, 기존 해시 고정 ASIO SDK 2.3.5로 빌드했습니다. 48 kHz에서 최소·권장값 32f를 보고하며 호스트가 요청한 유효 H를 수락합니다. ETW는 버퍼 한계 보고, `createBuffers` 요청·반환, 시작 결과를 해당 DLL 소유 PID에서 기록합니다. [공개 실행기](https://github.com/jjh212/SoundDevice/commit/52209571c24f4a0f825fb621c63f233bba86f8ab) · [비공개 후보 소스](https://github.com/jjh212/SoundDevice-Evidence/commit/69986038c10e650b687e7f1f7deb63a7a7fddb2e) · [바이너리 매니페스트](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)
- 무등록 DLL 시험에서 48 kHz 최소·권장 32f, 요청 32f·128f 수락, 31f 거부와 96 kHz 권장 128f를 확인했습니다. 후보 DLL 교체 모의 6건, 기존 DLL 교체 모의 6건, 소유 PID 선택 13건, 공급·전송 합성 시험, ETW 생성·중지·판독이 통과했습니다. 합성 P2에서 32f 30초, 호스트 128f 선택, 조기 종료와 불연속을 구별했습니다. 원격 입력 무설치 확인 전후 기존 DLL과 복구 저널 해시가 일치했습니다. [비공개 자체 확인 기록](https://github.com/jjh212/SoundDevice-Evidence/tree/0ea1a64f11ed25d6fdd0a17a94c9fc52f948e474/step08/a06-03/preferred32/offline)
- 현장 후보 DLL 교체, 설계자 WAV 재생, 실제 푸바 요청·응답, 30초 P2 안정성, 조건부 재협상은 미실행입니다.

## 후보 DLL 준비 및 설계자 재생

독립 승인 후 지정 푸바와 ASIO 호스트를 정상 종료하고 **64비트 관리자 Windows PowerShell**에서 아래 블록을 실행합니다. 무설치 검증은 `$checkOnly = $true`로 실행할 수 있습니다. 실제 준비는 기존 SYS·INF·CAT 바인딩과 등록 경로를 사용합니다. 설치 명령 1번의 재실행 없이 기존 사용자 모드 DLL을 백업하고 후보 DLL만 같은 경로에 교체한 뒤 협상 추적을 시작합니다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $revision = '52209571c24f4a0f825fb621c63f233bba86f8ab'
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        "$base/A0603Preferred32.ps1" = '3f697f05f3838542885bfccbb0f40ba6a6f12cf1'
        "$base/Prepare_STEP08_A0603Preferred32.ps1" = '58ee4e09fe4ff6744b5d81158ed13a346788e58a'
        "$base/Invoke_STEP08_A06_Field.ps1" = '8fd7e22898770fc225f519ef1227c2d0505e7b1d'
        "$base/Invoke_STEP08_A0603LiveCapture.ps1" = 'ac86f87ace72452d3f465065d06e802715a1d046'
    }
    function GitPinned {
        & git.exe @args
        if ($LASTEXITCODE) { throw 'Pinned Git operation failed' }
    }
    $root = Join-Path $env:TEMP ('SDA0603Runner-' + [guid]::NewGuid().ToString('N'))
    GitPinned init --quiet $root
    GitPinned -C $root fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
    if ((GitPinned -C $root rev-parse FETCH_HEAD) -cne $revision) { throw 'Unexpected runner commit' }
    $paths = @($blobs.Keys)
    GitPinned -C $root -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
    foreach ($path in $paths) {
        if ((GitPinned hash-object --no-filters -- (Join-Path $root $path)) -cne $blobs[$path]) {
            throw "Runner blob mismatch: $path"
        }
    }
    $runner = Join-Path $root "$base/Prepare_STEP08_A0603Preferred32.ps1"
    $runnerArgs = @()
    if ($checkOnly) { $runnerArgs += '-CheckOnly' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @runnerArgs
    if ($LASTEXITCODE) { throw "Candidate preparation exited with $LASTEXITCODE" }
}
```

`PREFERRED32=READY` 이후 설계자가 지정 푸바를 다시 열어 지정 ASIO+DSD 출력을 선택하고 Downloads의 `Stage4-48k-stereo.wav`를 처음부터 한 번 재생합니다.

## 2번은 재생 중 실행

같은 Windows 사용자 세션의 **64비트 관리자 Windows PowerShell**에서 아래 블록을 별도로 실행합니다. 재생 시작에 실패하면 `$playbackFailed = $true`로 협상 추적만 닫고 원자료를 저장합니다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $playbackFailed = $false
    $run = 'D:\SoundDeviceLab\STEP08_A06_Field\Runs\A06-03_20261216-212517_dc0bd594'
    $support = Join-Path $run 'Preferred32Support'
    $entry = Join-Path $support 'Invoke_STEP08_A0603LiveCapture.ps1'
    $helper = Join-Path $support 'A0603Preferred32.ps1'
    if ((Get-FileHash -LiteralPath $entry).Hash -cne '5D8C471269FE5643D9A4160BD87694CA7067A9413B245BAF0693B8A6F7FDD039' -or
        (Get-FileHash -LiteralPath $helper).Hash -cne '920E9AD6D3D02B8EAF0BA4C410B3AD16C1781312AD68A509970C4F157FCDEE3F') {
        throw 'Candidate capture runner identity mismatch'
    }
    $captureArgs = @('-RunRoot', $run, '-Preferred32')
    if ($playbackFailed) { $captureArgs += '-PlaybackFailed' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry @captureArgs
    if ($LASTEXITCODE) { throw "Candidate capture exited with $LASTEXITCODE" }
}
```

`PREFERRED32=PASS_32F_WINDOW` 기준은 같은 DLL 소유 PID의 48 kHz 최소·권장값 32f, 실제 `createBuffers(32)` 성공, 같은 공급 epoch에서 연속 45,000개 P2 레코드·1,440,000프레임·모든 `H=S=32f`, 정상 캡처 창 완료입니다. P1·P2 최대 기록 간격도 기록합니다. 다른 H가 선택되면 실제 요청·응답과 P2 H/S를 기록합니다. 32f 선택이 실측되고 공급이 불안정한 경우에만 더 큰 호스트 H 재협상 가능성을 확인하며, 재초기화 요청과 실제 새 `createBuffers`·epoch·P2 H/S를 별개로 입증합니다. 가변 `kH`는 이 후보 범위 밖입니다.

현장 실행 후 공개 제품 Git에 판정과 고정 링크를 기록합니다. `RESULT_DIR`의 PCM·P2·협상 ETL/CSV·PID 신원 및 결과는 승인된 비공개 SoundDevice-Evidence에 보존합니다.
