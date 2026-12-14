# ASIO A02 — Native DLL candidate and Windows field-test preparation
[한국어](A02_NATIVE_FIELD_PREPARATION_KO.md)

2026-12-14 KST · Implementer · A02 in progress. [Approved A02 directive](A02.md), [SDK intake](A02_SDK_INTAKE.md), baseline 94e37fb762503bafe9932046541d458e78b77dc3. Existing WASAPI product source/SYS/ABI v1 unchanged.

## Implementation and limitations
Original internal x64 COM DLL candidate referencing actual SDK 2.3.5 IASIO header, fixed product name DSDPCM (Sound-Device), candidate CLSID {81482BB3-3A83-46DF-92E9-39D0526A6FA1}, IClassFactory/QueryInterface, init, channels/format/rate/buffer/latency, create/disposeBuffers, start/stop, sample position/timeInfo, outputReady and in-process test P1 sink. QPC cumulative absolute deadlines, waitable timer (high-resolution preferred), MMCSS Pro Audio request, report actual timer failure or at least one full period missed as error; no global timer-resolution/HPET changes. SDK Windows timeGetTime timestamp separate from P1 QPC. Explicit completed generation capture on direct callback lane, unresolved terminal tail fails. A02 fixture supports only same callback lane outputReady, async/late outputReady association incomplete. General host compatibility unverified, internal fixture attach required for start (not A03 IPC). Candidate single ASIO owner per session; no WASAPI cross arbitration yet (A06). 32–4096f candidate declaration, 128f preferred, stereo PCM32LE and eight rate candidates; actual negotiation/support require testing. No P2 68f reblocking (A03/A04). Prior P1 core unchanged.
Original internal source and runner handed to designer by private chat file, preserved in local Downloads/SoundDeviceLab/<run>/private-source; no public GitHub SDK ZIP/integration source/binary. Contract execution/external distribution rights unconfirmed.

## EXP-ASIO-A02-C03 actual self-check
Linux x86_64, GCC/Clang C++20, actual SDK 2.3.5 common header, synthetic QPC. AdapterTest rerun PASS. ReadyTest: 48kHz68f, 1000 explicit-completion blocks/544000B complete byte match, duplicate rejected, stop/restart. GCC and Clang ASan/UBSan exit 0. Actual stdout: PASS 1000 explicit completion blocks, 544000 exact bytes, duplicate completion rejected, stop and restart. Native Windows compilation/COM/field measurement unexecuted. Not P01/P2 performance PASS.
Reproduce: g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -I. -I"<SDK>/common" ReadyTest.cpp -o ready-test; execute. Clang same flags plus -fsanitize=address,undefined -g; execute.

## EXP-ASIO-A02-C04 field candidate (not executed)
Designer-provided SDK ZIP SHA256 ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. Single internal Run_ASIO_A02_Native.ps1, SHA256 f275a42dffa17c9558891c50cbab93116accb007ddae62e6a2b686e09db56eb5. Isolated Windows x64 elevated PowerShell, CMake/MSVC and existing 7-Zip. SDK and own source hash verification, Release x64 build, temporary dedicated CLSID and ASIO registration (collision leaves existing keys unchanged), CoCreateInstance reference-host test, registration cleanup/check, unprotected synthetic P1 raw evidence and logs in 7z. 48kHz128f stereo PCM32LE, two 3-second cycles, bufferSwitch and timeInfo, real prefill/synchronous outputReady, sample position, complete generated PCM comparison, real QPC, normal stop/dispose/restart. Initial field objective A02 reference P0→P1 exact, actual COM load/negotiation/lifecycle. General apps/async outputReady/P2/180s/actual performance unverified. No Windows compiler or PowerShell in current work environment, so Windows build and runner execution/syntax check unexecuted. Correct against field results. Submit 7z and console output. Preserve evidence on failure, existing recovery/retry rules. Not A02 completion or independent review request.

Internal source SHA256:
- CaptureCore.h f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454
- AsioBufferAdapter.h 0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa
- DriverIdentity.h b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897
- NativeDriver.cpp 5cf92eb4069033bf1799cf1fb34a1d0cb2aeea944fd60ab24168e149b6d9069d
- HostTest.cpp 4f19124a6d0a8d8792d6527307d70d105ba063adcf9438377c9e53e61b949591
- CMakeLists.txt 7357ed35d82e9be87e8991922297f2d25ce0f8f17b20472a6ebe30d9c241907e
- AdapterTest.cpp 7f9aee61409f2ddfebbe2ccbad85c5aace8e75a8c5c403656ec992b6db1e32e1
- ReadyTest.cpp b6e6f19b9709200565069fcedd7f088c1c009bd12fe0994e536eb21fb3c994e7
