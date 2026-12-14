# ASIO A03 — C05 완료 소유권·종료 계약 최소 수정 후보 및 현장 준비
[English](A03_C05_FIELD_PREPARATION.md)

2026-12-14 KST · 구현자 · [C05 지시](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE_KO.md), 기준 5e292a86351cb34fe72ba05fef873ae6e42de473. A03 HOLD 유지, C05 Windows 실측 전. C03 원본 10개 소스 SHA256 직접 일치 확인, 별도 C05 후보. 기존 A02/C03 원본, 산출물 및 WASAPI product/e02/SYS/ABI v1 불변. S68 rate mapping, CaptureCore, Reblock, shared record/queue schema v1 그대로.

## 1. 정정
보존된 OwnershipCounterexample.cpp 1289 bytes에 sha256sum 직접 실행: eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8. 이전 KO의 eb48c33a6c342a424788e3c05b2cdd719b4df7f093a986e7b80fa8는 오기. EN은 정확. 원 제출 고정 커밋 보존, 현 브랜치 양 언어 정정 이력 추가.

## 2. 최소 수정
AsioBufferAdapter: B prefill은 SDK start 이전 호스트 계약에 의존(실제 미통지 위반 검출 불가). 각 callback에 epoch/generation/half ticket 발행. 같은 callback lane의 유효 명시적 outputReady만 capture, 중복/잘못된 lane 거부, pending 상태에서 예정 next switch 및 미확정 stop은 fault, PCM 게시 없음. terminalOwnershipConfirmed 인자도 실제 증거 없이 capture하지 않음. deadline 인도는 표준 준수 host의 시간 제한 계약이며 실제 쓰기 완료와 동치 아님. C05 strict explicit-only 후보에서는 no-ready/async/late 정상 지원하지 않음. host API에 generation 인자 없음, 동일 lane에서 host가 다른 세대 완료를 거짓 통지하거나 미완료 상태로 ready를 부르는 경우 직접 검출 불가능. 일반 앱 호환성과 SDK optional outputReady 정상 지원 범위 OPEN; host 변경 요구 없음. 성공 동기 경로 보존. H 출력 latency getter는 B prefill 시작/다음 H logical slice 모델(추가 prior-half copy 없음), 물리 출력/P1/P2 지연 아님. 실제 일반 호스트 latency/동기화 적합성 미검증. fault 후 inactive ready는 거부, 정상 정지 전후 probe는 능력 질의일 뿐 PCM 승인 아님.
WinTransport: grant/ACK 실패에 따른 remote handle 삽입/회수 위험을 제거하기 위해 제어 protocol v2로 변경(데이터 schema v1 유지). 기존 local pipe, SID/session/PID 확인, remote reject 및 단일 peer 보존. anonymous duplicate handle 대신 BCrypt 64-bit nonce의 Local session object names, 기존 객체 충돌 시 실패. DACL user data SECTION_MAP_READ, credit SECTION_MAP_READ|WRITE, event SYNCHRONIZE, SYSTEM full. 각 peer가 자기 handle만 열고 RAII 정리; remote handle 강제 close/PROCESS_DUP_HANDLE 제거. Consumer open 실패 시 자체 모든 매핑/핸들 정리. 이름을 아는 악성 동일 사용자 또는 소유자 DACL 변경 방어 전체 보증 아님. 실패 후 협조적 peer가 자기 handle을 닫아야 객체가 소멸; 악성 peer 자체 열린 handle 강제 회수 없음. 다른 계정/remote 검증 OPEN. pipe 단절은 process death가 아님.
종료: 실제 Core pop의 accepted P1 frame 수를 별도 집계, rb.records는 게시 record 수, read credit는 별도. 정상 reblock/tail flush 뒤 전체 credit drain 및 peer 생존 확인 후에만 terminal normal commit. drain timeout/peer exit → fault terminal. 최종 terminal publish 이후 event 알림 실패는 이미 확정한 정상 결과를 뒤집지 않음(consumer shared-state poll). read credit는 P2 메모리 copy/validator 승인이지 파일 flush 보증 아님. commit 이후 peer exit는 이전 정상 소비를 소급 취소하지 않으며 consumer가 실제 terminal을 관측했는지는 시험 증거에서 별도 확인.

