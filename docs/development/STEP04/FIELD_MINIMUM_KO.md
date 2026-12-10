# STEP04 — 확정 명칭 적용 및 최소 시험 실행 준비 결과
[English](FIELD_MINIMUM.md) | 한국어

2026-12-10 KST. [명칭 승인 지시](NAMING_KO.md) · [최소 시험 범위](FIELD_SCOPE_KO.md) · [독립 재검증](RECHECK_KO.md) · [재검증 요청](FIELD_RECHECK_REQUEST_KO.md).

**소스 적용 및 실행 준비 완료. 실제 Windows 빌드·설치·표시·P1/P2 실측 HOLD. 검증자 승인 전 실행 금지. 기존 이중 빌드 명령은 불승인 상태이며 사용하지 않는다.**

## 확정 신원 및 변경
- 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development, 인수 `0754e875c447d1fe475633b65c690dd4c87846f4`, 전임 승인 검토 제품 `05867ec1651afa35396be3f29621fb06ccf02fd5`.
- 명칭 적용 제품: [`519c78c05c3fd7150df8f7b303c9487e4e9e4275`](https://github.com/jjh212/SoundDevice/commit/519c78c05c3fd7150df8f7b303c9487e4e9e4275).
- 최소 실행 스크립트: [`8efcf18130942add0a6cbbc9665539b5ea0d88fd`](https://github.com/jjh212/SoundDevice/blob/8efcf18130942add0a6cbbc9665539b5ea0d88fd/docs/development/STEP04/Run_STEP04_Field.ps1), blob `fde5628c1e50bd0513f9b4f42191de6f4b7bbef1`.
- 목적함수: P1 취득 PCM을 P2 독립 소비 프로그램까지 무손실·최저지연 전달. 명칭만 별도로 빌드하지 않으며 STEP09 최종 통합 빌드·패키징을 선행하지 않는다.

| 표시 대상 | 기존 값 | 수정 값 |
|---|---|---|
| INF ProviderName | VS_Microsoft | DSDPCM |
| INF StdMfg | AudioCodec Device | DSDPCM |
| INF DeviceDesc | AudioCodec Device | DSDPCM (Sound-Device) |
| INF 서비스 DisplayName | DeviceDesc 참조 | Sound-Device (별도 DriverDisplayName 참조) |
| 렌더 FriendlyName | AudioCodec Speaker | DSDPCM (Sound-Device) |
| 설치 디스크 설명 | AudioCodec Installation Disk | DSDPCM Sound Device Installation Disk |
| SYS FileDescription | Audio Codec Acx Sample Driver | Sound-Device |
| SYS CompanyName/ProductName | SDK 기본값(실제 기존 바이너리 미확인) | DSDPCM / DSDPCM Sound Device |

제품 변경은 AudioCodec.inf, Resources.rc, PcmStep04Test.cpp 3개뿐이다. 내부 ROOT\AudioCodec, AudioCodec 서비스, AudioCodec.sys/.inf/.cat, Speaker0, 인터페이스 GUID, 공개 ABI, 기존 PCM 전달부, 서명 인증서, 라이선스/저작자 표시 및 동결 연구 기록 보존. 시험기는 연결 필터의 실제 adapter InstanceId로 먼저 식별한 다음 확정 이름 문자열을 검사한다. EndpointIdentity.txt에 대소문자 변환 전 실제 표시명을 기록한다. Windows 자체 접두/접미 표시는 그대로 허용·기록한다. PCM 비교 함수부터 프로그램 종료까지 기존 코드 문자열 동일.

## 실제 자체 확인
비절단 Git tree path/blob/mode 비교: 인수 tree `9efc1cfa5fa929e3885386034a47b92e7657ccbc`와 수정 tree `1cad2aac242992e5b5004fd2d4a3422ef39f29f8`에서 3개 수정, 371개 동일, 추가/삭제 0. PcmDelivery.cpp 및 PcmContract.h blob 동일.
실제 저장 blob의 정적 문자열/구간 확인 13/13: INF 확정 명칭·내부 식별자 보존, RC 명칭·내부 파일명 보존, 어댑터 우선 식별, 비교 함수 이후 동일, MSBuild 한 호출 경로, 단일 압축 해제, 캐시 재사용 3종, 단일 시험 호출, 동일 실행 명칭 확인 순서, 복구 신원, 고정 제품 SHA. 컴파일·PowerShell 구문 실행·설치·표시·실측 검증은 아니다.

## 최소 빌드·재사용 방식
- 단일 합성 시험용 Release x64 (`SdpcmSyntheticTrace=true`) 드라이버만 대상으로 한다. 기존 MSBuild /t:Build, /nr:false, WDK 10.0.28000.0 사용. 일반 제품 별도 빌드, 두 번째 소스 트리, Clean/Rebuild, 명칭 전용 빌드 없음. 동일 고정 소스로 PcmReceiver.exe 및 PcmStep04Test.exe만 준비.
- SoundDeviceLab 아래 지속되는 STEP04_SyntheticCache_* 경로를 사용한다. 고정 소스 SHA, 구성, WDK 버전, VS 경로/VC 버전 및 MSBuild/cl/link 해시를 신원 키에 포함. 단일 source archive 및 실제 product/e02 blob 대조, 캐시 잠금, source ready marker. 신원이 같은 정상 기존 산출물은 manifest와 SHA256이 모두 일치할 때 드라이버 SYS/INF 및 사용자 EXE 재사용. 미완성 빌드는 기존 중간 산출물을 유지한 /t:Build 증분 경로. 캐시 손상·불일치는 임의 삭제/재빌드하지 않고 중단. 최초 일치 캐시가 없으면 단일 시험용 최초 빌드가 불가피하다. 이전 R20 연구 바이너리나 명칭 적용 전 SHA를 새 제품으로 재사용하지 않는다.
- 캐시는 로컬 실행 증거이며 외부 신뢰 서명된 빌드 증명이 아니다. 키는 선택된 도구 및 버전 신원이며 전체 WDK 파일/환경의 완전한 해시가 아니다. 실제 빌드 로그 위치 및 manifest, 원본 산출물과 빌드 경로 보존. 이후 동일 시험 바이너리 재사용 가능하도록 기록한다.
- Field 모드에서만 기존 승인 시험 서명 및 CAT 생성. 동일 SYS/INF·구성·서명 도구/인증서의 정상 서명 산출물이 있고 해시 일치하면 재서명/재생성 없이 재사용. 실제 설치할 패키지에 서명 및 CAT membership 검증 한 세트 수행. 복구 패키지 사전 검증 및 복구 직전 변경 여부 해시 확인. 최종 배포 패키징·검증 반복 없음.

## 단일 현장 명령 (검증자 승인 이후)
기존 격리 호스트·복구 절차·시험 서명/신뢰·다른 오디오 소스 중지 전제. 실제 기존 R20 설치 상태를 가정하지 않는다. ROOT\AudioCodec 정확히 1개, Running AudioCodec 서비스, 현재 SYS 및 게시 INF와 승인 복구 패키지 일치, 유효 SYS/CAT 서명·CAT membership 확인을 요구한다. 기본 복구 경로는 기존 SoundDeviceLab\E01_E02_1ms_20261210-035959\E02, R20 SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. 동일 패키지가 다른 경로에 있으면 -RollbackPackage로 지정할 수 있다. 현재 설치가 다르거나 복구 경로가 확인되지 않으면 변경 없이 중단한다. 새 장치 자동 설치 없음. 보안/부팅/신뢰/전원/기본 출력 변경 금지.

아래 관리자 PowerShell 명령 하나만 검증자가 승인 후 설계자에게 전달한다. 확인 스위치는 실제 전제 확인을 대체하지 않는다. 별도 사전 빌드 필요 없음. 기본 Build 모드는 선택적 빌드 전용이며 서명·설치·측정 없음.

```powershell
& {
    $rev = '8efcf18130942add0a6cbbc9665539b5ea0d88fd'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne 'fde5628c1e50bd0513f9b4f42191de6f4b7bbef1') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

## 실행·중단·복구·증거
1. 복구/현재 설치 사전 신원 확인 → 고정 소스/캐시 확인 → 필요한 단일 증분 시험 빌드 또는 기존 정확한 산출물 재사용 → 필요시 시험 서명 및 CAT.
2. 기존 설치 재확인 및 Recovery.json 저장 → 승인된 기존 devcon update로 동일 장치 교체 → SYS/INF 및 PnP/service 파일 신원 확인. 설치 파일 해시이며 로드 메모리 증명 아님.
3. 같은 설치에서 InstalledDisplayNames.json에 DeviceDesc/PnP FriendlyName/제조사/Provider/서비스 DisplayName 및 SYS 버전 메타데이터 기록, 확정 명칭 확인. 시험기가 adapter 결합 및 실제 렌더 endpoint 이름 확인. 불일치 시 중단·증거 보존·복구.
4. 기존 48kHz PCM16 stereo 72 frames, 3초 합성 정상 입력, 정상 제어 및 전체 P1/P2 원자료 비교를 단 한 번 실행. 실패 자동 재시도 없음. STEP05 성능, STEP06 포맷, STEP07 전원/취소 경쟁 및 지속/부하/전환, STEP08 앱, STEP09 최종 빌드 선행 없음. 이전 OPEN/HOLD 유지.
5. 성공·실패 모두 finally에서 원래 R20 패키지의 SYS/INF/CAT 해시 재확인 및 기존 장치 복구 시도. 원형 패키지 수정 없음. 기존 상태이면 불필요한 교체 생략. 복구 후 파일 신원 및 서비스/장치 실제 이름 기록. 장치 불일치·복구 실패·재부팅 요구는 HOLD. 강제 삭제/재부팅/시험 제품 자동 잔류 방식 금지. 정상 OS에서 복구를 시도하는 절차로 시스템 장애 시 자동 복구 보장 없음. 새 stage 패키지는 자동 삭제하지 않는다.
6. RESULT_FOLDER, EVIDENCE_ZIP 및 SHA256. Context.json, SourceBlobs.csv, BuildIdentity.json(캐시/산출물 manifest/재사용 결정), 실제 빌드/서명 로그, Synthetic SYS/INF/CAT, UserTools EXE, 설치 및 복구 신원, InstalledDisplayNames.json, Recovery.json, Measurement/P1.etl, P2.bin, TerminalStatus.bin, Submissions.csv, P2_observations.csv, EndpointIdentity.txt, Context.txt, Results.txt/Failure.txt, RunStatus.json, FileHashes.csv. 미생성 파일은 미생성으로 유지. 이전 성공 빌드 로그는 기존 폴더 참조, 캐시 중간 산출물은 ZIP 밖 유지. ZIP 실패 시 원자료 보존/HOLD. 개인정보 경로 및 시험 패키지 포함 가능하므로 검증자에게 비공개 전달.

**실제 Windows/PowerShell 환경 부재로 실행·구문 파싱·빌드·설치·복구 및 실제 이름 확인 미수행.** 소스 적용, 정적 대조 및 절차 준비만 등록한다. D-STEP04-01/02/03 및 이전 STEP01/02의 실제 미확인 상태 유지. STEP09 최종 패키지/문서 일치 확인과 STEP10 배포본 실설치 표시 확인은 예정대로 수행. STEP05 승인 요청 아님.
