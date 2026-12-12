# STEP05·06·07 — 기존 시간축 보정안 평가 및 공급·전달 기술 선택
[English](U01_R2_INTEGRATED_TIMING_TECHNICAL_DECISION.md)

2026-12-12 KST. [통합 고도화 지시](U01_R2_R64_BOUNDED_CAUSAL_INDEPENDENT_REVIEW_KO.md) @ efc7ea39e14fe97080eea8a0c65f9a6271728176. 개정 헌법 4-1 적용. E02(8d489517738de4a0cf00f2cbe27cc06fb2e7a10c) 보존. 한정 계측 종료, 신규 현장 시험·계측기·실행기 없음. 이 문서는 기술 선택 결과이며 별도 사전 승인 절차가 아니다.

## 1. 공급 보정안의 정량 선별
기존 ZIP C44F31E47439758915ABF2FB27A4C7647A9CC7FAB1EE42BCB9ACC940B8BDDD51의 A52 P2_observations, Boundary, TimingEvents 사용. [이전 실제 계측 결과](U01_R2_R64_BOUNDED_CAUSAL_RESULT_KO.md). 실제 69642 set/69641 expiry, 55386 P1, 14255 B58 대응을 재사용. P1 55384 full signal/55383 intervals, T=1083.333333us. ClockInterrupt offset median1494760 ticks 사용. 최초 P1−최초 due=439.6us. P1 nominal phase는 최초 due+record_seq*T+B56−B55 누계 기준 근사. 최초 due는 실제 ETW arm 기한이며 제품 내부 절대 기한 직접 읽기 아님. R5.2의 첫 wake overshoot(guard 재예약 제외), cap400us, EWMA1/8을 trace에서 재구성; B57 54개 샘플 대비 차이 평균−0.5us, 최대 절대1.9us. 정확한 내부 QPC 또는 notify 반환 시각은 아님.

가설 A: 직전 interval이 T보다 짧을 때 다음 예약 선행량을 기존 cap 안에서 늘려 긴 간격을 줄인다. 가설 B: 직전 nominal phase가 음수일 때 앞당김. 둘 다 현재/직전 관측 debt=0인 때만, 보정량=min(양의 오차/2, T/8, 400us−기존 lead). 기존 due와 새 due가 직전 P1+750us+margin 이상인 경우만 가산; 다른 경로에는 기존 lead 그대로. 절대 기한 및 debt/repay 수식은 변경하지 않는 가설. margin 0/50/100us는 notify 반환 시각 미확보에 따른 민감도 비교이며 제품 guard 설정값 또는 새 cap이 아니다. 전후 양 P1을 각각 보정량만큼 이동시키되 다른 타이머/스케줄링/등록/클럭 상태는 원자료 고정. **비인과적 일회성 시간축 screen**이며 full controller replay, 새 제품 실측 또는 개선 예측 보장이 아니다. arm 변경 시 실제 expiry/notify/B58/debt/producer 시간은 달라질 수 있다. 선행량 증분 0인 구간도 포함하여 전체 55383 interval의 절대 오차를 계산. [파생표](evidence/U01_R2_R64_Bounded_20261212-180656/PhaseAdvanceScreen.csv).

|방법 (margin=50us)|보정 대상|P99 절대 지터 us|최대 us|>953us|
|---|---:|---:|---:|---:|
|실제 관측|0|501.1667|1032.9667|4|
|A: 직전 간격 오차/2|3759|495.7243|1029.2167|3|
|B: 직전 명목 phase 음수/2|4304|480.4710|990.9000|3|

A52 긴 양의 간격 639건 중 616건 B58 없음. 기존 cap까지 가능한 lead 증가가 486us 목표 미달량을 덮을 수 있는 no-B58 긴 간격은 311/639(직전 P1 고정 가정). 최대 한도 위반 4건에서 필요한 advance 79.967/39.067/7.367/37.267us, 추정 headroom165.6/141.6/162.3/43.0us. B는 119.333/99.083/120.533/0us를 선택(직전 P1 이동도 지터에 영향), 마지막은 직전 phase가 이미 +586.067us라 advance를 선택하지 않음. 따라서 P99 감소 가능성과 max 개선 가능성은 다르다. 과거 180초 >2T 세 건의 직전 음의 phase와도 양립하나 그 세 건의 직접 due/expiry 부재로 성공 주장 금지. B58 잔여 median242.7us, 50us 이하313/14255. KeStallExecutionProcessor로 대다수 guard를 대체하는 것은 DPC 시간/자원/보호 제약에 부적합. 기존 clamp, cap/lead/guard 확대, 전역 해상도는 제외.

B 가설은 일부 지터 개선 가능성을 보이지만 기존 486/953us 두 목표 동시 충족 못하고 debt 누적 최대32.0193ms와 phase P-P32.6325667ms 회귀에 대한 해결책 아님. E02 보존, 기존 750us/T/8 보호 및 명목 누적 기한 유지. 수정한 lead를 실제로 적용했을 때 EWMA 피드백/재예약/클럭이 변하므로 screen을 실측 효과로 채택할 수 없다.

