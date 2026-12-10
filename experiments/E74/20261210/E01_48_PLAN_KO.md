# E74-E01-48 — 48 frames 대조 실험계획
[English](E01_48_PLAN.md) | 한국어

2026-12-10 KST. 설계자 추가 지시로 E01 48 frames 단독 비교를 승인. 기존 [74 frames FAIL](E01_RESULT_KO.md)과 과거 [R05 48 frames FAIL](../../E01_E02/20261210/REPORT_KO.md)을 보존. 인수 ec04a28da6a0ad3bf47a352f6d4db0f43d4f18ca. 74 frames 후보 비교표의 실패를 대체하지 않는다. E03~E07 설치/구현 보류, E02 변경 없음.

## 목적 및 가설
E01 원본 UpdatePosition의 정수 ms DMA 진행량 계산으로 실제 48/96 frames 취득을 관측했다. 48 frames(1ms)가 실제 DMA 단위와 정합할 때 PCM 정확성이 개선되는지 검증한다. 기존 R05 48 frames 실패를 고려하며 통과를 가정하지 않는다.

## 조건과 수행
[74 frames 계획](E01_PLAN_KO.md) 및 [기존 실행기](scripts/Run_E01_74.ps1) 재사용. 요청/실제 할당 48 frames, 48kHz PCM16 stereo WASAPI exclusive event-driven, P0→P1, 기존 1ms 계약 유지. 동일 E01 패키지와 설치 파일 SHA256 48B3DAF4F25A38D379ABAB3A712B647BAE55243574C186E2C1489A7A1CEBA60C 확인. Balanced 및 동일 유휴 호스트 조건, Optimal 오버레이는 독립 확인되지 않음. 10초×3, 모두 통과 시 60초×1, 최초 비통과 중단. 실제 할당 48 불일치 시 PCM 미송신. 명목 신호 최대 90초; 준비/사용자 모드 빌드/분석 추가 약 1~2분 추정(실측 아님). 기존 정확성 및 임시 클럭 gate, PCM/ETL/CSV/해시 저장, 실패 T01 비교 제외 모두 유지. 신호 생성 알고리즘 동일, 기존 frame-dependent seed 규칙 유지(74와 seed 자체는 다름). 임시 계측 설정은 별도 명시 승인 스위치가 있을 때만 적용하고 E01만 재시작 및 종료 후 복원 확인. 값 부재/1에서 승인 없으면 HOLD. 장애/강제 종료 시 자동 복구 보장 불가. 드라이버 수정/재설치/계약/전원/보안 변경 없음.

[실행기](scripts/Run_E01_48.ps1). 관리자 PowerShell에서 고정 커밋 다운로드 후 실행, 임시 계측 설정 승인 시 -ApproveTemporaryE01MeasurementSetting 추가. 기존 74 결과와 별도 폴더 PCM_E01_48_<timestamp>. 실제 실행 및 독립 검증 미완료.
