# R2 하향 비교 실험 — 비재귀 완료 간격 제한
[English](R2_DESCENT.md)

2026-12-11, [R2 후보 aa05ff5a9a7ef228bbd61ad2058dec2903354301](https://github.com/jjh212/SoundDevice/blob/aa05ff5a9a7ef228bbd61ad2058dec2903354301/docs/development/STEP05/R2_COMPLETION_SPACING_KO.md). R1 성공 소스/패키지 동결, 44개 R1 build tree blob과 unsigned SYS/INF 해시 검증 후 별도 트리 복사, 변경된 StreamEngine.cpp/h 및 PcmDelivery.cpp(합성 진단만) 3개 반영. driver 증분 빌드/서명 1회, 기존 64 실패까지 실행한 정확히 동일한 신로직 tester dd5c1df9a24d427e3138ea185a0810b438fcc1a0, SHA256 6042D3899AAD627ED49EF193CAE1742413F0E7660CF55F32BAD7A8F0755F0392 재사용. 사용자 모드 빌드 없음. 원래 제품 설치 신원 확인 및 복구, R1 패키지 그대로 보존.

기존 설계자 확정 순서 72→68→64→60→56→52→49→48, 10/10/10/60초, Acer X34 P AMD DP 공유모드 YouTube·실사용 동적 부하. R2에서 72/68 회귀 확인 포함. 실제 협상 및 전수 PCM 정확성/정상 종료, Branch13=0, 합성 진단 증거를 단계 gate로 유지, 과거 클럭 합격 기준 없음. Branch53 및 Branch54 횟수, 40/41 저프레임 토큰 관측, 클럭·지터·지연·자원 원자료 기록. 첫 실패 중단. 0.5T는 연구 후보, 장기간 실제 샘플레이트 저하 여부 및 위치 보고는 별도 평가. 48 협상 실패는 PCM 실패와 분리. 결과/산출물 신원/공개 가능 증거를 기록. Windows 빌드·실측 미수행; 별도 후보, 제품 승인 아님.
