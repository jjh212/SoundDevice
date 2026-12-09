# R11 결과 — E02 67 frames 안정 기준 재검증 실패 (2026-12-10 KST)
[English](R11_RESULT.md) | 한국어 | [계획](R11_BASELINE_DESCENT_KO.md)

## 판정
E02 ACX, 기존 R05 1ms 패키지, 48kHz PCM16 stereo exclusive event-driven. 67 frames, 10초 3/3 PCM 및 임시 클럭 스크린 PASS; 60초 2,879,933/2,880,000 일치, 위치 오류 67, missing tail/outside/seq gaps/malformed/loss/flagged 각 0. PCM 절대조건 FAIL. 원 시험기 HOLD_OR_FAIL 및 clock_screen HOLD 보존. R11_LOWEST_SCREENED_FRAMES=0, TEST_EXIT=1. 66/65 미실행. R05의 67-frame 기존 성공은 보존하되 반복 안정성 확보 주장은 철회한다. 제품 채택 불가.

| 시험 | 드리프트 ms | 실효 Hz | PCM |
|---|---:|---:|---|
| 10초 1 | +0.136433 | 47999.345021 | PASS |
| 10초 2 | -0.077367 | 48000.371424 | PASS |
| 10초 3 | +0.285233 | 47998.630694 | PASS |
| 60초 | +0.077300 | 47999.938159 | FAIL |

60초: 명목 1.395833ms, 공급 간격 min/mean/P50/P99/max=0.0159/1.395835/1.5118/1.9443/2.4689ms, 지터 P99=0.582667ms, T01 min/P50/P99/max=1.5707/2.6769/3.3074/3.8111ms. 2T 초과 간격 0. 실효 오차 -1.288364ppm; 드리프트 수치 자체는 임시 2T 범위 내이나 PCM 실패 때문에 스크린 HOLD. 한 블록 분량의 위치 불일치와 매우 짧은 취득 간격은 R08 즉시 연속 처리와 유사할 가능성이 있으나 오류 위치·실제 패킷 ID·내용·시간 상관관계 미확인. 연속 67프레임 오류 또는 동일 원인이라고 확정하지 않는다. 클럭 최종 규격과 물리 출력 무팝 미검증.

## 후속 제안 (미승인)
안정 기준을 먼저 확보한다는 설계자 방향 유지. 기존 67-frame 실패 ETL을 보존하고 필요시 재생 없는 오프라인 분석. R12는 기존 드라이버에서 68 frames부터 상향하여 안정 기준 탐색하는 방안 제안; 실패 시 추가 범위와 비용을 먼저 합의한다. 66/65 및 클럭 구조 변경 보류. 신규 시험 수행 안 함.

## 증거
실행 커밋 [e5909dad](https://github.com/jjh212/SoundDevice/commit/e5909dad608cf55efe63064168a5b40fa77054f8), run PCM_R11_Descending_20261210-052753, VS Developer Command Prompt 18.10.3; 사용자 모드 시험기 컴파일 및 실행 완료 보고. 드라이버 재빌드/설치/시스템 변경 없는 스크립트. 설치 바이너리 해시 미확인. [콘솔 전사](R11_console.txt), [결과 CSV 전사](R11_results.csv), [클럭 CSV 전사](R11_clock.csv). 제공 콘솔에서 개인 경로 익명화, 원본 바이트 동일성 미검증. ETL/event/submission CSV, 실제 Results.csv/Clock.csv, Build.log, 생성 소스와 EXE, 원본 Console.txt 및 해시는 로컬 미수령/미등록. 공개 적합성 검토 후 등록해야 하며 원자료 보존 작업 미완료. 독립 승인 아님.
