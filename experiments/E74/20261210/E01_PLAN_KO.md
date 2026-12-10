# E74-E01 — 74 frames PCM 취득 실험계획
[English](E01_PLAN.md) | 한국어

2026-12-10 KST. 설계자 지시: E01→E03→E04→E05→E06→E07, E02 제외, 한 후보 완료 및 독립 검증 후 다음 후보 승인. 인수 cfd60dcff7d10de565dc7fd3b5b6a123fc23fc7c. [헌법](../../../AGENTS_KO.md), [E000](../../E000_EXPERIMENT_PLAN_KO.md), [B000](../../B000_BASELINE_BUILD_KO.md), [R21](../../E01_E02/20261210/DAY_CLOSE_R21_KO.md), [E02 R20](../../E01_E02/20261210/R20_RESULT_KO.md). E01 기존 1ms 계약, 14:11 설계자 제공 협상 74/74 frames, min/default 10000/100000 hns, shared min/fundamental/default 48/1/480, QUERY_EXIT=0. 원본 미수령. 협상 탐색 반복 금지.

## 조건과 절차
48kHz PCM16 stereo WASAPI exclusive event-driven, 74 frames(1.541667ms), P0 ReleaseBuffer 직전 QPC→P1 기존 WaveRT DMA ReadBytes 계측 QPC/실제 읽은 바이트, 동일 의미의 E02 P1과 비교 가능 여부는 별도 검증. R21 시험기/정확 비교/임시 클럭 기준 재사용, 원래 E01 계측 활성화 방식만 선택적으로 사용. 원본/드라이버 빌드, 재설치, 계약·보안·전원 변경 없음. 기존 Balanced 확인, Optimal 오버레이는 이전 설계자 보고일 뿐 현재 독립 확인 아님. 동일 호스트 유휴 조건으로 실행. E01 파일 해시와 기존 패키지 일치 확인(로드 이미지 증명 아님). 10초×3, 모두 통과 시 60초×1. 첫 비통과 중단. 요청과 실제 할당 74 불일치 시 PCM 미송신. 실제 취득 블록은 별도 관측. 총 명목 90초; 사용자 모드 1회 빌드 및 준비·분석 추가 약 1~2분 추정(실측 아님), 실행 1회. 드라이버/시스템 장애 시 중단.

## 계측 설정 승인
기존 R02/R05의 DoNotCreateDataFiles=0 필요. 기존 값이 0이면 변경 없이 실행. 값 없음/1이면 기본 실행 HOLD(3), 설계자가 이 임시 계측 설정을 별도로 승인한 경우에만 -ApproveTemporaryE01MeasurementSetting 사용. E01 단일 장치 ROOT\\MEDIA\\0001 하드웨어 ID ROOT\\SimpleAudioSample 확인, 원값 백업 후 DWORD 0 및 E01 disable/unload/enable, 종료 시 원래 값/존재 복원 및 장치 재로드/상태 확인. 재부팅·보안 변경 없음. 장애/강제 종료 시 자동 복구 보장 불가; 복구 미완료 시 백업 보존, 다음 후보 금지. E02 장치 변경 없음.

## 측정 및 증거
[실행기](scripts/Run_E01_74.ps1). 관리자 PowerShell에서 고정 SHA 파일 다운로드 후 powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> (승인 시에만 위 스위치 추가). 결정론적 고유 32bit stereo frame token과 회차별 seed, 전체 위치 비교, ETW/플래그/외부 비영 신호/누락 tail/위치 불일치, 프레임 가중 T01 min/mean/P50/P95/P99/max 및 표본 수, 블록/공급 지터/클럭 편차/드리프트. 임시 클럭 기준: 2T 초과 공백 0, |drift|<=2T. 원래 gate 유지, T01 전 프레임 매칭 추가. 실패 회차 T01/클럭은 위치 기준 참고치, 성능 비교 금지. ETL에서 추출한 전체 PCM과 integrity CSV에 고유 토큰 미관측/중복/외부 토큰/비정상 0/이전 토큰 위치/불연속 구간을 보존(변형과 누락의 인과 식별 불가, 마커 부재 시 NA; 관측 창 내 토큰 집계). 디지털 팝 위험 지표이지 가청/아날로그 팝 판정 아님. ETL/PCM, events/submissions CSV, Results/Clock, Console/Build, source/exe, 해시, 백업 및 복구 상태 보존. 원자료 공개 적합성 별도 확인. E02 72 frames 참고만, 동일 블록 비교 아님. 실제 실행 및 독립 검증 미완료.