## 2. 전달 경계의 추가 선별
A52 동일 raw TimingEvents의 CSwitch opcode0x24 v5 payload에서 receiver TID13328의 NewThreadPriority byte(offset8)를 읽고 P2가 포함된 switch-in과 대조. 55386/55386 priority24, T12>.451ms 6997/6997도 24. 이는 switch-in 시 관측 동적 우선순위이지 독립 base priority 조회가 아니다. 기존 PcmClient IOCP, Pro Audio MMCSS NORMAL7 credits, R6.2 HIGH 재현 실패와 일치. WdfRequestCompleteWithInformation은 device-type default boost 사용. WDF 명시 boost는 요청 스레드에 적용되고 일반 동적 boost는 base 16–31 스레드에 적용되지 않으므로, 실제 우선순위24 관측만으로 base를 단정하지 않더라도 명시 boost 추가/무작정 우선순위 상승의 근거 부족. 이전 ready→switch-in 82.66% 및 R6.4 idle 관련성은 전원 상태 인과 증거 아님. 새 우선순위 정책/IOCP polling/affinity/power 변경, lock/credit/copy 수정 미선정. 기존 안전 보호 및 소비 계약 유지.

## 3. 기술 결정 및 대안
현행 WDF 상대 고해상도 timer는 OS 만료 지연의 영향을 받는다. Microsoft 문서의 약 1ms 지연 가능성은 최대 보장 아님. 실제 기존 trace 전체 expiry excess 최대1587.4us; 콜백 코드 최적화만으로 해당 경계를 제거할 수 없다. 그렇다고 현행 구조에서 목표의 경험적 달성이 불가능하다는 증명도 아니다. B31 등록/lock 경계 및 비울트라 실제 max/P99 개선은 미해결. 현재 자료만으로 기존 계약을 유지하며 모든 필수 목표에 직접 기여하는 통합 수정안을 선정할 근거가 부족하다. 임의 소스 변경 및 전체 2차 반복을 하지 않는다.

제품 대안:
1. 현행 WDF timer 및 IOCP 구조 유지: E02 보존; 위 phase-aware lead 가설은 기존 cap/guard 내 일부 개선 후보로만 OPEN. 클럭 부채/전달/비울트라 해결 미입증이므로 단독 통합 후보 채택 보류. 장점: 낮은 변경 범위, 기존 PCM/ABI; 단점: 관측 OS tail 유지 가능.
2. 별도 deadline 기반 공급 backend: 기존 1ms 계약, 협상 주기, 세대 등록, 실제 notify 반환 후 750us 보호, T/8 회복, P1/P2 및 ABI를 유지하는 독립 스케줄링 엔진(예: passive-level 전용 worker + cancellable event/high-res deadline wait, 짧은 국소 최종 대기 가능성 검토). 장시간 DPC spin/전역 해상도 변경 제외. 스케줄링 수명주기/동시성 및 자원 비용 증가, worker wake jitter 가능성; 현행 OS tail 개선은 미입증. 기존 범위를 넘어가는 구조 선택이므로 승인된 설계 범위를 유지하려면 기술 검토 후 실제 설계 결정이 필요하다. 기존 시험기 그대로 사용 가능 여부는 인터페이스 보존으로 판단. 공급과 별개로 consumer ready 지연은 기존 MMCSS/IOCP 한계에서 해결 가능 여부를 판단해야 하며 임의 우선순위/전원 변경은 하지 않는다.
권고: 근거 없는 R5.2 파라미터 변경이나 측정 반복보다 2번 backend의 가능성을 설계 관점에서 검토. 해당 대안도 입증된 개선은 아니다. Bit-perfect, 기존 모든 성능 기준 유지. 신규 제품 변경/빌드/실측 없음. 원인 계측 종료 상태, 2차 FAIL, 3차 및 STEP08 금지.

## 실제 검토한 자료 (2026-12-12)
- StreamEngine.cpp/h 및 PcmDelivery.cpp/consumer/PcmClient.h/tools/PcmStep04Test.cpp @ efc7ea39e14fe97080eea8a0c65f9a6271728176.
- [High-resolution timers](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers), [Timer accuracy](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/timer-accuracy), [ExSetTimer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimer), [KeStallExecutionProcessor](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-kestallexecutionprocessor), [DPC guidelines](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/guidelines-for-writing-dpc-routines).
- [WDF completion boost](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/specifying-priority-boosts-when-completing-i-o-requests), [Priority boosts](https://learn.microsoft.com/en-us/windows/win32/procthread/priority-boosts), [MMCSS](https://learn.microsoft.com/en-us/windows/win32/procthread/multimedia-class-scheduler-service).
- [기존 R6.2](R62_RECEIVER_RESULT_KO.md) @ c2e5962867d50041afd9e66cdfeb541cd6888e55, [기존 R6.4](U01_R2_R64_TIMER_CENSUS_RESULT_KO.md), [MappedArm](U01_R2_MAPPED_ARM_STAGE2_FIELD_RESULT_KO.md), [E02](U01_R2_E02_PERIOD_CACHE_DECISION_KO.md).
