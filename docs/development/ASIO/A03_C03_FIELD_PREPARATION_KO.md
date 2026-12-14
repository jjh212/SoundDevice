# ASIO A03 — C03 Windows 독립 소비 통합 후보 및 현장 시험 준비
[English](A03_C03_FIELD_PREPARATION.md)

2026-12-14 KST · 구현자 · 진행 중. [A03](A03_KO.md) / [A02 독립 승인](A02_C04_R1_INDEPENDENT_REVIEW_KO.md) / [데이터 경로 자체검수](A03_DATA_PLANE_PROGRESS_KO.md). 기준 3f59b84b174d8798860104408ded19e8f7452975, codex/asio-development.
A02 R1 원본 SHA256 3c0c53a6ec371664c314b3e0593cecd554460efe4aa2ddcf4edc545510a0cdb4 재확인. 별도 후보 소스 디렉토리와 빌드; 기존 A02 원본/산출물, WASAPI product/e02 및 SYS/ABI v1 불변. SDK 2.3.5 및 공개 제한 유지.

## 구현 후보
- NativeDriver: R1 QPC 절대 deadline, 기존 Core/BufferAdapter/CLSID/제품명 보존. 제품 start의 SdA02Attach 의존 및 P1 pop fixture export 제거. Non-RT start에서 독립 소비자 handshake 후 capture scheduler 및 supply worker 시작. Worker만 Core.pop→Reblock→공유 큐 수행; 콜백의 IPC/디스크 접근 없음. 48k H128 S68, per-span P1 QPC, QPF 및 잔여 short record. 정상 stop 시 producer/worker join, drain 및 최대 2초 credit 반환 확인. peer 사망/포화/비정상 종료는 fault, 정상 PASS로 은폐하지 않음. optional SdA03Observe 시험 전용 P1 원자료 사본(선할당, supply worker)이며 start 조건이나 P2가 아님.
- WinTransport: session별 local named pipe, remote reject/first instance, 현재 user SID+SYSTEM DACL, PID/동일 사용자/세션 확인, BCrypt nonce, 고정 handshake 및 map ACK, anonymous section/이벤트와 producer process handle을 정확한 peer에 DuplicateHandle, 읽기 전용 data 및 별도 RW credit. consumer가 producer PID 일치 및 data write mapping 거부를 확인하는 시험 포함. peer 사망 signal, bounded control wait, 새 epoch/handle lifetime. 같은 사용자 악성 peer에 대한 완전한 보안 경계 주장은 금지; ACL/신원/실제 강제 종료/복구 검증은 OPEN. 전송 도중 실패한 grant의 remote handle이 peer 종료까지 유지될 수 있는 제한, pipe close만으로 살아있는 peer 사망 판정은 하지 않음.
- 일반 host 및 소유권: SDK 2.3.5 common/asio.h ASIOOutputReady에는 generation 인자가 없고 overload에서 늦게 호출될 수 있음을 확인. R1 동기 완료만 정상 명시적 취득 지원. 비동기/late 호출이 scheduler 외 또는 callback 밖이면 fault 및 ASE_NotPresent, 세대 추정 금지. no-outputReady 경로는 R1의 scheduled prior-half handoff 사용, 실제 host 검증 및 마지막 half 완료 증거 미확정; 미완료 tail은 fault(무음/가짜 완료 없음). 비동기/late/no-outputReady 실제 시험 및 정상 지원은 이 C03 범위 밖, A03 잔여.
- HostTest: CoCreateInstance 기준 host, 별도 ConsumerTest.exe를 non-inherited handles로 launch, 기존 fixture 동기 outputReady/P0 생성식, 2×3s, bufferSwitch/timeInfo. P1 observer는 optional diagnostics; P2 실제 별도 process. P1.csv/pcm, P2 per-cycle csv/pcm/span CSV, ConsumerMeta PID/QPF/read-only negative mapping, P1/P2 raw 전수 memcmp 및 P0 token 비교, stop/dispose/restart. 동기 정상 경로 1차 통합 실측만; 일반 앱/async/late/peer crash/second peer 권한 시험은 이후 검증. 180초 중복 시험 없음.

## 실제 자체검수
Linux x64 container GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror로 기존 AsioSupplyTest.cpp, AsioSharedQueueTest.cpp 재실행 exit 0, 실제 출력:
- PASS 48 synthetic rate/H combinations; 3603680 frames, 28829440 exact bytes, 26012 records; tail, provenance, sequence, backpressure, abort and restart
- PASS separate POSIX consumer, read-only data mapping, 128000 frames, 1024000 exact bytes, 1883 records including tail
- PASS stale nonce, bounded full, accepted prefix byte preservation, abnormal terminal, invalid credit
후보의 3개 코어 헤더는 기존 SHA256 일치. 새 Windows 소스 및 PowerShell은 현 환경의 Windows SDK/MSVC/PowerShell 미보유로 컴파일/실행/구문 검증 미실행. 따라서 Windows IPC·보안·P01은 PASS 아님. 내부 실행기 10개 embedded source 바이트/해시 직접 재검증 일치, SDK 파일 자체는 포함하지 않음.

## C03 Windows 실측 실행
Run_ASIO_A03_C03.ps1 내부 채팅 전달(공개 저장소 미등록), Downloads에 보관 후 관리자 PowerShell 단일 실행. 기존 A02 private-sdk와 R1 원본 및 SDK ZIP 해시 확인, Visual Studio CMake 자동 탐색, 별도 ASIO_A03_C03_* 폴더, x64 Release configure/build, 기존 CLSID/ASIO 등록 충돌 거부, 임시 등록→HostTest/ConsumerTest→해제 확인, 실제 시험 로그·원본 합성 PCM/CSV 및 SHA256 native 7z 압축. 실패도 증거 보존; 압축 실패 시 압축만 재시도. 사용자가 재생기를 시작/재시작할 필요 없음. 이전 A02를 다시 빌드하지 않음. 새 A03 후보 빌드/실측 미실행 상태. 소스, SDK 원본, 바이너리는 비공개 보존, 외부 배포·계약 서명 OPEN.
## 후보 고정 신원
| File | SHA256 |
|---|---|
| CaptureCore.h | f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454 |
| AsioBufferAdapter.h | 0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa |
| DriverIdentity.h | b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897 |
| AsioSupply.h | 82a64ae8f4d2e361154c08105d608dc90d23c43ce2ed7fa585762eea932e237f |
| AsioSharedQueue.h | 6eb709cf21c7f38387a6968abff4453c70451aa51b4a1780e69a854ba85a5235 |
| WinTransport.h | e17843053796f69deb4741eaff3d85684fe67e1c9dd38e60e1f31c20550fb7c7 |
| NativeDriver.cpp | 87bf363298c7dfa82c5179245926f08c2d4b5d4fb94495ee619cb2d48194850b |
| HostTest.cpp | e4f5f437385c1137799c23b7a7d48ee52731ac7504e54c863923b8750b97946e |
| ConsumerTest.cpp | 8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4 |
| CMakeLists.txt | 161c27a0b500ae05b87a7979d54ea094a21cf8b1dd132f4b1e17865305b4e1d5 |
| Run_ASIO_A03_C03.ps1 | 03374740360c056109c4abda0fbf5398f3dc4a8defc78ff3352f1ad237c2ffd5 |
