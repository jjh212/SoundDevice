# ASIO A02 — Native DLL 후보 및 Windows 현장 시험 준비
[English](A02_NATIVE_FIELD_PREPARATION.md)

2026-12-14 KST · 구현자 · A02 진행 중. [A02 승인 지시서](A02_KO.md), [SDK 인수](A02_SDK_INTAKE_KO.md), 기준 94e37fb762503bafe9932046541d458e78b77dc3. 기존 WASAPI 제품 소스/SYS/ABI v1 불변.

## 구현 및 제한
SDK 2.3.5 실제 IASIO 헤더를 참조하는 자체 내부 x64 COM DLL 후보, 고정 제품명 DSDPCM (Sound-Device), 후보 CLSID {81482BB3-3A83-46DF-92E9-39D0526A6FA1}, IClassFactory/QueryInterface, init, 채널·포맷·rate·buffer·latency, create/disposeBuffers, start/stop, sample position/timeInfo, outputReady 및 시험용 in-process P1 소비 연결. QPC 기준 누적 절대 deadline, waitable timer(고해상도 우선), MMCSS Pro Audio 요청, 실제 timer 실패/한 주기 이상 미스는 오류로 표기; 시스템 timer 해상도/HPET 변경 없음. SDK timeInfo의 Windows timeGetTime 기준과 P1 QPC 별도 기록. 직접 콜백에서 완료된 세대만 명시적으로 취득, 미확정 terminal tail 실패 처리. A02 전용 fixture는 동일 callback lane의 outputReady만 지원; 비동기/늦은 outputReady 연동 미완성. 일반 호스트 호환성 미검증, start 시 내부 fixture attach 요구(A03 IPC 아님). ASIO 내부 session 단일 점유 후보, WASAPI 교차 점유 미집행(A06). 32–4096f 후보 선언, 128f preferred, PCM32LE stereo 및 8개 rate 후보; 실제 협상/지원은 시험 후 판단. P2 68f reblocking 미구현(A03/A04). 기존 P1 코어 변경 없음.
자체 원본 소스·실행기는 설계자에게 내부 채팅 파일로 전달하고 로컬 Downloads/SoundDeviceLab/<run>/private-source에 보존; SDK ZIP/연동 소스/바이너리 공개 GitHub 등록 없음. SDK 계약 체결/외부 배포 권리 미확인.

## EXP-ASIO-A02-C03 실제 자체검수
환경 Linux x86_64, GCC/Clang C++20, 실제 SDK 2.3.5 common header, synthetic QPC. AdapterTest 재실행 PASS. ReadyTest: 48kHz68f, 명시적 완료 1000블록/544000B 전수 일치, 중복 완료 거부, 정상 종료/재시작. GCC 및 Clang ASan/UBSan 모두 exit 0. 실제 stdout: PASS 1000 explicit completion blocks, 544000 exact bytes, duplicate completion rejected, stop and restart. Native Windows 컴파일/COM/실측은 아직 미실행. P01/P2 성능 PASS 아님.
재현: g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -I. -I"<SDK>/common" ReadyTest.cpp -o ready-test; 실행. Clang 동일 옵션에 -fsanitize=address,undefined -g 추가 후 실행.

## EXP-ASIO-A02-C04 현장 시험 후보(미실행)
설계자 제공 원본 SDK ZIP SHA256 ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. 단일 내부 Run_ASIO_A02_Native.ps1, SHA256 f275a42dffa17c9558891c50cbab93116accb007ddae62e6a2b686e09db56eb5. 격리 Windows x64 관리자 PowerShell, CMake/MSVC 및 기존 7-Zip. 원본 SDK 해시 확인, 자체 소스 해시 검증, Release x64 빌드, 전용 CLSID 및 ASIO 레지스트리 임시 등록(충돌 시 기존 항목 불변), CoCreateInstance 기준 호스트 시험, 등록 제거/확인, 비보호 합성 P1 원자료 및 로그 7z. 48kHz128f stereo PCM32LE, 두 3초 cycle, bufferSwitch 및 timeInfo 경로, 실제 prefill/동기 outputReady, sample position 및 전체 생성 PCM 비교, 실제 QPC, 정상 stop/dispose/restart. A02 기준 host P0→P1 exact, 실제 COM 로드/협상 및 lifecycle의 초기 실측 목표. 일반 앱/비동기 outputReady/P2/180초/실제 성능 미검증. Windows 컴파일러와 PowerShell이 현재 작업 환경에 없어 Windows 빌드 및 스크립트 실제 실행/구문 검사 미실행. 현장 결과에 따라 수정. 시험 결과 7z 및 콘솔 로그 제출. 실패 시 원자료 보존, 기존 복구 및 재시험 규범 준수. A02 완료 또는 독립 검증 요청 아님.

내부 소스 SHA256:
- CaptureCore.h f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454
- AsioBufferAdapter.h 0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa
- DriverIdentity.h b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897
- NativeDriver.cpp 5cf92eb4069033bf1799cf1fb34a1d0cb2aeea944fd60ab24168e149b6d9069d
- HostTest.cpp 4f19124a6d0a8d8792d6527307d70d105ba063adcf9438377c9e53e61b949591
- CMakeLists.txt 7357ed35d82e9be87e8991922297f2d25ce0f8f17b20472a6ebe30d9c241907e
- AdapterTest.cpp 7f9aee61409f2ddfebbe2ccbad85c5aace8e75a8c5c403656ec992b6db1e32e1
- ReadyTest.cpp b6e6f19b9709200565069fcedd7f088c1c009bd12fe0994e536eb21fb3c994e7
