# STEP07 지연 보정 후보 R1 — 성공 소스 보존
[English](CLOCK_RECOVERY_R1.md) | 한국어

근거: [동적 부하 시험](YOUTUBE_180S_X3_RESULT_KO.md), 진단 기록 69d5cc05c085cda351528801eecbe6d929469717. 성공 제품 f766e19df9a11219de8543c4594bd9d0513e76e5, 60초/180초×3 성공 진단 드라이버 9fd10704f749fee5e14b91232870f0480dc52b11, 진단+시험기 기준 241fe91821a18ed6faa343e1fef3d0c042f81751 모두 동결. 수정 후보 codex/e02-step07-render-clock-recovery에서만 변경. 정상 제품에 병합/배포/설치하지 않음.

## 확인된 사실 및 판단
실제 Branch52 직후 0.0051ms 연속 완료 및 raw17220 중복 등록 충돌. 첫 콜백 당시 링에서 기대하는 현/다음 세대 신호 모두 불일치하여 이를 단순 재매핑하거나 무시할 안전한 근거 없음. Microsoft 공식 ACX 계약(2026-12-11 확인): https://learn.microsoft.com/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet — 정상 번호 관계는 current+1, glitch에서 번호 skip 가능, 이미/current packet은 late, 범위 초과는 overrun. https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming — 완료 통지 후 클라이언트가 다음 render buffer를 채움. 중복 허용·추정 세대 등록은 계약과 관측에서 도출되지 않음.

원래 StreamEngine.cpp ScheduleNextPass의 delay>=0 분기가 직접 StreamPassCallback을 호출한다. UpdatePosition은 HNS인 m_GlitchAdjust를 byte 위치에서 직접 빼는 단위 불일치가 존재한다(기존 코드의 별도 관측, 실제 재생 중단 기여 미확정). 후보는 render에서만 overdue 시 즉시 두 번째 완료 대신 기존 WDF timer를 통해 협상된 한 패킷 시간 후 재개; 시간 기준을 delay+packetPeriod만큼 재설정. 정상 음수 delay는 기존 그대로, capture 경로 및 PcmSubmit/PcmPublish/ABI/신호/credit/EOS/보호 불변. render 위치 보정은 elapsed HNS에서 차감 후 byte 변환. Branch53 진단은 기존 초과 delay 기록. no new allocation/copy/wait. 명목 72×48k period=15000 HNS, 관측 초과 8447 HNS에서 adjustment 증가 23447 HNS, 새 상대 timer -15000 HNS. 실제 WDF timer 정확성/ACX 위치 연속성은 미실증.

## 후보 상태 및 제한
보정 때 가상 재생 클럭의 일시적인 지연/위치 재기준화 가능, 과부하 반복·resume/position monotonicity 및 ACX 협상 영향 미검증. PCM 절대조건 및 최대 지연 목표와 실제 부하에서 비교할 후보이지 이미 해결한 제품 아님. 기존 보호/invalid submission fail-closed 유지, 중복 검사 삭제나 누락 프레임 합성 금지. 실제 Windows 빌드 및 실행 미수행. 후속 최소 검증은 동일 48k/72 기준 정상 및 동적 부하, branch53 관측 시 exact sequence·position·latency·clock 확인; 이전 성공 패키지 그대로 복구. 다른 포맷/전환 검증은 통합 일정 유지. 설계 변경/독립 승인 대체 금지.
