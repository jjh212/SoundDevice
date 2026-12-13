# ASIO A02 — Native ASIO 드라이버 및 직접 취득 구현
[English](A02.md)

[전체 지시서](IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](SCHEDULE_KO.md). 기존 헌법·실험·복구 규범 적용. 고정 SHA, 실제 결과, 실패/OPEN 및 원자료를 한영 기록 후 독립 검증 요청.

## 목적함수
정상 ASIO 호스트에서 Sound Device를 선택하고 실제 출력 PCM의 유효 취득 경계를 확보한다.
## 실행
승인된 SDK/설계를 적용한다. 필요한 x64 DLL/COM, 등록/해제, 이름/CLSID, init/exit, channel/rate/type/buffer/latency query, create/disposeBuffers, start/stop, callback, sample position/timeInfo, outputReady 지원 계약을 구현. 지원하지 않는 호출에 정당한 오류 반환. 실제 SDK 계약으로 buffer generation, host 쓰기 완료, memory lifetime 검증; 콜백 중 무제한 대기/할당/로그/디스크 쓰기 제거. 안전한 bounded buffer 및 정상 스케줄링. 비보호 기준 PCM, 실제 host 로드 및 출력 취득, 생성/중지/재시작/해제 반복에서 crash·stale buffer·잘못된 읽기 없는지 확인. 타 드라이버 등록/기존 WASAPI 변경 금지. 필요한 경우 기존 등록 복원.
## 완료 기준
실제 Windows 빌드/로드, 호스트 협상 및 P1 데이터/시각·소유권 증거, 정상 종료/해제, 기준 PCM과 취득 비교 가능한 결과. 단순 DLL 등록을 P01 PASS로 표기 금지. A03 연결에 필요한 인터페이스와 실패 기록 제출.

## 리듬게임 및 장치 계약 추가 — 2026-12-14
[장치 표시·ASIO 단일 점유·리듬게임 시간축 검증 규범](RHYTHM_GAME_CONTRACT_KO.md)을 적용한다. DJMAX 64f/EZ2ON 32f/128f 사용자 사례를 실제 협상과 분리하고, A01 설계·A04 계측·A05 실제 지원 앱 검증에 반영한다. 기존 WASAPI 68f FIX와 P01 절대조건 보존. ASIO↔WASAPI 선점 정책 및 ASIO 공급 버퍼 변경은 A01 설계자 결정 대상이다.
