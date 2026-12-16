# 일반 A06-03 두 번 Enter 실행기 독립 판정

**현장 승인 HOLD.** `ad648f8022342c4e901be48d3b25dc3e3d37c9ed`에서 출력 선택과 WAV 재생용 Enter 두 곳, 단일 30초 Gate, 시험 세션에 한정된 정상 Stop, 기존 원복과 Full 게시 경로를 확인했다. Windows 현장 설치·재생·원복은 이번 검토에서 실행하지 않았다.

재생용 Enter는 입력을 읽은 직후의 표본 하나에서만 유효하다. 그 표본이 정상적인 `WAIT_ASIO_START`, 온라인 유휴 또는 유휴 오프라인이면 `Wait-A0603App`의 끝에서 즉시 예외가 난다. 같은 실행에서 다음 표본에 신선한 PCM이 도착해도 이미 종료 경로에 들어간다. 현재 무설치 시험도 Enter 직후 PCM이 없는 첫 표본을 즉시 실패로 기대한다. 사용자가 재생을 누르고 Enter를 누르는 정상 조작에서 앱·관찰기 시작 시차만으로 종료할 수 있다. [대기 분기](https://github.com/jjh212/SoundDevice/blob/ad648f8022342c4e901be48d3b25dc3e3d37c9ed/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L263) · [현재 무설치 시험](https://github.com/jjh212/SoundDevice/blob/ad648f8022342c4e901be48d3b25dc3e3d37c9ed/docs/development/STEP08/Test_STEP08_A0603AppWait.ps1#L94)

## 후속 지시

재생용 Enter를 해당 단계에 한 번 기록하고 유지한다. 정상 시작 중 표본이면 새 Enter 없이 실제 재생을 정해진 시간 안에서 계속 확인하고, 온라인·유효 세대·지정 푸바·고정 DLL·신선한 48 kHz P2를 만족할 때 30초 Gate를 단 한 번 연다. 오류, 모순, 잘못된 포맷, 세대 상실 및 제한 시간 내 재생 미성립은 중단하고 기존 자동 정지·원복·게시로 간다. 출력 선택 Enter의 정지 확인과 기존 드라이버 원복 안전 관문은 유지한다. 사용자에게 필요한 입력은 두 번으로 유지한다.

무설치 검증은 재생 Enter 없이 관측 0회, 같은 Enter 뒤 정상 시작 중 표본 이후 PCM이 도착했을 때 관측 1회, 계속 PCM이 없거나 실제 거부 조건이 있을 때 관측 0회, 캡처 종료 후 추가 Enter 없이 시험 Stop·원복·게시를 확인한다. 고정 명령과 실행 기록을 갱신해 제출한다.

## English summary

Field approval is held. Playback confirmation is currently checked only on the same polling sample, so ordinary ASIO startup latency can abort the run. Keep the second Enter valid during a bounded admission window, without requiring a third action, and test delayed PCM and timeout before resubmitting the pinned command.
