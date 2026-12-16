# STEP 08.2 A06-03 프로그램 2 측정 검증요청서

[English](STEP08_2_A06_03_PROGRAM2_MEASUREMENT_VERIFICATION_REQUEST.md)

재생 중인 지정 푸바 ASIO+DSD의 실제 48 kHz `H=S=32f` 세션에서 10초 이상 P1/P2와 PCM을 수집하고, 실제 공급 terminal·활성 ASIO Stop 결과·스케줄러 종료 부채를 같은 스트림에 대응하는 프로그램 2의 독립 검증을 요청합니다. 현장 실행은 미승인·미실행입니다. 기존 30초 PCM 일치 결과는 계승합니다. [설계자 지시](https://github.com/jjh212/SoundDevice/blob/815c44fd04579f54b9a607377181ae31d82fbee7/docs/development/STEP08/STEP08_2_A06_03_PROGRAM2_MEASUREMENT_DIRECTIVE.md) · [공개 실행기](https://github.com/jjh212/SoundDevice/commit/e5878ed683915f834312f809d543503c1966ae14)

프로그램 2는 지정 자식 ASIO 호스트의 PID·실행 파일·등록 DLL을 명령 시점에 확인하고 ETW와 수신을 시작합니다. 첫 실제 PCM에서 `MEASUREMENT_START`를 출력합니다. 수신 연결 이후의 ETW 이벤트가 PID·인스턴스·epoch와 첫 수신 순번을 연결합니다. `schedule_.stats().debt`의 실제 종료 값과 QPC 주파수, 정상 transport terminal의 원시 카운터, 활성 ASIO Stop의 결과를 별도로 기록합니다. 소멸자 정리와 무동작 Stop은 활성 Stop으로 인정하지 않습니다. 전송 terminal 뒤 결과 신호를 기다리는 5초 한도는 종료 증거 누락을 분류합니다. 재생 중에는 10초나 이전 30초·37초 창을 종료 조건으로 사용하지 않습니다.

## 1번은 재생 전에 설치

독립 승인 후 푸바와 자식 ASIO 호스트가 닫힌 상태에서 **64비트 관리자 Windows PowerShell**로 실행합니다. 이전 32f DLL은 등록 경로에서 `SoundDeviceAsio.PreStopEvidence.dll`로 백업하고, 계측 DLL과 두 도구를 준비합니다. 프로그램 1은 설치 완료 뒤 종료합니다. 공개 실행기는 같은 Windows 사용자의 로컬 캐시에 미리 저장됩니다. 무설치 검증에는 `$checkOnly = $true`를 사용합니다.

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

## 2번은 WAV 재생 중 실행

프로그램 1 완료 후 지정 푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고 기존 `Stage4-48k-stereo.wav`를 처음부터 한 번 재생합니다. 재생 중 같은 Windows 사용자의 **64비트 관리자 Windows PowerShell**에서 아래 블록을 실행합니다. `MEASUREMENT_START`부터 10초 이상 지난 뒤 푸바에서 Stop을 한 번 누르면, 프로그램이 종료 증거를 저장하고 반환합니다. 추가 콘솔 입력은 없습니다. `RESULT_DIR`과 상태를 확인합니다.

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

## 고정 산출물과 사전시험

비공개 계측 소스 `e1b762d519d80899764cbf3a61e9560b0f25cef4`, 바이너리 커밋 `049cd5ef8eeae995e80d0bbe18be8b981a24e6a6`입니다. SYS·INF·CAT 및 기존 스케줄링 정책을 계승합니다. [비공개 바이너리 매니페스트](https://github.com/jjh212/SoundDevice-Evidence/blob/049cd5ef8eeae995e80d0bbe18be8b981a24e6a6/step08/a06-03/program2/input/Manifest.json)

| 파일 | SHA-256 |
| --- | --- |
| `SoundDeviceAsio.dll` | `1C52C97A225244D47B2CF9AAB5F8CDA3C8848A2816AEF2D26FC2DA5F3DF6C634` |
| `A0603StopCapture.exe` | `EF8F6C6313423A56BD24252F05160C7CC0E6F059EB0C2705C6D4B5A4D6D7EE42` |
| `Read_A0603StartupTrace.exe` | `E4F8BF1E76482C7BBF8C5C15552A8315D7A60592D10C60B8861B8AA2157C4D82` |

- 커널을 사용하지 않는 별도 모의 ASIO 호스트에서 재생 후 프로그램 2 명령을 시작했습니다. 실제 Stop 후 P1 11.5563초와 39.5296초 시나리오 모두 정상 terminal, 활성 Stop 성공, 실측 부채 0과 `EVIDENCE_COMPLETE`를 기록했습니다. 모든 자식 프로세스는 표준입력이 열린 채 종료했습니다.
- 2.5168초 조기 Stop, 실제 비정상 terminal, 실제 소멸자 정리는 각각 `HOLD`였습니다. 부채 누락·양수, 잘못된 호스트·epoch, 마지막 2T 미회복, Stop 실패·누락 및 terminal 누락을 포함한 변경 자료 10건도 `HOLD`로 구분했습니다. 모의 DLL은 커널 임대만 생략하고 기존 스케줄러·어댑터·전송·ETW를 사용하며, 수신기와 판독기는 배포 바이너리를 사용했습니다. [재현 시험 코드](https://github.com/jjh212/SoundDevice/blob/e5878ed683915f834312f809d543503c1966ae14/docs/development/STEP08/Test_STEP08_2_A0603Measurement.ps1) · [비공개 사전시험 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/3e7dd0467581e5672ee4d167a4a3b71f1fcd698b/step08/a06-03/program2/offline)
- 1번의 고정 패키지 무설치 확인과 임시 경로 냉간 교체·기존 DLL 백업·재호출 재사용 검증이 통과했습니다. 확인한 현장 파일 18개의 실행 전후 해시가 일치했습니다. 실제 푸바의 종결 판정은 독립 검증 범위입니다. [비공개 설치 및 검증 기록](https://github.com/jjh212/SoundDevice-Evidence/tree/3e7dd0467581e5672ee4d167a4a3b71f1fcd698b/step08/a06-03/program2/offline)

- DLL 교체가 필요한 경우 지원 경로에 쓰기 전에 가드를 획득하고 설치가 끝날 때 해제합니다. 호스트 열림과 잠금 실패를 각각 모의한 네 경우에서 지원 디렉터리 유무와 관계없이 DLL·백업·지원 경로가 동일했습니다. 교체 성공 경로에서 가드 유지와 해제, 기존 1번 기본 경로 7건도 확인했습니다. 실제 푸바의 Stop은 미측정입니다. [가드 회귀 로그](https://github.com/jjh212/SoundDevice-Evidence/blob/5260a62ed6849de8bca8ea24c9690bfea2a7e8d8/step08/a06-03/program2/offline/ColdGuardRegression.log)
