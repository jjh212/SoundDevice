# STEP05·06·07 — R6.4 타이머 해상도 연관성 검증 및 공급 지연 원인 분리 지시
[English](U01_R2_R64_TIMER_DISPATCH_EVIDENCE_REVIEW.md)

2026-12-12 KST. [제출 분석](U01_R2_R64_TIMER_DISPATCH_EVIDENCE_KO.md) @ 928de4b7e76ca59c2d69eb667a139048990140b1. 시간축 단서 인정, 인과 미확정. 기존 네 목적함수 및 일괄 수행 권한 유지. 새로운 중간 승인 없음.

## 독립 확인 및 한계
실제 Git 보고서, DispatchWindows.csv 6행, 기준본 deadline 분석, R64 timeline 기록 및 기준 소스 StreamEngine.cpp L245–254 직접 대조. HighGap 4건 1961.4–2046.8us, 정상 1083.3–1083.4us. 네 건 모두 중간 coarse request(10000/15000HNS), 동일 CPU fine request 미관측; 정상 비교 2건 fine request. receiver Ready→run 7–56us는 P1 발생 후이므로 해당 P1 gap의 직접 원인 아님. 제출 ZIP/ETL 자체는 이번 검증자가 직접 읽거나 재해시하지 않았으며 위 값은 등록 파생자료 대조. 선택된 6개 비교이며 실제 180초 실패 사건의 ETL 아님. 요청값≠실제 clock resolution≠특정 timer expiration. CPU와 thread 역할/정렬 한계 유지. 4/4 대 0/2를 전체 확률이나 인과로 해석 금지. one-shot 만료 또는 pending timer 변화가 해상도 요청 변화의 원인인 역방향 설명도 배제 못함.

기준 제품은 이미 WDF high-resolution one-shot, AutomaticSerialization TRUE, parent m_Stream. Microsoft 공식 문서 확인: OS가 필요한 경우 동적으로 clock resolution 조정, relative high-resolution timer도 지연 가능. AutomaticSerialization은 parent synchronization scope None이면 무효. ExSetTimerResolution은 시스템 전역 영향 및 power 처리 deadlock 위험. 참고 https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers , https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/ns-wdftimer-_wdf_timer_config , https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimerresolution .

## 계속 수행
기존 ETL/추출 자료에서 가능한 범위로 전환 요청 전체 구간과 정상/지연 분포를 대조해 선택 표본 편향을 제거한다. CPU/시간 정렬, 요청 방향, 재요청 여부, 선행 P1 및 B58 등 조건을 구분하고 정상 구간의 coarse 요청, 지연 구간의 fine 유지 반례를 확인. 기존 이벤트에서 실제 timer identity 및 arm/expire/callback 경계를 해석할 수 있는지 확인한다. 없으면 확인 불가능을 명시하고 동일 자료 반복 분석을 중단한다. 해상도 전환과 timer dispatch가 실제로 관련 있는지 분리 가능한 기존 진단만 목적에 맞게 사용; 기존 일괄 권한 범위 내 구현자 판단, 추가 사전 승인 불요. 기존 자료로 확인 가능하면 신규 현장 실행 없음. 전역 해상도 고정, 인위적 tick, 전원/CPU 정책 변경, 주기 타이머로의 무근거 교체, guard/lead/debt 수치 조정 금지. 직접 원인과 기술 효과 근거 확보 시 해당 경계 개선, 기존 성공 기술 유지. B31 실제 미등록 원인은 별도 과제. 1차 생략, 2차 합격 전 3차 금지, 복구 안전조건 유지. 본 검토는 기술 성공 판정이 아니며 제품 소스 변경 없음.
