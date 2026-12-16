# SH03 P2 전달 경계 진단

[English](SH03_P2_DELIVERY_BOUNDARY_RESULT.md) | 한국어

**2026-12-16 KST 기준 기존 자료 분석과 진단 준비 완료. 현장 실측 대기.** 고정 소스로 48kHz float32 stereo, H=S=32f의 공유 이벤트 방식 정상 재생을 30초 한 번 계측한다. 자세한 범위는 정본을 따른다. [SH03 구현지시서](https://github.com/jjh212/SoundDevice/blob/d64e6c736bd0ad1fa8d218361290e67dcf264f7f/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_DIRECTIVE_KO.md)

## 기존 실측 분석

세 실행의 로컬 48kHz/32f `P2_observations.csv`에는 인접 레코드 번호, 동일 레코드의 P1·P2 QPC, QPC 주파수가 있다. `T=32/48000초`에서 동일한 인접 레코드 쌍을 대조해 `2T`를 엄격히 초과한 간격을 셌다. T12 P99는 각각의 `DelayMetrics.csv`에서 확인했다.

| 실행 | 레코드 | P1 >2T | P2 >2T | P2에서만 >2T | 양쪽 >2T | P1에서만 >2T | T12 P99 (ms) |
|---|---:|---:|---:|---:|---:|---:|---:|
| SH01 rc.2 | 45,000 | 497 | 1,365 | 901 | 464 | 33 | 0.4424 |
| SH02 | 45,001 | 641 | 2,258 | 1,652 | 606 | 35 | 0.4575 |
| SH02-R2 | 45,001 | 550 | 1,653 | 1,133 | 520 | 30 | 0.4621 |

같은 레코드 쌍의 P2 간격에서 P1 간격을 빼면 두 레코드의 T12 차이가 된다. P2에서만 `2T`를 초과한 건은 P1 이후 간격 변동이 추가된 증거다. 기존 소스에서 P1은 P1 ETW 기록·수신 요청 인출·매핑 버퍼 복사 전에 찍히고, P2는 성공한 IOCP 반환 직후에 찍힌다. WDF 완료 호출 직전 QPC가 없어 변동이 완료 호출 전후 어느 구간에 생겼는지 가를 수 없다. 단일 추가 계측이 필요하다. SH02-R2 자료는 이번 간격 CSV의 로컬 재계산에만 사용했으며, 별도의 채택과 증거 판정은 기존 기록을 따른다.

과거 조건별 결과에는 P1/P2 전량 일치가 각각 1,440,256, 1,440,288, 1,440,224프레임으로 기록돼 있다. 변형·누락·추가 프레임은 모두 0이며 정상 종료와 내부 종료 부채 0이 보고됐다. 수신기 단일 코어 기준 CPU는 8.192%, 5.653%, 7.466%, 피크 작업 집합은 13,606,912, 13,598,720, 13,574,144바이트였다. 모두 과거 계측 실행의 비교값이다.

| 실행 | SHA-256 |
|---|---|
| SH01 rc.2 | `2b1371e6d9756b826574f050e50f32184cd83ab3c2123ae39fa501332724f586` |
| SH02 | `37fd989004946f18ba35ff365b2fd6efb19be52b240a67565bd0336f2778c1ea` |
| SH02-R2 | `3e83bf2ee2c9abf28ab4f4445166fa0bd9298dc4630460b62b720373cae26082` |

## 진단 소스와 해석 범위

- 기준 제품은 `277573779fe0a0fab1560ccfd28f4319241c65ad`, 진단 제품과 계측 판독 소스는 `738b55692537c565b2b4f29f31c242e8235dc2e9`다. [고정 기준 소스](https://github.com/jjh212/SoundDevice/commit/277573779fe0a0fab1560ccfd28f4319241c65ad) · [실제 소스 diff](https://github.com/jjh212/SoundDevice/compare/277573779fe0a0fab1560ccfd28f4319241c65ad...738b55692537c565b2b4f29f31c242e8235dc2e9)
- 실행기 리비전은 `a7ee55829019240ed38a9b166e3d98b7da9d3e90`, 실행기 blob은 `5dcf241190c20ac961ff2620ab5ad653b1d2283e`이다. SH02 시험기의 credit 7개, Pro Audio MMCSS NORMAL, PCM 검증 및 복구 절차를 재사용한다. [고정 실행기](https://github.com/jjh212/SoundDevice/blob/a7ee55829019240ed38a9b166e3d98b7da9d3e90/docs/development/STEP08/Run_SH03_Diagnostic.ps1) · [재사용한 SH02 시험기](https://github.com/jjh212/SoundDevice/blob/ce4635901ed3ca9a9a0f64b36d9e86b8909491a3/product/e02/tools/PcmSH02H32Test.cpp)
- 성공한 WDF 완료 호출 직전에 QPC를 잡는다. 기존 완료 처리가 끝나면 시험용 ETW 공급자가 세션·레코드 번호·QPC를 기록한다. 시험기는 기존 ETL의 표식을 읽어 동일 세션·레코드 번호의 IOCP 시각과 대응한다. 기존 P2 관측은 같은 IOCP 반환 직후 QPC이므로 두 이름에 동일한 값을 기록한다. 공개 PCM 레코드 필드는 그대로 사용한다.
- 동일 인접 레코드 쌍에서 P1→WDF 호출 직전과 WDF 호출 직전→IOCP 반환 직후의 간격 변화량을 대조하고, 어느 구간 변화량으로 기존 `2T` 보고 기준을 넘는지 기록한다. 후자는 WDF 완료·IOCP 대기열 및 디스패치·수신 스레드 스케줄링을 포함한다. 이 구간 내부의 원인은 후속 근거가 필요하다. 단일 진단 결과는 해당 실행에서 간격이 벌어난 구간을 보여 준다. 스케줄러 수정이나 개선 제안은 그 근거에 따라 판정한다.
- 레코드 대응률, 표식 누락·형식 오류, ETW 유실, 지연 분포와 짧은 간격을 기록한다. 1,024레코드마다 첫 표식 쓰기 비용을 표본 측정한다. 계측 실행은 후속 스케줄링에 영향을 줄 수 있다. 표본은 시계 읽기를 포함한 첫 표식 쓰기 호출 비용이며, 비용 표본을 기록하는 두 번째 쓰기·다른 추적 활동·비계측 드라이버 대비 전체 실행 비용은 별도 근거가 필요하다. 기존 수신기·렌더러 CPU와 메모리는 비교값이다.
- PCM 전량 일치, 시퀀스 연속성, 실제 H/S, 정상 종료 증거를 보존하고 B67/B68 내부 부채를 가능한 경우 별도 기록한다. T12와 P02–P06 비교 자료를 수집한다. P0 경계가 대응하지 않는 T01·T02는 `NOT_MEASURED`다. 제품 지연 목표 및 신규 수치 합격 기준은 두지 않는다.

MSVC 시험기 빌드와 기존 산술 자체검사를 마쳤다. 기존 `sscanf`의 C4996 경고 1건이 있었다. PowerShell 파서 검사 및 오프라인 표본으로 레코드 대응, 간격 분류, 비용 표본, 레코드 누락 처리를 확인했다. 드라이버 빌드·서명·설치, 실제 계측 패키지 해시, 실측 및 자동 복구는 현장 실행 대기다.

## 소스 반출 오류 수정

현장 실행 `20261216-160859_86f01f8f`는 Windows Git archive가 `product/e02/Directory.Build.props`의 바이트를 변환해 사전검사에서 종료했다. 추출본은 1,358바이트, blob ID는 `d330f394a0f0ed6ddcdfef293b6078b6da0776d3`이었다. 고정 원본은 1,351바이트, blob ID는 `7687e392c1f72c2c94fc8edf59ebb6470cdfdddb`다. 당시 드라이버 빌드·서명·설치·실측은 실행되지 않았고 복구 저널도 생성되지 않았다. [독립 실패 판정과 수정지시서](https://github.com/jjh212/SoundDevice/blob/9b3bd1ed2e6297bbdd4dbfd3d84c357ffbd2cfe1/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE_KO.md)

빌더와 시험기의 두 반출 명령에 해당 Git 호출에서만 적용되는 `core.autocrlf=false`와 `core.eol=lf`를 지정했다. 추출 파일은 기존과 동일하게 `git hash-object --no-filters`로 원본 바이트를 검증한다. 제품 SHA와 시험·서명·복구 조건을 유지했다. [실행기와 빌더 실제 diff](https://github.com/jjh212/SoundDevice/compare/94d6364cf44c8d261cea8f39ebf12cfe83cd5717...a7ee55829019240ed38a9b166e3d98b7da9d3e90)

깨끗한 Windows 임시 체크아웃에 종전 실행기 리비전을 가져와 Windows PowerShell 5.1에서 확인했다. 로컬 `core.autocrlf=true` 조건에서 종전 명령은 제품 파일 62개 중 61개와 시험기 지원 파일 3개 중 3개가 불일치했다. 수정 명령은 고정 blob과 제품 **62/62개**, 시험기 지원 파일 **3/3개**가 일치했다. 로컬 `core.eol=crlf`를 추가한 조건에서도 모두 일치했고, 반출 뒤 저장소 설정은 유지됐다. 수정한 두 PowerShell 스크립트는 구문 검사를 통과했다. 이번 확인 범위는 소스 반출이며 드라이버 빌드·서명·설치·실측·복구는 현장 실행 대기다.

**독립 검증 요청.** 빌더와 시험기의 원본 blob 일치, 고정 제품과 현장 시험 조건의 보존, 아래 명령에서 고정 실행기와 제품 기준 커밋을 모두 확보하는지 확인해 주십시오. 검수 결과에 따라 설계자 현장 재실행 여부를 판정해 주십시오.

## StampInf 패키지 사전검사 수정

현장 실행 `20261216-162500_bd836b53`은 고정 소스 62개로 진단 드라이버를 컴파일하고 링크했다. 빌드 출력과 패키지의 SYS 두 파일이 일치했고 INF 두 파일도 일치했다. INF에서 StampInf가 `12/16/2026,16.25.8.676`을 생성했지만 기존 고정 해시는 `12/16/2026,3.38.56.857`을 담은 파일의 값이었다. 기존 검사는 서명·설치·재생·복구 저널 생성 전에 중단됐다. [독립 실패 판정과 수정지시서](https://github.com/jjh212/SoundDevice/blob/ae5f18de56c7b7f56b5766ff0163c6104f535a58/docs/development/STEP08/SH03_STAMPINF_PREFLIGHT_INDEPENDENT_REVIEW.md)

수정 빌더는 출력과 패키지의 SYS·INF 원본 해시를 그대로 대조한다. 기준 INF 비교에서만 `[Version]`의 유효한 단일 `DriverVer` 값을 메모리 복사본에서 치환하고, 나머지 바이트는 기존 기준 SHA-256으로 검사한다. 카탈로그 생성과 서명에는 실제 생성 INF를 사용하고 원본 해시와 버전을 기록한다. 컴파일·링크·패키지 검사 단계와 패키지 검사가 실패할 때의 기대·실제 해시를 각각 남긴다. [빌더 수정](https://github.com/jjh212/SoundDevice/commit/3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0)

새 무서명 빌드는 컴파일·링크를 마치고 `12/16/2026,16.31.10.56`으로 패키지 사전검사를 통과했다. 실제 INF SHA-256은 `D702AC1EB00725DB31387E219815630B83942A306E1CBBF55C40FA4E346D9FC5`이다. MSBuild는 임시 출력 경로에 대해 MSB8029 경고를 기록했다. 동일 검사 함수는 이전 현장 출력도 통과시켰고 하드웨어 ID 변경, 출력·패키지 INF 불일치와 SYS 불일치, 중복 `DriverVer`를 각각 거부했다. [빌드 및 거부 검사 증거](SH03_STAMPINF_PREFLIGHT_EVIDENCE.json)

Windows는 순위가 같은 패키지를 비교할 때 날짜와 버전을 사용한다. 새 시험 INF 날짜는 사전 준비된 복구 INF의 `12/10/2026`보다 이후다. 기존 현장 절차는 `devcon update`에 후보 또는 복구 INF를 직접 지정하고 설치된 파일 신원을 확인하므로 자동 선택 순서에 의존하지 않는다. 이 리비전의 실제 서명·설치·복구, P01·P2 실측은 검증 대기다. [Windows 드라이버 선택](https://learn.microsoft.com/en-us/windows-hardware/drivers/install/how-windows-selects-a-driver-package-for-a-device) · [DevCon Update](https://learn.microsoft.com/en-us/windows-hardware/drivers/devtest/devcon-update)

**독립 검증 요청.** 단일 항목 예외 처리, 원본 INF 해시, 새 빌드 및 거부 검사 증거, 기존 서명·카탈로그·복구 검증의 보존을 확인해 주십시오. 제안 실행기 리비전은 `3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0`, 실행 스크립트 blob은 `5dcf241190c20ac961ff2620ab5ad653b1d2283e`, 빌더 blob은 `13a1f67ee0392a6379e3af49ccfb55e8ceec1a7b`입니다. 아래 현장 명령의 실행은 수정본 독립 검수 이후입니다.

## 설계자 현장 재실행 제안 명령

승인된 격리 Windows 시험 호스트의 관리자 PowerShell에서 아래 블록을 한 번 실행한다. 기존 서명자와 복구 확인 절차를 사용해 한 조건을 계측하고, native 7-Zip Full/Review 분할 볼륨과 SHA-256 목록, 압축 검사 로그를 만든다. 기본 증거 폴더는 `D:\SoundDeviceLab\SH03_DIAGNOSTIC_48000_32_30`이다.

이전 실행기의 커밋 다섯 개 가져오기 명령은 StampInf 실패를 확인하기 전에 승인됐다. 새 명령은 고정 실행기 리비전의 Git 이력을 함께 가져와 빌더가 진단 제품과 그 부모 커밋을 대조할 수 있게 한다. 새 리비전은 독립 검수 대기다. [이전 소스 반출 수정 검수](https://github.com/jjh212/SoundDevice/blob/f4e071b06b6e319fda794d4f77250f052b9f8719/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_INDEPENDENT_REVIEW_KO.md)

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
