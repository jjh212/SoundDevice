# 일반 A06-03 1번 드라이버 제작 지시

**이번 범위는 1번 드라이버와 설치 전용 PowerShell 명령 하나다.** 설치 명령은 푸바에서 지정 DSDPCM ASIO 출력을 선택할 수 있는 드라이버 구성을 설치하고 결과를 출력한 뒤 종료한다. 구현자는 드라이버와 고정 설치 명령을 Git에 즉시 제출한다.

설계자가 직접 설치한 뒤 푸바에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 출력 장치로 설정하고 시험 WAV를 한 번 재생한다. **WAV가 실제로 재생되는 것이 이번 합격 기준이다.** 기존 ASIO의 소비자 연결 의존성이 재생을 막는 경우 드라이버 쪽의 최소 수정으로 해결한다. [기존 ASIO start](https://github.com/jjh212/SoundDevice-Evidence/blob/673b95817cc1512c1aec3f3ca0f73aea0223e145/step08/asio-v110-d3/source/NativeDriver.cpp#L302)

재생이 시작되지 않으면 설계자가 검증자에게 알린다. 1번 실패로 기록하고 설계자 지시에 따라 구현 담당을 교체한다. **2번 캡처 명령 제작과 시험은 1번 재생 통과 이후로 보류한다.** 검증자는 설치·재생을 대신 시작하지 않는다.

## English summary

Implement and submit only the driver and its installation command. The designer installs it and plays the WAV through the DSDPCM ASIO output. Playback success is the acceptance gate. Capture implementation and testing wait for that result.
