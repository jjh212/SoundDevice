# STEP 08 A06 현장 사전검사 및 독립 검증요청서

[English](STEP08_A06_FIELD_PREPARATION.md) | 한국어

설계자 확정 정책은 ASIO, WASAPI 독점, 앱 직접 선택 공유, Windows 기본 출력 공유 네 모드 모두 48kHz 기준 32f, 샘플레이트 비례 반올림 및 실제 협상 H에 대한 S=H다. 44.1·48·88.2·96·176.4·192·352.8·384kHz의 비례 기준은 29·32·59·64·118·128·235·256f다. 이전 68f 결과는 이력으로 유지한다. 이번에는 확정 정책의 일반 패키지 실측 방법과 현장 명령의 독립 검수를 요청한다. 이 실행기로 드라이버 서명·설치, ASIO 등록, 재생은 아직 실행하지 않았다. [이전 통합 검수 및 현장 준비 지시](https://github.com/jjh212/SoundDevice/blob/7035f0a70cc893b17bee3431afd0c9bdefeb29fd/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_INDEPENDENT_REVIEW.md)

## 일반·계측 패키지 고정 신원

ASIO 8/8, WASAPI 독점 R3 8/8, SH01 공유 공통 엔진 누적 8/8의 기존 증거를 계승하며 별도 반복 시험을 추가하지 않는다. 검토한 Git 기록에서 Windows 기본 출력 상속 자체의 별도 8주파수 시험은 식별되지 않았다. 해당 경로는 공통 엔진 근거를 계승하고 실제 라우팅은 관찰된 범위로 기록한다. [8주파수 기존 통과 자료](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md) · [정정 구현지시](https://github.com/jjh212/SoundDevice/blob/de8e00b47a91d9b6473ad1af19272a86e726e44c/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_INDEPENDENT_REVIEW.md)

| 역할 | 고정 빌드 | 현장 증거 범위 |
|---|---|---|
| 일반 R3 x64 | 소스 `40c1af2506a141348081195d11a6f4a7741f7967`, 무서명 SYS `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542`, INF `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` | 일반 런타임, 실제 앱 라우팅, 복구에 사용한다. 읽기 전용 D3 상태 조회에서 QPC, 활성·최근 세대, 실행 수, 취소 상태를 확보한다. |
| 계측 R3 x64 | 동일 소스, 서명 SYS `43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10`, INF `A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190`, CAT `F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616` | 커널 D3 허가·거부·해제와 ASIO API 결과, 세션 라우팅, 실제 PCM을 대응한다. 판정은 계측 패키지 범위에 적용한다. |
| ASIO x64 | 두 경로가 동일 DLL 사용, SHA-256 `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` | 실제 호스트 모듈 신원, 사용자 API 결과, 협상 H 및 ASIO 수신의 바이트·시퀀스 증거에 사용한다. |

기존 WDK 로그에서 일반 빌드는 `SDPCM_SYNTHETIC_TRACE` 없이 컴파일했고 계측 빌드는 해당 정의를 사용했다. 일반 SYS의 D3Query는 조건부 블록 밖이지만 요청 단위 거부 결과를 제공하지 않는다. 실제 커널 거부가 필요한 A06-04/05/06은 계측 패키지로 진행한다. 도구는 ASIO 거부를 PID·QPC로, WASAPI 거부를 선점 세대로 대응한다. 라우팅 스냅샷, 출력 선택 또는 후발 PCM 부재만으로 실제 API 거부를 입증할 수 없다. 앱 API와 호스트에서 미확인인 부분은 독립 판정에 남긴다. [고정 산출물 신원](STEP08_INTEGRATION_PREPARATION_EVIDENCE.json) · [D3 소스](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp)

## 비공개 빌드 입력

ASIO 소스 23개와 빌드 입력 목록을 비공개 리비전 `673b95817cc1512c1aec3f3ca0f73aea0223e145`에 고정했다. 소스 목록 SHA-256은 `7CA522FB57987495D1340E188188446280F6821EF7A18AC1CA01DD41FEF3ECDD`다. 비공개 Git 링크는 검증자에게 전달한다. SDK 변경 기록은 ASIO 2.3.5이고 컴파일러 의존성 로그에서 아래 헤더 세 개를 확인했다. SDK 파일은 Git에 등록하지 않았다.

| SDK 입력 | SHA-256 |
|---|---|
| `common/asio.h` | `5D058EA8AE41B34A2F30FE6E5EFA036CDA213873CF09D58CBC562882669CD8B2` |
| `common/asiosys.h` | `98EF2EAB4917C79ED9144B2BACF36AC5F9541822985DE3C38D7A39163D9EDDA6` |
| `common/iasiodrv.h` | `8E8C9645C4EF1B9ECF85BB5F2740388DE2DE34244FBB7873D38BE3676DD47F05` |
| `changes.txt` | `8DECD4F0207D74E0829A3F4D90FCA48E495C18714604F995D576E5B07E498E4C` |
| `LICENSE.txt` | `74F4688684CA821B3E099A1FA91C55AB6FD832FE897D84A232645E81428C26BE` |

비공개 빌드 기록에는 Visual Studio 18 2026, x64, 승인 로컬 SDK를 지정한 `ASIO_SDK_ROOT`와 `SoundDeviceAsio` Release 빌드 명령이 들어 있다. 현재 DLL 해시는 기존에 빌드한 산출물의 신원이다.

## 현장 실행 범위

| `-Case` | 패키지와 증거 |
|---|---|
| `A06-03` | 일반. foobar2000에서 **ASIO+DSD : DSDPCM (Sound-Device)**를 선택한다. 고정 DLL, 실제 PCM 및 D3 세대를 확인한 뒤 30초를 관측한다. 협상 H와 실제 S 및 전체 시퀀스·terminal을 대조한다. |
| `A06-04` | 계측. TIDAL이 Sound Device를 독점으로 먼저 재생한다. 안내 후 foobar2000에서 실제 ASIO 시작을 한 번 요청한다. 커널 거부와 ASIO start PID·QPC를 대응하고 동일 WASAPI 세션의 정상 공급을 30초 확인한다. |
| `A06-05` | 계측. foobar2000 ASIO가 먼저 재생한다. TIDAL 독점 재생을 한 번 요청한다. 동일 ASIO 선점 세대의 커널 거부, 불변 epoch의 30초 공급 및 후발 PCM 미게시를 확인한다. |
| `A06-06-ASIO-first`, `A06-06-WASAPI-first` | 계측. A06-04/05 자료로 부족한 방향만 개별 실행한다. 선점 API를 정상 종료하고 커널 해제 이후 상대 API를 시작한다. ASIO는 새 세대, WASAPI는 허가 후 새 PCM과 관찰기의 새 epoch를 독립 대조한다. 후속 공급을 30초 확인하며 이전 PCM 혼입 여부를 검증한다. |
| `Shared-App`, `Shared-Windows` | 앱 직접 선택은 Windows 기본 출력을 별도 장치에 두고 foobar2000 공유에서 Sound Device를 지정한다. Windows 기본 출력은 Sound Device와 Chrome 기본 경로를 사용한다. 기본은 계측 패키지에서 P1 비교를 수집한다. `-OrdinaryShared`는 일반 패키지의 런타임·라우팅을 확인한다. 실제 세션, 관측 전후 공유 엔진 주기, 32f 비례 기준, P2 패킷을 각 경계에 기록한다. 앱 버퍼 용량·공유 엔진 주기·P2 패킷은 실제 H 근거와 구분한다. |
| `RecoveryAudit` | 일반 패키지 시험 복구 뒤 `-RecoveryReceipt`로 해당 `RecoveryReceipt.json`을 지정한다. 현재 복구 신원·역할·포맷 일치를 확인하고 실제 재생 라우팅과 후발 요청 결과를 수집한다. 스냅샷과 조작자 기록은 검토 자료이며, 독점 우선순위에는 출처가 확인되는 실제 API 결과도 필요하다. |

지원되는 비보호 콘텐츠의 기존 시험 조건을 적용한다. 관찰기는 원자료와 계측 시작 근거를 보존한다. 전량 PCM 비교, 실제 협상 H와 실제 런타임 판정은 별도로 검토한다. T01/T02는 대조 가능한 P0 없이는 미측정이다.

## 현장 명령·회수·복구

아래 블록은 장치와 등록을 변경하지 않는다. 고정 리비전을 가져오고 입력 파일의 원본 해시를 확인한다. [고정 실행기](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1)

```powershell
& {
    $revision = '9e3437d6efc12dc36281c6a885e4b274bf01efd9'
    $expectedBlob = 'bb17e0692e7899ac0fba12d80c41d012566b7687'
    $checkout = Join-Path $env:TEMP ('SoundDevice-A06-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned A06 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned A06 checkout failed' }
    $path = 'docs/development/STEP08/Invoke_STEP08_A06_Field.ps1'
    Push-Location $checkout
    try {
        $actual = git hash-object ("--path=" + $path) $path
        if ($LASTEXITCODE -or $actual -cne $expectedBlob) { throw 'A06 script identity mismatch' }
        $scriptPath = Join-Path $checkout $path
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Case Preflight
        if ($LASTEXITCODE) { throw 'A06 read-only preflight failed' }
        Write-Host ('FIELD_SCRIPT=' + $scriptPath)
    } finally {
        Pop-Location
    }
}
```

승인된 관리자 PowerShell에서 출력된 `FIELD_SCRIPT`를 `$scriptPath`로 지정한다. 독립 승인 이후 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Case A06-03`처럼 표의 조건 하나를 실행한다. 일반 공유 런타임은 해당 조건에 `-OrdinaryShared`를 붙인다. 일반 시험 복구 후 `-Case RecoveryAudit -RecoveryReceipt '<실제 실행>\Evidence\RecoveryReceipt.json'`으로 실제 경로·우선순위 검증 자료를 기록한다.

실행기는 기존 복구 패키지의 신원, 기본 장치 역할·포맷과 유휴 상태를 확인한다. 계측 패키지는 기존 서명본을 재사용한다. 일반 조건을 실행할 때는 기존 실험실 서명자로 고정 SYS에 서명하고, 서명 영역 외의 바이너리가 일치하는지 확인한 뒤 카탈로그를 검증해 재사용한다. 드라이버 갱신 전 복구 저널에 후보와 원복 신원을 기록하며 필요한 경우에만 ASIO 임시 등록을 만든다. 종료 시 앱을 정상 정지하고 ASIO 소유를 해제한다. 실행기는 D3 유휴 상태와 관찰기 배출 완료를 확인하고 자체 등록을 제거한 뒤 정확한 이전 패키지·설치 파일·역할·포맷을 대조한다. 기존 표준 복구본은 승인된 PCM 복구 검사를 실행하고 대체 공유 복구본의 PCM은 제어 확인과 구분한다. 소유가 남거나 신원·복구가 미확인이면 저널을 보존한다. 위반 조건을 해소한 뒤 같은 루트에서 `-Case Recover`를 실행한다. 재생 앱을 강제 종료하지 않는다.

현장 기록은 `D:\SoundDeviceLab\STEP08_A06_Field\Runs` 아래에 보존한다. native 7z Full/Review 분할볼륨, SHA-256 목록과 검사 로그가 출력된다. Full은 승인된 증거 경로에 보존하고 해시와 공유 승인된 Review 자료를 전달한다. Windows PowerShell 읽기 전용 사전검사, 라우팅 구분, 32f 비례 기준과 실제 H/S 분리, 거부 대응 검사가 통과했다. 실제 서명·설치·등록·재생·복구 동작은 이 실행기에 대해 독립 현장 검수 대기다.
