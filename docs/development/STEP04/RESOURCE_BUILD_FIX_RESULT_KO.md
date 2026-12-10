# STEP04 — SYS 버전 리소스 연결 수정 및 독립 검증 요청
[English](RESOURCE_BUILD_FIX_RESULT.md) | 한국어

2026-12-10 KST. [수정 지시](RESOURCE_BUILD_FIX_KO.md). 인수 `ce7fd96c197abfaee5262697f3913b91890dd70e`. **D-STEP04-08 소스 수정 및 증분 빌드 재개 준비. 실제 확인 전 OPEN / STEP04 HOLD.**

- 수정 제품 [`021614ae722d5e23dad35bc5f86e7248296d4587`](https://github.com/jjh212/SoundDevice/commit/021614ae722d5e23dad35bc5f86e7248296d4587).
- 재개 스크립트 [`9ea0b400a6d5b1eb9d3479df32af9171dead56f0`](https://github.com/jjh212/SoundDevice/blob/9ea0b400a6d5b1eb9d3479df32af9171dead56f0/docs/development/STEP04/Run_STEP04_Field.ps1), blob `c96c8fe86f9754cf4c172cf6098fea8e296deb6e`.
- 기존 성공 사용자 EXE 빌드 제품 `0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`.
- 지시서 기록: 현장 201544_64f45cbf 드라이버/사용자 빌드와 설치, PnP 장치명/서비스명/제조사/Provider 확인 성공. D-STEP04-07 PASS 유지. 기존 SYS PE resource RVA/size=0 및 버전 문자열 5개 null로 DISPLAY_IDENTITY 중단; P1/P2 시험 미진입, 기존 설치 복구 확인. 구현자가 새 실측 또는 현장 재현을 수행한 것은 아니다.

## 수정 내역
AudioCodec.vcxproj에 기존 Resources.rc를 무조건 ResourceCompile 항목으로 등록하는 ItemGroup 하나 추가. 표준 MSBuild C++ 리소스 컴파일·링크 흐름을 사용하고 별도 리소스 생성기나 링크 명령은 추가하지 않는다. Resources.rc 자체, INF, 내부 식별자, PCM 소스, 공개 ABI, 테스트 gate, 경고 정책 및 도구체인 파일 변경 없음. 기존 프로젝트 필터는 실제 빌드 입력이 아니므로 수정하지 않음.

## 실제 자체 확인
비절단 Git tree 양방향 product/e02 path/blob/mode 대조: 이전 `8735c560cb1e1513092189c93a13262de5c04220`, 수정 `da69c512599434bc815e1c8edc0cd43dd37a31e1`. 44/44 파일, 변경 1개(AudioCodec.vcxproj), 동일 43개, 추가/삭제 0. 프로젝트 blob `6121501b5ba734ef7842c4a0d395d3da55fb5b12` → `e7717306aff68f7deee398502cf089de9569b58a`. 추가 ItemGroup 제거 시 이전 프로젝트와 바이트 문자열 동일. Resources.rc 및 모든 사용자 빌드 입력 동일.

등록 소스/스크립트 직접 대조 19/19 정적 조건: 정확한 프로젝트 차이, ResourceCompile 단일 등록, 고정 SHA, 캐시 anchor, 기존 raw 복원 경로, 두 tree 차이 gate, 원래 사용자 manifest 검사/실물 해시 복사 확인/보존, 기존 CheckCache, 실행 코드상 단일 MSBuild /t:Build(주석의 Rebuild 금지 문구는 호출 아님), PE resource directory 확인, 버전 5개 값, .res 및 로그 경로 증거, unsigned/signed 선행 gate, 기존 설치 후 이름 검사 동일, 기존 설치/시험/복구 구간 동일, 단일 시험 호출. 이는 정적 확인이며 실제 WDK RC/LINK 실행 및 결과는 확인하지 않았다.

## 최소 재개 절차
1. 기존 캐시 anchor `519c78c05c3fd7150df8f7b303c9487e4e9e4275`와 도구/구성 신원 보존. 이전 성공 사용자 제품과 새 제품의 44개 tree를 재확인하여 지정 프로젝트 blob 이외의 43개가 동일해야 한다. raw blob 불일치만 복원하여 기존 드라이버 중간 산출물 유지.
2. USER_REUSE: 기존 UserArtifacts_0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b.json, 해당 리비전 UserTools의 두 EXE, 원래 소스 SHA/구성/도구/실제 SHA256 확인. 불일치 시 중단, 사용자 빌드 호출 없음. 원래 manifest는 읽기/복사만 하고 새 manifest에 BuiltSourceSha, 원래 manifest 해시 및 경로, 실제 두 파일 해시, 재사용 근거와 UserBuildPerformed=false를 기록. UserReuse.json 및 OriginalUserArtifacts.json, 두 EXE 복사본을 실제 재개 증거에 포함.
3. SYNTHETIC_BUILD: 동일 캐시에서 /t:Build, Release x64, SdpcmSyntheticTrace=true만 호출. Clean/Rebuild·일반 제품 빌드 없음. MSBuild가 리소스 및 필요한 링크/종속 작업을 결정한다; 실제 재컴파일 수는 빌드 로그로 판단. 현재 SHA의 검증된 캐시가 있으면 재빌드하지 않는다. 성공 SYS/INF의 새 manifest는 리소스 선행 검사 이후 기록. 이전 실패/성공 필드 증거와 manifest를 변경하지 않음.
4. RESOURCE_PRECHECK: Release x64 경로의 Resources.res 존재/단일성 및 해시, 실제 SYS 경로/해시를 ResourceBuildIdentity.json에 기록. 예상 .res 출력 경로가 실제 WDK에서 다르면 안전 중단 후 검증자 판단. Synthetic_MSBuild.log에서 RC 및 LINK 입력/출력 확인. 실제 unsigned SYS AMD64 PE32+ resource directory RVA/size nonzero 및 FileVersionInfo의 FileDescription=Sound-Device, CompanyName=DSDPCM, ProductName=DSDPCM Sound Device, InternalName=AudioCodec.sys, OriginalFilename=AudioCodec.sys 정확 일치 필수. Unsigned_SysVersion.json 기록. 불일치 시 서명/설치 전에 중단.
5. 검증된 unsigned SYS/INF를 별도 복사 보존. 변경 SYS에 필요한 시험 서명/CAT 생성(현재 SHA 및 동일 바이너리의 검증된 서명 캐시가 있으면 재사용). 실제 서명된 설치 대상의 PE 리소스 및 같은 다섯 값 재확인(Signed_SysVersion.json), 서명/CAT membership 확인. 실패하면 장치 교체 없음.
6. 이후 기존 승인 Field 설치/실제 이름 확인/P1/P2 단일 시험/복구 경로 그대로 유지. 기존 안전·서명·격리·복구 신원 및 실패 중단 조건 유지. 기존 설치 이름 gate 완화 없음. 결과에는 실제 RC/link 로그, .res 및 SYS 해시, 원래 사용자 manifest와 실제 EXE, unsigned/signed 바이너리 및 버전 증거, 기존 측정/복구 원자료 포함. RunStatus의 DriverBuildPerformed는 MSBuild 호출 여부이며 그 자체로 성공 판정이 아니다.

## 검증자용 재개 명령
검증자가 수정본을 검토한 후 기존 승인된 격리 호스트/복구본/시험 서명 조건에서 설계자 또는 검증자가 한 번 실행한다. 이전 명령 대신 아래 고정 스크립트 사용.

```powershell
& {
    $rev = '9ea0b400a6d5b1eb9d3479df32af9171dead56f0'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne 'c96c8fe86f9754cf4c172cf6098fea8e296deb6e') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

실제 Windows 빌드·PowerShell 구문 실행·SYS 리소스 값·EXE 해시·설치·시험은 구현자 미수행. D-STEP04-08 실제 해소는 RC/LINK 로그 및 실물 리소스 5개 값으로 검증자가 판단한다. D-STEP04-04/05/06/07 기존 PASS 유지, STEP04 HOLD 및 STEP05 불승인 유지. STEP09 최종 통합 빌드 유지.
