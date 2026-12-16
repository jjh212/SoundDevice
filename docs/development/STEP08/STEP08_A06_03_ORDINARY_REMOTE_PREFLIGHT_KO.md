# STEP 08.1 일반 A06-03 원격 사전검토 요청

[English](STEP08_A06_03_ORDINARY_REMOTE_PREFLIGHT.md) | 한국어

08.1의 독립 확인을 통과한 **일반 R3 SYS·INF와 ASIO v1.1.0/D3 DLL**을 사용하는 A06-03 전용 경로를 준비했다. 승인된 비공개 원격에서 세 바이너리와 다섯 도구를 가져와 원본 Git blob, 바이트 길이, SHA-256을 대조한다. 이전 경로에 보관된 파일을 준비할 필요가 없다. 운영 경로에서 사용하는 도구는 엔드포인트 식별기·실제 ASIO 관찰기·원복 PCM 검사기이며, 계측 D3Watch 및 공유 주기 도구의 기존 원격 바이트도 목록에 고정했다. [08.1 독립 판정](https://github.com/jjh212/SoundDevice/blob/9d3da5ce86d257adcd78665d70bd4612cef3c76b/docs/development/STEP08/STEP08_1_ORDINARY_CANDIDATE_CLOSURE_KO.md) · [원격 입력과 목록](https://github.com/jjh212/SoundDevice-Evidence/tree/ff70b7f54fbea642a0aa137177ff65d5227bc1b9/step08/a06-03/inputs) · [실행기 diff](https://github.com/jjh212/SoundDevice/commit/3dd97d2d8236c2390db1611c4d58a3801cb4481a)

| 일반 후보 | 고정 SHA-256 |
|---|---|
| 무서명 SYS | `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542` |
| INF | `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` |
| ASIO DLL | `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` |

- 새 임시 경로에서 기본 명령으로 8개 원격 입력을 검증했다. A06-03과 원복 입력 사전검사 모두 설치·서명·ASIO 등록·재생 없이 통과했다. 모의 검사에서 DLL 한 바이트 훼손, 다른 앱·모듈·PID, 취소된 소유권을 거부했다. 임시 Git에 게시한 모의 Full을 새 체크아웃에서 읽고 5개 원본 해시를 대조했다. [무설치 확인 결과](STEP08_A06_03_ORDINARY_REMOTE_PREFLIGHT_EVIDENCE.json)
- 승인 뒤에는 기존 바인딩·유휴·역할·포맷·ASIO 상태 검사와 패키지 서명·카탈로그·D3 관문, 복구 저널을 사용한다. D3 거부 시 개별 값 또는 조회오류를 저장한다. 별도 WPR 관찰과 동시 실행되지 않도록 두 실행기의 공통 드라이버 교체 잠금을 사용한다.
- 현장에서는 실행기가 만든 48 kHz 스테레오 PCM을 foobar2000의 **ASIO+DSD : DSDPCM (Sound-Device)**로 반복 재생한다. 호스트에 제어가 있으면 32f를 요청한다. 고정 DLL·foobar2000 프로세스·PID·D3 세대의 공급을 30초 관측한다. 호스트가 제공한 H와 실제 공급 S를 결과에서 대조하고 요청값을 읽을 수 없으면 미관측으로 남긴다. 관찰자의 원본 레코드와 PCM, 시퀀스, 정상 terminal 및 원복 결과는 비공개 Full에 보존한다. 호스트 P0 독립 비교는 이 관찰기의 범위 밖이다.

## 고정 명령

기본값은 읽기 전용 사전검사다. **A06-03 현장 독립 승인 이후에만** 관리자 PowerShell에서 `$runField = $true`로 바꾼다. 게시만 실패하면 `$runField = $false`와 기존 `$publishRun`으로 해당 Full만 다시 올린다. 활성 저널이 남으면 기존 원복 지시에 따라 같은 일반 트랙의 `-OrdinaryA0603 -FieldCase Recover`를 사용한다. 승인 후 실제 장치·인증서·원복 조건을 확인한다.

```powershell
& {
    $runField = $false     # Set true only after ordinary A06-03 field approval
    $publishRun = ''       # Same A06-03 PUBLISH_RUN ID, if only publication failed
    if ($runField -and $publishRun) { throw 'Choose one field run or publish-only retry' }
    $rev = '3dd97d2d8236c2390db1611c4d58a3801cb4481a'
    $dir = Join-Path $env:TEMP ('SDA0603-'+[guid]::NewGuid().ToString('N').Substring(0,8))
    $base = 'docs/development/STEP08'
    $blobs = [ordered]@{
        'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = 'f87284d8df9f63f8c2b92ce84a85fe36746a6021'
        'Invoke_STEP08_A06_Field.ps1' = '564f6df2daa4d5c1abd24f186f67a654e2848a35'
    }
    git init --quiet $dir
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
    if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned runner fetch failed' }
    $zip = Join-Path $dir 'Runner.zip'
    $paths = @($blobs.Keys | ForEach-Object { "$base/$_" })
    git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
    if ($LASTEXITCODE) { throw 'Runner export failed' }
    Expand-Archive -LiteralPath $zip -DestinationPath $dir
    foreach ($name in $blobs.Keys) {
        $actual = git hash-object --no-filters -- (Join-Path $dir "$base/$name")
        if ($LASTEXITCODE -or $actual -cne $blobs[$name]) { throw "Runner blob mismatch: $name" }
    }
    $runner = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
    if ($publishRun) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -PublishRun $publishRun }
    elseif ($runField) { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 }
    else { powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrdinaryA0603 -FieldCase A06-03 -CheckFieldInputs }
    if ($LASTEXITCODE) { throw "Ordinary A06-03 command exited with $LASTEXITCODE" }
}
```
