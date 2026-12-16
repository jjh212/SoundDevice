# STEP 08 4단계 원격 P01 재검토 및 첫 현장 실행 승인

## 판정

수정 실행기의 원격 증거 보존과 게시 재개에 대한 사전검토가 완료됐다. **승인된 격리 Windows 시험 호스트에서 `Exclusive` 첫 현장 시험을 한 번 실행한다.** WASAPI 독점 48 kHz/32f 요청과 30초 시나리오로 적응형 후보를 검증한다. 이 조건은 고정 R3의 동형 실측 근거가 있으며 별도 재생 앱이나 수동 라우팅 변경을 요구하지 않는다.

현장 P01, 공급 안정성 개선, 정상 원복 및 실제 현장 게시 결과는 실행 후 판정한다. 이번 후보의 범위는 실제 `S=H` 공급의 회수·선행 예약 비교다. 최신 정책의 독점 재협상·가변 `S=kH`와 공유 연결 시 적응형 주기 결정의 검증은 이 실행 범위에 포함되지 않는다.

## 독립 확인

- 고정 실행기 리비전 `a7b9cd94797b857e486382e5a3f73cc8005caac9`, 상위 실행기 blob `748151c5e8f1bc9631a1b3f675682ed12e514924` 및 A06 실행기 blob `98f3f85e14863071fe53eaa39af313ac7dac5f65`을 확인했다. 한영 명령 본문이 일치한다. 후보 입력 리비전과 21개 원본의 기존 검증 신원은 변경되지 않았다. [후보 검증 기록](https://github.com/jjh212/SoundDevice/blob/e6ecb6a76fe734d6e5ee5b53c0401d14f1afcfee/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_INDEPENDENT_PREFLIGHT_REVIEW.md)
- 모의 비공개 고정 커밋 `470d7018f7f123283e747a5d53cdef1f63796925`에서 원격 바이트를 읽어 Full 15개 분할, 부속 파일 3개와 게시 영수증을 합해 19개 SHA-256을 재계산했다. 세 게시 커밋과 합쳐진 60,925바이트 7z 헤더 CRC를 확인했다. 이 모의 시험의 원본 6개 추출 및 재호출 결과는 구현자 증거를 인수했다. [비공개 고정 모의 결과](https://github.com/jjh212/SoundDevice-Evidence/tree/470d7018f7f123283e747a5d53cdef1f63796925/step08/adaptive-stage4/results/MockP01_20261216-192000_91c2d8a5/4a4b67a83e5fe2eb) · [구현자 모의 검증](https://github.com/jjh212/SoundDevice/blob/a5131b7fedd5a6100d4f4c5931c630acc0757f51/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_REMOTE_P01_EVIDENCE.json)
- 실제 배치는 48 MiB 이하 Full을 사용한다. 게시 전에 각 분할 및 상태·원자료 목록의 해시를 확인한다. 같은 실행에서 이미 게시된 바이트를 확인해 누락분만 보내고 새 체크아웃에서 재확인한다. `-PublishRun`은 입력 준비·서명·설치·재생보다 앞에서 분기한다. 시험 결과의 종료 오류와 복구 저널 상태는 게시 성공과 별도로 확인한다. [실행기 실제 수정](https://github.com/jjh212/SoundDevice/commit/a7b9cd94797b857e486382e5a3f73cc8005caac9)

## 승인 명령

```powershell
& {
    $case = 'Exclusive'
    $publishRun = ''  # Set PUBLISH_RUN here to retry publication only
    if ($case -and $publishRun) { throw 'Select a field case or a publish-only run ID' }
    $rev = 'a7b9cd94797b857e486382e5a3f73cc8005caac9'
    $dir = Join-Path $env:TEMP ('SoundDevice-Stage4Runner-' + [guid]::NewGuid().ToString('N'))
    $paths = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '748151c5e8f1bc9631a1b3f675682ed12e514924'
        'Invoke_STEP08_A06_Field.ps1' = '98f3f85e14863071fe53eaa39af313ac7dac5f65'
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

호스트가 승인된 기존 시험 인증서와 복구 신원을 갖추고 비공개 Git을 읽고 게시할 수 있어야 한다. 실행 후 `REMOTE_EVIDENCE` 고정 링크로 결과를 검증한다. 게시만 실패했다면 위 블록에서 `$case = ''`, `$publishRun = '<PUBLISH_RUN 값>'`으로 지정해 **같은 결과의 게시만 재개**한다. 활성 복구 저널을 알리는 실패는 현장 조건을 재실행하기 전에 복구 상태를 확인한다.

## English disposition

The fixed runner and remote evidence restart passed independent preflight review. Approve one isolated `Exclusive` field run under the command above. All 15 synthetic archive volumes, three sidecars and the receipt were hashed directly from the private remote. Actual field P01, stability, rollback and publication remain to be verified. Scope is adaptive scheduling under S=H.
