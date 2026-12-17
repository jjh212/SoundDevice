# RC1 WASAPI exclusive PCM comparison

English | [한국어](RC1_EXCLUSIVE_PCM_CHECK_KO.md)

December 17, 2026 KST. We extracted RC1 and verified its files against the manifest. An independent fixture built against the RC1 SDK sent synthetic stereo PCM16 to the Sound Device endpoint on an existing Windows installation with the same driver file hash. The test compared the submitted reference with received PCM, including sample values and order. Windows default playback roles were identical before and after the run.

| WASAPI exclusive format | Negotiated buffer | Compared reference frames | Mismatches | Driver-reported missing frames | Normal termination |
| --- | ---: | ---: | ---: | ---: | --- |
| 44.1 kHz · 16-bit stereo | 441 frames | 132,300 | 0 | 0 | PASS |
| 48 kHz · 16-bit stereo | 480 frames | 144,000 | 0 | 0 | PASS |

In both runs, the first reference frame aligned to the first received frame. The counts include three seconds of reference PCM at each rate. The trial did not independently trace P1 or separately validate the P1-to-P2 boundary. Physical audio output, listening quality and latency against other products were outside the test. Clean Windows installation and removal using the same package, and ASIO verification, remain pending.

- RC1 archive SHA-256 `39F7F79F31527FF35483B7678B9280E85BA604AE8970E655F030BAB77244A75B`
- RC1 SYS SHA-256 matching the installed file `54041F8E8D4AE75665841E2BF2B86BDF6CA9190C27124097F6E261CDCC6B8E34`
- SDK source `a9e7677e215bc0b19981854caec8b979644d7646`

We ran the [synthetic PCM fixture](ExclusivePcmCheck.cpp) against the verified Sound Device endpoint ID. Build with MSVC x64 and C++17 using the RC1 SDK's `include/dsdpcm/consumer` include directory and link `ole32.lib`. Pass the Sound Device endpoint ID and either `44100` or `48000` as arguments. Both executions returned 0.
