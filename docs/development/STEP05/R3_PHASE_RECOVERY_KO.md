# R3 — 조건부 위상 회복 및 단간격 제한 후보
[English](R3_PHASE_RECOVERY.md)

R2 동결 aa05ff5a9a7ef228bbd61ad2058dec2903354301, [R2 결과](https://github.com/jjh212/SoundDevice/blob/54c50804e5ec813ef1885dbc20dfdf24e84235ae/docs/development/STEP05/R2_DESCENT_RESULT_KO.md). 56 PCM 4/4, 실효 47296.129Hz, drift 892.905ms ≈ Branch53 누적 893.349ms. 52 실패는 직전 notify 간격 .5690ms, P1 .5802ms, .5417ms 반주기 제어 후에도 중복 raw662. 실제 OS refill 완료/소유권 미입증.

R3 render 미래 기한 분기만 변경. R1 overdue 보정 그대로 유지. 명목 주기 T>=1ms에서 floor=max(ceil(T/2),6500HNS), 그 미만 기존 반주기 유지. 절대 기한이 floor보다 빠르면 R2와 같이 예약만 연장, m_GlitchAdjust 누적 없음(54). 기한에 여유가 있고 기존 보정 부채가 양수이면 min(부채, 기한-floor 여유, floor(T/8)) 만큼 m_GlitchAdjust와 예약 절대 기한을 함께 감소(55). 최소 미래 기한 now+1 HNS. 단일 예약, PCM 승인/전달/포맷/보호/ABI/기존 capture 불변. 650us와 T/8은 구현자 선택 실험값, 보장된 하한 아님. 신규 PCM 버퍼/복사/대기 없음. Branch55 성공 중에도 기록, Branch53 발생량 합 - 55 회수량 합을 실측 drift와 비교. R1/R2 source/package 유지. 클럭 회수에 따른 순간 위치 진전 및 기존 overdue 위치 후퇴/정확성, WDF wake, 52 충돌 방지, 유효 rate 모두 실측 미검증; ACX 위치 단조성은 기존 시험기 직접 계측 없음. 과거 R09/R10처럼 느린 공급을 성공 제품으로 간주하지 않음. PCM 하향 gate와 성능 평가 분리. Windows 빌드/실행/독립 승인 없음.
