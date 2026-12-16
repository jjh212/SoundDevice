# 일반 A06-03 설치·캡처 명령 구현 지시

설계자 확정 절차는 독립 PowerShell 명령 두 개다. 기존 A06-03의 실험용 조작 순서는 이 절차로 교체한다.

1. **설치 명령.** 승인된 후보 패키지를 설치하고 성공 여부를 출력한 뒤 종료한다. 지정 ASIO 출력 이름으로 푸바에서 선택할 수 있는 설치 상태를 남긴다. 설치 단계는 WAV 재생이나 시험 캡처를 실행하지 않는다.
2. **캡처 명령.** 설계자가 푸바를 직접 열고 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택한 뒤 시험 WAV를 재생한다. 재생이 시작된 상태에서 2번 명령을 직접 실행한다. 명령은 그때 공급되는 PCM만 캡처하고, 수신 프레임 수와 결과 파일·성공 또는 실패를 출력한 뒤 종료한다. 시작을 성공으로 보고하려면 실제 PCM이 있어야 한다. 명령에서 앱 실행·출력 변경·재생·정지 또는 별도 Enter를 요구하지 않는다.

**재생 실패 시 사용자 조치.** 지정 DSDPCM ASIO 출력에서 WAV가 시작되지 않으면 설계자는 2번 캡처 명령을 실행하지 않고 검증자에게 알린다. 설치·재생 구현 단계의 실패로 기록하고 설계자 지시에 따라 구현 담당을 교체한다. 캡처 결과는 미실행으로 기록한다.

고정 v1.1.0/D3 ASIO 소스는 `start()`가 끝나기 전에 독립 소비자와 핸드셰이크하도록 작성됐다. 기존 순서에서는 후발 캡처를 그대로 충족할 수 있다고 가정하지 않는다. 설계자 순서를 유지할 수 있는 최소 변경을 적용하고, 캡처 명령을 실행하기 전에 앱 재생이 시작되며 그 뒤 실행한 캡처가 같은 재생의 PCM을 받는 경로를 검증한다. 설치나 Play 이전에 시험용 수신기를 수동 실행하도록 요구하지 않는다. [현재 ASIO start](https://github.com/jjh212/SoundDevice-Evidence/blob/673b95817cc1512c1aec3f3ca0f73aea0223e145/step08/asio-v110-d3/source/NativeDriver.cpp#L302) · [현재 소비자 연결](https://github.com/jjh212/SoundDevice-Evidence/blob/673b95817cc1512c1aec3f3ca0f73aea0223e145/step08/asio-v110-d3/source/WinTransport.h#L78)

구현자는 두 명령과 각각의 성공·실패 출력 예를 고정 Git에 제출한다. 드라이버와 푸바의 현장 조작은 설계자가 한다. 검증자는 제출 전에 기존 방식으로 현장 시험을 시작하지 않는다.

## English summary

The designer will run two independent PowerShell commands. The first installs the device and exits. The designer then selects the ASIO output and starts the WAV in foobar2000. The second command captures PCM from that running stream and reports the actual received frames before exiting. The current ASIO startup handshake requires a consumer before startup returns, so the implementation must support the designer’s late-capture order without an extra operator step.
