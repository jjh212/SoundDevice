# STEP 08.2 A06-03 프로그램 1 측정기 설치 / Program 1 installer

설계자가 재개한 범위는 **1번 설치 프로그램만**이다. 이 문서는 이전 구현지시를 대체한다. 프로그램은 두 개로 분리하며 2번 측정 프로그램은 이번 지시에서 보류한다.

- 1번은 필요한 측정기 파일과 시험용 사용자 모드 구성만 설치한다. 기존 SYS·INF·CAT은 사용 중인 설치를 계승한다. 기존 후보 및 설치·백업 경로를 재사용한다. 기존 동작에 이미 적합한 부분은 그대로 사용한다.
- 설치가 완료되면 완료를 표시하고 즉시 종료한다. Enter 입력 대기, 재생이나 정지 감지, ETW 세션 시작, 수신이나 측정의 시작을 포함하지 않는다. 실패하면 실패 이유를 표시하고 종료한다. 설치 성공 여부는 프로세스 종료 코드로 구분한다.
- 중단 전에 만든 초안이 있으면 보존하고 이번 설치 프로그램에 필요한 부분만 작업한다. 2번 프로그램 또는 그 동작은 구현·변경하지 않는다.
- 현장 PC의 설치 상태를 바꾸지 않은 상태에서 설치 프로그램의 성공 및 오류 경로를 검증한다. 성공 경로가 입력을 요청하지 않고 종료하며 추적이나 측정을 시작하지 않는다는 근거를 제출한다. 설치 명령, 고정 소스·산출물 신원과 검증 로그를 Git에 기록하고 현재 검증자에게 제출한다. 기존 08.2 판정의 변경은 이번 지시에 포함하지 않는다.

기반 후보 소스 `69986038c10e650b687e7f1f7deb63a7a7fddb2e`, 공개 실행기 `7580feda8fd70be7cd72b21c87e63838822fcc30`. [08.2 판정](https://github.com/jjh212/SoundDevice/blob/6b91c0f1b750a81b0ad5a4da5e403a311140c8e0/docs/development/STEP08/STEP08_2_A06_03_ORDINARY_RUNTIME_VERDICT_KO.md)

## English

The designer has resumed work on **Program 1, the installer only**. This directive supersedes the previous implementation directions. The installer and the measurement program are separate programs. Program 2 is on hold.

- Install only the necessary measurement files and test user-mode components. Reuse the existing SYS, INF and CAT installation and the existing candidate, installation and backup paths where applicable.
- Show completion and exit immediately. The installer has no input prompt, playback or stop detection, ETW session start, capture or measurement start. On failure, print the error and exit with a failure status.
- Preserve any draft work from before the stop instruction. Implement only the installer scope and leave Program 2 untouched.
- Verify the installer's success and failure paths without changing the field machine's installation. Show that successful completion exits without waiting for input or starting trace or measurement. Record the pinned installation command, source and artifact identities, and verification logs in Git and submit them to the current verifier.
