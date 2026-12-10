# R2 — 비재귀 짧은 완료 통지 간격 제한 후보
[English](R2_COMPLETION_SPACING.md)

기준 동결 R1 41f846ec8770d63bb033d272453bf32135c2b81b (72 180초×3 및 72/68 10/10/10/60 PCM 통과), 결과 [R1 하향 시험](https://github.com/jjh212/SoundDevice/blob/8414573b39ab7080d19eb7789ac73f4f3efd2aff/docs/development/STEP05/R1_DESCENT_RESULT_KO.md). 64 T3의 0.5489ms 연속 취득과 raw5876 중복, branch13=1/53=0. 과거 R08-A 비재귀 1건과 유사; OS 내부 번호 산정의 직접 원인은 미확정.

후보: render-only, 직전 실제 AcxRtStreamNotifyPacketComplete 반환 직후 QPC를 같은 HNS 시계로 기록. RUN마다 초기화. 기존 R1 overdue branch53 및 capture, 정상 명목 절대기한, PCM 등록/복사/보호/credits/ABI 보존. **아직 미래인 명목 기한**이 직전 통지 반환+ceil(T/2)보다 이른 경우에만 단발 타이머 예약을 연장. 64의 T=1.333333ms, 하한 0.6667ms; 49의 T=1.020833ms, 하한 0.5105ms. 일반 예약 연장분은 m_GlitchAdjust에 누적하지 않고 기존 절대 위상 유지. 이전 R09/R10은 49의 0.8T로 실효 rate 약 9% 저하; 이 후보는 낮은 하한 및 R1 overdue 분기 조합, 실제 평균 rate/클럭·지연·지터 검증 필수. 0.5T는 구현자가 정한 첫 실험값, 보장된 안정 하한이나 최종 규격이 아님. 짧은 간격의 발생 자체가 충분조건으로 입증되지 않았고 OS refill 완료를 보장하지 않음. WDF 기상 오차/위치 보고 영향 미검증. 신규 PCM 버퍼/복사/대기/락 없음(기존 synthetic trace lock 외 신규 없음).

Branch54 = 예약 연장량 HNS, 성공 중에도 기록. 합성 토큰 진단 40/41의 기존 72 고정 가드를 실제 48~72 후보 packet bytes 기반으로 확장; 2 슬롯 및 48k PCM16 stereo/기존 보호 가드 유지, 관측은 승인 판단에 쓰지 않음. 정상 전달부 수정 없음. Windows 빌드 및 실측 전, 독립 승인 아님. R1 성공 소스/패키지에 병합하지 않는다.
