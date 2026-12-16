# STEP 08 설치 직후 D3 진단 보강 검증 요청

[English](ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_DIAGNOSTIC.md) | 한국어

첫 Exclusive 실행은 `HOLD / NOT_STARTED`다. 수정본은 설치 바인딩과 후보 엔드포인트가 확인된 뒤, 활성화 전 D3 조회 원자료를 `PostInstallD3.json`에 원자적으로 저장한다. 응답이면 장치 수·온라인·실행 상태, 활성 소유권·최근 세대·취소 상태, 드라이버 QPC를 기록한다. 조회의 시작·종료 UTC, QPC와 QPC 주파수도 남긴다. 호출 오류는 `CALL_ERROR`로 구분하고 제어 장치 열기·IOCTL·응답 형식 단계, 예외 내용과 해당하는 Win32 코드 값을 보존한 뒤 오류를 다시 전달한다. [독립 판정 및 구현지시](https://github.com/jjh212/SoundDevice/blob/5a4cfe9db9102026ca002f9f0c8044b3a2fc0847/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_INDEPENDENT_REVIEW_KO.md) · [수정 실행기 실제 diff](https://github.com/jjh212/SoundDevice/commit/f308882b30832504f3a146b07e1920efa06ec586)

응답은 기존 장치 수·온라인 관문과 활성 소유권·실행·취소 검사 전에 저장된다. 관문과 서명·설치 신원·복구 확인의 조건은 유지했다. 기록은 기존 복구 후 Full 아카이브 및 원자료 해시 목록에 포함된다. 첫 실행에서 누락된 조회값은 여전히 미확인이고 전원 상태는 추정이다.

| 오프라인 조건 | 결과 |
|---|---|
| 정상 단일 온라인 장치 | 원자료 기록 및 기존 관문 통과 |
| 장치 수·온라인·활성 소유권·실행·취소 | 각 상태값 저장 뒤 기존 관문 거부 |
| 제어 장치 열기·IOCTL·응답 형식 오류 | 단계와 오류를 구분해 기록하고 재전달 |
| 미활성 복구와 활성 상태 복구 차단 | 모의 미활성 복구에서 형식·합성 PCM 확인 후 저널 해제. 활성 상태에서 조회 불가 시 기존 HOLD 및 저널 보존. |
| Full 보존 | 게시 영수증과 분할의 길이·해시를 대조했다. 임시 로컬 Git 게시 후 새 체크아웃에서 추출한 D3 파일도 원본 및 원자료 목록과 일치했다. |

아래 고정 명령은 오프라인 픽스처만 실행한다. 후보 입력 21개와 일곱 디스패치의 무설치 사전검사도 통과했다. 현장 재실행과 실제 D3 조회는 독립 검토 뒤 판정한다. [오프라인 확인 결과](ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_EVIDENCE.json)

```powershell
& {
    $rev = 'f308882b30832504f3a146b07e1920efa06ec586'
    $dir = Join-Path $env:TEMP ('SDD3Runner-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '748151c5e8f1bc9631a1b3f675682ed12e514924'
        'Invoke_STEP08_A06_Field.ps1' = '1ff72bf4618be2fd3d28e3b335a2798e748bc7ba'
        'Test_STEP08_PostInstallD3Evidence.ps1' = 'e440ddd5c1ba203faae9898e5b60e7685bb85d22'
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
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/Test_STEP08_PostInstallD3Evidence.ps1")
    if ($LASTEXITCODE) { throw 'D3 offline fixture failed' }
}
```
