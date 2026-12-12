# STEP05·06·07 — D01 독립 데드라인 공급 스케줄러 실험 후보
[English](U01_D01_DEADLINE_BACKEND_CANDIDATE.md)

2026-12-12 KST. 설계자 명시 승인: "신규 공급 스케줄링 엔진의 실험적 구현을 승인". [독립 방향 결정](U01_R2_INTEGRATED_TIMING_TECHNICAL_INDEPENDENT_REVIEW_KO.md) @ fb2bb4f2e0ea51d685c3187a4f7b645b0694fe92. 기존 브랜치 codex/step05-07-supply-reoptimization 동결. 연구용 codex/step05-07-deadline-d01 분리. 제품 채택 아님. E02 캐시 유지.

## 목적 및 가설
D01: 원래 R5.2 명목 누적 기한·부채·750us 실제 notify 후 보호를 유지하며 고해상도 동기화 EX_TIMER(콜백 없음) 및 취소 가능한 전용 passive worker를 사용한다. 실제 arm에서 QPC 절대 기한을 상대 시간으로 변환한다. 기존 첫 기상 관측/400us cap/EWMA1/8을 유지한다. 기상 후 남은 실제 guard 또는 선택 기한이 40us 이하인 경우 한 번만 국소 대기하여 새 timer/dispatch 왕복 또는 짧은 조기 완료를 줄일 수 있다는 가설이다. guard가 더 길면 원래 cancellable timer re-arm, 기한까지 먼 조기 기상은 R5.2와 동일하게 guard 이후 진행. 선행 예약 clamp, cap/guard 확대, 장시간 spin 없음. 국소 stall 요청 상한40us, 실제 경과는 preemption 등으로 더 길 수 있다. 매 packet 최대 한 번; 52f/48k에서 최대 요청 비율 3.69% 한 코어(실측 아님). 기존 60초 B58 14255 중 <=50us 313건으로 개선 범위 제한; worker 자체 ready-to-run 지연이 추가될 수 있고 cap 보정의 효과는 미검증. 새로운 OS 클럭 또는 OS tail 제거 주장 없음.

## 최소 적용 범위
두 소스 StreamEngine.cpp/h. 검증된 stereo 5표현×8rate의 52f 매핑 및 period>=1ms만 D01 선택. 72/480/4800, legacy48/49 및 기타/캡처 기존 WDF 경로 유지. 유효 선택의 생성 실패는 RUN 실패, 숨은 fallback 없음. 실제 PcmSubmit/PcmPublish, generation, format/ABI/1ms, 기존 E02 및 consumer/IOCP/7 credits/MMCSS NORMAL, tester, lock/copy/credit은 불변. B31 및 비울트라 잔여 미해결.

## 수명주기
RUN 시 EX_TIMER와 전용 스레드 생성, start gate 전 Ready 확인 후 기존 명목 클럭 초기화·첫 arm, state RUN 이후 Start 신호. worker 단일 공급자; WDF timer는 선택된 RUN에서 arm하지 않음. WaitAny stop index0/동기화 timer index1, nonalertable KernelMode. Wake 전후 취소 확인; 진행 중 pass는 stop join 후 정리. Pause/Release/Free 및 render destructor에서 join. 기존 WDF timer child cleanup은 PASSIVE_LEVEL로 parent cleanup 전에 호출되어 비정상 종료에서도 join 앵커. 생성/참조 실패 정리, 기존 capture 경로 유지. WDF/ACX callback 동시성 및 driver unload는 Windows 실제 검증 필요. 고정 계약과 trace branch 의미 유지(국소 대기로 guard를 만족하면 B58 없음). 
실측 전 소스 정적 확인: cap40us/packet, floor 재확인, stop 우선, 정확 PCM 함수 불변, 기존 4모드 2차 gate 적용. 1차 생략. 기존 180초 A4+보완 180초, 별도 원인 계측이나 시험기 신설 없음. 기존 정상 2차 실행기·유효 signer·복구 패키지 재사용. P99/max/phase/ppm/연속성/자원 및 정확성 기존 기준; 실패·회귀 시 D01 미채택. 기존 2차 FAIL, 3차/STEP08 금지. Windows 컴파일 및 실측 미수행, 아직 성능 개선 입증 없음.

## 근거
Microsoft 문서 확인 2026-12-12: [ExAllocateTimer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exallocatetimer), [ExSetTimer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimer), [ExDeleteTimer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exdeletetimer), [PsCreateSystemThread](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-pscreatesystemthread), [KeWaitForMultipleObjects](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-kewaitformultipleobjects), [KeStallExecutionProcessor](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-kestallexecutionprocessor), [WDF cleanup ordering](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfobject/nc-wdfobject-evt_wdf_object_context_cleanup), [ACX notify](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete). [기존 원인 계측](U01_R2_R64_BOUNDED_CAUSAL_RESULT_KO.md), [보정안 선별](U01_R2_INTEGRATED_TIMING_TECHNICAL_DECISION_KO.md). 

## 구현 자체검수 및 기존 빌드 재사용
제품 후보 고정 39275f2e2572d64d6d2a879bf931c2c9732a6407. 기준 44개 파일 중 StreamEngine.cpp/h 두 개 변경, 나머지 42개 동일. 명목 누적 기한 및 B53–56 부채/회수 산식 구간, SetRenderPacket, ProcessPacket, StreamPassCallback 본문 byte-identical. 8rate×5표현×4모드 160개 매핑 계산에서 Ultra 40개만 선택, 120개 기존 경로. 국소 guard/target 경계·취소·이미 사용 여부·모델 경과시간 조합 1,920개 추상 분기 검사(취소960, 공급412, 재예약548; 국소 stall 요청60, 상한40us 및 guard 이전 공급 금지). C++ 실행이나 thread 동시성·Windows 검증은 아님. 새 시험기 없음. 기존 [증분 빌드 실행기](Build_R2_MappedArmCandidate.ps1)의 후보 SHA/두 blob/캐시·출력 이름만 갱신하여 재사용. 새 unsigned SYS/INF와 실제 빌드 신원을 확보한 후 기존 signer와 정상 2차 실행 절차를 재사용한다. 기존 빌드 로그/binlog는 현장 보존, ZIP은 기존 4항목 계약. 기존 제품/실패 후보 브랜치 변경 없음. 현재 Windows 컴파일·서명·설치·시험 미수행.
