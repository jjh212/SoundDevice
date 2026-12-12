# STEP05·06·07 — 기존 한정 원인 계측 자료 자동 회수
[English](U01_R2_R64_EXISTING_EVIDENCE_COLLECTION.md)

2026-12-12 KST. 설계자 계속 진행 지시. [재진입 차단 기록](U01_R2_R64_BOUNDED_CAUSAL_REENTRY_HOLD_KO.md) @ 161270e01e06fc754ab25fd0a91e458e406ff4c7. 신규 시험 대신 일회용 marker에서 실제 최초 계측 결과 위치를 자동 식별한다. [회수 스크립트](Collect_R64_BoundedExisting.ps1)는 기존 최종 ZIP에 상태/manifest 항목이 있으면 그대로 전달하고, 없다면 기존 결과 폴더를 별도 복사하고 저장된 ETL 및 기존 컴파일된 변환기의 고정 hash/PID를 이용해 누락된 원시 이벤트를 오프라인 추출한다. 기존 export가 있으면 재추출하지 않는다. TraceStats 및 원본 ETL hash를 보존한다. 원래 ETL과 모든 실행 이력, 복구 상태, marker는 변경하지 않는다. 원본 프로세스 실행 중이면 복사를 중단하여 자료 변동 방지. 새 드라이버 설치/복구 실행/서명/빌드/WPR 시작/재생/부하 입력 없음. 필요 시 300MiB 자동 분할. 실제 원자료 및 기능 복구 결과는 아직 미수령이며 회수 후 검증한다. 스크립트 Windows 실행 미검증, 기존 2차 FAIL 및 3차/STEP08 금지.
