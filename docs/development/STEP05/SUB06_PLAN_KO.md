# SUB06 — 44 frames 클럭 선별 계획
[English](SUB06_PLAN.md)

2026-12-11 KST. SUB05 기준 driver `68b362779b4149eb4e4b9eee56f12ed606ab7575`, SUB06 후보 `406a45e1a1c1822656d1c790e7a4693153286e89`. 비교 결과 StreamEngine.cpp 1행 변경(1+/1-). 기존 제품 및 SUB05 보존.

목적: 48k PCM16 stereo exclusive/event 44 frames에서 기존 7500HNS floor를 6500HNS로 조정하면 실시간 공급률이 개선되는지 확인. 6500HNS는 R3 선례이며 44 frames 안전성은 미검증. 적용 조건은 기존 lowFrameCandidate 및 packet size 176B; 포맷 확장 시 별도 검토. 기존 보호/PCM/ABI/credits7/MMCSS 유지.

기준: SUB05 44 10초, 480084 exact, B13=0, 43139.7387164Hz, drift 1126.5194ms, jitter P99/max .309033333333/.679733333333ms, B56 1126.729ms, B55 .6441ms. 목표 48000Hz, 절대 drift 및 jitter 감소, PCM/metadata/sequence 전수 일치와 정상 종료 필수. 10초 1회, 동일한 별도 출력 및 부하 조건 기록. 실험 선택은 단일 후보의 관측 비교이며 전역 최적/제품 승인 아님. 실패 시 추가 하향 시험 없음. 실제 빌드, 실행, 설치 및 결과 미확인. 실행 스크립트 등록 요청이 차단되어 현장 실행 미준비. 승인된 빌드/시험 환경과 기존 안전·복구 규범을 유지한다.
