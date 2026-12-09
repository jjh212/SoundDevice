# R12 결과 — E02 68 frames 안정성 실패 (2026-12-10 KST)
[English](R12_RESULT.md) | 한국어 | [계획](R12_BASELINE_68_KO.md)

## 판정
기존 E02 ACX 1ms 패키지, 48kHz PCM16 stereo exclusive event-driven, 68 frames. 첫 10초 479,932/480,000 일치(99.985833%), 위치 오류 68, missing tail/outside/seq gaps/malformed/loss/flagged 각각 0. PCM 절대조건 FAIL. 원 시험기 HOLD_OR_FAIL / clock_screen HOLD 및 R12_SCREENED_FRAMES=0, TEST_EXIT=1 보존. 2·3차 10초 및 60초 시험 미실행. 기존 드라이버 변경 없이 중단. R11의 67-frame 60초 실패와 함께 보존하며 안정 기준 미확보.

명목 1.416667ms, 공급 간격 min/mean/P50/P99/max=0.0025/1.416727/1.5117/1.9928/2.4087ms, 지터 P99=0.598133ms, T01 min/P50/P99/max=1.6274/2.7557/3.382/3.8494ms. 초기 취득 1.7108ms. 실효 47997.968041Hz (-42.332478ppm), 드리프트 +0.423233ms, 2T 초과 간격 0. 임시 수치 클럭 스크린 범위 내이지만 PCM 실패로 종합 HOLD_OR_FAIL. 파일 SHA-256 일치 확인: E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. 실행 중 메모리 이미지 검증은 아님.

## 분석 및 다음 실험 제안 (미승인)
R11 67-frame 60초에서 67 위치 오류와 최소 0.0159ms, R12 68-frame 10초에서 68 위치 오류와 최소 0.0025ms. 블록 크기와 같은 오류 수 및 극단적 단간격이 반복됨. R08의 즉시 연속 처리/오래된 패킷 현상과 유사할 가능성이 있으나 오류가 연속 한 패킷인지, 단간격과 직접 관련되는지, 동일 원인인지는 상세 자료 없이는 확정 불가. 1-frame 증가로 안정성이 보장되지 않고 확률적 실패 및 비단조 가능성이 있음. 설계자 목적(안전 기준 확보 후 하향) 유지. 다음 R13은 이전 3ms 성공 기록(144 frames)을 현재 동일 패키지 및 동일 시험 기준에서 다시 확인하는 방안 제안. 10초×3+60초, 첫 실패 중단, 최대 명목 90초; 통과 시 다음 별도 실험에서 중간 크기 96 frames를 검토하되 전역 최솟값 또는 단조성 주장 금지. 추가 시험, 코드 수정 및 범위 확대 미수행. 실패 원인 규명에는 R11/R12 ETL과 event/submission 자료 필요.

## 증거
실행 커밋 [91362a73](https://github.com/jjh212/SoundDevice/commit/91362a73c19cc31e612463cc51e219f5ac1c18a4), run PCM_R12_68_20261210-053259, VS Developer Command Prompt 18.10.3. 사용자 모드 시험기 컴파일/실행 완료 보고. [결과 CSV 전사](R12_results.csv), [클럭 CSV 전사](R12_clock.csv), [콘솔 전사](R12_console.txt), [드라이버 해시 전사](R12_driver_identity.csv). 개인 경로 익명화. 원본 ETL, event/submission CSV, Results/Clock/DriverIdentity/FileHashes CSV, Console.txt, Build.log, 생성 소스/EXE 미수령 및 미등록; 원본 바이트 일치 미검증. R11 원자료도 미수령. 공개 적합성 검토 후 보존 필요. 독립 승인 아님.
