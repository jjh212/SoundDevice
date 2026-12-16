# STEP 08 4단계 현장 사전검토 요청

[English](ADAPTIVE_SUPPLY_STAGE4_FIELD_PREPARATION.md) | 한국어

3단계 정적 검토를 통과한 후보와 실제 빌드 로그를 승인된 비공개 원격에 고정했다. 후보 제품 소스와 SYS·DLL은 3단계와 동일하다. 이번 제출은 실행기, 무설치 사전검사, 현장 비교 범위에 대한 독립 검토 요청이다. 서명·설치·재생은 미실행이다. [독립 구현지시](https://github.com/jjh212/SoundDevice/blob/ed402122340627fc07252d5a814cac8c58e3f996/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_INDEPENDENT_REVIEW.md) · [후보 바이너리·INF·원본 빌드 로그 및 해시](https://github.com/jjh212/SoundDevice-Evidence/tree/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4/inputs) · [기존 관찰기와 복구 도구](https://github.com/jjh212/SoundDevice-Evidence/tree/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4/helpers) · [사전검사 기록](ADAPTIVE_SUPPLY_STAGE4_PREFLIGHT_EVIDENCE.json)

독립 사전검토에서 입력 21개의 신원을 확인했다. 수정 실행기는 WASAPI P1 ETL·P2 바이너리, ASIO 제어 호스트·독립 소비자의 PCM, 존재하는 P0와 메타데이터를 손실 없는 Full 아카이브에 담는다. 공유 시험에서는 생성 WAV도 보존한다. [독립 수정지시](https://github.com/jjh212/SoundDevice/blob/e6ecb6a76fe734d6e5ee5b53c0401d14f1afcfee/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_INDEPENDENT_PREFLIGHT_REVIEW.md)

## 모드별 실행과 대조 범위

| 실행값 | 후보와 30초 조건 | 직접 비교 및 계승 범위 |
|---|---|---|
| `ASIO` | 고정 R3 커널과 ASIO ON DLL. 기존 제어 호스트가 48 kHz/32f를 요청하고 생성 PCM, P1, 독립 소비자 P2 및 정상 terminal을 대조한다. 정지 이후 R3 종료 부채와 자원 사용량을 남긴다. | 같은 호스트·커널의 ASIO OFF 빌드를 `ASIO-Fixed`로 사용할 수 있다. 채택된 A04 8주파수 결과는 계승한다. |
| `Exclusive` | WASAPI 독점 후보 SYS, 48 kHz/32f 요청, 기존 R3 고정 시험기의 합성 PCM·P1/P2·정상 종료 자료. | 독립 승인 R3의 동일 시험·협상·계측 구간을 우선 대조한다. 모호한 차이 확인에는 같은 소스의 `Exclusive-Fixed`를 사용할 수 있다. |
| `Shared-App` | 공유 후보 SYS. Windows 기본 출력은 별도 장치로 두고 foobar2000이 Sound Device를 공유로 직접 지정한다. 실행기가 생성한 PCM을 반복 재생하고 앱 세션, 공유 엔진 주기 전후, P1/P2를 기록한다. | SH01 공통 엔진과 SH03 48/32를 계승한다. 부하, 실제 H 또는 관측 경계가 다른 지표는 이력으로 표시한다. |
| `Shared-Windows` | 같은 공유 후보 SYS. Windows 기본 출력의 Sound Device를 Chrome이 상속하고 같은 생성 PCM을 재생한다. 앱 세션과 Windows 역할을 확인한다. | 공유 공통 엔진 증거를 계승한다. Windows 기본 출력 경로에 대한 동일 조건의 고정 대조 측정이 없으면 개선 판정은 `OPEN`이다. |

[모드별 기존 합격 자료](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md) · [SH03 독립 현장 결과](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) · [후보 실제 소스와 diff](ADAPTIVE_SUPPLY_STAGE3_RESULT_KO.md)

기준은 48 kHz 최소 32f, 주파수 비례 환산 및 실제 H 기준 S=H다. 요청을 지원하는 호스트는 비례 목표를 요청한다. 다른 H를 받으면 관측한 H를 그대로 사용한다. 제어 호스트가 요청 거부 후 실제 값을 얻지 못한 경우는 미지원으로 남긴다. 공유에서 앱 요청, OS 엔진 주기, P1 및 P2 레코드 크기는 각각의 관측값이다. 앱 요청값이 노출되지 않으면 `HOST_REQUEST_NOT_OBSERVED`로 남기고 P2의 레코드 크기만으로 H를 판정하지 않는다. 기존 합격을 재입증하는 별도 반복 시험을 추가하지 않는다.

이 후보는 실제 S=H 경로의 적응형 부채 회수와 선행 예약을 평가한다. 최신 연결 정책인 독점 재협상 우선 및 불가 시 가변 S=kH, 공유 연결 시 적응형 시험에 따른 유도 주기 선택은 별도 구현·검증 근거를 등록한다. 공유 `--sh-capability`는 실제 주기를 조회한다. [확정 연결 정책](https://github.com/jjh212/SoundDevice/blob/a754bef4252746ac9c02ccc4050938c90a976612/README_KO.md#목적함수-및-우선순위)

## 전환 증거와 판정

- **고정 시나리오.** 두 WASAPI 후보의 동일 제어기와 비공개 ASIO 실제 스케줄러를 각각 빌드해 검증한다. 적격 1·2·3회 분모 배수 2, 4회 이후 배수 1, 부적격 배수 1과 연속 횟수 초기화, 다음 적격의 제한 재개, 새 epoch 초기화를 구분한다. ASIO는 T/8·T/4 두 상한과 안전 floor, 종료 시 상태 초기화를 함께 검사한다. 이 결과의 적용 범위는 고정 소스 시나리오다.
- **실행 시 관측.** WASAPI B90은 초기 및 1,024패킷 표본이다. 같은 generation 및 패킷에 B55 실회수와 B62 lead를 대응할 수 있을 때 연결한다. ASIO 제어 호스트는 실제 스트림의 R3 종료 부채와 P1/P2 공급 시각을 기록한다. ASIO 후보의 종료 합산 통계와 WASAPI B90만으로 현장 전환의 순서나 원인을 판정하지 않는다. 후기 전환 순서가 원자료에 식별되지 않으면 `NOT_MEASURED`로 기록한다. 공유 SYS에는 R3 D3 조회가 없어 라우팅·세션·관찰기 증거만 적용한다.
- **P01을 우선 판정.** P1/P2 전체 바이트, 프레임 수, 포맷, 순서, 누락·중복, 정상 terminal을 대조한다. 시작·전환·정지의 PCM 이상과 내부 최종 부채를 별도 기록한다. WASAPI 부채는 유실 없는 B53 추가 및 B55 회수와 종료 관측이 대응할 때 재구성한다. ASIO는 동일 제어 호스트의 `R3Stats.txt`를 사용한다. 별도 원본 바이트가 확보되지 않은 경계의 완전 일치는 `OPEN`이다.
- **안정성과 비용.** 동일 세션 내 연속 레코드의 QPC 차이를 직전 실제 블록의 T=H/rate와 대조한다. P1·P2 각각 측정 수, p50/p95/p99, 최대 간격, 절대 주기 편차 및 0.5T 미만·1.5T 초과 횟수를 보고한다. 두 배수는 보고 구간이며 합격 기준이 아니다. 같은 경계와 구간에 해당하는 CPU·피크 작업집합·private bytes를 대조한다. 워밍업·배출·epoch 변경은 정상 30초 간격과 따로 집계한다. P0 대응이 없으면 관련 지표는 `NOT_MEASURED`다.

## 고정 명령

아래 기본값은 서명·설치·재생 없이 원격 파일 신원, 고정 전환 시나리오 및 일곱 디스패치 값의 입력을 검사한다. 독립 사전검토 이후 승인된 관리자 PowerShell에서 `$case`에 표의 값 하나를 넣는다. 공유 두 모드는 실행기의 경로 안내에 따라 생성 WAV를 사용한다. 현장 실행기는 기존 승인 서명과 카탈로그, 단일 드라이버 잠금, 설치 전 저널, 관찰기 정상 종료, 이전 바인딩 및 기본 경로·포맷 회복을 사용한다. 복구 증거가 불완전하면 저널을 보존하고 같은 기본 실행 루트에서 `Recover`로 재개한다. 공유 구형 후보는 교체 전에 대상 앱 세션이 비활성이고 실제 경로를 확인할 수 있어야 한다.

```powershell
& {
    $case = ''  # ASIO, Exclusive, Shared-App, Shared-Windows; controls: ASIO-Fixed, Exclusive-Fixed; recovery: Recover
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

현장 실행이 끝나면 Full 아카이브를 48MiB 이하 분할로 나눠 승인 비공개 Git에 게시한다. 새 체크아웃에서 전체 분할과 원자료 목록·상태 파일·게시 영수증을 다시 읽고 SHA-256을 확인한 뒤 `REMOTE_EVIDENCE` 고정 링크를 출력한다. 원격에서 `Full.7z.001`부터 풀고 `Full.7z.Files.csv`로 P01 원자료의 크기와 해시를 확인할 수 있다.

게시가 중단되면 같은 현장 호스트에서 `PUBLISH_RUN`에 출력된 ID를 위 명령의 `$publishRun`에 넣고 `$case`를 비운다. 게시 전용 호출은 보존된 Full 파일과 복구 상태를 사용한다. 이미 올라간 분할을 확인하고 남은 분할만 게시하므로 현장 시험을 다시 실행하거나 파일을 수동으로 전달할 필요가 없다.

모의 게시를 첫 배치 뒤 중단했다. 게시 전용 재개 후 같은 ID로 다시 호출했을 때 동일 커밋이 반환됐다. 원격에서 내려받은 15개 분할을 추출해 원본 6개의 길이와 SHA-256을 확인했다. 실제 서명·설치·재생은 독립 사전검토 이후 진행한다. [비공개 모의 Full 증거](https://github.com/jjh212/SoundDevice-Evidence/tree/470d7018f7f123283e747a5d53cdef1f63796925/step08/adaptive-stage4/results/MockP01_20261216-192000_91c2d8a5/4a4b67a83e5fe2eb) · [모의 검사 기록](ADAPTIVE_SUPPLY_STAGE4_REMOTE_P01_EVIDENCE.json)
