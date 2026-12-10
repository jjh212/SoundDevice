# R4 — 52/49/48 frames 계속 탐색 및 3축 평가
[English](R4_DESCENT.md)

설계자 2026-12-11 확정: 비트퍼펙트 100%, 공급 연속성, 정상 종료를 절대 제약으로 유지. SNR/THD/SINAD 별도 측정 제외(동일 PCM에 대한 중복). 고음질 측정치>지연, 미디어 균형, 울트라/저지연 지연>측정치. 모드 선정 보류, 독립 3축 정렬: P1 절대 주기 편차 P99(보조 P95/max/2T 초과), 클럭 절대 ppm/종점 drift 및 first P1 기준 위상 peak-to-peak(순간 변동 폭), 실제 최소 negotiated frames(보조 T01/T12/T02). 10초/60초 분리, 정상 4/4만 후보, 부하 비통제 및 버전 구분. clock 최종 수치 허용한도 미확정. [초기 60초 표](evidence/FRAME_AXIS_60S.csv).

R3.1 057b907c4f9f431017ba1eee927199083c9dd5f2 동결. R4 92530230541c729a2b836e88b392f93f8de43cc5. 52/49/48에 해당하는 render bytesPerSecond=192000, packet bytes=208/196/192 한정(동일 산술조건 타 포맷도 가능, 포맷 확대 검증 필요). R3.1 52 T4 .6918ms 간격에서 B13 충돌, B53 누적2386.7912ms, B55 회수947.4891ms, drift1439.3048ms. R4 실험값 0.75ms notify-return floor; overdue에서는 full T를 추가하는 대신 max(lastNotify+7500 HNS, now+1 HNS)로 단발 예약, 실제 증가량만 부채에 누적(B56). R3 회수량 T/8, B54, PCM/종료/보호/ABI 그대로. 56 이상 기존 R3.1 스케줄링 유지. B56은 정확한 추가 HNS(주기 추가 금지), B53+B56-B55와 drift 비교. .75ms는 실험값, 회수 여유 감소 가능, 충돌 방지/클럭 보장 아님. 최초 RUN/notify 시계 불가시 기존 R3.1. 

52→49→48, 10/10/10/60, 최대 270초, 49 성공 후 48. 실제 48 협상 불가와 PCM 실패 분리. 기존 동적 부하 동일. 44개 R3.1 소스 blob과 unsigned SYS/INF 검사, 별도 트리 복사, 2개 파일 변경 후 driver 빌드/서명 1회, R3.1 시험기 SHA256 18F1623F9E2A16525544EB1CB2C1B5B78FDE31621BE0667D801DEE3E008C4581 재사용. 기존 제품 복구, R3.1 원본 보존. 56 이상 재실행하지 않음; R4 회귀 승인 아님. Windows 빌드/동작 미검증.
