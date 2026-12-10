# STEP04 — 검증자용 통합 빌드·현장 실행 준비
[English](FIELD_RUN.md) | 한국어

2026-12-10 KST.

**이 문서의 이중 빌드 명령은 독립 검증자가 불승인했다. 실행 금지. 기존 기록 보존용이다. [개정 최소 시험 절차](FIELD_MINIMUM_KO.md)를 참조한다. 개정 명령도 검증자 승인 전 실행 금지.**

 **아직 실행하지 않음. 검증자 승인 전 Field 모드 실행 금지.**

- 고정 제품 `05867ec1651afa35396be3f29621fb06ccf02fd5` · [실행 스크립트](https://github.com/jjh212/SoundDevice/blob/784b4f8541a449aeff8dd31f02d643cd18468e1d/docs/development/STEP04/Run_STEP04_Field.ps1) · script blob `6938c87b1a47eeb08ff131e97fa7ed33d1a3aaf3`.
- 기존 [E02 빌드/설치](../../../experiments/E01_E02/20261210/scripts/Prepare_1ms.ps1), [R20 신원/시험](../../../experiments/E01_E02/20261210/scripts/Run_E02_R20_72.ps1), 기존 E03 연결 어댑터 식별 방식 재사용. 새로운 후보/장기 시험 없음.

## 실행 전제
검증자가 소스·스크립트 및 실행 승인 범위를 먼저 확인한다. 설계자에게 별도 반복 작업을 요구하지 않는다. 기존 승인된 격리 Windows x64 호스트 및 복구 절차, VS/WDK 10.0.28000.0, 기존 SoundDeviceLab 폴더·R20 패키지, 기존 시험 서명/신뢰/개인키, 다른 오디오 소스 중지 상태가 필요하다. 보호 콘텐츠/실사용 오디오 및 anti-cheat 프로그램을 실행하지 않는다. 부팅·보안·신뢰·전원·기본 출력 설정 변경 없음.

기존 E02 R20 복구 패키지 기본 경로: `%USERPROFILE%\Downloads\SoundDeviceLab\E01_E02_1ms_20261210-035959\E02`. SYS SHA256 `E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C`. 정확히 1개의 기존 ROOT\AudioCodec 장치, Running 서비스, SYS/게시 INF 해시와 복구 패키지 일치 및 SYS/CAT 서명·CAT membership을 요구한다. 실제 이전 설치가 다르면 설치하지 않고 중단한다. 경로만 다른 동일 패키지는 -RollbackPackage로 지정 가능. 설치되지 않은 새 환경에 devcon install을 자동 수행하지 않는다.

## 단일 통합 실행 명령
아래는 검증자 현장 실행 승인 후 관리자 PowerShell에서 한 번 실행하는 명령이다. 현재는 명령만 준비했다. 다운로드된 스크립트의 실제 Git blob을 검증하고, 실행 정책 우회는 기존 방식의 해당 자식 프로세스에만 적용한다. 세 개 확인 스위치는 실제 전제 충족 확인을 대체하지 않는다.

```powershell
& {
    $rev = '784b4f8541a449aeff8dd31f02d643cd18468e1d'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '6938c87b1a47eeb08ff131e97fa7ed33d1a3aaf3') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

기본 모드 Build 또는 위 명령의 -Mode Build로 빌드만 가능(확인 스위치 불필요). 이 경우 서명/설치/재생 없음. 빌드와 현장 실행을 모두 할 경우 별도 Build 모드 선행 실행을 요구하지 않는다.

## 동작 및 중단
1. 기존 환경·복구 신원 확인. 고정 커밋 git fetch/archive 및 두 빌드 디렉터리에서 모든 제품 blob 해시 대조.
2. 일반 제품 Release x64 WDK 빌드(SdpcmSyntheticTrace=false), 합성 시험 전용 Release x64 WDK 빌드(true)를 분리. MSBuild 노드 재사용 해제. 일반 SYS/INF/CAT는 미서명 산출물로 보존. Field에 한해 기존 lab signer로 합성 SYS/CAT 서명 및 검증, 새 인증서/신뢰 변경 금지.
3. 동일 고정 소스로 PcmReceiver.exe 및 기존 PcmStep04Test.exe 빌드. 빌드/해시/서명 실패시 설치 이전 중단.
4. 이전 설치 신원 재확인, Recovery.json과 복구 패키지 사본을 먼저 보존. 승인된 기존 devcon update 방식으로 정확히 한 기존 AudioCodec 장치만 교체. 설치 후 SYS/INF 파일 신원 및 PnP/서비스 확인. 실제 로드 메모리 해시를 주장하지 않는다. 시험기 내부에서 연결된 adapter ID까지 확인.
5. 기존 48kHz PCM16 stereo exclusive/event 72-frame 협상, 3초 합성 자극과 명시된 tail, 사전 ARM→RUN→STOP→completion drain. P1/P2 전체 비교 결과 및 QPC 보존. 다른 후보 재시험 또는 실패 자동 재시도 없음.
6. 정상/실패 모두 finally에서 이전 정확한 R20 패키지 복구를 시도하고 같은 장치 및 SYS/INF 파일 신원 확인. 기존 패키지가 이미 그대로이면 불필요한 교체 없음. 새로 stage된 패키지 삭제는 자동 수행하지 않음. 시스템 장애/재부팅 요구/복구 실패는 HOLD이며 강제 제거·재부팅 금지. OS 정상 동작을 전제로 한 복구 준비이지 시스템 장애 시 자동 복구 보장이 아니다. Recovery.json의 정확한 장치·이전 패키지·devcon 정보 및 기존 승인 복구 절차 활용.

## 산출물
실제 콘솔 RESULT_FOLDER 및 EVIDENCE_ZIP, SHA256. 새 SoundDeviceLab/STEP04_... 디렉터리: RunStatus.json, Context.json, SourceBlobs.csv, 모든 빌드/서명/신원/설치/복구 로그, Normal·Synthetic SYS/INF/CAT, UserTools EXE, Recovery.json 및 이전 패키지 사본, Measurement/P1.etl, P2.bin, TerminalStatus.bin, Submissions.csv, P2_observations.csv, EndpointIdentity.txt, Context.txt, Results.txt 또는 Failure.txt, FileHashes.csv. 미생성 증거는 생성했다고 표시하지 않는다. 빌드 scratch 디렉터리는 별도 보존(원자료 ZIP에는 미포함). ZIP 실패 시 로컬 원본 보존 및 콘솔 HOLD, ZIP SHA 미출력. 결과 폴더와 ZIP에 개인정보 경로 및 로컬 시험 패키지가 포함될 수 있으므로 독립 검증용으로 비공개 전달하고 공개 릴리스하지 않는다.

성공 종료코드는 해당 실행 절차의 결과일 뿐 독립 검증 PASS 아님. 실제 정합성/정상 제어/결함 확인은 검증자가 판정한다. 소스/빌드 준비만 등록한 현재 시점에는 모든 실제 증거 HOLD.
