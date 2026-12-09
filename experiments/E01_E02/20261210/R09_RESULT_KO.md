# R09 결과 — PCM 성공, 실시간 시계 실패 (2026-12-10 KST)
[English](R09_RESULT.md) | 한국어 | [계획](R09_BOUNDED_CLOCK_KO.md)

## 절대상수 및 최종 판단
49 frames/48kHz PCM16 stereo/독점 event-driven, nominal 10초 1회. 타이머 취득 PCM 480000/480000 정확 일치, 누락/위치 불일치/범위 외 비영점/sequence gap/trace loss/flagged event 0. 실험기 exactness 게이트 PASS_10S_ONLY는 원문대로 보존. 그러나 실효 처리율 43767 Hz(-8.81865%), 누적 시계 오차 +967.064ms로 실시간 48kHz 요구 미달. **종합 FAIL / 채택 불가**. 시작 전 제출 ID 오프셋 1건도 미해결. 60초 및 10초×3 미실행. 이전 67 frames 기준 PASS 보존.

## 실측
[실행 콘솔](R09_console.txt), [결과 CSV](R09_results.csv). R08 비교 근거는 [상세 분석](R08_A_TIMING_ANALYSIS_KO.md).
| Metric | R08 | R09 |
|---|---:|---:|
| Timer exact frames | 478530/480000 | 480000/480000 |
| In-stream ID offset | 30 | 0 |
| Rejected submissions | 6 | 0 |
| GlitchAdjust changes | 29 | 0 |
| T01 min/P50/P99 ms | 0.8858/2.0228/2.6246 | 1.3168/2.1028/2.9713 |
| Timer recurring mean ms | 1.021196 | 1.119576 |
| Timer interval SD ms | 0.237962 | 0.145291 |
| Timer abs nominal jitter P99 ms | 0.644367 | 0.564267 |
| Max supply gap ms | 2.0149 | 1.9308 |
| First-last signal span ms | 10002.6253 | 10966.1 |
| Nominal signal span ms | 9999.0625 | 9999.06 |
| Cumulative phase error ms | +3.5628 | +967.064 |
| Effective rate error ppm | -356.19 | -88186.5 |


R09 타이머 최소 간격 0.828ms, 0.75T 미만 0건, 2T 초과 0건. 제출 관측 9798, 타이머 9797, 총 19595, trace lost/malformed/seq gap/timer unlink/PacketCount mismatch 0. 신호 제출 9796, 승인 9796, 고유 ID 9795, 중복 1, 관측 불일치 49 frames(시작 ID 오프셋 별도). 제출 matched_frames 479951은 중복 가능 합산값으로 고유 PCM 정확도가 아님. 시작 ID 오프셋 1, 재생 중 ID 오프셋 0, callback window 오류 0. 송신 지터 P99 0.609067ms, 제출 콜백 주기 절대 편차 P99 0.611967ms. 타이머 정확성과 출력 무팝은 동일하지 않으며 물리 출력 미검증.

## 결론 및 후속
재귀 즉시 완료 제거와 최소 상대 대기 0.8T의 결합은 이번 조건에서 오류 억제 가능성을 보였으나 실시간 처리율을 크게 저하시켰다. 80% 바닥 제한은 최종 규격이 아닌 실험값. 재생 시계 지연 원인의 추가 분리(실제 타이머 기상 오차 및 실행 시간)와 명목 시계에 맞는 스케줄링 개선 필요. 무결성, 정상 처리율, 낮은 공급 지터가 동시에 충족되기 전 48/24 frames 탐색 및 제품 채택 보류. 현재 자료는 인과관계를 모든 조건에서 입증하지 않음.

## 실행 증거 및 한계
E02_R09_BoundedClock_20261210-050252/PCM_R09_BoundedClock. DriverVer 12/10/2026,5.2.57.837. E02 증분 빌드/시험 서명/CAT/설치 및 시험기 컴파일 성공. 원본 소스 복원 및 이전 E02 1ms 패키지 재설치·running 성공 보고. 67 frames 재실측 없음. 시스템 변경 없음. [원본 스크립트](scripts/Run_E02_R09_BoundedClock.ps1) Git blob 35193e5560eea2e45159f22ac81f73981c390eb0, SHA-256 475bee4b8a86686e3f9cd8881ca8fa8637a692c4a6590fd03487e3aebaff3177. 콘솔은 설계자 제공 내용 전사(개인 홈 경로 익명화); ETL, 상세 clock/dual/submission CSV, 패치, 빌드 전문, 바이너리 해시는 아직 로컬. 독립 검증 또는 최종 제품 승인 아님.
