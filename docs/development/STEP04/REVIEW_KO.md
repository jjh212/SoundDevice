# STEP 04 — 독립 소스 검증 및 계속 구현 판정
[English](REVIEW.md) | 한국어

2026-12-10 KST. 인수 be596949562260d6947472737d87f31089c17123, 검증 제품 8be6e8fa9f1d207958ee165fccac5e8acff19c70, 구현자 보고 3c2b58c02580d9cb01fa2057fcab8a4c44c30018. [계약](../STEP03/CONTRACT_KO.md) · [착수 승인](../STEP03/REVIEW_KO.md) · [결과](RESULT_KO.md) · [증거](EVIDENCE_KO.md).

**종합 HOLD. STEP04 미완결, STEP05 진행 불승인.** 공개 ABI 정적 규격 PASS, 실제 제품 전달 코드 존재 확인. 소스 결함 1건, 종료 경쟁 추가 확인 1건. Windows 빌드·실제 전달 및 제어 미검증. 신규 실측 FAIL/PASS 없음.

## 직접 확인
- 비절단 Git 트리 양방향 path/blob/mode 비교: 제품 9개 수정, 6개 추가, 0개 삭제, 전체 334개 동일(제품 29개), 제품 밖 변경 0. 후속 보고 커밋은 문서만 변경. 동결 연구 원본 보존.
- PcmContract.h 실제 blob 4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5의 고정 폭 필드 배치를 독립 계산: 크기 16/48/96/104 (4/4), 필드 오프셋 50/50, CTL_CODE 5/5 = 59/59. 자체 Linux 컴파일은 구현자 증거이며 독립 Windows 빌드 아님.
- Common/StreamEngine.cpp 697–856, RenderCircuit.cpp 741–815, PcmDelivery.cpp 554–687 직접 확인: 실제 ACX 협상 포맷, 슬롯/제출/EOS 길이/32비트 wrap 및 ProcessPacket→PcmPublish, MDL 검증, 원본 payload 복사와 완료 경로 존재. 실제 패킷 제출 순서/partial·zero EOS/경쟁은 미실증.
- PcmDelivery.cpp 212–260,333–399,591–687: CDO, 5 IOCTL, 기본 SYSTEM/Administrators ACL, 소유 핸들/PID/session, 사전 MDL 매핑, bounded queue, 16KiB/8 credits/131840B 및 최소 ARM 2, 권한 검사 후 user-buffer 쓰기, 잠금 밖 완료. 정상 경로에는 소비자 대기/PCM 할당 없음. 실제 IRQL, 권한/보호 경쟁, 수명, 자원 및 최저지연은 미검증. WDF DDI 문서 직접 확인: https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuepurgesynchronously ; https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/canceling-i-o-requests .
- Device.cpp 191–193,251–252,318–352 및 AudioCodec.inf 85–87: 렌더만 등록, Capture 노출 제거 후보 확인. Driver.cpp 29–31,46–47,138–139, StreamEngine.cpp 788–792,852–856: 기본 제품의 PCM 파일 저장 및 ETW 공급 경로 제외, 합성 시험 전용 trace 분리. 실제 설치 상태는 STEP09/10 확인.
- consumer/PcmClient.h 65–144,146–266 및 PcmReceiver.cpp 19–47: 실제 DeviceIoControl/IOCP, 완료 관측 QPC, 시퀀스 순서 소비, 종료 drain. tools/PcmStep04Test.cpp 188–289,308–425: 실제 P1 ETL 및 P2 원본 비교 gate, 정상 72 frames 합성 시험. 아직 실행되지 않았으며 EOS/전원/취소 증거를 대체하지 않음.

## 결함 및 보류
- D-STEP04-01 기존 HOLD 유지: 실제 Windows WDK/MSVC 빌드와 드라이버/독립 수신기 실행, P1/P2 전수 비교 및 정상 스트림 제어 없음.
- D-STEP04-02 소스 계약 불일치 OPEN: PcmDelivery.cpp 74–79,448–455. PcmDevicePower(FALSE)는 Active(ARMED/RUNNING)일 때만 FAULT 처리. OPEN에서 RECEIVE를 미리 등록한 세션은 D0 손실에도 살아남고 D0 복귀 후 같은 epoch ARM 가능. 승인 계약 §6의 전원 손실 FAULT 및 종료/자원 정리와 불일치. OPEN 포함 실제 전원 손실 시 세션 종료와 요청 정리를 보장하도록 최소 수정. 신규 현장 장애 관측은 아님.
- D-STEP04-03 확인 HOLD: PcmDelivery.cpp 85–120,136–153. Terminate가 drain 작업을 예약한 직후 FinishIfDrained 호출; queue count가 0이면 drain worker 실행 전 terminal 공개 가능. framework의 취소 완료와 drain 예약/실행 사이에서 terminal 공개, 새 epoch 및 STOP 반환이 모든 요청 정리 이후라는 보장이 충분한지 확인하고 필요한 최소 수정. 실제 경쟁 실패 미관측.
- D-STEP02-01/02/03 소스 조치 후보 확인, 최종 해소 OPEN. 기존 STEP01 보존 OPEN 유지.

## 결정
[계속 구현지시서](CONTINUE_KO.md)에 따라 계약 불일치 수정, 종료 경쟁 확인, 승인된 실제 시험 준비 및 실행 증거 확보. 별도 후보 연구 및 장기/전수 후속 STEP 시험 선행 금지. 독립 검증자는 제품 소스 변경, Windows 빌드, 실제 실행, 설치를 하지 않았다.
