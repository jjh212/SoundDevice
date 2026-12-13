# ASIO A03 — 공개 소비 계약 및 무손실 전달
[English](A03.md)

[전체 지시서](IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](SCHEDULE_KO.md). 기존 헌법·실험·복구 규범 적용. 고정 SHA, 실제 결과, 실패/OPEN 및 원자료를 한영 기록 후 독립 검증 요청.

## 목적함수
독립 소비자가 ASIO PCM을 실제 읽으며 P1→P2 전수 일치한다.
## 실행
A01 승인 transport/adapter를 구현하고 기존 ABI v1의 기존 경로/의미/크기/검증 유지. 채널 배열/샘플 원본 바이트·포맷/sequence/frame range/QPC 보존; ASIO 고유 세대와 ACX packet 의미를 혼동하지 않는다. 필요 시 승인된 별도 source metadata/adapter. 단일 consumer/source 및 epoch, credit/ownership, bounded backpressure, 취소/종료/drain, peer crash 및 권한 검증; 오류 은폐·무음 삽입 금지. 실제 host output 완료 데이터와 독립 수신 데이터를 전수 비교, 양쪽 경계 및 format/sequence/terminal 증거. 기존 측정기의 비교/분석 재사용, 실제 P2 수신 시각 확인. 기존 WASAPI 정상 소스/바이너리 불필요 변경 금지.
## 완료 기준
P01 100%, 변형·누락·중복·역순/비정상 중단0, 실제 독립 소비, 정상 종료·복구. transport/ACL 및 ABI 호환 증거. 최종 샘플을 숨기지 않고 tail 처리 기록.
