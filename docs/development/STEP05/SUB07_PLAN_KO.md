# SUB07 — 보호시간을 고려한 타이머 예약 단일 후보
[English](SUB07_PLAN.md) | 한국어

2026-12-11 KST. 원자료 SUB06 ZIP SHA256 E2E84DA3F0D46B928AC7D32E2092E9DDE07A26B8F02DB342B77166FF4F285CD4. Boundary.csv B58 current와 P2_observations.csv acx_packet을 결합, 10MHz QPC. 전 P1 간격 10910, B58 6803개 각각 고유 packet. B58 유무별 평균 P1 간격 1.031932/1.006077ms(6803/4107). B58 패킷의 이전 P1→B58 QPC P50 .5123ms, B58 잔여 P50 .1434ms, B58→현재 P1 P50 .5131ms, 후자에서 잔여 차감 P50 .3692ms. 이는 타이머 재예약 비용 대리지표이며 실제 arm→callback 직접 측정 아님. 재예약 없는 간격도 목표 .916667ms 초과. 단일 비통제 관측의 인과관계 확정 불가.

기존 WDF high resolution relative one-shot timer 사용 확인. Microsoft Learn https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers (2026-12-11 확인): 고해상도 상대 타이머는 늦게 만료될 수 있으며 시스템 클럭 제약을 받음. 새 타이머, spin, 시스템 타이머 해상도 변경은 도입하지 않는다.

후보 26e0b3f786466e613190d2805dde4b851b06fd99: SUB05 7500HNS guard 복원, 기존 R5.2 lead를 176-byte lowFrameCandidate에서만 guard 이전 예약이 되지 않도록 제한. 실제 callback guard 유지, PCM/ABI/슬롯/부채정책 변경 없음. 다른 packet size 불변. 48k PCM16 stereo exclusive/event 44 frames 10초 1회, 기존 7 credits/MMCSS 및 유튜브 별도 출력 조건 기록. SUB06 cache 복제, 동일 tester, 승인된 기존 시험서명/복구. 목적: B58 재예약 감소 및 실측 48000Hz 근접/Drift 감소, PCM 전수 일치/충돌 0/정상 종료 절대조건. T01/T12/T02, jitter, CPU, B54/55/56/58 비교. 실패 시 무근거 추가 파라미터 조정 금지. 제품 승인 아님. 실제 빌드 및 실행 미확인.
