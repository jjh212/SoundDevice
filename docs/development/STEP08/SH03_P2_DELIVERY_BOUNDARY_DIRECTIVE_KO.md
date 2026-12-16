# SH03 — P2 전달 경계 원인분리 및 공급 안정성 고도화 구현지시서
[English](SH03_P2_DELIVERY_BOUNDARY_DIRECTIVE.md)

2026-12-16 KST · 독립 검증자 · 설계자 진행 지시.
근거: [최신 인수 정본](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/CAPTURE_HANDOVER_20261216_KO.md), [원래 전달 경계 지시](https://github.com/jjh212/SoundDevice/blob/852b5d1fc82c055cbcc8aac0c4d3338bff882eb6/docs/development/STEP08/SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE_KO.md), [SH02-R2 보충 검수](https://github.com/jjh212/SoundDevice/blob/64e524f795557a114196011e2cf7ee22027e40a6/docs/development/STEP08/SH02_R2_EVIDENCE_SUPPLEMENT_INDEPENDENT_REVIEW_KO.md).

## 1. 목적 및 정정
P01 누적 8/8 성공 정책을 보존하고 P2 전달 경계에서 발생하는 추가 공급 불안정성을 규명·최소화한다. P01만 필수 공급성능 관문이며 P02~06은 종합 비교 지표다. SH02-R2 선택적 lead 실측은 미채택 종결, 원자료 미검증 OPEN 보존. 추가 전송·재압축·재시험 요구를 철회한다. 기존 결과는 폐기하지 않는다. 본 지시는 이전 R2 후속 지시보다 우선한다. 적응형 T/x/H 연구, 신규 스케줄러 탐색, Golden 승격은 범위 밖이다.

## 2. 기준 및 보호
SH01 rc.2/3/5 누적 성공 정책과 SH02 FIFO 공통화(277573779fe0a0fab1560ccfd28f4319241c65ad)를 보존한다. H32/0.5ms/S=H, 실제 호스트 협상, PCM ABI, 소유권, 안전 floor/guard, R3 절대 시간축, refill, terminal 및 기존 독점/68f Golden 불변. 48k/32f는 성공 기준 lead T/8, repayment T/8. 88.2k/59f 회수 T/4 보존. 384k 선택적 확대는 R2 재현 실패로 통합 채택하지 않고 SH02의 개별 성공 관측만 보존한다. 이 단계에서 다른 주파수 정책을 수정하거나 시험하지 않는다. RAW를 공유/독점 구분자로 사용하지 않는다.

## 3. 기존 자료 우선 원인분리
SH01/SH02/R2 기존 자료와 실제 PcmDelivery.cpp, PcmClient 및 시험기 경로를 분석한다. SH01→SH02 P2-only >2T 5487→5485, both-long 3981→5309, P1-only 344→276. P2-only는 전달 간격 추가 변동의 증거이지 특정 단계의 원인 확정이 아니다. 동일 record_seq/session_id 및 QPC로 P1→ETW/credit retrieval/mapped copy→WDF completion 호출 직전→user completion dequeue 직후→기존 P2 관측→credit 재등록/consumer callback을 대응한다. 기존 자료로 충분하면 신규 계측 생략. 원인과 관측 한계, 개선 가능성을 명시한다.

## 4. 필요한 경우에만 단일 진단
기존 자료로 원인분리가 불가능할 때만 48kHz float32 stereo H=S32 정상 재생 30초를 한 명령으로 계측한다. 기존 성공 정책과 동일 시험기·credit·MMCSS 조건 유지. 필요한 최소 경계 timestamp만 추가하고 기존 P1/P2 정의 및 ABI를 바꾸지 않는다. completion 호출 직전과 실제 완료를 구별한다. 계측 비용/누락 및 record 대응률 기록. 신규 lead/회수/우선순위/credit 후보 동시 변경 금지. 다른 주파수·프레임·독점·외부 부하 반복 금지. 실제 원인이 입증되면 최소 개선안을 제시하고 검증 결과에 따라 다음 수정 범위를 결정한다. 원인 불명 또는 개선 여지 부족이면 고도화 종결을 검토한다. 진단과 개선 효과를 혼동하지 않는다.

## 5. 결과 제출
기존 자료 분석 또는 필요한 단일 진단 결과를 한영 동일 커밋으로 제출. 실제 소스 diff와 신원, P01 exact/연속/terminal, 종료 debt 별도 기록, P02~06 및 경계별 지연 분포·>2T/short 분류·T12·CPU/메모리·계측 비용을 가능한 범위에서 기록한다. P0 미입증 T01/T02 NOT_MEASURED. 신규 수치 관문 없음. 신규 실행 시 기존 인증서 재사용, 필요한 빌드/서명/설치 1회, 자동 복구/취합, native 7z -t7z -v400m Full/Review SHA256 및 검사 로그. 기존 증거 재제출·영구 실행 잠금·중간 승인·사용자 타이밍 강제 금지. 실제 개선과 공유 Golden 동결은 후속 독립 판정으로 결정한다.