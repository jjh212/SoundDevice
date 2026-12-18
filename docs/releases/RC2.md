# Sound-Device RC2

English | [한국어](RC2_KO.md)

RC2 combines the high-rate Windows PCM driver and the x64 ASIO driver in one source candidate. The RC1 package supplied the Windows driver and PCM consumer SDK. The separately registered ASIO baseline used for comparison on the test host capped PCM at 384 kHz.

| Input | RC1 or comparison baseline | RC2 |
| --- | --- | --- |
| WASAPI exclusive stereo PCM | Windows format list through 384 kHz | 705.6 and 768 kHz. Registers 16-bit, packed 24-bit, 24 valid bits in a 32-bit container, 32-bit integer, and 32-bit float. |
| ASIO stereo PCM | Separately registered driver through 384 kHz | 705.6 and 768 kHz PCM32LE |
| ASIO Native DSD | Separate baseline had no Native DSD negotiation | DSD16, 32, 64, 128, 256, and 512 in both the 44.1 and 48 kHz families. Stereo, LSB-first, one bit per sample. |
| Windows shared PCM | Audio engine mix format | Existing observed maximum of 384 kHz/32-bit. The 705.6 and 768 kHz shared requests in the Windows field run delivered 44.1 kHz. |

## Field verification

- **WASAPI exclusive** · 705.6/768 kHz × 16-bit, packed 24-bit and 32-bit integer, **6/6**. Each combination negotiated and delivered about 32.01 seconds of exact source PCM with zero missing or duplicate data. The last submitted silent stop packet was outside the acquired interval (1,000 or 1,088 frames). The source signal was fully observed. The 24-in-32 and float representations were outside this field matrix.
- **ASIO PCM** · Both high rates passed exact synthetic PCM32LE transfer in STEP 02. The evidence applies to the directly loaded test candidate.
- **ASIO Native DSD** · foobar2000 with an empty DSP chain played DSD64/128/256/512 at both base rates, **8/8**. The receiver measured 47.59–47.90 seconds of exact stereo source bits per condition, zero missing or duplicate records, and normal termination. Earlier synthetic testing covered all 12 combinations. The historical scheduling-timing holds remain open.
- The test host was returned to its original RC1 package, output settings, and ASIO registration. The trial driver package and its temporary signing trust were removed. The field results do not establish production signing or Sound Scope integration.

## Source and build inputs

| Component | Revision or input |
| --- | --- |
| RC1 Windows driver | `a26e9b6316d9adaa42a2628d2e94cf67ffe2aa43` |
| RC1 public PCM SDK | `a9e7677e215bc0b19981854caec8b979644d7646` |
| RC2 Windows high-rate source | [`7a451dde2989c084335dbb5d4ec3ff544bbb6abc`](https://github.com/jjh212/SoundDevice/commit/7a451dde2989c084335dbb5d4ec3ff544bbb6abc) |
| RC2 ASIO source | `2942f0a6891ae8e88edfbb80ec755c18aeb79f82`, carried in `product/asio/driver` |

Build the Windows driver with Visual Studio and WDK 10.0.28000.0 from `product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln`, using Release x64. The Windows field package enabled synthetic P1 tracing. The Microsoft-derived Windows source retains its [MS-PL notice](../../product/e02/LICENSE).

Build the ASIO component from `product/asio/driver` with CMake 3.20 or later and a Windows x64 C++20 toolchain. Set `ASIO_SDK_ROOT` to an external [Steinberg ASIO SDK](https://www.steinberg.net/developers/) installation. Use the SDK under the applicable Steinberg license. To match the ASIO field configuration, enable `SoundDeviceA0603LateCapture`, `SoundDeviceA0603Preferred32`, and `SoundDeviceA0603StopEvidence`. The SDK is obtained separately.