## 3. 실행한 자체검수
실제 SDK 2.3.5 헤더 + 수정 Adapter + 동결 Core, Linux GCC -std=c++20 -O2 -Wall -Wextra -Wpedantic -Werror, Clang -std=c++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined, 양 빌드/실행 exit0, 동일 출력:
PASS partial-write counterexample: no unconfirmed generation published
PASS explicit completion exact; duplicate rejected
PASS terminal cannot manufacture completion
PASS recovery and stale epoch rejected by core
기존 a03-recheck-supply/queue 실행파일 재실행 exit0: 48조합 3603680f exact; 독립 POSIX 128000f exact; stale nonce/full/prefix/abnormal terminal/invalid credit PASS. 실제 Windows toolchain/PowerShell 없음으로 수정 Windows 소스 컴파일, IPC ACL/복구 및 실제 DLL 회귀 미실행. 13개 embedded 파일 내용/해시 일치 확인. 합성 시험 결과는 일반 host 호환 PASS 아님.

## 4. 현장 시험
Run_ASIO_A03_C05.ps1 내부 채팅 전달. 기존 C03 소스10/바이너리3 실제 hash, A02 및 SDK 확인 후 별도 후보 x64 Release 빌드. OwnershipTest, TransportTest(별도 프로세스: hello 후 disconnect, bad ACK, ACK timeout 및 alive peer handle count/객체 소멸, drain timeout, peer exit, normal recovery), HostTest 250ms×2 H128/S68 정상 P0/P1/P2 actual exact, BoundaryTest(부분 쓰기, 중복 ready, off-lane ready, 정상 복구) 실행. disconnect의 실제 실패 stage 기록; 반드시 grant write 자체가 실패했다고 선판정하지 않음. 실제 다른 계정/remote 미시험. latency getter logical H 확인, no 180s/타이머 강제 변경. 실패 포함 7z 증거 및 해시; 임시 등록 복구. 기존 성공 산출물 불변. A03 독립 승인 요청 전 실제 C05 결과 필요.
## 후보 신원
| File | SHA256 |
|---|---|
| AsioBufferAdapter.h | 385e6172948621098b5453e35f115bfbd1ad2f610b22a1bccbe4f432098cae7c |
| AsioSharedQueue.h (unchanged) | 6eb709cf21c7f38387a6968abff4453c70451aa51b4a1780e69a854ba85a5235 |
| AsioSupply.h (unchanged) | 82a64ae8f4d2e361154c08105d608dc90d23c43ce2ed7fa585762eea932e237f |
| BoundaryTest.cpp | 495bf45444583b25e758e0ff1c0d80108ee3f7a5e6f332e4cc602324e4bb34f1 |
| CMakeLists.txt | 2a293cee2a16dec7076d595095dafdf368368a63c54a831f10644e8878f4c16f |
| CaptureCore.h (unchanged) | f7413a59e06aa9a3b65d7443d7ccc6061f19348920787387789a98a05765a454 |
| ConsumerTest.cpp (unchanged) | 8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4 |
| DriverIdentity.h (unchanged) | b4b22af52b056938a851a003df3e6d8014a52c8d2bb1e18750ffedaedbe75897 |
| HostTest.cpp | c54477d142967826bbc255f2b33da89deff142d4dc39c9d899ba8940737a9e61 |
| NativeDriver.cpp | d9444ab7061be66f9d9118d16dae6914f2d3681aba29f014ed5d7a64e0b5152e |
| OwnershipTest.cpp | 1bef3e33a6e81b22a31b41258e142a4edede4cdc2f2c36a888b7658e01a14d32 |
| TransportTest.cpp | 3bebd528840fc2604e31c39d986fee949a23f3a109897a708010855fa8d3a657 |
| WinTransport.h | 493b318b0619dc2d3d5d709c03c3e826a2a82562938d5581f7f209d2c12d3f3a |
| Run_ASIO_A03_C05.ps1 | c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd |
