# A06-03 푸바 ASIO 48 kHz 권장 32f 후보 및 현장 명령 재검증요청서

[English](STEP08_A06_03_ASIO_48K_PREFERRED_32_VERIFICATION_REQUEST.md)

수정한 한영 명령은 동일합니다. 고정 준비 명령은 무설치 모드에서 통과했고, 기존 DLL과 복구 저널의 해시는 실행 전후 일치했습니다.

지정 포터블 foobar2000 DarkOne의 `ASIO+DSD : DSDPCM (Sound-Device)`에서 권장 32f가 실제 32f 연결로 이어지는지 검증을 요청합니다. 현장 실행은 독립 승인 후 진행합니다. 기존 48 kHz 30초 `H=S=128f` PASS를 기준으로 계승합니다. [설계자 정정 지시](https://github.com/jjh212/SoundDevice/blob/a0aa5aff6b1e5ef629154b78998655e73965603f/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_VALIDATION_ORDER_KO.md) · [128f 기준 판정](https://github.com/jjh212/SoundDevice/blob/dbe7456c9850151fcf9623a0ace5f2dcda3a9bac/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

## 고정 후보와 자체 확인

- 공개 실행기 `7580feda8fd70be7cd72b21c87e63838822fcc30`, 비공개 소스 `69986038c10e650b687e7f1f7deb63a7a7fddb2e`. Release x64, MSVC 19.51.36260.0, Windows SDK 10.0.28000.0, 기존 해시 고정 ASIO SDK 2.3.5로 빌드했습니다. 48 kHz에서 최소·권장값 32f를 보고하며 호스트가 요청한 유효 H를 수락합니다. ETW는 버퍼 한계 보고, `createBuffers` 요청·반환, 시작 결과를 해당 DLL 소유 PID에서 기록합니다. [공개 실행기](https://github.com/jjh212/SoundDevice/commit/7580feda8fd70be7cd72b21c87e63838822fcc30) · [비공개 후보 소스](https://github.com/jjh212/SoundDevice-Evidence/commit/69986038c10e650b687e7f1f7deb63a7a7fddb2e) · [바이너리 매니페스트](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)
- 무등록 DLL 시험에서 48 kHz 최소·권장 32f, 요청 32f·128f 수락, 31f 거부와 96 kHz 권장 128f를 확인했습니다. 후보 DLL 교체 모의 6건, 기존 DLL 교체 모의 6건, 소유 PID 선택 13건, 공급·전송 합성 시험, ETW 생성·중지·판독이 통과했습니다. 합성 P2에서 32f 30초, 호스트 128f 선택, 조기 종료와 불연속을 구별했습니다. 원격 입력 무설치 확인 전후 기존 DLL과 복구 저널 해시가 일치했습니다. [비공개 자체 확인 기록](https://github.com/jjh212/SoundDevice-Evidence/tree/0ea1a64f11ed25d6fdd0a17a94c9fc52f948e474/step08/a06-03/preferred32/offline)
- 현장 후보 DLL 교체, 설계자 WAV 재생, 실제 푸바 요청·응답, 30초 P2 안정성, 조건부 재협상은 미실행입니다.

## 후보 DLL 준비 및 설계자 재생

독립 승인 후 지정 푸바와 ASIO 호스트를 정상 종료하고 **64비트 관리자 Windows PowerShell**에서 아래 블록을 실행합니다. 무설치 검증은 `$checkOnly = $true`로 실행할 수 있습니다. 실제 준비는 기존 SYS·INF·CAT 바인딩과 등록 경로를 사용합니다. 설치 명령 1번의 재실행 없이 기존 사용자 모드 DLL을 백업하고 후보 DLL만 같은 경로에 교체한 뒤 협상 추적을 시작합니다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $revision = '7580feda8fd70be7cd72b21c87e63838822fcc30'
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        "$base/A0603Preferred32.ps1" = '815b745b4ec641d4cbe8ccfd0b5c66ceae0a13b9'
        "$base/Prepare_STEP08_A0603Preferred32.ps1" = '58ee4e09fe4ff6744b5d81158ed13a346788e58a'
        "$base/Invoke_STEP08_A06_Field.ps1" = '8fd7e22898770fc225f519ef1227c2d0505e7b1d'
        "$base/Invoke_STEP08_A0603LiveCapture.ps1" = 'fe17f751939b91133057e186682c3ac706577fa4'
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
    if ((Get-FileHash -LiteralPath $entry).Hash -cne '3D071E7551905128A49B550352F69D720890C3C6F284FCE45783B890370D671C' -or
        (Get-FileHash -LiteralPath $helper).Hash -cne '3E77F2416ECD48D50B09D1A351CDD533A0F1EC6651F77C0479BC94318B78296C') {
        throw 'Candidate capture runner identity mismatch'
    }
    $captureArgs = @('-RunRoot', $run, '-Preferred32')
    if ($playbackFailed) { $captureArgs += '-PlaybackFailed' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry @captureArgs
    if ($LASTEXITCODE) { throw "Candidate capture exited with $LASTEXITCODE" }
}
```

## 같은 캡처의 판정 결과

`Preferred32Result.json`과 콘솔에 `ConnectionStatus`, `CaptureStatus`, `SupplyStability`를 따로 기록합니다. 수신기의 `CAPTURE=PASS`는 수신 결과입니다. 독립 검토의 5초 공백을 연속 45,000개·1,440,000프레임을 유지한 채 재현했습니다. 수정본은 `CONNECTED_32F`, `COMPLETE_WINDOW`, `UNSTABLE`과 P1/P2 최대 간격 5,000.6667ms, 종료 시점 지연 5,000ms를 기록합니다. [독립 HOLD 기록](https://github.com/jjh212/SoundDevice/blob/8b4907648d7f3ade20f44c715fc3fbff6d4130c6/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_INDEPENDENT_REVIEW_KO.md)

- `CONNECTED_32F`는 검증된 DLL 소유 PID가 48 kHz 최소·권장값 32f를 보고하고 실제 `createBuffers(32)`에 성공했으며 P2의 epoch와 H/S가 일치할 때 기록합니다. 호스트가 다른 H를 고르면 `HOST_SELECTED_OTHER_H`를 기록하고 해당 H의 캡처·시간축도 판정합니다.
- 32f에서 `COMPLETE_WINDOW`는 정상 완료 표시와 단일 epoch의 연속 P2 45,000개·1,440,000프레임·`H=S=32f`를 모두 요구합니다. 정상 조기 종료는 `INCOMPLETE_WINDOW`, 비정상 종료는 `CAPTURE_FAILED`입니다.
- 시간축 진단에는 실제 `T=H/48000`과 기존 2T 간격·구간 드리프트 기준을 적용합니다. P1/P2별 2T 초과 횟수, 최대 간격, QPC 시작·끝과 부호 있는 종료 편차를 보존합니다. 종료 편차는 첫 기록부터 마지막 기록까지 QPC 경과 시간에서 같은 프레임 구간의 명목 시간을 뺀 값입니다. 완료 창이 진단 기준을 충족하면 `STABLE_WINDOW`, 초과 후 회복하면 기존 ASIO 승인 사례에 따라 `REVIEW_REQUIRED`입니다. 완료 창 끝에서 양의 지연이 2T를 초과하거나 비정상 종료가 확인되면 `UNSTABLE`입니다. 정상 조기 종료는 `NOT_ESTABLISHED`입니다. 종료 편차는 관측 시간축이며 내부 스케줄러 부채와 원인 귀속에는 별도 근거가 필요합니다. [클럭 진단 기준](https://github.com/jjh212/SoundDevice/blob/7bf4eadc11b0f15514c4ecea338a3488fa5fc634/experiments/common/CSV_SCHEMA.md#clock) · [회복을 확인한 A04 ASIO 승인](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · [A05 실제 앱 시간축](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A05_30S_INTEGRATED_RESULT_KO.md)
- `PASS_32F_WINDOW`는 32f 연결, 캡처 완료, `STABLE_WINDOW`를 모두 요구합니다. `LargerHostPeriodReview=true`는 실제 32f 연결과 공급 불안정이 함께 확인됐을 때만 기록합니다. 명령은 `Renegotiation=NOT_REQUESTED`를 유지합니다. 후속 재초기화 요청, 호스트 반응, 실제 새 `createBuffers`·epoch·P2 H/S는 각각 근거가 필요합니다.

Windows PowerShell 합성 시험 8건이 통과했습니다. 정확히 2T, 2T보다 1 QPC 틱 초과 후 회복, P2만 초과, 5초 공백, 정상 조기·비정상 종료, 128f 안정·불안정 사례를 확인했습니다. [고정 회귀 시험 코드](https://github.com/jjh212/SoundDevice/blob/7580feda8fd70be7cd72b21c87e63838822fcc30/docs/development/STEP08/Test_STEP08_A0603Preferred32Result.ps1) · [비공개 합성 결과](https://github.com/jjh212/SoundDevice-Evidence/blob/7039141952ad12b10f60aed67edbb89756047ba6/step08/a06-03/preferred32/offline/TimingVerdictRegression.json)

현장 실행 후 공개 제품 Git에 판정과 고정 링크를 기록합니다. `RESULT_DIR`의 PCM·P2·협상 ETL/CSV·PID 신원 및 결과는 승인된 비공개 SoundDevice-Evidence에 보존합니다.
