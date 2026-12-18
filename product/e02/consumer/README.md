# Sound Device PCM SDK

English | [한국어](README_KO.md)

Use this C++17 SDK to receive native PCM from DSDPCM Sound Device on Windows x64. Sound Processor and third-party applications can use the same client. The SDK uses the existing PCM v1 wire contract for streams routed to the Sound Device Windows render endpoint through WASAPI. The ASIO receiver transport has its own interface. [PCM v1 wire contract](https://github.com/jjh212/SoundDevice/blob/635958852d23bcc0bbf12024becbdc336b43fe16/docs/development/STEP03/CONTRACT.md)

## Build and try the receiver

From the repository root, build with a Visual Studio x64 C++ toolchain, Windows SDK, and CMake 3.20 or later.

```powershell
cmake -S product/e02/consumer -B build/pcm-sdk -A x64
cmake --build build/pcm-sdk --config Release
cmake --install build/pcm-sdk --config Release --prefix build/pcm-sdk/install
```

1. With the Sound Device driver installed, use a local account authorized to open its PCM control device and close any existing consumer. Have the source open and initialize a WASAPI render stream on DSDPCM Sound Device. Keep that stream open before starting playback so the device is online when the receiver arms.
2. Run `build\pcm-sdk\install\bin\PcmMetrics.exe --discard`. After `ARMED` appears, start the prepared source. If an application opens its render stream only at Play, use a source that can prepare the stream before playback to collect from the first frame.
3. Stop the source or press Ctrl+C. The receiver prints the observed format, driver counters and timing statistics, then drains outstanding requests. Exit code 0 indicates nonempty reception and a consistent normal terminal state. For bit-exact verification, compare with an independent reference at the measured boundary.

`PcmReceiver.exe --discard` is the smaller receive-only example. Both examples refrain from saving or rendering the PCM.

## Link the installed SDK

Point `CMAKE_PREFIX_PATH` to the installation prefix in the client project's CMake configuration.

```cmake
find_package(SoundDevicePcm CONFIG REQUIRED)
target_link_libraries(my_consumer PRIVATE SoundDevice::Pcm)
```

Include `<SoundDevicePcm.h>`. For use directly from this repository, add `product/e02/consumer` with `add_subdirectory` and link the same target.

| API | Use |
| --- | --- |
| `dsdpcm::sdk::Client`, `caps()` | Open the authorized local endpoint and read the session, clock and request limits. |
| `prepare(credits)`, `arm()` | Submit receive buffers before arming. The client defaults to six requests and clamps the count to driver limits. |
| `pump(timeoutMs, handler)` | Wait for I/O completion. The ordered handler receives the v1 record, its P2 QPC timestamp and the native PCM pointer. A wait timeout returns `false`. |
| `status()`, `stopAndDrain(handler)` | Read driver counters and terminal reason, then stop and drain. Check `exactNormal(status)` and that the expected data arrived. |

Use one thread to drive a client instance through its session. The record and PCM pointer are valid during the callback. Copy the bytes into application-owned storage if processing continues asynchronously. Keep the callback short so the client can promptly repost the receive slot. Open and arm a new session after a terminal state or format change. Driver permissions, one active consumer and protection restrictions are defined in the wire contract.

## Use the diagnostics

`StreamStatistics::observe(record, p2Qpc)` accumulates statistics as packets arrive. The example prints P1-to-P2 delay, supply intervals, absolute jitter, intervals above twice the nominal block period, and effective clock error against QPC. Clock error is a rate derived from the first and last timing samples. When P2 completion times reverse in sequence order, the example reports the count, omits those intervals, and marks the P2 rate unavailable.

The example reports accepted, published and known missing frames from the driver status. Its clock and jitter statistics cover the records actually observed, including any final PCM block drained at stop. Independent PCM byte comparison requires a reference at the same boundary. Game-input timing, DSP timing and physical output latency or clock require measurements at their respective boundaries.
