# Sound-Device RC2

[English](RC2.md) | 한국어

RC2는 고레이트 Windows PCM 드라이버와 x64 ASIO 드라이버를 하나의 소스 후보로 묶는다. RC1 패키지는 Windows 드라이버와 PCM 소비 SDK를 제공했다. 시험 PC에서 비교 기준으로 사용한 별도 등록 ASIO 드라이버의 PCM 상한은 384 kHz였다.

| 입력 | RC1 또는 비교 기준 | RC2 |
| --- | --- | --- |
| WASAPI 독점 스테레오 PCM | Windows 포맷 목록 최대 384 kHz | 705.6 및 768 kHz. 16비트, packed 24비트, 32비트 컨테이너 내 유효 24비트, 32비트 정수, 32비트 float를 등록한다. |
| ASIO 스테레오 PCM | 별도 등록 드라이버 최대 384 kHz | 705.6 및 768 kHz PCM32LE |
| ASIO Native DSD | 별도 등록 기준본에는 Native DSD 협상이 없었다. | 44.1/48 kHz 두 계열에서 DSD16·32·64·128·256·512를 지원한다. 스테레오, LSB 우선, 샘플당 1비트다. |
| Windows 공유 PCM | 오디오 엔진 믹스 형식 | 기존 실측 상한 384 kHz/32비트. Windows 실기에서 공유 705.6/768 kHz 요청은 실제 44.1 kHz로 전달됐다. |

## 실기 검증

- **WASAPI 독점** · 705.6/768 kHz × 16비트, packed 24비트, 32비트 정수 **6/6**. 조합당 약 32.01초를 협상·수신했고 원본 PCM 일치, 누락·중복 0을 확인했다. 중지 시점에 제출한 마지막 영점 패킷 1,000 또는 1,088프레임은 취득 구간 밖이었다. 합성 신호 본문은 전량 확인했다. 24-in-32와 float는 이번 실기 조합에 포함되지 않았다.
- **ASIO PCM** · STEP 02에서 두 고레이트의 PCM32LE 합성 전달이 일치했다. 이 증거는 시험 도구가 직접 로드한 후보에 적용한다.
- **ASIO Native DSD** · 빈 DSP 체인의 foobar2000에서 DSD64/128/256/512 두 계열 **8/8**. 조건마다 좌우 원본 비트가 47.59~47.90초 일치했고, 누락·중복 레코드 0과 정상 종료를 확인했다. 앞선 합성 시험은 전체 12개 조합을 다뤘다. 기존 정시성 보류 판정은 별도다.
- 시험 PC의 원래 RC1 패키지, 출력 설정, ASIO 등록을 복구했다. 임시 드라이버 패키지와 시험 인증서 신뢰 항목을 제거했다. 실측 범위는 드라이버 전송이며, 정식 배포 서명과 Sound Scope 연동은 별도 확인 사항이다.

## 소스와 빌드 입력

| 구성품 | 리비전 또는 입력 |
| --- | --- |
| RC1 Windows 드라이버 | `a26e9b6316d9adaa42a2628d2e94cf67ffe2aa43` |
| RC1 공개 PCM SDK | `a9e7677e215bc0b19981854caec8b979644d7646` |
| RC2 Windows 고레이트 소스 | [`7a451dde2989c084335dbb5d4ec3ff544bbb6abc`](https://github.com/jjh212/SoundDevice/commit/7a451dde2989c084335dbb5d4ec3ff544bbb6abc) |
| RC2 ASIO 소스 | `2942f0a6891ae8e88edfbb80ec755c18aeb79f82`의 소스를 `product/asio/driver`에 둔다. |

Windows 드라이버는 Visual Studio와 WDK 10.0.28000.0으로 `product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln`을 Release x64로 빌드한다. Windows 실기 패키지는 합성 P1 계측을 활성화했다. Microsoft 기반 Windows 소스의 [MS-PL 고지](../../product/e02/LICENSE)를 유지한다.

ASIO 구성품은 `product/asio/driver`에서 CMake 3.20 이상과 Windows x64 C++20 도구 체인으로 빌드한다. `ASIO_SDK_ROOT`에 외부 [Steinberg ASIO SDK](https://www.steinberg.net/developers/) 경로를 지정하고 해당 Steinberg 라이선스에 따라 사용한다. 실기와 동일한 ASIO 빌드 옵션은 `SoundDeviceA0603LateCapture`, `SoundDeviceA0603Preferred32`, `SoundDeviceA0603StopEvidence` 활성화다. SDK는 별도로 확보한다.
