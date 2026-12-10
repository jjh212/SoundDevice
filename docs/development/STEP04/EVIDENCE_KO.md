# STEP04 — 실제 증거 및 미확인 항목
[English](EVIDENCE.md) | 한국어

2026-12-10 KST. 구현 후보: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02). [결과](RESULT_KO.md).

## 실제 수행한 확인
- 비절단 Git 트리: 인수 `be596949562260d6947472737d87f31089c17123` 대비 제품 변경 9/추가 6/삭제 0/동일 334, 제품 밖 변경 0. [변경 내역](https://github.com/jjh212/SoundDevice/compare/be596949562260d6947472737d87f31089c17123...8be6e8fa9f1d207958ee165fccac5e8acff19c70).
- 공개 ABI blob `4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5`: 독립 자연 정렬 계산 4개 구조체 크기 + 50개 필드 오프셋 + 5개 IOCTL = 59/59. 오프셋과 IOCTL 값은 승인 계약 v1과 일치.
- 실제 blob 바이트를 로컬에 재현하고 git hash-object로 동일 blob 확인 후 g++ -std=c++17 -Wall -Wextra -Werror로 헤더 포함 프로그램을 컴파일·실행. 실제 출력:
  ```
  ABI_BLOB_SHA=4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5
  x86_64
  g++ (Debian 14.2.0-19) 14.2.0
  HOST_ABI_SIZES=16,48,96,104
  ```
  이 확인은 Linux x64의 고정 폭 구조체 정적 검사이며 WDK 및 실제 IOCTL 교환 확인이 아니다.

## 실제 산출물 상태
| 항목 | 현재 상태 |
|---|---|
| 고정 제품 소스·공개 헤더·수신기·합성 시험 소스 | Git 등록 |
| 실제 Windows WDK/MSVC 빌드, SYS/INF/CAT 및 EXE 해시 | HOLD — 실행 환경 없음 |
| 실제 장치 로드/권한/IOCTL/MDL/수명 및 P1→P2 원자료 | HOLD — 미실행 |
| 정상 종료 및 partial/zero EOS, wrap, 보호 전환, 취소·전원·제거 경쟁 | HOLD — 소스 경로만 작성, 실제 시험 없음 |
| 전체 PCM 100% 일치·변형·누락·중복·역순 0 | HOLD — 측정 없음 |

## 제한된 실제 시험 재현 (아직 미실행)
설계자/검증자의 기존 빌드·격리 시험·복구 승인 경계를 유지한다. 별도의 승인 없이 Windows 설치·보안 설정·서명을 변경하지 않는다. 정상 배포용 제품 빌드와 합성 시험 전용 빌드를 분리한다. 합성 시험 빌드는 타 앱/보호 콘텐츠를 차단한 격리 환경에서만 사용하고 배포하지 않는다.

- 고정 소스 `8be6e8fa9f1d207958ee165fccac5e8acff19c70`의 별도 checkout에서 기존 승인 WDK/VS x64 환경을 사용한다. 기존 AudioCodec.sln 빌드 방식으로 Release x64, 합성 계측에 한해 MSBuild 속성 `SdpcmSyntheticTrace=true` 사용. 정상 제품에는 이 속성을 지정하지 않는다. 실제 드라이버 패키지의 파일 신원·해시·빌드 로그 및 기존 격리 설치/제거 절차를 보존한다.
- x64 Native Tools 환경의 product/e02에서 독립 수신기와 제한된 시험 프로그램 빌드:
  ```powershell
  cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE consumer\PcmReceiver.cpp /Fe:PcmReceiver.exe
  cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE tools\PcmStep04Test.cpp /Fe:PcmStep04Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
  ```
- 합성 계측 전용 드라이버 신원이 확인된 승인된 격리 호스트에서 다른 오디오 소스가 없고 활성 AudioCodec 렌더 엔드포인트가 정확히 하나인 경우에만 실행한다. 이미 승인된 기존 설치/복구 절차를 사용하며 시험 프로그램 자체는 설치·시스템 설정을 하지 않는다.
  ```powershell
  .\PcmStep04Test.exe C:\SoundDeviceLab\STEP04_NewResult --confirm-isolated-synthetic
  ```
  새 출력 폴더 사용. 기존 R20 48k PCM16 stereo 독점 이벤트 72 frames 협상 확인, 3초 합성 입력 및 명시적 zero tail 2개 제출. 사전 ARM→실제 RUN→STOP→completion drain. 다른 프레임 후보 재시험 없음.
- 원자료: P1.etl, P2.bin(각 레코드 u64 P2 QPC + v1 96-byte header + 실제 payload), TerminalStatus.bin, Submissions.csv, P2_observations.csv, Context.txt, Results.txt 또는 Failure.txt. 실제 생성 파일·로그·SHA-256을 보존한다. 전체 P1/P2는 trim 없이 대조. 제출된 결정론적 신호와 최대 두 source zero tail은 별도 확인.
- 결과의 P1/P2 gate는 100% 일치, 전체 레코드/프레임 일치, 변형/누락/추가/중복/역순 0, 메타데이터/ETW 손실/오류 0, 정상 terminal 및 실제 실행 성공을 모두 요구한다. 실패·중단은 최초 결과 그대로 보존한다. 이 한 번의 정상 연결 시험으로 partial/zero EOS, wrap, 보호·취소·제거 경쟁의 실제 검증을 대체하지 않는다.

소스 확인만 수행했으며, 위 재현 명령의 Windows 실행 결과를 주장하지 않는다.
