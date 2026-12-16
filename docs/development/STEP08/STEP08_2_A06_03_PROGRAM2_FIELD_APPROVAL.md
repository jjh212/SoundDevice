# STEP 08.2 A06-03 단일 현장 실행 승인 / Single field run approval

**현장 1회 실행을 승인합니다. 08.2 자체 판정은 HOLD입니다.** 실제 푸바에서 Stop이 활성 ASIO Stop과 정상 공급 종료로 이어지는지는 이번 실행에서 확인합니다. 아래 명령은 수정된 공개 소스 `e5878ed683915f834312f809d543503c1966ae14`를 사용합니다.

## 1번 설치

푸바를 닫고 같은 Windows 사용자의 **64비트 관리자 Windows PowerShell**에서 실행합니다. SYS·INF·CAT은 기존 설치를 사용합니다. 이번에는 종료 부채를 기록하는 **사용자 모드 ASIO 계측 DLL**과 두 측정 도구를 준비합니다. 기존 32f DLL은 백업됩니다. `PROGRAM1_INSTALL=PASS`가 표시되면 끝입니다.

```powershell
& {
 $ErrorActionPreference = 'Stop'
 $checkOnly = $false
 $env:GIT_TERMINAL_PROMPT = '0'
 $env:GCM_INTERACTIVE = 'never'
 $revision = 'e5878ed683915f834312f809d543503c1966ae14'
 $base = 'docs/development/STEP08'
 $blobs = [ordered]@{
  "$base/Install_STEP08_2_A0603Meter.ps1" = '532e4d12e3fb4d7fe3d261fb7729e1314bc5a321'
  "$base/A0603StopEvidenceKit.ps1" = '8f1a8916ef951167267ae8be3a3f79771a88c3da'
  "$base/A0603StopEvidenceResult.ps1" = '1e054ed961a4319b59dd46f9bea9f08553bd021a'
  "$base/Invoke_STEP08_2_A0603Measurement.ps1" = '1698390cee8e44237332faf4aca28169b2b7d3ee'
 }
 function GitPinned {
  & git.exe @args
  if ($LASTEXITCODE) { throw "Git failed (exit $LASTEXITCODE)" }
 }
 $checkout = Join-Path $env:LOCALAPPDATA "SoundDevice\A0603-Program2\$revision"
 if ($checkOnly) { $checkout = Join-Path $env:TEMP ('SDA0603KitCheck-' + [guid]::NewGuid().ToString('N')) }
 GitPinned init --quiet $checkout
 GitPinned -C $checkout fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $revision
 if ((GitPinned -C $checkout rev-parse FETCH_HEAD) -cne $revision) { throw 'Wrong program revision' }
 $paths = @($blobs.Keys)
 GitPinned -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
 foreach ($path in $paths) {
  if ((GitPinned hash-object --no-filters -- (Join-Path $checkout $path)) -cne $blobs[$path]) {
   throw "Program blob mismatch: $path"
  }
 }
 $file = Join-Path $checkout "$base/Install_STEP08_2_A0603Meter.ps1"
 $options = @('-StopEvidence')
 if ($checkOnly) { $options += '-CheckOnly' }
 powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $file @options
 if ($LASTEXITCODE) { throw "Program 1 failed (exit $LASTEXITCODE)" }
}
```

## 2번 측정

푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고 기존 `Stage4-48k-stereo.wav`를 재생합니다. **재생 중** 같은 관리자 PowerShell에서 다음 명령을 한 번 실행합니다. `MEASUREMENT_START` 표시 후 **10초 이상** 지나 푸바에서 **Stop을 한 번** 누릅니다. 추가 Enter는 없습니다. 명령에 표시된 `RESULT_DIR`을 알려주면 검증자가 원자료를 확인합니다.

```powershell
& {
 $ErrorActionPreference = 'Stop'
 $revision = 'e5878ed683915f834312f809d543503c1966ae14'
 $root = Join-Path $env:LOCALAPPDATA "SoundDevice\A0603-Program2\$revision\docs\development\STEP08"
 $blobs = [ordered]@{
  'A0603StopEvidenceKit.ps1' = '8f1a8916ef951167267ae8be3a3f79771a88c3da'
  'A0603StopEvidenceResult.ps1' = '1e054ed961a4319b59dd46f9bea9f08553bd021a'
  'Invoke_STEP08_2_A0603Measurement.ps1' = '1698390cee8e44237332faf4aca28169b2b7d3ee'
 }
 foreach ($name in $blobs.Keys) {
  $path = Join-Path $root $name
  $actual = & git.exe hash-object --no-filters -- $path
  if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Measurement file missing or mismatched: $name" }
 }
 powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File (Join-Path $root 'Invoke_STEP08_2_A0603Measurement.ps1')
 if ($LASTEXITCODE) { throw "Program 2 did not produce complete evidence (exit $LASTEXITCODE)" }
}
```

## 검증 근거 / Verification

- 설치 잠금 실패 또는 ASIO 호스트 열림을 모의한 임시 경로 네 경우에서 기존 DLL·백업·지원 경로에 변화가 없었다. 성공 경로는 가드를 지원 파일 복사와 DLL 교체 내내 보유하고 이후 해제했다. 각 실제 설치 경로를 읽기 전용으로 확인했으며 기존 파일 18개의 전후 해시가 일치했다.
- 모의 호스트의 11.5563초·39.5296초 ETL을 배포 판독기로 독립 재판독했다. 이벤트 유실 없이 같은 공급 종료, 활성 Stop 및 실측 종료 부채 0을 재현했다. 조기 Stop, 비정상 terminal 및 소멸자 정리 자료는 HOLD로 다시 계산했다. 파이프라인 사전시험은 모의 호스트의 결과이며 실제 푸바 종료 동작은 이번 승인 범위에서 처음 관측한다. [비공개 사전시험 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/3e7dd0467581e5672ee4d167a4a3b71f1fcd698b/step08/a06-03/program2/offline)
- The cold-install guard was independently tested before any destination write. The field paths were checked read-only. The pinned decoder independently reproduced the active Stop and zero terminal debt for the two passing fixture runs. The verifier authorizes one field run. Start the second command while the WAV is playing, wait at least ten seconds after the measurement-start message, press Stop once, and report the result directory. The overall verdict remains HOLD pending actual foobar evidence.
