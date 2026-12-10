# STEP04 — 실제 컴파일 결함 수정 후보 및 독립 검증 요청
[English](BUILD_FIX_RESULT.md) | 한국어

2026-12-10 KST. [수정 지시서](BUILD_FIX_KO.md). 인수 `5fcf8486451c3534b70e32f2fbe18d2f1f4c82df`, 이전 제품 `519c78c05c3fd7150df8f7b303c9487e4e9e4275`.

**목적함수: 실제 컴파일 오류 8건·관련 경고 30건 해소. 소스 수정 후보 등록; 실제 해소 여부는 재빌드 전 HOLD.**

- 수정 제품 [`73266da35bff3eb7caa43dc8e16f58c2a69b961a`](https://github.com/jjh212/SoundDevice/commit/73266da35bff3eb7caa43dc8e16f58c2a69b961a)
- 수정 실행 스크립트 [`c0efee4aa18f1ab649909d186e6a221f8e39efea`](https://github.com/jjh212/SoundDevice/blob/c0efee4aa18f1ab649909d186e6a221f8e39efea/docs/development/STEP04/Run_STEP04_Field.ps1), blob `626671355bba9f6860ceb81315f9d6208c87e6db`.
- 기준 현장 실행 195236_19ffd2e3: 독립 검증 지시서에 기록된 MSBuild 6.72초, 오류 8·경고 30, 설치/측정 미진입. 구현자가 이 실제 로그를 재생성하거나 별도 측정했다고 주장하지 않는다.

## D-STEP04-05 — VC/커널 CRT 충돌
PcmContract.h의 무조건적인 stdint.h/stddef.h 포함은 WDK 커널 헤더 뒤에서 VC 사용자 CRT 헤더를 도입할 수 있는 직접 경로다. MSVC /kernel의 _KERNEL_MODE 분기로 커널에서 두 헤더를 제외한다. 커널 namespace 내 고정 폭 unsigned 기본 타입과 폭 static_assert 추가, 사용자 경로의 기존 표준 헤더·타입 유지. 64비트 Unknown은 동일 최대값 (~uint64_t{0}). 커널의 offset 검사에는 MSVC의 __builtin_offsetof, 사용자에서는 기존 offsetof를 사용한다. 크기 16/48/96/104 및 기존 50개 offset assertion, 상태/reason, 5개 IOCTL 값, 구조체 필드 순서 모두 보존. PcmDelivery.cpp의 uint64_t 사용 3곳만 커널 namespace에 명시적으로 한정. 전역 /WX, 경고 정책, SDK 설치 파일 변경 없음.

## D-STEP04-06 — FLOAT 식별자
StreamEngine.cpp에서 실제 미선언된 WAVE_FORMAT_IEEE_FLOAT / KSDATAFORMAT_SUBTYPE_IEEE_FLOAT에 대한 직접 참조를 등록 WAVE 태그 0x0003 및 ksmedia.h의 DEFINE_WAVEFORMATEX_GUID를 이용한 동일 표준 GUID 값으로 변경. 일반 WAVE 및 WAVEFORMATEXTENSIBLE 두 판별 경로에서 encoding=3 유지, PCM 판별 및 formatValid 이하 전체 코드 동일. FLOAT32/64의 기존 validation 보존. 지원 포맷 확대나 실측 주장은 하지 않는다.

## 자체 확인
- 비절단 tree 비교: `8f2194daf858b995b5a65db692c83bc32a37641b` → `e78cd0b104c883b04181fbc8ad92b47b0584ed6e`. 제품 소스 3개 수정, 나머지 381개 파일 동일, 추가/삭제 0. 전체 product/e02 44개, mode 100644.
- 변경 blob: Shared/PcmContract.h `4635c4f17110a094595bc2a0a93dab2aa759f5d4`; Common/PcmDelivery.cpp `f115184081027026c4aaabf586ed11a5b08df07c`; Common/StreamEngine.cpp `7e694ac6b8298743a28ed82e613e24ba7bddd0f9`.
- 18/18 정적 확인: 커널 CRT 분리·정수 폭·ABI 구조체/크기/50 offset/상수 보존·Unknown 값·커널 offset·FLOAT GUID/일반 태그·validation·전달 코드의 타입 외 동일·기존 설치/실행/복구 구간 동일·고정 SHA·이전 캐시·raw bytes 복원·44개 검증·리비전별 manifest·단일 빌드. 이후 스크립트의 File.Replace null 문자열 전달만 명시화. Windows 컴파일 또는 실제 경고/오류 소멸 검증 아님.
- 기존 INF, RC, 명칭, 시험기와 전체 P1/P2 비교 gate, 제품 기능, 라이선스, 서명 경계 및 연구 원본 보존.
- 근거(2026-12-10 확인): [MSVC /kernel](https://learn.microsoft.com/en-us/cpp/build/reference/kernel-create-kernel-mode-binary?view=msvc-170) (_KERNEL_MODE); [MSVC C++ 준수 개선](https://learn.microsoft.com/en-us/cpp/overview/cpp-conformance-improvements-2017?view=msvc-170) (__builtin_offsetof); [WAVE 태그/GUID 대응](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/converting-between-format-tags-and-subformat-guids); [WAVEFORMATEXTENSIBLE](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-waveformatextensible). 실제 WDK 28000/VC 14.51 헤더 및 컴파일 결과는 현장에서 검증한다.

## 증분 빌드 재개 준비
현장 실패에서 이미 취득한 동일 도구 신원의 이전 캐시 경로를 유지한다. 고정 SHA 갱신, 기존 Git 객체 저장소 활용, 수정 커밋 없을 때만 fetch. 파일별 정확한 Git blob을 비교하고 불일치/누락만 cat-file의 바이너리 stdout으로 복원, 임시파일 해시 확인 및 전체 44/44 대조 후 marker 기록. 일치 파일의 시간·중간 산출물 유지. D-STEP04-04의 기존 복원 방식을 스크립트에 반영(새 실제 검증 없음). 현재 리비전 전용 manifest/사용자 도구/서명 패키지 경로로 이전 리비전 결과를 새 바이너리로 오인하지 않는다. 기존 /t:Build 단일 합성 시험, 기존 설치/시험/복구 경로 유지. 캐시가 다른 도구 신원일 경우 일치 캐시만 사용; 기존 캐시·중간 산출물 전체 삭제 금지. 완전한 도구체인 무결성 증명은 아님.

## 검증자용 재개 명령 (실행 권한은 설계자·검증자)
기존 [FIELD_MINIMUM](FIELD_MINIMUM_KO.md) 승인된 격리 호스트, 원래 R20 복구본 및 서명·장치 신원 전제는 그대로 적용. 이전 제품 SHA 명령은 이 수정본으로 대체한다. 아래 명령은 검증자가 수정 스크립트를 검토하고 승인한 뒤 현장에서 한 번 실행한다.

```powershell
& {
    $rev = 'c0efee4aa18f1ab649909d186e6a221f8e39efea'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '626671355bba9f6860ceb81315f9d6208c87e6db') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

실제 빌드·설치·실행·PowerShell 구문 검사는 구현자가 수행하지 않았다. 실제 오류 8/경고 30 해소 및 이후 필수 P1/P2 시험은 독립 검증자가 확인한다. D-STEP04-05/06 수정 후보 OPEN, D-STEP04-04 재사용 절차 실증 OPEN, 기존 D-STEP04-01/02/03 및 기타 OPEN/HOLD 유지. STEP05 착수 금지, STEP09 최종 통합 빌드 유지.
