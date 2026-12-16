# SH03 StampInf 수정 독립 검증 및 현장 재실행 승인

## 판정

수정된 INF 사전검사는 통과했다. 승인된 격리 Windows 시험 호스트의 관리자 PowerShell에서 아래 고정 명령으로 48 kHz float32 stereo, H=S=32 프레임, 정상 재생 30초 진단을 한 번 실행할 수 있다. 실제 서명, 설치, P01, P2 및 복구는 현장 결과로 별도 판정한다.

## 확인 근거

- 제품 `738b55692537c565b2b4f29f31c242e8235dc2e9`, 기준 부모 `277573779fe0a0fab1560ccfd28f4319241c65ad`, 실행기 리비전 `3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0`을 확인했다. 새 Windows 체크아웃에서 한영 보고서의 동일한 전체 이력 가져오기 명령으로 기준 부모와 스크립트 3개의 Git blob을 확인했고, PowerShell 구문 검사를 통과했다. 실행기 blob은 `5dcf241190c20ac961ff2620ab5ad653b1d2283e`, 빌더 blob은 `13a1f67ee0392a6379e3af49ccfb55e8ceec1a7b`, 분석기 blob은 `4e335915108cadd932337431e91166d864823d04`이다.
- 제출된 새 무서명 빌드에서 소스 62/62개의 원본 blob 및 SHA-256을 독립 대조했다. 생성 INF, SYS, 패키지 검증 JSON, 소스 ZIP, MSBuild 로그와 binlog의 6개 SHA-256이 빌드 기록과 일치했다. 로그에는 임시 디렉터리 관련 MSB8029 경고가 있다.
- 고정 빌더의 검증 함수만 추출해 이전 현장 산출물과 새 빌드 사본에 적용했다. 둘 다 통과했고 INF 원본 바이트는 보존됐다. INF 본문 변경, 출력과 패키지 사이 INF 또는 SYS 불일치, 중복 버전 지시문, 유효하지 않은 날짜와 버전, 다른 섹션으로 이동한 버전 지시문은 각각 거부됐다. 기준 비교는 `[Version]`의 단일 `DriverVer` 값만 메모리에서 치환하며 그 외 바이트는 기존 기준 SHA-256에 일치해야 한다.
- 기존 서명·카탈로그 코드와 설치·복구 실행기 blob을 대조했다. 카탈로그 검증 및 설치 신원 대조에는 실제 생성 INF 원본 해시를 사용한다. 자동 드라이버 선택에서는 동순위 패키지의 날짜와 버전이 영향을 준다. 현장 설치와 복구는 `devcon update`로 두 INF를 각각 직접 지정하고 설치된 파일 신원을 확인한다. 현장 복구 성공은 실행 증거로 확인해야 한다. [Windows 드라이버 선택](https://learn.microsoft.com/en-us/windows-hardware/drivers/install/overview-of-the-driver-selection-process) · [DevCon Update](https://learn.microsoft.com/en-us/windows-hardware/drivers/devtest/devcon-update)

## 승인 현장 명령

```powershell
& {
    $revision = '3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0'
    $runnerBlob = '5dcf241190c20ac961ff2620ab5ad653b1d2283e'
    $checkout = Join-Path $env:TEMP ('SoundDevice-SH03-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 checkout failed' }
    $runner = Join-Path $checkout 'docs/development/STEP08/Run_SH03_Diagnostic.ps1'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Revision $revision -ExpectedRunnerBlob $runnerBlob
    if ($LASTEXITCODE) { throw "SH03 exit code $LASTEXITCODE. See the run directory." }
}
```

## English disposition

The StampInf preflight correction passed independent review. The pinned command above is approved for one run on the isolated Windows test host. Independent verification covered the fresh Git bootstrap, three scripts, 62 source blobs, six unsigned build artifact hashes, two successful INF checks and seven rejection cases. Signing, installation, the PCM and P2 field results, and rollback are pending field evidence.
