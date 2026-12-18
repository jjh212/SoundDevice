# Sound Device PCM SDK

[English](README.md) | 한국어

이 C++17 SDK로 Windows x64의 DSDPCM Sound Device에서 원본 PCM을 받을 수 있습니다. Sound Processor와 타사 프로그램이 같은 클라이언트를 사용할 수 있습니다. SDK는 WASAPI를 통해 Sound Device Windows 재생 엔드포인트로 전달된 스트림에 기존 PCM v1 계약을 사용합니다. ASIO 수신에는 별도 인터페이스가 있습니다. [공개 PCM 계약 v1](https://github.com/jjh212/SoundDevice/blob/635958852d23bcc0bbf12024becbdc336b43fe16/docs/development/STEP03/CONTRACT_KO.md)

## 예제 수신기 빌드 및 실행

저장소 루트에서 Visual Studio x64 C++ 도구, Windows SDK, CMake 3.20 이상을 사용합니다.

```powershell
cmake -S product/e02/consumer -B build/pcm-sdk -A x64
cmake --build build/pcm-sdk --config Release
cmake --install build/pcm-sdk --config Release --prefix build/pcm-sdk/install
```

1. Sound Device 드라이버가 설치된 상태에서 PCM 제어 장치에 접근할 수 있는 로컬 계정을 사용하고 기존 수신기를 종료합니다. 소스에서 DSDPCM Sound Device의 WASAPI 출력 스트림을 열고 초기화합니다. 수신기가 ARM할 때 장치가 온라인이도록 스트림을 열어 둔 상태에서 재생 시작을 기다립니다.
2. `build\pcm-sdk\install\bin\PcmMetrics.exe --discard`를 실행합니다. `ARMED`가 뜨면 준비한 소스를 재생합니다. Play할 때만 출력 스트림을 여는 앱의 경우 첫 프레임부터 받으려면 재생 전에 출력 스트림을 준비할 수 있는 소스를 사용합니다.
3. 소스를 정지하거나 Ctrl+C를 누릅니다. 수신기가 관측 포맷과 드라이버 카운터, 타이밍 통계를 표시하고 남은 요청을 정리합니다. 종료 코드 0은 비어 있지 않은 수신과 일관된 정상 종료를 뜻합니다. 바이트 무손실을 검증하려면 같은 측정 경계의 독립 기준 PCM과 대조합니다.

`PcmReceiver.exe --discard`는 수신만 보여주는 간단한 예제입니다. 두 예제 모두 PCM을 저장하거나 출력하지 않습니다.

## 설치한 SDK 연결

소비 프로그램의 CMake 설정에서 `CMAKE_PREFIX_PATH`에 SDK 설치 경로를 지정합니다.

```cmake
find_package(SoundDevicePcm CONFIG REQUIRED)
target_link_libraries(my_consumer PRIVATE SoundDevice::Pcm)
```

`<SoundDevicePcm.h>`를 포함합니다. 저장소에서 직접 사용하려면 `product/e02/consumer`를 `add_subdirectory`로 추가하고 같은 타깃을 연결합니다.

| API | 사용 방식 |
| --- | --- |
| `dsdpcm::sdk::Client`, `caps()` | 권한이 부여된 로컬 장치를 열고 세션, 클럭, 요청 한도를 읽습니다. |
| `prepare(credits)`, `arm()` | 수신 버퍼를 미리 제출한 뒤 ARM합니다. 기본값은 요청 6개이며 드라이버 한도에 맞춰 조정합니다. |
| `pump(timeoutMs, handler)` | I/O 완료를 기다립니다. 핸들러는 순서대로 정렬된 v1 레코드, P2 QPC 타임스탬프와 원본 PCM 포인터를 받습니다. 대기 시간이 지나면 `false`를 반환합니다. |
| `status()`, `stopAndDrain(handler)` | 드라이버 카운터와 종료 사유를 읽고, 공급을 중지해 남은 요청을 정리합니다. `exactNormal(status)`와 예상한 데이터의 수신 여부를 확인합니다. |

한 세션에서는 한 스레드가 클라이언트 인스턴스를 제어합니다. 레코드와 PCM 포인터는 콜백 안에서 유효합니다. 비동기 처리에 필요하면 애플리케이션 소유 메모리로 복사하세요. 콜백은 짧게 유지해 수신 슬롯이 빠르게 재등록되게 합니다. 종료 상태나 포맷 변경 이후에는 새 세션을 열고 ARM합니다. 접근 권한, 단일 활성 수신자, 보호 콘텐츠 제한은 공개 계약을 따릅니다.

## 측정치 사용

`StreamStatistics::observe(record, p2Qpc)`로 패킷이 도착할 때마다 통계를 누적합니다. 예제는 P1→P2 전달 지연, 공급 간격, 절대 지터, 명목 블록 주기의 두 배를 넘은 간격 수, QPC 대비 유효 클럭오차율을 표시합니다. 클럭오차율은 처음과 마지막 타이밍 표본을 기준으로 구합니다. 레코드 순서상 P2 완료 시각이 역전되면 예제에서 해당 건수를 보고하고 그 간격을 제외하며 P2 공급률을 미측정으로 표시합니다.

프레임 취득·공급·확정 누락 수는 드라이버 상태에서 읽습니다. 클럭과 지터 통계의 범위는 종료 시 정리된 마지막 PCM 블록을 포함해 실제 관측된 레코드입니다. 독립 PCM 바이트 비교에는 같은 경계의 기준 데이터가 필요합니다. 게임 입력, DSP, 물리 출력의 지연과 클럭은 각각 해당 경계에서 측정해야 합니다.
