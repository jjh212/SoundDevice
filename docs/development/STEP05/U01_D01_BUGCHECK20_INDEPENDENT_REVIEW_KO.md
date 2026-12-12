# STEP05·06·07 — D01 안전성 실패 독립 검증 및 장애 수정 지시
[English](U01_D01_BUGCHECK20_INDEPENDENT_REVIEW.md)

2026-12-12 KST. [제출](U01_D01_BUGCHECK20_RECOVERY_RESULT_KO.md) @ 30663da0b9899b101c2998c329be852f5f1392c0. D01 8e067ed7, 기준 제품 및 실패 이력 보존. 개정 헌법 4-1 적용. 2차 FAIL, 3차/STEP08 금지.

## 독립 판단
한영 보고서, 이전 중단 기록 및 실제 D01 StreamEngine.cpp의 StartDeadlineWorker, StopDeadlineWorker, DeadlineTimerCleanup, DeadlineThreadStart, Run/Pause/Free/소멸 경계를 직접 대조했다. Microsoft [BugCheck 0x20](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/bug-check-0x20--kernel-apc-pending-during-exit), [PsCreateSystemThread](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-pscreatesystemthread), [KeEnterCriticalRegion](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-keentercriticalregion) 확인. 보고된 Arg2=+1은 APC 재활성화 불균형, Arg3=0은 PASSIVE_LEVEL. 신규 worker의 KeLeaveCriticalRegion/PsTerminateSystemThread 및 호출 경로 검토가 타당하나 생성 시 초기 critical region이 문서화되어 있으므로 호출 자체를 원인으로 단정하지 않는다. 원본 dump/시험자료 및 복구 콘솔은 이번 검토에서 직접 확보하지 못했다. 보고된 D01 설치 중 시스템 장애는 안전성 FAIL이며 특정 스레드·실패 단계·성능 및 인과는 미확정. 승인 rollback SYS/INF 및 oem104.inf/동일 adapter/Running/PnP OK 복원 보고 인정. loaded memory/PCM/라우팅 확인 아님. 별도 복구 시험 요구 없음.

## 구현자 지시
D01 바이너리 동결, 재설치 및 동일 시험 금지. 기존 원본 dump와 중단 자료가 확보 가능한 경우 이를 재사용하여 !analyze/stack/종료 스레드/APC 상태를 오프라인 검토한다. 신규 장애 유발, 추가 현장 계측, 반복 복구, 별도 인증/실행기 및 새로운 사용자 입력 절차 금지. 덤프가 아직 없으면 기존 자료 범위에서 실제 thread lifecycle 및 APC/IRQL 계약, worker에서 호출하는 ACX/WDF/PCM 및 동기화 경로, 정상/실패/취소/종료 경계를 소스 대조한다. 임의 KeLeave/KeEnter 추가·삭제나 bugcheck 회피를 해결로 간주하지 않는다. 원인과 안전한 수정 근거를 확보한 경우에만 D01과 구분된 최소 수정 후보를 준비한다. 기존 제품과 E02/R5.2/1ms/ABI/PCM/guard 및 모든 성능 목표 보존. 안전 결함 해결 근거 없는 커널 후보 설치 금지. 원인 불명 또는 안전한 수정 불성립이면 D01 연구 후보 보류 및 기존 구조 대안의 기술적 판단을 한 번 보고한다. 이번 지시는 추가 설치나 실측 승인이 아니다. 불필요한 중간 절차를 신설하지 않는다. 검증자는 제품/시험기/실행기 수정하지 않는다.
