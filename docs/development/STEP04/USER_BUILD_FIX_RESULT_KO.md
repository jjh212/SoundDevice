# STEP04 — 사용자 모드 컴파일 수정 및 독립 검증 요청
[English](USER_BUILD_FIX_RESULT.md) | 한국어

2026-12-10 KST. [수정 지시](USER_BUILD_FIX_KO.md). 인수 `67115cdf1b25efccbc0853c197526649f5c13306`. **D-STEP04-07 소스 수정 및 사용자 모드 빌드 재개 준비 완료. 실제 컴파일 확인 전 OPEN, STEP04 HOLD.**

- 드라이버 실제 성공 빌드 제품 `73266da35bff3eb7caa43dc8e16f58c2a69b961a`.
- 수정 제품 [`0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`](https://github.com/jjh212/SoundDevice/commit/0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b).
- 재개 스크립트 [`68505bc6c483400f80f53bbcd42a8e34d1c210d2`](https://github.com/jjh212/SoundDevice/blob/68505bc6c483400f80f53bbcd42a8e34d1c210d2/docs/development/STEP04/Run_STEP04_Field.ps1), blob `42b5f7b1cc84e17d7afaba4eca3e76bf5959740e`.
- 지시서 기록: 현장 200254_25c3f5db 드라이버 Release x64 성공, 8.70초, 오류 0/경고 0. D-STEP04-04/05/06 해당 현장 PASS 유지. 사용자 C2872 3건으로 중단; 설치/서명/시험 미진입. 기존 설치 유지. 실제 성공 드라이버 바이트는 기존 ZIP에 없으므로 현장 캐시에서 재확인해야 한다.

## 수정 범위 및 실제 정적 확인
PcmClient.h 130행의 두 Unknown, 272행의 한 Unknown만 각각 sdpcm::Unknown으로 명시. 윈도우 SDK winioctl.h의 _MEDIA_TYPE Unknown과의 이름 충돌 제거 후보. 조건식의 비교 값, 분기, 동작, ABI, 시험 gate 변경 없음. 기존 파일 blob `c261788320a388c5224caef116fa4b290fb10b7c` → `8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed`.

실제 빌드 성공 제품 tree `e78cd0b104c883b04181fbc8ad92b47b0584ed6e`와 새 제품 tree `8735c560cb1e1513092189c93a13262de5c04220` 비절단 양방향 product/e02 path/blob/mode 대조: 44/44 파일, 변경 1개(PcmClient.h), 동일 43개, 추가/삭제 0. 드라이버 전체 빌드 입력·INF/RC·공개 ABI·수신기/시험기 .cpp 및 비교 gate 동일. 새 헤더가 드라이버 빌드 입력이 아님.

등록 blob 직접 대조 15/15 정적 조건: 정확한 3개 한정 치환, 드라이버 빌드 경로 부재, 이전 도구 신원, CheckCache 동일, 양쪽 tree 44개 조건, 43개 비교 gate, 원래 manifest 미변조, 재사용 provenance, 사용자 빌드 이전 증거, 기존 사용자 빌드 명령 동일, 기존 현장 설치/실행/복구 구간 동일, 캐시 anchor, USER_BUILD 단일, source restore 단일, 새 SHA 고정. 정적 비교는 실제 Windows 컴파일 성공이나 실제 바이너리 검증이 아니다.

## 성공 드라이버 재사용 (재빌드 금지)
- 기존 캐시 anchor 519c78c05c3fd7150df8f7b303c9487e4e9e4275와 도구/구성 신원 유지, 성공 제품 marker 73266da3 및 새 제품 marker 허용.
- 고정 두 제품 tree를 현장에서 다시 비교. 지정 이전/현재 client blob과 나머지 43개 path/blob/mode 일치 필수. 현재 제품 44/44 raw blob 대조·필요 파일만 복원, 기존 정상 소스/중간 산출물 유지.
- 기존 DriverArtifacts_73266da35bff3eb7caa43dc8e16f58c2a69b961a.json 및 실제 캐시 SYS/INF 필수. 원래 SourceSha, 기존 Release|x64|SdpcmSyntheticTrace=true 구성, 동일 도구 신원, 두 파일 SHA256, 원래 BuildEvidencePath 확인. 불일치/누락 시 DRIVER_REUSE 단계 중단. 드라이버 MSBuild 호출 및 자동 재빌드 경로 자체 제거.
- 원래 manifest는 읽기/복사만 한다. 새 리비전 DriverArtifacts_<새 SHA>.json에는 현재 SourceSha와 실제 BuiltSourceSha를 분리, 원래 manifest SHA256·경로, 원래 BuildEvidencePath, 43/44 tree 근거, 파일 해시, DriverBuildPerformed=false 기록. 원래 manifest 및 unsigned SYS/INF를 run-local OriginalDriverArtifacts.json/ReusedDriver에 보존하고 복사본 해시도 대조. DriverReuse.json을 사용자 빌드 전에 기록하여 사용자 컴파일 실패 시에도 증거가 남는다.
- 기존 사용자 빌드 명령으로 PcmReceiver.exe와 PcmStep04Test.exe만 컴파일(새 리비전 캐시 일치 시 재사용). 이후 기존 승인 Field 절차: 실제 필요한 시험 서명/CAT만 생성, 동일 산출물 서명 캐시 검증 후 재사용, PnP 신원·명칭·72-frame 합성 P1/P2 및 안전 복구. 서명은 run-local 복사본을 이용하며 원래 unsigned 드라이버 변경 없음. 이전 현장 03은 서명 미진입.
- BuildIdentity.json / RunStatus.json에 실제 빌드 SHA 및 드라이버 재빌드 없음 기록. 기존 실패 기록·원자료 및 안전 조건 보존.

## 검증자용 재개 명령
검증자 승인 이후 설계자/검증자가 기존 격리 호스트·원래 R20 복구 패키지·시험 서명·다른 오디오 중지 전제에서 한 번 실행. [기존 필드 범위](FIELD_MINIMUM_KO.md) 및 승인 조건 유지. 이전 SHA 실행 명령 대신 다음 고정 스크립트 사용.

```powershell
& {
    $rev = '68505bc6c483400f80f53bbcd42a8e34d1c210d2'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '42b5f7b1cc84e17d7afaba4eca3e76bf5959740e') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

실제 Windows/PowerShell 컴파일 및 실행, 드라이버 SYS/INF 캐시 해시 확인, 서명/설치/측정은 구현자 미수행. 검증자가 실제 C2872 해소와 두 EXE 생성, 성공 드라이버 동일성, 이후 시험 결과 확인. D-STEP04-07 OPEN 및 STEP04 HOLD 유지; 이전 D-STEP04-04/05/06 PASS는 철회하지 않는다. STEP05 착수 금지. STEP09 최종 빌드 유지.
