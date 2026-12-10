# STEP04 — 계속 구현 결과
[English](CONTINUE_RESULT.md) | 한국어

2026-12-10 KST. [독립 HOLD](REVIEW_KO.md) · [계속 구현지시서](CONTINUE_KO.md) · [증거](CONTINUE_EVIDENCE_KO.md) · [통합 실행 준비](FIELD_RUN_KO.md) · [재검증 요청](RECHECK_REQUEST_KO.md).

- 저장소: jjh212/SoundDevice, 브랜치: codex/e02-product-development.
- 인수/독립 검증 HEAD: `da64a51050a5aaa0e66dd6d15d4dd28828ad6b36`.
- 전임 제품: `8be6e8fa9f1d207958ee165fccac5e8acff19c70`.
- 수정 고정 제품: [`05867ec1651afa35396be3f29621fb06ccf02fd5`](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5).
- 실행 준비 스크립트 고정 커밋: [`784b4f8541a449aeff8dd31f02d643cd18468e1d`](https://github.com/jjh212/SoundDevice/commit/784b4f8541a449aeff8dd31f02d643cd18468e1d).
- 목적함수: P1에서 취득한 PCM을 P2 독립 소비 프로그램까지 무손실·최저지연으로 전달하는 기능 완결.

**소스 조치 후보 등록 및 실제 빌드/실행 준비 완료. 종합 HOLD 유지.**

| 지정 항목 | 조치 및 상태 |
|---|---|
| D-STEP04-02 | 실제 D0→비D0 전이에서 OPEN/ARMED/RUNNING 모두 FAULT 종료. 기존 첫 종료 사유 우선, 전원 정책 보존. 소스 조치 후보; 독립/실제 검증 전 OPEN |
| D-STEP04-03 | drain 예약 시점부터 purge/start 완료까지 terminal 공개 차단. 등록·driver-owned 완료 반환·queue count 독립 조건 유지. STOP 완료까지 event/epoch 재사용 차단. 소스 조치 후보; 실제 경쟁 미검증 HOLD |
| D-STEP04-01 | 고정 제품의 일반/합성 Release x64 빌드, 독립 수신기 및 기존 시험기 빌드, 정확한 대상 신원, 승인된 기존 서명/복구 절차, 단일 실행 및 원자료 수집 준비. Windows 실행 미수행 HOLD |

## 최소 변경
- Common/PcmDelivery.cpp: `PcmDevicePower`의 기존 D0 여부를 읽고 실제 손실 시 `Terminate` 호출. `Terminate`의 기존 상태 가드는 OPEN 포함, DRAINING/terminal 불변. 초기 offline/중복 exit는 새 손실이 아니다. D0 복귀 시 종료 epoch의 상태를 되돌리지 않는다.
- `drainPending`을 기존 `drainInProgress` 대신 사용. gLock 아래 enqueue 전에 세우고 PASSIVE worker에서 `WdfIoQueuePurgeSynchronously` 및 `WdfIoQueueStart` 후에만 해제. FinishIfDrained는 drainPending, registration, driver-owned inFlight, queue count가 모두 정리되어야 terminal 공개. RT 경로에는 대기 추가 없음.
- `stopWaiters`는 STOP 대기 시작부터 요청 완료 반환 후까지 유지한다. FileCreate는 drainPending, registration, inFlight, stopWaiters가 없을 때만 새 세션을 연다. 이전 STOP의 notification event를 새 epoch가 먼저 reset하지 못하게 한다. 작업자 말미에는 잠금 해제 이외의 이전 epoch 큐 조작이 없다. 실제 WDF 경쟁은 별도 확인 대상.
- tools/PcmStep04Test.cpp: 기존 E03 연결 필터/어댑터 신원 확인 방식을 재사용. 친숙명뿐 아니라 실제 IDeviceTopology 연결을 따라 PKEY_Device_InstanceId와 지정 어댑터 ID가 일치해야 실행한다. 증거 EndpointIdentity.txt 추가. 기존 정상 72-frame 시험 자극, 비교 함수 및 완료 gate 유지.
- 제품 소스 비교: 수정 2개, 추가/삭제 0, 동일 357개 전체 파일, 비제품 변경 0. 공개 계약 blob 및 기존 취득/형식/수신기 소스 보존.
- 기존 연구 기록·실험·검증자 보고서 수정 없음. D-STEP02-01/02/03, STEP01 기존 OPEN 유지.

## 제한
Windows WDK/MSVC/PowerShell 실행환경 부재로 실제 컴파일 및 스크립트 실행을 하지 못했다. 7개 정적 조건 및 Git 트리 확인은 실제 커널 동작, STOP 경쟁, D0 손실, P1/P2 실측, 100% 일치 또는 최저지연 PASS가 아니다. 필드 절차는 정확한 R20 기존 설치 상태가 확인되는 경우만 지원하며, 그렇지 않으면 교체하지 않고 중단한다. 이전 패키지 복구는 정상 OS에서 시도·해시 확인하는 절차이며 시스템 장애·재부팅 필요시 자동 복구 보장 없음.

독립 검증자에게 [재검증 요청](RECHECK_REQUEST_KO.md) 및 [단일 실행 절차](FIELD_RUN_KO.md)를 제공한다. STEP05 진행 요청 아님.
