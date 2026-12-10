# R3.1 종료 결함 수정 후 하향 재개
[English](R31_DESCENT.md)

2026-12-11. [종료 경계 수정 후보 057b907c4f9f431017ba1eee927199083c9dd5f2](https://github.com/jjh212/SoundDevice/blob/057b907c4f9f431017ba1eee927199083c9dd5f2/docs/development/STEP05/R3_TERMINAL_FIX_KO.md). 동결 R3의 44개 build tree blob 및 unsigned SYS/INF 검증 후 새 트리에 복사. driver 변경은 PcmDelivery.cpp의 동일 소유자/유효 출력 길이/종료 상태 RECEIVE 취소 일관성 1건뿐. StreamEngine.cpp/h는 R3 그대로. 별도 시험기 36ff15506bacfbf155b1283d07ad015a3e141513는 원문 오류 및 종료 실패 시 P1/P2 비교 보존, 정상 gate 불변. 기존 시험기와 드라이버 각각 한 번 빌드, 기존 시험 서명자 사용, 원래 설치 복구. R3 성공 패키지 및 원자료 보존.

재개 순서 64→60→56→52→49→48, 10/10/10/60초 각 단계, 최대 24회/540초 명목 신호. R3의 72/68 통과 재실행하지 않으며 R3.1의 해당 단계 회귀 승인으로 해석하지 않음. Acer X34 P AMD DP 공유 YouTube 및 동적 실사용 부하. 협상·PCM·종료·진단 gate 첫 실패 중단. 클럭/지터/지연 측정은 판정과 분리, B53/54/55 기록. R3 기존 오류 Win32 미기록으로 정확 원인은 아직 가설, 수정 후보 실측 검증 필요. Windows 실제 빌드/실행 미수행. 결과/산출물 등록.
