# STEP 08 WPR Power 재생 전 진단 실행기 — 검증 요청

[English](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION.md) | 한국어

같은 Exclusive 후보를 설치 한 번으로 관찰하는 `D0-Diagnostic` 모드를 준비했다. 후보 제품·패키지와 기존 D3 장치 수·온라인·유휴·점유 관문은 유지했다. 이번 제출은 **실행기 준비 및 오프라인 검증**이다. [독립 판정과 구현지시](https://github.com/jjh212/SoundDevice/blob/58f410adf074b76fd5aaca9e66ae23ac53e47f67/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE_INDEPENDENT_REVIEW_KO.md) · [고정 실행기 실제 diff](https://github.com/jjh212/SoundDevice/commit/a8f192951f031a86a88b9fc6847799af0c29d00c) · [오프라인 검사 기록](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_EVIDENCE.json)

1. 기존 WPR 또는 충돌 가능 커널 추적을 조회한다. 이미 실행 중이거나 상태를 확인할 수 없으면 후보 설치 전에 중단한다. 시작하는 Power 파일 추적에는 고유한 이름을 붙이고, 종료·취소 요청을 그 인스턴스에만 보낸다. [WPR 상태와 인스턴스 옵션](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options#instancename)
2. 설치 요청·완료, 바인딩 확인, 대상 엔드포인트 확인, D3 조회 및 판정의 UTC·QPC를 `PowerTimeline.csv`에 기록한다. 추적 시작과 원복 직전에는 UTC 및 QPC가 담긴 WPR 표식을 쓴다. 기존 설치 신원·엔드포인트 토폴로지·`PostInstallD3.json`을 같은 Full에 넣는다. 후보 재생, ASIO 등록, PCM 세션 호출은 관찰 분기에서 하지 않는다.
3. 설치를 시작한 뒤에는 관문 판정, 식별 실패, 추적·시간 오류와 관계없이 기존 원복 경로를 호출한다. WPR 도구 호출은 개별 제한 시간을 적용하고 180초 관찰 상한은 단계 경계에서 검사한다. 진행 중인 설치·원복 명령은 중간에 종료하지 않는다. 정상 원복 후 기존 패키지에서 수행하는 합성 PCM은 후보 관찰과 별개다. 기존 원복 조건에서 보류하면 저널과 오류를 보존한다.
4. 비공개 Full에 `Power.etl`이 있으면 함께 게시하고, 추적 상태·유실 통계·표식·대상 신원 및 원복 증거를 유지한다. WPR 수집기와 최종 ETL 헤더의 유실을 따로 확인한다. ETL 누락·유실 및 검증 불가를 상태로 구분한다. D0 원인은 `INCONCLUSIVE`로 두고, 검증에서 대상 장치의 D-state 전이를 타임라인과 대응한다.

모의 16건에서 기본·명명 추적 충돌, 상태 확인 불가, 시작 실패·부분 시작·표식 실패는 설치 전 중단했다. 설치에 도달한 경우 관문 통과·거부, 엔드포인트 실패, 상한 초과, 유실·ETL 누락, 종료 실패에서 원복 호출과 Full 보존을 확인했다. 원복 보류 모의에서는 저널이 남았다. 임시 Git에 모의 Full을 게시해 새 체크아웃에서 진단·복구 자료 6개를 재해시했다. 기존 D3 모의 12건과 고정 입력 21개·디스패치 8개의 읽기 전용 검사도 통과했다.

## 고정 명령

기본값은 오프라인 픽스처와 무설치 입력 확인을 실행한다. **독립 승인 뒤** 격리 호스트의 관리자 PowerShell에서 `$runObservation = $true`로 한 번 호출한다. 게시만 실패하면 `$runObservation = $false`, `$publishRun`에 기존 ID를 넣는다.

```powershell
& {
    $runObservation = $false  # After independent approval, set to $true for one diagnosis
    $publishRun = ''          # After a publication failure, use the same PUBLISH_RUN ID
    if ($runObservation -and $publishRun) { throw 'Choose one diagnosis or publish-only retry' }
    $rev = 'a8f192951f031a86a88b9fc6847799af0c29d00c'
    $dir = Join-Path $env:TEMP ('SDD0Runner-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '860d4c868c44ffa9e3f14739030199d2b89622f9'
        'Invoke_STEP08_A06_Field.ps1' = '42eed5ec1c08461ae412f56df72aa1131e9748ae'
        'Stage4PowerObservation.ps1' = '2497bcb342db7736cbbfab2050583200774d6c71'
        'Test_STEP08_Stage4PowerObservation.ps1' = '4835a3d36e2cb03117ab55089c84eff720dee0ae'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $zip = Join-Path $dir 'Runner.zip'
    $paths = @($blobs.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Raw runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $blobs.Keys) {
        $actual = git hash-object --no-filters -- (Join-Path $dir "$base/$name")
        if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -PublishRun $publishRun }
    elseif ($runObservation) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -FieldCase D0-Diagnostic }
    else {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/Test_STEP08_Stage4PowerObservation.ps1")
        if ($LASTEXITCODE) { throw 'Power observation offline tests failed' }
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -FieldCase D0-Diagnostic -CheckFieldInputs
    }
    if ($LASTEXITCODE) { throw "Power observation command exited with $LASTEXITCODE" }
}
```
