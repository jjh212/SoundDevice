# STEP04 — 계속 구현 자체 확인 및 증거
[English](CONTINUE_EVIDENCE.md) | 한국어

2026-12-10 KST. [수정 제품](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5) · [통합 절차](FIELD_RUN_KO.md).

## 실제 수행
- 인수 tree `ec78aa321f7978233c4c0a3914108feacc9e894a`와 수정 제품 tree `ec0aa37f552c952551f935fac18a916cb2b062ac`를 비절단 Git tree의 양방향 path/blob/mode로 비교: 2개 수정, 나머지 357개 동일, 추가/삭제 0, 제품 외 변경 0.
- 변경 blob: PcmDelivery.cpp `deb5a17c12dfed6f04ae06827aca206780ef218a`, PcmStep04Test.cpp `e1f38e410834d15215eea62156211ac61db290e6`.
- 공개 ABI PcmContract.h blob `4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5` 동일. 기존 독립 정적 59/59 확인을 활용하고 재시험으로 과장하지 않음.
- 실제 등록 blob을 대상으로 수행한 문자열/구간 대조 7/7: (1) 실제 D0 전이 조건, (2) terminal gate의 drainPending/registration/inFlight/queue 조건, (3) enqueue 전 latch, (4) purge→start→latch 해제 순서, (5) 새 epoch의 STOP 대기자 차단, (6) 이전 compare 함수와 바이트 문자열 동일, (7) 연결 어댑터 ID 일치 조건. 이는 정적 코드 존재·순서 확인이며 실제 실행 결과가 아니다.

## 종료 경로 확인 근거
Microsoft Learn 문서 직접 확인(2026-12-10):
- [WdfIoQueuePurgeSynchronously](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuepurgesynchronously): PASSIVE에서 미처리 및 driver-owned 요청 완료/취소 이후 반환한다. 큐 카운트만으로 이를 대체하지 않는다.
- [WdfIoQueueStart](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuestart): purge 이후 요청 수락/전달 재개. 구 epoch의 수락은 별도 state gate로 차단한다.
- [WdfWorkItemFlush](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfworkitem/nf-wdfworkitem-wdfworkitemflush): 예약/실행 중 work item 완료 대기. 기존 device detach의 passive flush 보존.

검토한 순서: Terminate가 DRAINING 및 drainPending을 잠금 내에서 설정→worker에서 동기 purge/start→latch 해제→registration/inFlight/queue count 0일 때 terminal 공개. 등록 중인 요청은 DRAINING 상태에서 queue 전달하지 않고 완료하며, 완료 반환 전까지 inFlight 유지. STOP event는 waiter가 남은 동안 새 FileCreate에서 reset하지 못한다. 이전 epoch worker의 큐 조작 종료와 실제 callback 경쟁은 실제 Windows에서 독립 확인 필요.

## 실제 미수행
- Windows WDK/MSVC 빌드, PowerShell 구문/실행 확인, 드라이버 패키지·수신기 EXE 생성 및 해시: HOLD.
- 실제 D0 loss/OPEN, 취소·STOP·새 epoch 경쟁: HOLD. 신규 실측 FAIL/PASS 없음.
- 실제 정상 72 frames PCM 전달 및 제어, P1/P2 전수 원자료: HOLD.
- [통합 실행 절차](FIELD_RUN_KO.md)는 소스 준비이며, 기존 R20 성공 실측이나 새 Windows 증거로 계산하지 않는다.
