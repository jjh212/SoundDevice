# SH02-R2 — H32 성공 정책 선별 및 P2 전달 경계 원인분리 구현지시서
[English](SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE.md) · [SH02 결과](https://github.com/jjh212/SoundDevice/blob/ae9503f97374d790cf2d3b0d32aedf0e0cf5d604/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_RESULT_KO.md) · [SH01 기준](SH01_H32_BASELINE_REVIEW_KO.md)

2026-12-16 KST · 독립 검증자. 기존 설계 범위의 안정성 고도화. H32/0.5ms/S=H 고정, 적응형 x/H 연구 미착수.

## 1. SH02 독립 판정
제품 07b8a3128e0ce5f5ae4cf8d93751779ede11f31b, signed trace SYS f93837c11b7e97943a87304de30cd7c6f24fd24c9d22cbf6e7eba107e8c8d93b. 보고서, 비공개 SH02_H32_8cell_independent_metrics.csv 8행, SH02_H32_matched_gap_analysis.csv 및 rc.5 대비 실제 제품 변경 3파일 소스 직접 대조. 원자료 materialization 접근 제한으로 ETL/PCM/실물 재해시 독립 재검증 불가. 준비서의 rc.2 Full 신원 불일치 기록 보존, 일치 Review 기반 이전 집계와 rc.3/5 자료 활용; 기존 원자료 재제출 불요. 동일 계측 SYS 실제 H=S 8/8, 30초 정상 exact 보고 360415records/41451876f, B11/B13/B31/B70=0, B67/B68 각1. 최종 부채 176400 .3590 /192000 .4135 /352800 .4138ms로 HOLD, 나머지5 PASS. 정상 복구 보고 인정. P1/P2 >2T4325/9468→5585/10794, short8951→7870, P2 excess988.829838→1225.424932ms, receiver CPU 평균9.266065→7.68625%. 공통 SH02 정책 전체 채택 거부. P01 절대조건과 P02~06 비교 유지.
실제 StreamEngine.cpp blob be3bdabe4204c143848335da1ce1d1b3a692094a: 기존 건강한 lead gate 및 EWMA/slack/2 내에서 debt>0만 cap=min(T/2,500us), 그 외 T/8. R3 repayment, floor, refill, PCM/ABI 불변. FIFO 공통화 별도 commit 277573779fe0a0fab1560ccfd28f4319241c65ad: StreamEngine.h e159808ba7428b909a3656dd29af4918d7e09add, RenderCircuit.cpp 3f38cd8c6c4149da45708261569cad3fb7ed09cd, 실제 RAW 상태 공통 저장, H29 predicate 동일. 두 빌드 컴파일 성공 보고 및 trace H29 실제 FIFO0 확인. FIFO 공통화 소스 채택, nontrace runtime 미검증 유지.

## 2. 조건별 성공 정책
| Fs/H | 보존할 정책 | 사유 |
|---|---|---|
|44100/29|rc.5 lead T/8, FIFO 공통화 유지|P2 >2T930→2151, peak3.3141→146.4535ms|
|48000/32|rc.2 T/8|P2 1365→2258|
|88200/59|rc.3 lead T/8, repayment T/4|P2 809→1545, peak15.877→147.2866ms|
|96000/64|rc.2 T/8|P2 1303→1000 개선이나 P1 494→602, peak8.7143→23.9594ms; 혼합 결과 보수적 선택|
|176400/118|rc.2 T/8|HOLD .3590ms|
|192000/128|rc.2 T/8|HOLD .4135ms|
|352800/235|rc.2 T/8|HOLD .4138ms|
|384000/256|SH02 debt-only lead|P2 1339→886, short1328→146, excess140.0432→99.8009ms, peak8.4108→2.6279ms, T12 P99 .4389→.1441ms, receiver CPU10.8371→5.49587%, final0; P1 561→739 악화 명시|
384 조건만 SH02 실제 leadLimit의 debt-only 확대 승인. 단일 관측에서 최종 전달 안정성 및 부채·비용 종합 판단이며 원인/재현성 확정 아님. 그 외 7조건 T/8 복원, 회수량 기존 T/8 및 88200/59 T/4 불변. 정확 실제 rate384000 및 H256 분기, 다른 H 확대 금지. RAW 공유/독점 구분 불가, 기존 독점 Golden 변경 금지. 선별 정책은 서로 다른 성공 바이너리의 증거 합산이며 통합 최종 Golden 아님. 제품 소스 통합 후 기존 유효 결과 재사용, 동일 성공 반복 금지.

## 3. SH02-R2 목적: P2 추가 지연 경계
실제 SH02 matched pairs360347, both-long3981→5309, P1-only344→276, P2-only5487→5485. 모든 SH02 short7870건 P2-only. 동일 레코드 인접 시간축의 T12 변화는 관측되나 특정 전달 단계의 원인은 미입증. 기존 SH02 준비서: 7 credits, Pro Audio NORMAL, spool peak2096~4608B/32MiB, writer_failed0, overflow 근거 없음. 실제 PcmDelivery.cpp PcmPublish L982–1034 P1 timestamp→ETW trace→WDF credit retrieval→mapped copy→CompleteOwned. PcmSH02H32Test.cpp L509–555 실제 consumer.pump와 spool.push, receiver MMCSS, sessionWorker 분리. 기존 측정 P2는 consumer 관측 시각이며 kernel request complete와 동일하지 않다.
기존 원자료/소스로 P2-only 원인을 최대한 분리한다. 새로운 경계 계측 없이는 특정 원인을 확정할 수 없다면 **48kHz/32f 한 조건 30초**에서 실제 P1 시각 이후 kernel completion 직전, 사용자 I/O completion dequeue 직후 및 기존 P2 관측, 다음 credit 재등록/consumer callback 사이 구간을 동일 record_seq/session_id와 QPC로 대응하는 최소 진단을 추가한다. 기존 PCM ABI/측정 P1/P2 시각은 변경하지 않는다. 실제 completion 호출 직전 시각을 완료 시각으로 가장하지 않고, 측정 비용·누락/분포 및 관측 한계를 기록한다. 기존 경계 계측으로 충분하면 신규 시험 생략. 목적은 P2-only 추가 간격과 short의 발생 구간 특정이며, 단순 동일 조건 성능 재측정 아님. 48k 선택 근거 기존 기준 P2-only901건, 대표 H32, SH02 공통 정책에서1652건. 스케줄러 새 후보나 우선순위/credit 변경을 동시에 시험하지 않는다. 보호/소유권/취소/terminal/zero-copy 계약 그대로. 원인 근거가 확보된 경우에만 다음 최소 개선을 설계한다. 원인 불명 또는 개선 가능성 부족이면 추가 무작위 후보 탐색 종료를 검토한다.

## 4. 실행 및 증거
SH02 소스 기반 선별 lead 복원, FIFO 공통화 유지. 실제 diff로 보호 정책 확인. 진단 필요 시 한 후보/명령/기존 인증서/설치1회, 동일 48k float32 H=S32, 정상30초, 기존 시험기·측정·credit/priority 계약, 복구 및 취합. P01 exact/연속/terminal/내부 종료 부채, P02~06, 기존/신규 경계의 시간 분포와 >2T/short 분류, 진단 누락 및 비용. 신규 숫자 관문 금지. 기존 8조건·독점/H48/H64/부하 반복 금지. 실제 48k 개선 효과를 주장하지 않는다. 비공개 raw, 한영 결과, source diff/신원, native7z -t7z -v400m Full/Review SHA256. 추가 개선 및 Golden 동결은 검증 결과를 보고 판단. 적응형 x/H 연구 및 최종 통합/호환성/배포 기존 순서 유지.
