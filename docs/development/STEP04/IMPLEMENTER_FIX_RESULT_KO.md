# STEP04 신규 구현자 — 취득부 보존 및 제출 회귀 최소 수정
[English](IMPLEMENTER_FIX_RESULT.md) | 한국어

2026-12-10 KST. 저장소 jjh212/SoundDevice; 브랜치 codex/e02-product-development; 인수 HEAD 3cff4e03628d775efcc1f03d72c5161deba7be21. 기준 정상 STEP02 제품 5cc243f9772d5d39210c4c414c0f359550d76cf8; 실패 시험 제품 021614ae722d5e23dad35bc5f86e7248296d4587. 본 소스 변경은 실제 실행/독립 승인 이전의 후보이다.

## 목적 및 원인 근거
정상 E02 `CRenderStreamEngine::SetRenderPacket`은 현재 렌더 packet 번호를 취득하여 `Packet <= currentPacket`은 늦음, `Packet > currentPacket + 1`은 초과, `Packet == currentPacket + 1`은 허용했다. 실제 취득부는 `ProcessPacket`에서 현재 번호의 ring slot과 첫 패킷 offset을 사용했다. STEP04에서 `SetRenderPacket`을 `PcmSubmit` 호출로 치환한 뒤 `PcmSubmit`은 `nextPacket` 대비 delta 계산 후 `s->running && delta == 0`을 무조건 오류 처리했다. `PcmPublish`가 packet N을 처리하면 `nextPacket=N+1`이 되므로 이후 정상 N+1 제출은 RUN 중 delta=0으로 거부될 수 있다. 정상 취득 경계와 새 전달 상태의 부적합이 소스상 직접 확인되었다.

현장 05: 제출 144 frames, P1/P2 0/0, ReasonSubmissionInvalid, fault_acx_packet 1. 제출 콜백의 개별 순서/정확히 어느 술어가 최초 실패했는지는 기존 원자료로 입증되지 않았다. 본 수정은 해당 증상과 일치하는 확인된 계약 충돌을 제거하는 것이며 현장 원인 및 복구 성공의 실증이 아니다.

## 소스 수정
1. `Common/StreamEngine.cpp`의 `CRenderStreamEngine::SetRenderPacket`에 기존 E02 `currentPacket` 늦음/초과 판정을 먼저 복원. 허용된 packet의 STEP03 계약 메타데이터는 기존 `PcmSubmit`을 거쳐 검증한다. `ProcessPacket`, ACX timer, packet completion, offset, 기존 ring allocation은 변경하지 않는다.
2. `Common/PcmDelivery.cpp`: `s->running && delta == 0` 금지를 제거. `nextPacket` 대비 범위, 기존 slot.valid 중복 거부, flags, EOS, 포맷/길이, buffer/offset/보호/권한, credit, request ownership 및 오류 처리는 보존한다. 이 검증은 정상 ACX packet 입장 검사의 대체가 아니다.
3. 공개 ABI와 FIXED DSDPCM/Sound/Device 명칭, INF/RC/SYS 버전 리소스, 소비자 및 기존 시험기는 변경하지 않는다.

## 자체 정적 검수와 한계
기존 E02 admission 규칙 및 신규 slot gate 대조; 변경 지점 외 취득·소비 알고리즘 불변; ABI/명칭·시험 프로그램 불변. RUN 상태 연속 packet에서 `nextPacket=N+1`인 정상 제출의 delta=0이 더 이상 자동 거부되지 않는 것을 코드상 확인. 초기 preroll, late, 중복, overflow, EOS·보호·요청 제어 검사 제거 없음. **Windows WDK/MSVC 빌드 및 드라이버 실행·P1/P2 전수 비교는 실행하지 않았다.** 따라서 컴파일 PASS, P1/P2 100%, 지연 PASS 및 STEP04 완료 주장 금지.

## 독립 검증 요청
변경된 2개 Common 소스만 기존 STEP04 synthetic Release x64 캐시에서 증분 빌드할 것. 기존 manifest/파일 해시 일치하면 사용자 모드 PcmReceiver.exe 및 PcmStep04Test.exe를 재사용하고 사용자 모드 재빌드 금지. 기존 72-frame 48 kHz PCM16 stereo 단일 격리 시험을 검증자 승인 후 재개. 현장 PASS는 P1/P2 비영(0 아님) 전체 시퀀스 정확 일치, 변형·누락·중복·역순 0, 합성 원본 gate 및 정상 종료 조건 모두 충족해야 한다. 기존 최초 실패 및 복구 원자료 보존. STEP04 HOLD, STEP05 불승인 유지.
