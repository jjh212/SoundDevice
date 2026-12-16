# STEP 08.2 A06-03 1번 측정기 설치 프로그램 검증요청서

[English](STEP08_2_A06_03_PROGRAM1_METER_INSTALL_VERIFICATION_REQUEST.md)

기존 A06-03 실행 `A06-03_20261216-212517_dc0bd594`의 32f ASIO 구성을 사용하는 **1번 설치 프로그램**의 독립 검증을 요청합니다. 등록 DLL·백업·복구 저널을 확인하고 `Preferred32Support`에 필요한 두 실행 파일의 고정 바이트를 설치합니다. 이미 일치하는 파일은 그대로 사용하며, 다른 바이트가 있으면 덮어쓰기 전에 실패로 반환합니다. 32f DLL은 현장에 등록된 후보를 재사용합니다. 후보가 다르면 이 설치 프로그램은 실패를 보고합니다. [설계자 정본](https://github.com/jjh212/SoundDevice/blob/f165f5e0efa0fdf3f017f76af6df1395594c6610/docs/development/STEP08/STEP08_2_A06_03_STOP_EVIDENCE_DIRECTIVE.md) · [고정 설치 및 시험 소스](https://github.com/jjh212/SoundDevice/commit/d146ff16bd8d78808b5ce9eb454de407c271cb62)

1번은 입력, 재생·정지 감지, ETW, 수신, 측정 호출 없이 완료 표시 후 종료합니다. 2번 프로그램과 중단된 종결 계측 초안은 이번 변경 범위 밖입니다. SYS·INF·CAT과 ASIO 등록은 기존 설치를 계승합니다.

## 고정 설치 명령

현장 검증 승인 후 기존 설치에 쓰기 권한이 있는 **64비트 Windows PowerShell**에서 실행합니다. 독립 검증은 `$checkOnly = $true`로 실행할 수 있습니다. 1번 프로세스는 성공 시 `PROGRAM1_INSTALL=PASS`와 종료 코드 0, 실패 시 `PROGRAM1_INSTALL=FAIL REASON=...`과 종료 코드 1을 반환합니다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $checkOnly = $false
    $env:GIT_TERMINAL_PROMPT = '0'
    $env:GCM_INTERACTIVE = 'never'
    $revision = 'd146ff16bd8d78808b5ce9eb454de407c271cb62'
    $path = 'docs/development/STEP08/Install_STEP08_2_A0603Meter.ps1'
    $blob = 'a3ef9da99669ff543aa04ac7b16438f8566f4d03'
    $checkout = Join-Path $env:TEMP ('SDA0603Program1-' + [guid]::NewGuid().ToString('N'))
    function Invoke-PinnedGit {
        & git.exe @args
        if ($LASTEXITCODE) { throw "Git failed (exit $LASTEXITCODE)" }
    }
    Invoke-PinnedGit init --quiet $checkout
    Invoke-PinnedGit -C $checkout fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
    if ((Invoke-PinnedGit -C $checkout rev-parse FETCH_HEAD) -cne $revision) { throw 'Wrong installer revision' }
    Invoke-PinnedGit -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- $path
    $installer = Join-Path $checkout $path
    if ((Invoke-PinnedGit hash-object --no-filters -- $installer) -cne $blob) { throw 'Wrong installer blob' }
    $installerArgs = @()
    if ($checkOnly) { $installerArgs += '-CheckOnly' }
    powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer @installerArgs
    if ($LASTEXITCODE) { throw "Program 1 failed (exit $LASTEXITCODE)" }
}
```

## 신원과 무설치 자체검증

비공개 후보 소스 `69986038c10e650b687e7f1f7deb63a7a7fddb2e`와 입력 커밋 `9750747baf9c866dee7a196616f30f9f59de7eb4`를 사용했습니다. [비공개 산출물 매니페스트](https://github.com/jjh212/SoundDevice-Evidence/blob/9750747baf9c866dee7a196616f30f9f59de7eb4/step08/a06-03/preferred32/input/Manifest.json)

| 파일 | SHA-256 |
| --- | --- |
| 등록된 `SoundDeviceAsio.dll` | `3D14BE801635A21D0269E57FD3DC8AD846AE20DC1BCD09F54E07E842302EE44B` |
| `A0603Capture.exe` | `8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C` |
| `Read_A0603StartupTrace.exe` | `852BC5D288658BA40E5E97714CD7169464C002A556014AF1E9EEECB2FF00C950` |

- 정본 명령의 무설치 경로가 `PROGRAM1_CHECK=PASS MISSING=0`을 반환했습니다. 기존 DLL과 백업 두 개, 복구 저널 및 측정 지원 파일을 포함해 비교한 18개 파일의 실행 전후 SHA-256이 일치했습니다.
- Windows PowerShell 5.1 임시 경로 시험 7건이 통과했습니다. 두 파일 설치·기존 두 파일 재사용·누락 한 파일 설치·무설치 확인은 종료 코드 0이었습니다. 대상 바이트 불일치·입력 변조·등록 불일치는 종료 코드 1이었습니다. 실제 설치 함수는 고정 원격 산출물을 사용했고, 임시 시험에서 실행 경로 조회와 입력 위치만 대체했습니다. 표준입력을 열린 채로 유지했으며 모든 프로세스가 입력 없이 종료했습니다.
- 현장 설치는 미실행입니다. 원격 자체검증 로그는 비공개 Git에 보존했습니다. [고정 검증 로그](https://github.com/jjh212/SoundDevice-Evidence/blob/e22d028c1ad900741a65e02e9bb66513184a938b/step08/a06-03/program1-meter-install/offline/InstallerChecks.json)
