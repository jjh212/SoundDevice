# STEP05·06·07 — 공급 안정성 재고도화 및 2차 필수 통과 구현지시서
[English](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE.md) | 한국어

2026-12-12 KST. 설계자 확정: **1차 무부하 시험 생략. 2차 저부하 시험을 통과한 경우에만 3차 고부하 시험 진행.** 저부하 공급 안정성 미달 상태에서 3차를 지시한 전임 검증자의 판단은 부적합하며 폐기한다. 본 지시는 [직전 재고도화 지시](U01_R2_STABILITY_LOW_LOAD_REFINEMENT_DIRECTIVE_KO.md)의 기술·보존 조건을 유지하고 상충하는 진행 지시를 대체한다.

## 1. 목적함수 및 인수
실사용 저부하 및 고부하에서 정확하고 안정적인 무손실·최저지연 PCM 공급을 완결한다. 시험 실시 자체는 목적이 아니다.
- 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development, 인수 HEAD 4b9da982d4b3164883d0e1c6bfd83e5ff0da26f7.
- 동결 U01-R2 driver 1cc792f2c234e2e0985143571127f1b17b3d6677; 불채택 C01/C02 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce. 원본과 실패 증거 보존.
- 기존 tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용.
- [헌법](../../../AGENTS_KO.md), [전체 지시](../../IMPLEMENTATION_DIRECTIVE_KO.md), [일정](../../E02_DEVELOPMENT_SCHEDULE_KO.md), [통합 지시](INTEGRATED_05_07_KO.md), [G01~05 지시](U01_R2_INTEGRATED_SUPPLY_STABILITY_DIRECTIVE_KO.md), [후보 검토](U01_R2_INTEGRATED_SUPPLY_STABILITY_CANDIDATE_REVIEW_KO.md), [실패 결과](U01_R2_STABILITY_LOW_LOAD_RESULT_KO.md), [실패 판정·정정](U01_R2_STABILITY_LOW_LOAD_REFINEMENT_DIRECTIVE_KO.md), [울트라 목표](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md), [신규 검증자 인수 요청](U01_R2_STABILITY_NEW_VERIFIER_REVIEW_REQUEST_KO.md) 숙지.

## 2. 통합 수정 대상 및 요구
G01 A52: >2T 1→1, max jitter 1.109167→1.277467ms, phase P-P 4.4598→8.956033ms. G02 B05: 단기 gap 0 유지, 이전 gap 이력 보존. G03 A72: B53 재발, 보호 분기 보존 및 실제 지연 원인 해소. G04 A52: 종전 3차 약172초 B31 미등록 generation 소비 실패, 정상180초 공급 확보; C-S3-01 기각 및 C-S3-02 in-flight 입증 전 미적용. G05: R2/R6.2 지터·클럭·phase·지연 목표 미달 해소, A4800 jitter P99 .6403ms 개선. 신규 B12/B25: >2T 2/1회, max jitter 1.219965/2.3536ms 회귀 해소.
저부하 전체 >2T 1→4, B53 0→3, PCM exact100%는 구현자 보고 수치이다. 원자료 직접검증 주장 철회 및 접근 한계 유지. 단일 비교로 C01/C02 인과 단정 금지.

