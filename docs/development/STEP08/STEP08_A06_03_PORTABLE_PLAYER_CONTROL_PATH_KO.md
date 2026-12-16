# 일반 A06-03 포터블 foobar2000 제어 경로 검토

[English](STEP08_A06_03_PORTABLE_PLAYER_CONTROL_PATH.md) | 한국어

**현장 HOLD.** 사용자 세션에서 포터블 `D:\11.Music\foobar2000-DarkOne\foobar2000.exe` v2.25.8의 PID 7976과 HWND 460218을 읽기 전용으로 확인했다. Windows의 `App Paths\foobar2000.exe`와 `Applications\foobar2000.exe\shell\open\command`는 `C:\Program Files\foobar2000\foobar2000.exe`를 가리킨다. 이는 실제 포터블 프로세스와 등록된 앱 식별자가 서로 다른 경로를 가리킨다는 근거다. `list_windows()`로 재열거하고 `get_window({id})`로 다시 읽는 절차도 소유권 검사를 통과하지 못했다. 정확한 포터블 창을 이 환경에서 제어할 수 있다는 지원된 경로는 아직 확인되지 않았다. [독립 HOLD 판정](https://github.com/jjh212/SoundDevice/blob/7c6b31a9471c8208c8e3a23e105950cf9993fbd6/docs/development/STEP08/STEP08_A06_03_AUTO_CONTROLLER_INDEPENDENT_REVIEW_KO.md)

## 확인 가능한 앱 내부 API

- **공식 SDK 경로.** 배포처의 2026-12-03 SDK 아카이브 SHA-256은 `76C028CA824EF3FFD8F1339EA98C9CCEEBFCE7F47AA5416AE0CDEE7277E26150`이다. 아카이브에서 `foobar2000/SDK/output.h`, `playback_control.h`, `playlist.h`, `core_api.h`, `commandline.h` 선언을 읽었다. `output_manager_v2::listDevices`는 표시 이름과 출력 모듈·장치 GUID를 돌려준다. `setCoreConfigDevice`로 유일하게 일치하는 두 GUID를 선택하고 `getCoreConfig`의 `m_output`, `m_device`를 다시 읽어 적용을 검증할 수 있다. `playlist_manager::playlist_execute_default_action`으로 지정한 단일 WAV를 시작하고 `playback_control::get_now_playing`, `is_playing`, `stop`으로 같은 파일의 활성 재생과 정지를 확인할 수 있다. 행위는 같은 포터블 프로세스에서 로드한 테스트 전용 x64 컴포넌트가 앱의 메인 스레드에서 수행한다. [공식 SDK](https://www.foobar2000.org/SDK) · [ASIO+DSD 출력 장치 안내](https://www.foobar2000.org/components/view/foo_out_asio-dsd)
- **이미 로드된 JSplitter 경로.** 지정 PID에 `foo_uie_jsplitter.dll` 4.1.0 beta 8 및 `foo_outinfo.dll`이 로드된 것을 확인했다. JSplitter의 문서화된 `fb.GetOutputDevices()`는 GUID와 `active` 값을 제공하고 `fb.SetOutputDevice()`와 `fb.GetNowPlaying()`은 선택·읽기 검증에 사용할 수 있다. `foo_outinfo`의 출력 장치·샘플레이트 필드는 보조 증거다. 현재 확인한 문서의 스크립트 로딩은 패널에 파일을 연결하는 방식이다. 해당 시험 프로필에서 이미 승인된 스크립트 진입점이 확인되기 전에는 무조작 대안으로 판정할 수 없다. [JSplitter 출력 조회](https://dima-lur.github.io/jsplitter/fb.html#GetOutputDevices) · [출력 설정](https://dima-lur.github.io/jsplitter/fb.html#SetOutputDevice) · [스크립트 로딩](https://dima-lur.github.io/jsplitter/module-ESModules.html) · [Output Info](https://foobar.hyv.fi/?view=foo_outinfo)
- 기본 CLI의 재생·정지와 메뉴 호출만으로는 지정 출력이 실제 적용됐다는 모듈·장치 GUID 읽기 근거를 얻지 못했다. 배포된 별도 메뉴 확장도 실행 결과만으로 적용된 출력의 독립 읽기 검증을 대체할 수 없다. [명령줄 안내](https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3ACommandline_Guide) · [동적 메뉴 확장](https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3AComponents%2FRun_Main_%28foo_run_main%29)

## 다음 독립 검토에 제출할 최소 변경

공식 SDK의 테스트 전용 x64 컴포넌트를 우선 경로로 제안한다. 소스·SDK 아카이브·DLL을 고정하고, 별도 승인된 시험 포터블 프로필에 배치한다. 제어 요청은 기존 A06-03의 로컬 RunId·단계·일회 값에 한정한다. 앱은 자기 프로세스 경로·PID·프로필과 출력 GUID 쌍, 선택한 파일의 절대 경로, 재생·정지 상태를 응답한다. 초기에는 현재 출력 조회와 무재생 상태를 입증하는 읽기 전용 표본을 얻는다. 그 뒤에만 기존 임시 ASIO 등록 후 출력 목록에서 `ASIO+DSD : DSDPCM (Sound-Device)`가 하나일 때 선택·읽기 검증하고, 준비한 WAV를 한 번 재생한다. 30초 시작은 기존 D3·PID·고정 DLL·48 kHz P2 관문에서 판단한다. 같은 파일과 세션이 계속 확인될 때만 정지하고, 원래 앱 설정·드라이버 원복과 Full 게시를 기록한다. 설계자 조작은 필요 시 관리자 시작 승인 한 번이다.

이번에는 SDK 선언과 현재 프로세스·등록·로드 모듈을 읽기 전용으로 확인했다. 컴포넌트나 패널 스크립트 추가, 앱 출력 변경, 관리자 승격, 드라이버 변경 및 재생은 미실행이다. 새 컴포넌트 경로에는 독립 검토와 별도 현장 승인이 필요하다.
