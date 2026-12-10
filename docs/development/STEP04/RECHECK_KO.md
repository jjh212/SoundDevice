# STEP04 — 지정 결함 독립 재검증 및 빌드 범위 정정
[English](RECHECK.md) | 한국어

2026-12-10 KST. 인수 da64a51050a5aaa0e66dd6d15d4dd28828ad6b36, 수정 제품 05867ec1651afa35396be3f29621fb06ccf02fd5, 실행 준비 784b4f8541a449aeff8dd31f02d643cd18468e1d, 보고 HEAD 9efe439aedff0b6b737addf6cacb9b6d07250711.

**소스 지정 조치 확인, 종합 HOLD. 기존 Field 실행 절차 불승인. STEP05 진행 불승인.**

- 실제 비절단 Git 트리 양방향 비교: PcmDelivery.cpp, PcmStep04Test.cpp 2개 수정, 357개 동일, 추가/삭제 0, 비제품 변경 0. 보고 HEAD 제품 동일. 공개 ABI 및 기존 취득/수신기 보존.
- D-STEP04-02: PcmDelivery.cpp 462–472,109–124. 실제 D0 손실(wasOnline && !online)에서 OPEN 포함 Terminate 호출, DRAINING/terminal 불변. 소스 조치 적합, 실제 전원 전환 검증 OPEN.
- D-STEP04-03: PcmDelivery.cpp 86–155,166–190,317–344. drainPending을 enqueue 전 설정, 동기 purge/start 이후 해제, registration/inFlight/queue 조건과 함께 terminal 공개. stopWaiters로 STOP 완료 반환까지 event 재사용 차단. 소스 조치 적합, 실제 WDF 경쟁 검증 HOLD.
- PcmStep04Test.cpp 160–231,342–358: IDeviceTopology 연결 어댑터 신원 확인 추가. 기존 compare 함수 바이트 동일 확인. 정상 72 frames 시험 gate 보존. Windows 컴파일 및 실제 실행 미확인.
- D-STEP04-01 HOLD: 실제 P1/P2 원자료 및 빌드/실행 없음. 기존 STEP01/02 OPEN 유지.

## 일정 및 비용 정정
[공식 일정표](../../E02_DEVELOPMENT_SCHEDULE_KO.md), [STEP04 지시서](DIRECTIVE_KO.md), [STEP09 지시서](../STEP09/DIRECTIVE_KO.md), [헌법](../../../AGENTS_KO.md) 직접 재확인. STEP04의 실제 읽기/전수 비교를 위해 필요한 시험 빌드는 허용되지만 최종 제품 통합 빌드/패키징은 STEP09 귀속. 기존 검증자 CONTINUE의 일반/합성 이중 빌드 제한 미비를 정정한다.
Run_STEP04_Field.ps1의 BuildDriver Normal 및 Synthetic 별도 전체 빌드, 독립 checkout 두 개는 현 목적에 과다하다. 실행 준비는 보존하되 기존 명령 실행 불승인. [범위 정정 지시](FIELD_SCOPE_KO.md)에 따라 단일 시험 빌드·실행으로 축소한다. 실제 호스트의 기존 설치 신원은 검증하지 못했으며 R20 일치를 가정하지 않는다. 재검증에서 제품 소스, 빌드, 설치, 실제 실행 변경 없음.