1. C01(guard 충족 시 추가 dispatch 제거)과 C02(상대 예약 보정)의 영향을 분리하여 근거에 따라 선별 보완/원복한다. B25는 C02 대상 아님. P0 pre-ReleaseBuffer, 실제 등록, notify, timer/wake, lock, debt, P1 간격을 구별한다. B31 원인 미확정, B01 부재를 callback 미호출로 단정 금지.
2. G01~05+B12/B25 통합 최소 수정 후보 1개 제출. 기존 R5.2 성공 기술, 52/72/480/4800(48kHz), 1ms 선언, 40 PCM 표현·32 프레임 매핑, ABI 및 정상 P1→P2 보존. 원인 구분 불가 시 부족한 관측 및 최소 분리 방법 제출.
3. 복구 HOLD 병행 해소: 보고된 원본 SYS/INF 복귀와 live endpoint 미확인 구별, 기존 SetupAPI/읽기 전용 신원 확인 및 유효 lab 복구 경로 준비. 기존 격리·서명·60분 여유·복구 gate 유지.
4. 고정 후보 SHA, 실제 diff, 결함별 원인·수정 대응표, 기존 성능 보존 근거, 자체검수, 기존 시험기 재사용 및 안전 복구 준비를 한 번에 제출. 독립 소스 검증 전 빌드·설치·실측 금지.

## 3. 시험 순서 — 필수 관문
| 단계 | 조건 |
|---|---|
| 1차 | 무부하 생략(SKIPPED_BY_DESIGNER), PASS 아님. 기존 자료 보존, 재실행 금지 |
| 2차 | YouTube 재생+웹서핑 저부하, 별도 물리 DAC 외부 재생, 실제 환경·라우팅 기록. 소스 승인 후 단일 driver 증분 빌드 및 기존 tester 재사용. 48k16 A52/A72/A480/A4800 각180초 및 기존 승인 B/C 보완 조건·상한 유지. 변경 영향 검증 |
| 3차 | **2차 필수 통과 및 검증자의 명시 승인 후에만** 동일 바이너리로 foobar2000+oxmuseEngine DSD512 실시간 변환+웹서핑, 기존 A4 각180초 및 보완 계약 적용 |

2차 합격: P1/P2 전수 PCM·metadata·sequence 100% 일치, 변형/누락/추가/중복/역순0, 정상 FAULT/timeout/late/B31/중단/>2T/디지털 공급 결함0, 정상 종료·복구 및 변경 영향 범위 회귀 없음. 기존 승인 R2/R6.2 모드별 성능 기준 유지: 공통 jitter P99≤0.6ms/max≤1ms; Ultra R6.2 P99≤0.486ms/max≤0.953ms, T01 P50/P99/max≤2.04/2.66/3.48ms, T12≤0.036/0.451/0.758ms, T02≤2.09/2.78/3.51ms, abs rate error≤9.25ppm, phase P-P≤4.02ms. 타 모드의 기존 승인 기준도 적용. 단기 B/C screen을 장기 성능 승인으로 대체 금지. 필수 항목 FAIL/HOLD 또는 목표 미달 시 3차 진입 금지. 비차단 잔여도 최종 완료 조건 면제 불가.

**2차 불합격: 원자료 보존 → 원인 분석 및 통합 재고도화 → 신규 수정 후보 독립 검토 → 동일 시험계약 2차 재검증.** 실패한 동일 후보 반복 및 3차 금지. 원시 Stage1 marker/HOLD 불변. 1차 생략 및 실제 2차 승인 신원 연결만 최소 실행기 검토, 일반 gate 완화 금지. 철회된 3차 연결 초안 실행 금지. 2차 합격 후 제품 소스/바이너리 변경 시 2차 적합성 재확립 전 3차 금지.

## 4. 금지 및 제출
신규 측정기/시험기, 프레임 재탐색, 임의 guard/lead/debt/timeout 확대, 보호 제거·로그 은폐, 무음·stale slot 삽입, late 허용, 지연 희생, 근거 없는 수정, 결함별 빌드 반복, STEP08 선행 금지. 만료 서명 우회, 강제 제거, boot/trust 변경 금지.
실제 소스·산출물·실측·복구 신원 및 실패 기록을 한영 GitHub 문서로 제출. 독립 검증자가 2차 합격 및 3차 진입을 결정한다. 검증자는 제품/시험기/runner 수정 및 빌드 금지. 전체 HOLD, STEP08 대기. 본 등록은 구현 승인만이며 신규 빌드·설치·실측 승인 아님.
