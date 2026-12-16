# 일반 A06-03 복구 전용 독립 승인

**기존 원래 드라이버 복구 1회 승인.** 이 명령은 실행 `A06-03_20261216-195417_650f8656`의 활성 저널에 적용한다. 새 A06-03 재생은 복구 완료와 별도 판정 이후다.

한영 고정 명령, 실행기·모의 검증기 두 원격 blob, 승인 입력 manifest와 제출한 무설치 결과를 대조했다. 현장 활성 저널의 SHA-256이 수정본에 고정된 값과 일치했고 푸바와 대상 관찰 프로세스가 실행되지 않은 상태를 읽기 전용으로 확인했다. 기존 패키지 서명·카탈로그 검사, 정확한 후보 바인딩과 저널 엔드포인트 검증, 앱 유휴·임시 등록 소유권·예약 확인 뒤에만 주기 조회와 D3 검사를 수행한다. 후보 엔드포인트의 주기를 읽고 참조를 해제한 뒤 `Devices=1, Online=1, Active=Running=Revoked=0`과 예약 부재가 확인되어야 기존 등록 제거와 원래 패키지 설치로 진행한다. 관문이 실패하면 기존 저널을 보존한다. 성공은 원래 바인딩, 기본 출력 역할·포맷, 합성 PCM, 복구 영수증, 저널 해제로 확인한다. 실제 관리자 복구 실행과 Windows 모의 재실행은 이번 독립 검토에서 수행하지 않았다. [수정 diff](https://github.com/jjh212/SoundDevice/commit/4fe392751cb6fd1273f277ca855cc3ee7584b921) · [무설치 기록](https://github.com/jjh212/SoundDevice/blob/00659783dc58a02048d14af8a47ea2bf4566b21f/docs/development/STEP08/STEP08_A06_03_RECOVERY_ONLY_PERIOD_REVIEW_EVIDENCE.json)

## 복구 승인 명령

푸바를 정상 종료한 상태에서 격리 호스트의 64비트 관리자 PowerShell에 아래 블록을 한 번 붙여넣는다. 제출 명령에서 `$runRecovery`만 `$true`로 설정했다. `PUBLISH_RUN` 또는 콘솔 마지막 줄을 확인한다. 게시가 남으면 기존 고정 게시 전용 흐름에서 같은 ID를 사용한다.

```powershell
& {
    $runRecovery = $true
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

## English summary

One journal-bound rollback to the original package is approved. Package, endpoint, registration, reservation and idle state are checked before the existing rollback and PCM recovery gates. No further playback case is approved. The submitted command only changes the recovery switch to true.
