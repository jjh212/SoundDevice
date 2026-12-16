# STEP 08.2 A06-03 프로그램 1 독립 판정 / Independent Program 1 verdict

**프로그램 1 PASS. 현장 경로의 측정 파일 두 개는 이미 설치 기준을 충족한다.** 설치 프로그램은 고정된 사용자 모드 수신기와 판독기만 설치하며 기존 ASIO 등록과 SYS·INF·CAT을 사용한다. 소스에서는 입력, 재생 감지, ETW 시작 및 측정 호출 경로가 없다. 승인 범위는 설치 프로그램 1에 한정한다. 이 판정으로 08.2 종결 HOLD를 변경하지 않는다.

- 공개 소스 `d146ff16bd8d78808b5ce9eb454de407c271cb62`의 설치 blob `a3ef9da99669ff543aa04ac7b16438f8566f4d03`과 비공개 입력 `9750747baf9c866dee7a196616f30f9f59de7eb4`의 매니페스트 및 실행 파일 SHA-256을 대조했다.
- Windows PowerShell 5.1에서 임시 경로 시험 7건을 독립 재실행했다. 설치, 재사용, 한 파일 보충, 확인 모드는 성공했다. 대상 불일치, 입력 변조, 후보 등록 불일치는 실패로 반환했다. 각 프로세스는 표준입력을 연 상태에서 반환했다. 검증자 환경에서는 원격 다운로드 단계에 고정 해시를 대조한 로컬 입력을 공급했다. 원격 Git 확인은 구현자 검증로그에 있다.
- 같은 로컬 입력으로 실제 등록과 설치 경로를 읽기 전용 점검했다. `PROGRAM1_CHECK=PASS MISSING=0`과 기존 18개 파일의 전후 SHA-256 일치를 확인했다. 실제 현장 설치, 측정, 재생은 수행하지 않았다. 현재 경로에서는 재설치 작업이 필요 없다.

[구현지시](https://github.com/jjh212/SoundDevice/blob/f165f5e0efa0fdf3f017f76af6df1395594c6610/docs/development/STEP08/STEP08_2_A06_03_STOP_EVIDENCE_DIRECTIVE.md) · [고정 검증요청서와 설치 명령](https://github.com/jjh212/SoundDevice/blob/766a311de4f727c49403c04cfc6186a010fb6978/docs/development/STEP08/STEP08_2_A06_03_PROGRAM1_METER_INSTALL_VERIFICATION_REQUEST_KO.md) · [구현자 로그](https://github.com/jjh212/SoundDevice-Evidence/blob/e22d028c1ad900741a65e02e9bb66513184a938b/step08/a06-03/program1-meter-install/offline/InstallerChecks.json)

## English

**Program 1 PASS. Both measurement files already meet the installation criteria at the field path.** The installer installs the pinned user-mode receiver and decoder, using the existing ASIO registration and SYS, INF and CAT. Source inspection found no path for input, playback detection, ETW start or measurement. This verdict covers Program 1. The overall 08.2 status remains HOLD.

The verifier checked the installer blob and pinned input identities and reproduced all seven temporary-path tests on Windows PowerShell 5.1. All child processes exited while standard input remained open. The independent rerun supplied local copies verified against the pinned hashes. The implementer's evidence records the remote Git check. The read-only check of the real registration and installation returned `PROGRAM1_CHECK=PASS MISSING=0`. The hashes of all 18 checked files matched before and after. No field installation, measurement or playback was performed. The current path needs no reinstall.
