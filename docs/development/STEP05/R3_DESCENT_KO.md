# R3 하향 비교 실험 — 조건부 위상 회복
[English](R3_DESCENT.md)

2026-12-11, [R3 후보 7c3dbf2a37c40a2dcf0bdb79921767a6ad54f379](https://github.com/jjh212/SoundDevice/blob/7c3dbf2a37c40a2dcf0bdb79921767a6ad54f379/docs/development/STEP05/R3_PHASE_RECOVERY_KO.md). R1/R2 성공 소스/패키지 동결. R2 기존 build tree의 44개 blob 및 unsigned SYS/INF 해시 검증 후 별도 트리에서 StreamEngine.cpp와 PcmDelivery.cpp(진단 로깅)만 교체. driver 증분 빌드/서명 1회. 동일 신로직 tester dd5c1df9a24d427e3138ea185a0810b438fcc1a0, SHA256 6042D3899AAD627ED49EF193CAE1742413F0E7660CF55F32BAD7A8F0755F0392 재사용, 사용자 모드 빌드 없음. 기존 설치 원본 복구.

기존 확정 순서 72→68→64→60→56→52→49→48, 10/10/10/60초, Acer X34 P AMD DP 공유모드 YouTube 및 동적 실사용 부하. 49 통과 후 48. 최초 협상/PCM/진단 필수 gate 실패 시 중단. PCM 무결성 100%, 정상 종료, Branch13=0 유지. 클럭/지터/지연/자원 측정은 하향 gate 아님. 신규 Branch55 횟수와 회수량 기록; Branch53 보정량 합 - Branch55 회수량 합과 실효 drift 비교. 650us/T/8은 실험값. R2 대비 성능 회귀 및 52 실패 해소 여부 검증. 실시간 제품 채택 및 ACX presentation position 연속성은 별도, 실제 Windows 빌드/동작 미검증. 결과/산출물 등록.
