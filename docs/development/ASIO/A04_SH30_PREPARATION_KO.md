# ASIO A04 — S=H 직접 공급 구현 및 30초 현장시험 준비
[English](A04_SH30_PREPARATION.md)

2026-12-15 KST · 구현자 · [최신 지시](A04_SH_DIRECT_SUPPLY_DIRECTIVE_KO.md) · 기준 7baa27c6500d6f49d5a0b44e5d75a6b6429aa15e. 기존 S64, S68 성공 제품/증거, WASAPI SYS/ABI v1/68f/1ms 및 C03 스케줄러·회복 변경 없음.

## 구현
실제 비공개 S64 소스에서 DirectSupply로 교체. 완료된 Block 1개를 즉시 emit 1회, 동일 H frames/seq/generation/epoch/proof/QPC, 단일 span offset0 flags0; PCM 분할·병합·잔여 flush·추가 누적 대기 제거. 32..4096f 전 범위 capacity. CaptureCore의 비례 매핑 함수는 representativeFrames로 이름 변경하여 대표 시험값 전용. NativeDriver.cpp는 Reblock→DirectSupply 한 줄만 변경. 기존 ownership, worker, terminal/drain, fault, timer, scheduler 유지. Record schema v2, queue magic v2, control protocol v3 (기존 pipe name 및 SID/session/PID/권한/동기화 유지); 이전 hello/grant 및 schema/magic/layout 불일치 거부, Consumer reader validity 확인 후 ACK. 기존 ASIO v1 소비자는 호환되지 않으므로 독립 소비자 동시 갱신. 4096f stereo PCM32LE 32768B + 96B metadata = Record32864B, DataPage2103680B/64 slots; DWORD mapping capacity static assertion, mapped page 직접 초기화로 큰 임시 stack object 제거. 생산자/소비자 검증 후 metadata+유효 PCM만 copy, unused capacity를 매회 복사하지 않음. 공개 SDK 비의존 헤더와 테스트 동기화; private Native/SDK/runner 미공개. 공개 AsioSupply/AsioSharedQueue 및 두 수정 테스트 git blob이 자체검수 입력과 동일 확인. CaptureCore 공개/비공개 차이는 보존.

## 자체검수
실제 후보 비공개 SDK 비의존 헤더로 GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 -O1 -g 동일 경고/ASan/UBSan 각각 build/run exit0. 8rate×10 H(32/59/64/127/128/256/544/545/1024/4096), 5555000f /8080개 단일 record exact, full/backpressure 유효 prefix, invalid schema/layout/shape/범위, stale nonce, sequence, abort 및 재시작. 별도 POSIX 독립 read-only data mapping process 6 H(32/64/128/256/1024/4096), 합5600000f exact, 6000records, 정상 terminal. POSIX test의 queue-full 대기는 합성 시험 fixture에만 존재, 제품에는 추가 안 함. C03 R3ScheduleTest GCC 기존 40 synthetic schedules PASS. Windows SDK 빌드/실측/실제 이전 버전 IPC 거부/수명주기 및 권한 회귀는 미확인. 공개 CaptureCoreTest는 함수명 정합 변경, 이번 별도 실행 없음.

## 실행
Run_ASIO_A04_SH30.ps1: 기존 S64 14 소스/3바이너리와 SDK 2헤더 identity 확인, 별도 경로 복사, 9개 신규/변경 embedded file SHA256 검증, 새 DLL/측정기와 두 unit target 빌드. 48kHz PCM32LE stereo, H=S64/32/128/256/4096 각각30초; 새 구조의 H64 정상 통과 후 H32, H32 실패 시에도 128/256/4096 진행. 4096은 advertised 상한 및 544 초과 단일 record 현장 검증. 64 실패 시 32 미실행 명시, 이후 호환 후보 결과 보존. 제품의 기존 C03 알고리즘 변경 없음. 30초 기준 실제 P01~06/시간축, 기존 180초 결과는 기록 재사용 및 빈도 정규화. 기존 임시 COM 등록/정리, raw/Review native 7z -v400m, 해시/실패 보존. 외부 부하 강제 없음. Windows PowerShell parser/실행 미확인. 실제 성능 및 P01 판정은 제출 후 확인. 추가 rate/포맷/정지·재개/오류·복구/이전 IPC 버전 거부·실사용 부하는 변경 영향 범위에서 후속 검증; 기존 H!=S/tail 강제 시험 폐기. A04 완료 승인 아님. C06 원본 확보 상태.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_SH30.ps1 |59f7300268f4dadca3e0334aad80aa85f44fe1644d972dee58d07949828f1edf|
| AsioSharedQueue.h |8678a0d86b208998094c38c98d9ae07136151c7e2efac4fc7947efdc997cf45d|
| AsioSupply.h |ae0eb7fd9367585a836354672e6f991acb160d3c9da5911d84c5e430d9cf3a71|
| CMakeLists.txt |5b64bdd3a791b1401d4e70c41460b610b9574c4bba3ca006d84452ae219fc01c|
| CaptureCore.h (private) |018c3e6470d12c2829840d47c9bdbc994f582f608d5faa828367421674619fa0|
| DirectSupplyTest.cpp |e5590080ee3a894ffc5d7fc282ff72b0f6960e80c6afbe080c25e5d8c1b618fc|
| DirectQueueProcessTest.cpp |d84d258e74c70ee18d3d21a2515fd2777747466bd1668877dad586d927eeaa77|
| NativeDriver.cpp |04ed1e9384522bcd5d8235f1bcd29d5f386c606c9308b723409f4e24277f29c4|
| WinTransport.h |5d8b5881ac3d94e3cc21f03c33769267eb7f5de683af3554af7f1110afd36eb6|
| MeasureConsumer.cpp |b98592d812e0bab16ca1cd380ca4ad482702b7553d712262d5ae5fa7e22c648b|
| MeasureHost.cpp |b4578774c3165fd107f8f929fca0080a2c32a1f9eb53acfa9a54268207f94765|
| C03 R3Schedule.h (unchanged) |a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b|
| Frozen S64 DLL (preserved field identity) |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
