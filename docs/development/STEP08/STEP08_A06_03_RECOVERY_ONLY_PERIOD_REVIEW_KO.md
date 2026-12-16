# 일반 A06-03 복구 전용 검증요청서

[English](STEP08_A06_03_RECOVERY_ONLY_PERIOD_REVIEW.md) | 한국어

`A06-03_20261216-195417_650f8656`의 고정 Recover는 원래 패키지의 서명과 카탈로그를 확인한 후 활성화 이후 소유권 관문에서 중단됐다. 원래 바인딩 교체와 복구 PCM은 시작되지 않았고 저널과 임시 ASIO 등록은 남아 있다. 추가 관리자 읽기 전용 D3 호출은 `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`을 반환했다. 해당 Windows 세션에서 예약 이벤트가 열리지 않았지만, 기존 관문상 오프라인 표본으로 원복할 수 없다. [고정 원복 실패 판정 및 Full](https://github.com/jjh212/SoundDevice/blob/294a11cbdcda2d5993ffe2ba51a7a60c888d925d/docs/development/STEP08/STEP08_A06_03_PINNED_RECOVER_HOLD_KO.md)

아래 경로는 이 실행, 활성 저널 SHA-256, 설치된 후보 SYS·INF·CAT, 대상 토폴로지와 해당 등록에 기록된 동일 DLL 및 매니페스트에 고정된다. 푸바와 관찰기를 정상 종료한 뒤, 기존 경로 조회에서 대상 세션 유휴를 확인한다. 임시 등록과 예약 부재를 확인하고 기존 R3 주기 조회·즉시 해제 직후 D3를 읽는다. 주기 조회 성공, 단일 온라인 장치, `Active=Running=Revoked=0`, 예약 부재를 충족해야 기존 등록 해제·패키지 원복으로 진행한다. 조회 오류, 오프라인, 점유, 등록 또는 패키지 불일치는 드라이버 교체 전에 중단한다. 저널 삭제는 기존 바인딩·기본 역할·포맷·합성 PCM 검사와 현장 복구 영수증 작성 후에만 기존 코드에서 수행한다. 실제 앱 라우팅과 독점 우선순위는 별도 판정 상태를 유지한다. [복구 전용 실제 diff](https://github.com/jjh212/SoundDevice/commit/4fe392751cb6fd1273f277ca855cc3ee7584b921)

새 경로는 고정 명령 기본값으로 원격 실행기 및 현장 staging 바이트를 무설치 확인하고, 모의 D3에서 오프라인·장치 수 불일치·활성·실행·회수·조회 오류·프로세스·예약·등록 드리프트의 거부를 확인했다. 실제 호스트에서 주기 조회가 온라인 관문을 통과시킬지는 미확인이다. 복구 전용 분기는 독립 승인 대기이며 후보 재생은 미실행이다. [무설치 확인 기록](STEP08_A06_03_RECOVERY_ONLY_PERIOD_REVIEW_EVIDENCE.json)

복구 이후 별도 검토에서는 **앱 재생 대기**와 **30초 관측 진입**을 분리한다. 재생 대기의 정상적인 유휴 오프라인 표본은 UTC/QPC 및 전체 D3 필드와 함께 따로 기록한다. 장치 수 불일치, D3 호출 오류, 모순된 점유 또는 회수는 중단을 유지한다. 실제 관측은 온라인, 유효한 ASIO 세대, WASAPI 비실행, 고정 DLL·foobar2000/PID, 신선한 P2 프레임이 모두 확인된 시점에만 시작한다. 재생 중 기준과 종료·복구 판정은 현행 절차를 적용한다. 해당 변경은 이번 복구용 diff에 포함하지 않았다.

## 고정 복구 명령

기본값은 무설치 검사다. 이 복구 전용 경로의 독립 승인 후 격리 호스트의 관리자 x64 PowerShell에서 푸바와 관찰기를 정상 종료한 상태로 `$runRecovery = $true`를 한 번 사용한다. 실행 뒤 출력된 같은 `PUBLISH_RUN`을 기존 승인 게시 전용 분기 `-OrdinaryA0603 -PublishRun`으로 올린다. 게시만 실패하면 같은 ID로 게시만 재개한다.

```powershell
& {
    $runRecovery = $false
    $ErrorActionPreference = 'Stop'
    $rev = '4fe392751cb6fd1273f277ca855cc3ee7584b921'
    $base = 'docs/development/STEP08'
    $pins = [ordered]@{
        'Invoke_STEP08_A06_Field.ps1' = 'd4ced88edb04319061c4ef09cac52f3463b23415'
        'Test_STEP08_PostInstallD3Evidence.ps1' = '12a808975a60ed0b7144b4ea292e8a13e99f3d6e'
    }
    $lab = 'D:\SoundDeviceLab\STEP08_A06_Field'
    $journal = Join-Path $lab 'ActiveRecovery.json'
    if ((Get-FileHash -LiteralPath $journal).Hash -cne '0C4F0703F90BA982ED1B0D9907AD3FD465722C30C087DD3084C84DDFA773128B') { throw 'Active journal differs from the fixed run' }
    $cls = 'HKLM:\SOFTWARE\Classes\CLSID\{81482BB3-3A83-46DF-92E9-39D0526A6FA1}\InprocServer32'
    $dll = (Get-Item -LiteralPath $cls).GetValue('')
    $inputs = Split-Path -Parent $dll
    $manifest = Join-Path $inputs 'Manifest.json'
    if ((git hash-object --no-filters -- $manifest) -cne '1465f25b1954dcccdec996be438c8656acf856cc' -or $LASTEXITCODE) { throw 'Original staging manifest mismatch' }
    $rows = (Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json).Files
    foreach ($item in $rows) {
        $file = Join-Path $inputs $item.Path
        if ((Get-Item -LiteralPath $file).Length -ne $item.Bytes -or (Get-FileHash -LiteralPath $file).Hash -cne $item.SHA256) { throw "Original staging identity differs: $($item.Path)" }
    }
    $dir = Join-Path $env:TEMP ('SDA0603Recovery-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned recovery fetch failed' }
    $zip = Join-Path $dir 'Recovery.zip'
    $paths = @($pins.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Recovery export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $pins.Keys) {
        if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $pins[$name] -or $LASTEXITCODE) { throw "Recovery blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_A06_Field.ps1"
    $options = @('-Case','Recover','-OrdinaryA0603RecoveryPeriod','-OrdinaryA0603Tree',$inputs,'-OutputRoot',$lab)
    if ($runRecovery) {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @options -AdaptiveReceiptPointer (Join-Path $dir 'RecoveryPointer.json')
        if ($LASTEXITCODE) { throw "Recovery exited with $LASTEXITCODE. Preserve the journal and publish the same RunId." }
    } else {
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner @options -AdaptiveCheckOnly
        if ($LASTEXITCODE) { throw 'No-install recovery input check failed' }
        $fixture = Join-Path $dir "$base/Test_STEP08_PostInstallD3Evidence.ps1"
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $fixture -OutputRoot (Join-Path $dir 'OfflineEvidence')
        if ($LASTEXITCODE) { throw 'No-install recovery fixture failed' }
        Write-Host "RECOVERY_PREFLIGHT=$dir"
    }
}
```
