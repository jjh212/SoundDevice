# SH02-R2 — 384kHz 선택적 선행예약 적용 및 공유 H32 8조건 통합 실측 구현지시서
[English](SH02_R2_SELECTIVE_LEAD_DIRECTIVE.md) · [역할별 헌법](../../../AGENTS_KO.md) · [SH02 결과](SH02_H32_STABILITY_REFINEMENT_RESULT_KO.md) · [SH02 지시서](https://github.com/jjh212/SoundDevice/blob/95b5bd3304c5706e671082658f1de0d90502761a/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_DIRECTIVE_KO.md)

2026-12-16 KST · 독립 검증자 · 재개 지시. 제품 소스 변경·실행은 구현자 책임이며, 최종 채택은 R2 실측 독립 판정 후 결정한다.

## 1. 목적함수 및 고정 신원
공유 H32 계약에서 PCM 무손실·정상 연속 공급을 보존하고, SH02에서 유효했던 384kHz 정책만 조건부로 유지하여 전체 8조건의 안정성을 확보한다. H=S, 기존 0.5ms 선언, 실제 포맷 및 소유권 보호 고정. 68f/독점/ASIO Golden 및 과거 성공·실패 기록 불변.
- 인수 HEAD: `ae9503f97374d790cf2d3b0d32aedf0e0cf5d604` (codex/sh02-h32-stability).
- SH02 제품: `07b8a3128e0ce5f5ae4cf8d93751779ede11f31b`; FIFO 공통화: `277573779fe0a0fab1560ccfd28f4319241c65ad`.
- SH01 rc.5 결과 HEAD: `4fdddb3e0421a13bc337e1d09865ac5c0a881ced`; 기존 누적 8조건 성공은 rc.2 6조건, rc.3 88.2kHz, rc.5 44.1kHz로 출처 구분.
- 이전 대화의 SH02-R2 진행 합의를 인수한다. 이미 R2 구현/실측이 존재한다면 고정 SHA와 결과 링크를 먼저 확인하고 동일 작업·실험을 반복하지 말고 통합 검수 요청으로 전달한다.

## 2. 검증 근거와 결정
SH02 구현 결과 및 기존 독립 산출물 SH02_H32_8cell_independent_metrics.csv의 8행을 대조하고 07b8a31의 실제 diff를 확인했다. 같은 계측 바이너리에서 P1→P2 exact 8/8, 종료 내부 부채 0인 5조건 PASS 및 잔여 부채 3조건 HOLD는 구분한다. 176.4/192/352.8kHz 잔여 0.3590/0.4135/0.4138ms. P1 >2T 4325→5585, P2 >2T 9468→10794이므로 공통 확대 정책은 채택하지 않는다.
384kHz/256f에서 P1 >2T 561→739의 회귀에도 P2 >2T 1339→886, short 1328→146, P2 jitter P99 0.788133→0.761133ms, T12 P99 0.4389→0.1441ms, peak debt 8.4108→2.6279ms, final debt 0, receiver CPU 10.83710→5.49587%로 종합 개선. 단일 비교의 인과/재현성은 확정하지 않는다. 96kHz의 일부 개선은 peak debt 회귀로 이번 적용에서 제외. 44.1/48/88.2 및 나머지 모든 조건의 기존 정책 보존. 이번 인수에서는 기존 독립 파생 CSV와 Git 소스·보고서 확인이며 Full 원자료 전체 재디코딩·Windows 신규 실행·서명 검증을 재수행하지 않았다. R2의 실측 PASS는 미결정이다.

## 3. 구현 요구
1. SH02의 FIFO 공통화와 정상 format allocation/lifecycle 계약을 그대로 보존한다.
2. 실제 협상 Fs=384000 및 H=S=256인 H32 계열 계약의 기존 R3 healthy/nonoverdue/returned/lead-enabled 및 잔여 debt>0 조건에서만 SH02의 선행 상한 확대를 유지한다. 기존 EWMA cap=min(T/2,5000hns), actual slack/2 내에서 실제 leadLimit=cap; 다른 조건 또는 debt=0이면 기존 T/8. 44.1/48/88.2/96/176.4/192/352.8kHz는 SH01의 실제 선행 정책으로 복원; 88.2kHz의 기존 회수 T/4는 변경하지 않는다. T/x 회수, one-shot, 절대 시간축, EWMA 학습, guard/safe floor, refill/one-defer, notify/slot 보호, P1/P2, ABI, 포맷 및 H는 불변.
3. 실제 협상 계약과 소스 분기를 대조하여 해당 정책의 조건 제한을 증명한다. RAW를 공유 판별자로 사용 금지. 실제 공유/독점 분리 불가 시 별도 격리 후보이며 독점 Golden에는 반영 금지. 다른 H 계열에 일반화하지 않는다.
4. 최소 diff 및 기존 성공 경로 보존이 핵심이다. 적응형 요소 등록은 후속 연구를 위한 선행정책 ON/OFF·강도와 실제 적용 조건/근거를 기록하는 것으로 한정한다. 연결별 단시간 테스트나 자동 강도 탐색은 이번 구현 범위가 아니다.

## 4. 시험 및 제출
동일 완성 후보에서 44.1/29, 48/32, 88.2/59, 96/64, 176.4/118, 192/128, 352.8/235, 384/256 (kHz/f), 각 정상 30초 총 240초를 한 실행기로 자동 순차 검증한다. SH02 대비 7조건 분기가 바뀌고 384 유지 조건까지 같은 바이너리로 확인해야 하므로 8조건 일괄 시험이다. 44.1 PCM16 explicit MATCH_FORMAT 및 실제 FIFO B85 0/0, 나머지 float32 stereo 기존 stimulus/tester/관측 경계/credit/priority/host 보존. 실제 B67/B68 및 잔여 부채, H=S, 전체 PCM/terminal/recovery, P01 필수 및 P02~06 전수 기록. P01 무손실·연속성·복구 필수, 2T/short·지터·T12·CPU/메모리 종합 비교; 신규 숫자 합격 관문 없음. P0 미입증 T01/T02 NOT_MEASURED. 정상 종료 및 부채 잔여를 구분한다.
일반/계측 동일 정책 확인과 필요한 빌드·기존 서명·계측 설치·시험·복구·압축을 단일 실행 절차에 통합. native 7-Zip -t7z -v400m Full/Review, SHA-256 및 test 결과 보존; 실제 원자료는 비공개. 중간 승인·타이밍 맞춘 재생·추가 부하·별도 48/64계열·독점 재시험·새 후보·영구 실행 잠금 금지. 기존 안전·복구 원칙, 실제 정적/빌드/서명/런타임 증거 구분. 실패·복구 후 승인 범위에서 자체 계속하며 원자료 보존.
한영 검수요청서에 실제 소스/빌드/서명/실행 신원, 8조건 실측·SH01 및 SH02 동일 조건 비교, diff, 복구, 증거 해시, 미측정·미해결 항목을 GitHub에 등록하고 제목과 고정 커밋 링크 제공. R2 최종 승인 전 Golden 승격 또는 적응형 신규 구현 금지.
