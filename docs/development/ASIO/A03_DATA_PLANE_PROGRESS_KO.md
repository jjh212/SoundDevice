# ASIO A03 — 별도 공급 Schema·재분할·공유 메모리 데이터 경로 자체검수
[English](A03_DATA_PLANE_PROGRESS.md)

2026-12-14 KST · 구현자 · A03 진행 중, 단계 완료/독립 승인 요청 아님.
[승인](A02_C04_R1_INDEPENDENT_REVIEW_KO.md), [A03](A03_KO.md), 기준 f37966a646ff95be6cb4e941f0e550fc667b681e, codex/asio-development.
A02 C04-R1 성공 경로 및 기존 WASAPI product/e02, SYS, ABI v1 불변. SDK 2.3.5/연동 코드/바이너리 공개 제한 유지. 본 변경은 SDK 비의존 자체 데이터 경로와 시험기만.

## 구현
product/asio/AsioSupply.h: ASIO 독립 Schema v1(기존 PCM ABI v1과 별개), PCM32LE stereo, epoch/sequence/firstFrame/rate/hostFrames/frequency, host generation/hostOffset/frames/P1 QPC/완료 proof span 유지. H와 S 분리, S=round(rate*68/48000), 원본 바이트 재분할, 정상 종료 shortTail(실제 잔여만), fault 시 정상 terminal 금지, 검증자(Validator)가 순서/범위/시각/잔여/format 검증. 미사용 구조체 배열 공간은 전송 PCM이 아님; frames*8만 원본 payload.
product/asio/AsioSharedQueue.h: 고정 64-slot 공유 메모리 데이터/credit page 분리, x64 같은 ABI 후보, lock-free atomic_ref acquire/release, producer만 데이터 쓰기, consumer 별도 credit, epoch/nonce, 단조 credit, 포화 시 overwrite 금지, terminal 상태 및 accepted prefix 보존. Span 32B/Record 5024B, static assert. OS 제어 경로/ACL 및 악의적 peer 대응은 미구현. Linux read-only data mapping 실제 검증; Windows 메모리 모델, 매핑/핸들/권한/알림/프로세스 종료 검증은 OPEN. 큐 용량 64는 후보(실시간 목표/지연 PASS 아님).
제품 DLL/실시간 콜백/P1 증거 연결 변경 없음. SdA02Attach 제품 의존 제거, SDK 소유권 동기/비동기/late 및 미지원, QPC 실제 frequency와 P2 read QPC, Windows 독립 소비자 및 ACL/peer crash 복구는 잔여 작업. A04 180초 시험 중복 없음.

## EXP-ASIO-A03-C01/C02 자체검수
환경 Linux x86_64 컨테이너, GCC 14.2.0, Clang 17.0.0, C++20. 실제 시험 입력은 합성 PCM, QPC 10MHz 가정/합성 tick. 실제 ASIO 호스트, Windows scheduler, 부하, 장기 시험 아님.
C01: 8 rate × 6 H(32,64,68,72,128,4096) × 101 blocks, 48 조합, 3,603,680f/28,829,440B/26,012 records 전수 일치. 각 rate S mapping, 잔여, generation span, 순서, 시각 변조 거부, 포화, 중단, restart. 지원 실제 협상 주장 아님.
C02: Linux fork 별도 프로세스, shared mmap, child mprotect PROT_READ, 별도 credit page. 48kHz H128 S68, 1000 blocks 128,000f/1,024,000B, 1,883 records(1,882×68 + 24f tail), 정상 terminal 및 실제 child exit 0, 전수 byte 일치. stale nonce/invalid credit/64-slot 포화/기존 prefix 보존 및 abnormal terminal 확인. consumer 부재·credit 미반환 모의이며 실제 강제 peer 종료/복구 시험 아님. fork 상속 mapping은 Windows 별도 EXE/권한 보안 증거 아님.
두 시험 모두 GCC -Werror 및 Clang -Werror ASan/UBSan exit 0. 재현: product/asio에서 각 AsioSupplyTest.cpp/AsioSharedQueueTest.cpp에 대해 g++ -std=c++20 -O2 -Wall -Wextra -Wpedantic -Werror <file> -o <test> 후 실행; clang++ -std=c++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined <file> -o <test-san> 후 실행. CMake 테스트 등록 추가(이 변경의 CMake/MSVC 실행 미검증).
소스 Git blobs: CaptureCore.h 43a5e63d7e2c9619431805c021013725d385f159 (A02 그대로), AsioSupply.h fe8e937324a483e6401b1573f016904870c7307a, AsioSupplyTest.cpp eda081dacac147f935369b888086a9df9af4310c, AsioSharedQueue.h e6083b1dd170d3f3752e1ac4bc3051365987e5f3, AsioSharedQueueTest.cpp cc8a4973185e6d6b7a1440a8f4f7c4c190f9d2b3.
[실행 기록](../../../experiments/ASIO/A03/C01_C02/self-check.txt). A03 실제 P01/P2/Windows/호스트 시험 미실행. 기존 A02 field PASS 범위 유지. 구현자 자체검수 PASS(합성 데이터 경로에 한정).
