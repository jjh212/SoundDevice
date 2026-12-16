# Sound Device 모드별 설치·재생 중 캡처 절차

**설계자 확정.** ASIO, WASAPI 독점, 앱 직접 WASAPI 공유, Windows 기본 공유에서 1번과 2번을 분리한다.

1. **설치 명령과 재생 확인.** PowerShell 설치 명령은 해당 후보를 설치하고 결과를 출력한 뒤 종료한다. 설계자가 앱에서 해당 출력을 직접 선택하고 동일한 테스트 WAV를 한 번 재생한다. 재생이 시작되지 않으면 2번을 실행하지 않고 재생 실패를 보고한다. 동일한 설치 후보를 사용하는 경로는 설치 기록과 바인딩을 계승한다.
2. **재생 중 캡처 명령.** 앱이 이미 재생 중일 때 별도 PowerShell 명령으로 해당 세션의 실제 PCM을 캡처한다. 명령은 수신한 프레임 수, 캡처 결과, 파일 위치를 명확히 출력하고 종료한다. 재생 시작·정지, 장치 선택, 드라이버 설치나 추가 사용자 Enter를 이 명령에 넣지 않는다. 무프레임은 성공으로 기록하지 않는다.

| 경로 | 재생 출력 확인 |
| --- | --- |
| ASIO | 지정 앱의 `ASIO+DSD : DSDPCM (Sound-Device)` |
| WASAPI 독점 | 앱이 Sound Device를 독점 출력으로 직접 선택 |
| 앱 직접 WASAPI 공유 | 앱이 Sound Device를 공유 출력으로 직접 선택 |
| Windows 기본 공유 | Windows 기본 재생 장치를 Sound Device로 설정하고 앱이 기본 경로를 사용 |

## ASIO 1번 현장 판정

실행 `A06-03_20261216-212517_dc0bd594`, **1번 설치와 지정 출력 WAV 재생 시작 PASS.** 설치 영수증에서 `INSTALLED_FOR_PLAYBACK`, 설치 SYS `54041F8E8D4AE75665841E2BF2B86BDF6CA9190C27124097F6E261CDCC6B8E34`, DLL `BE9E4C79EF35BE33B32BA37EB7736F44F93C02B64D00254291BF68C1719EC8CA`를 확인했다. 설계자 제공 화면에 지정 출력, `Stage4-48k-stereo` 첫 재생, `PCM 48.0 kHz` 표시와 양 채널 피크가 함께 확인됐다. 48 kHz 표시는 푸바의 재생 관찰 근거다. H/S·독립 수신 PCM·연속성은 아직 미측정이다. [1번 승인](https://github.com/jjh212/SoundDevice/blob/67334144aacf6223821a5432e060825328fb162a/docs/development/STEP08/STEP08_A06_03_PLAYBACK_INSTALL_ONLY_APPROVAL_KO.md)

**현재 후속 작업은 ASIO 2번이다.** 1번 재생 전용 빌드는 외부 PCM을 게시하지 않으므로 그 빌드에 캡처 명령만 실행해서는 프레임을 받을 수 없다. 후속 빌드가 필요하면 수신기 없이 먼저 재생을 시작할 수 있는 1번 동작을 보존하고, 새 설치가 필요한지를 캡처 명령과 분리하여 표시한다. 사용자가 재생을 시작한 뒤 수신기를 연결해 해당 실행에서 받은 PCM만 캡처한다. 단계별 실제 결과를 구분해 기록한다.

## English summary

The designer approved one install-and-play step followed by a separate live PCM capture command for ASIO, WASAPI exclusive, application-selected shared output, and Windows default shared output. Ordinary ASIO playback initiation passed in foobar2000 at its displayed 48 kHz. ASIO live capture is next and remains unmeasured. A capture-capable update must preserve playback before the receiver is started.
