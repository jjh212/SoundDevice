# 일반 A06-03 재생 확인용 설치 전용 명령

[English](STEP08_A06_03_PLAYBACK_INSTALL_ONLY.md) | 한국어

이번 단계는 **설치 명령 하나와 설계자의 실제 푸바 재생 확인**이다. 명령은 승인된 격리 호스트의 x64 관리자 PowerShell에서 실행한다. 패키지 신원과 기존 장치·유휴·서명 관문을 확인한 뒤 커널과 ASIO 등록을 설치하고 종료한다. `INSTALL=PASS`는 설치·등록 성공을 의미한다. 설치가 끝나면 지정 푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고 준비한 WAV를 재생해 실제 시작 여부를 확인한다. Play가 시작되지 않으면 이 단계는 구현 실패로 기록하고 검증자에게 전달한다. [설계자 확정 절차](https://github.com/jjh212/SoundDevice/blob/bbb8b7fc89d339c738cf5d1e610c73c172f12aeb/docs/development/STEP08/STEP08_A06_03_INSTALL_AND_CAPTURE_DIRECTIVE_KO.md)

재생 전용 ASIO DLL은 `start()`에서 외부 수신기 핸드셰이크 없이 호스트 콜백과 완성된 프레임 검증을 시작한다. 이 후보는 검증된 호스트 프레임을 외부로 공급하거나 캡처 파일로 쓰지 않는다. Play 시점의 전용 D3 요청은 단일 장치와 무경쟁 상태를 확인하고 WDF로 D0에 진입한 뒤 기존 온라인·소유권 관문을 다시 적용한다. 참조는 같은 ASIO lease에 묶이고 실패 또는 핸들 정리 시 반환된다. 설치 직후 상태가 유휴 오프라인이어도 단일 장치·무점유가 확인되면 등록을 완료할 수 있다. [커널 diff](https://github.com/jjh212/SoundDevice/commit/a26e9b6316d9adaa42a2628d2e94cf67ffe2aa43) · [ASIO diff](https://github.com/jjh212/SoundDevice-Evidence/commit/7bde9a8269cb947886d498fc7d7b965b5dfb46b7) · [WDF D0 동작](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/a-device-returns-to-its-working-state)

빌드한 일반 R3 기반 SYS와 신규 ASIO DLL, `DriverVer`만 달라진 INF, 설치·원복 확인에 필요한 기존 도구 세 개를 비공개 Git에 고정했다. 설치 성공 시 설치 영수증과 기존 안전 원복용 저널이 같은 실행에 남는다. 등록 또는 설치 실패는 기존 원복을 시도하고, 안전 조건을 확인할 수 없으면 저널을 보존한다. 실제 설치·푸바 재생은 미실행이다. [패키지와 빌드 증거](https://github.com/jjh212/SoundDevice-Evidence/tree/f43c3ad57b6cb976f4ba0fbcac638bae287e77e9/step08/a06-03/playback-install) · [설치 실행기 diff](https://github.com/jjh212/SoundDevice/compare/dcc9857eb78746baaf9e801265a1f6b249e1be63...eabe04906733701e5f64220551a35fd6b62e7bf7) · [무설치 결과](STEP08_A06_03_PLAYBACK_INSTALL_ONLY_EVIDENCE.json)

## 설치 명령

아래 블록을 그대로 실행하면 설치만 수행한다. 예시 출력은 다음과 같다.

- 성공 `INSTALL=PASS RUN_ID=A06-03_… OUTPUT=ASIO+DSD : DSDPCM (Sound-Device)`와 `INSTALL_RECEIPT=…`
- 실패 `INSTALL=FAIL …`과 오류 내용

```powershell
& {
    param([switch]$VerifyOnly)
    $ErrorActionPreference = 'Stop'
    try {
        $rev = 'eabe04906733701e5f64220551a35fd6b62e7bf7'
        $base = 'docs/development/STEP08'
        $dir = Join-Path $env:TEMP ('SDA0603Install-'+[guid]::NewGuid().ToString('N').Substring(0,8))
        $pins = [ordered]@{
            'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '8244bcd6a9ea40764c90ac6774995f9da30c6d4e'
            'Invoke_STEP08_A06_Field.ps1' = 'e9cf0131d85892031ebe66a1639d7c7d78f67d9f'
            'Test_STEP08_A0603PlaybackInstallOnly.ps1' = '21fe9353909453cdde9354e2082730f29d737fed'
            'Test_STEP08_PostInstallD3Evidence.ps1' = '4559b6756050d3b00d17075d06c7e14cd6d75efa'
        }
        git init --quiet $dir
        if ($LASTEXITCODE) { throw 'Git init failed' }
        git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
        if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned installer fetch failed' }
        $zip = Join-Path $dir 'Installer.zip'
        $paths = @($pins.Keys | ForEach-Object { "$base/$_" })
        git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
        if ($LASTEXITCODE) { throw 'Installer export failed' }
        Expand-Archive -LiteralPath $zip -DestinationPath $dir
        foreach ($name in $pins.Keys) {
            if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $pins[$name] -or $LASTEXITCODE) { throw "Installer blob mismatch: $name" }
        }
        $script = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
        $argsList = @('-OrdinaryA0603','-FieldCase','A06-03','-A0603PlaybackInstall','-OutputRoot',(Join-Path $dir 'Inputs'))
        if ($VerifyOnly) { $argsList += '-CheckFieldInputs' }
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script @argsList
        if ($LASTEXITCODE) { throw "Installer exited with $LASTEXITCODE" }
        if ($VerifyOnly) {
            foreach ($fixture in 'Test_STEP08_A0603PlaybackInstallOnly.ps1','Test_STEP08_PostInstallD3Evidence.ps1') {
                $output = Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($fixture))
                powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/$fixture") -OutputRoot $output
                if ($LASTEXITCODE) { throw "No-install fixture failed: $fixture" }
            }
            Write-Host "NO_INSTALL_EVIDENCE=$dir"
        }
    } catch {
        if (-not $VerifyOnly) { Write-Host "INSTALL=FAIL $($_.Exception.Message)" }
        throw
    }
}
```
