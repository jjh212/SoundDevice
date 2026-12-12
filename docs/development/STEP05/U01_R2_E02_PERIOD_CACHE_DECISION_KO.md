# STEP05·06·07 — E02 불변 패킷 주기 계산 최적화 및 통합 후보 결정
[English](U01_R2_E02_PERIOD_CACHE_DECISION.md)

2026-12-12 KST. [기준 복귀 독립 검증 및 계속 지시](U01_R2_SUPPLY_REOPTIMIZATION_BOUNDARY_INDEPENDENT_REVIEW_KO.md) @ 4b35ee29d6b8bbd9bbdce60842345e00cc059331. 기준 1cc792f2. 기존 일괄 수행 권한과 기능 복구 계약 유지. 설계자가 부하를 관리하며 새로운 입력 절차를 추가하지 않는다.

## 구현 완료한 범위
기존 승인 E02([실험 설계](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN_KO.md))의 불변 주기 계산만 적용. StreamEngine.cpp/h 두 파일, 나머지 제품 파일 불변. 실제 MDL/포맷 검증 성공 시 period=floor(packetBytes*10^7/bytesPerSec), halfPeriod=ceil(packetBytes*10^7/(2*bytesPerSec))를 저장한다. live byte-rate 및 packetSize 일치 때만 render에서 사용; capture/불일치/미검증/실패/Free는 원래 산식 또는 무효 캐시. Allocate 진입과 Free에서 무효화. Pause/Resume은 동일 할당 geometry를 보존하며 기존 clock reset을 변경하지 않는다. GetBytesPerSecond 및 전체 누적 byte→HNS 절대 기한 수식, first RUN, B53~58, 750us guard, EWMA, 1/8T repayment, PCM/ABI/lock/credit/1ms/40표현/32매핑 유지. MappedArm을 재적용하지 않는다. 정적 모델 208 geometry(160 mapped+8 legacy/short+40 U32 aligned boundary), 5 cache/fallback 경계, low/normal 및 debt/slack 조합 49920건 일치(cache 9984, fallback 39936). 실행시간 개선 수치는 미측정. 정상 eligible render 예약에서 두 반복 나눗셈, overdue에서 한 나눗셈을 캐시 조회로 대체하되 컴파일러 생성 코드/CPU 개선은 Windows 실측 전 미확정.

## 통합 후보로 채택할 수 없는 이유
기존 원본 ZIP SHA256 F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061 재해시 일치. A4 full signal DelayObservations/Boundary 직접 대조: T12 P99 한도 초과 건수 3782/8/13/3, 현재 간격 최대 지터 한도 초과와 동시 발생 1/0/0/0. B50은 각 회차 처음 3개뿐. PcmPublish의 P1 QPC 이후 trace, request dequeue, 보호된 원본 copy, WdfRequestCompleteWithInformation(잠금 밖), IOCP dequeue 후 qpc()가 P2다. 전체 T12에서 kernel complete 경계가 없어 후기 지연을 driver/IOCP/receiver ready 분리 불가. R6.4 별도 10초의 ready→switch 관측을 이번 장기 모든 T12에 일반화하지 않는다. 기존 소비자 및 B31 보호 불변.
- A52: R5.2 early arm은 이미 최종 arm QPC를 재취득한다. 산술 감소는 callback 전 처리 비용을 줄일 수 있으나 관측 .88–.96ms 후행 지연, 실제 OS expiry 및 앞선 .18–.24ms 조기 완료를 수정하지 않는다. 3개 >2T 초과량 .0426/.0583/.0624ms 및 phase 부채 3.9233ms에 대한 개선 근거 없음.
- A72/A480/A4800: relative arm 오차 중 불변 계산 비용만 감소할 수 있다. 실제 만료 분포/최대 및 P99 개선 미입증. MappedArm의 혼합 결과를 재적용 근거로 쓰지 않는다.
- B31: 생산 callback 미진입/lock 대기 구별 불가. 미등록·stale 수용/무조건 wait 금지.

## 단일 기술 결정 요청
E02는 정확한 수식 동등성의 최소 개선 구성요소로 보존하되, 전체 2차 목표를 달성할 통합 후보로 단독 채택하지 않는다. 기존 증거로 타이머 및 완료 경계 개선의 타당성이 확정되지 않아 불필요한 새 build/sign/15분 2차를 시작하지 않는다. 선택 가능한 최소 대안은 **기존 R6.4 시간축 수집·분석 방법을 재사용한 한정 원인 계측**으로, 기존 P1/P2/PCM 측정 계약 변경 없이 A52의 actual arm/expiry/driver entry 및 WDF completion/receiver ready→IOCP 관측을 같은 시간축에 확보하고, 비울트라 실제 만료 경계를 확인한다. 기존 full Stage2 재실행 또는 동일 후보 성능 재검증으로 취급하지 않는다. 기존 trace에서 노출 가능한 경계 먼저 사용; 실제 completion marker가 없으면 추가 진단 빌드가 필요한지 별도로 판단한다. 실제 희귀 지연이 관측되지 않으면 원인 확정 불가(기간 증가 자동 반복 금지). 장점: OS 만료 전/후 및 완료 전/후 중 수정할 경계 선정. 단점: 추적 오버헤드 및 희귀 사건 미관측, Windows 현장 수행 필요. 기존 독립 지시의 기준 재실측 금지와 구별되는 제한된 원인 계측 허용 여부를 단일 결정으로 요청한다. 설계 변경, 목표 완화, 전역 해상도/전원 변경, 추가 시험기 개발, 반복 현장 실행은 요청하지 않는다. 아직 Windows 빌드/서명/실측 미수행. 2차 FAIL, 3차 및 STEP08 금지 유지.
