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

## A01 최종 설계 승인 및 A02 착수 — 2026-12-14 KST
설계자 확정: "DSDPCM은 Proprietary 라이선스를 채택". D1 Proprietary, D2 독립 ASIO 취득·공급 구조, D3 ASIO/WASAPI 선점유 유지 정책 모두 확정. A01 설계 PASS, A02 착수 승인. 이전 HOLD 및 미결 표기보다 본 결정 우선. 라이선스 선택 승인과 계약 체결/실제 사용권 검증은 구분한다.
- A02 첫 작업으로 공식 Steinberg SDK 2.3.5 원본, SHA256, 최신 계약/사용 지침과 적용 권리 확보·확인. 적법한 내부 개발 허용 범위에서 진행하며 양측 계약 서명 대기만으로 내부 개발을 중단하지 않는다. 실제 권리 확인 전 SDK 소스 반입·사용 금지. SDK 원본/권리 제한 코드 및 미허용 산출물 공개 금지; 외부 배포는 계약 체결 및 배포 권리 확인 후. 개인 계약 신청/서명은 설계자 본인 수행 사항; 구현자가 신청 양식 및 공식 경로를 준비하고 필수 조치만 요청. 계약 체결 완료로 표시하지 않는다. 공식 원본 접근 불가 또는 권리 불명확 시 원인과 적법한 대안을 보고하며 SDK 비의존 작업은 계속한다.
- Native x64 in-proc DLL/COM, DSDPCM (Sound-Device), 초기 stereo PCM32LE, 실제 호스트와 SDK에 따른 버퍼 완료 소유권(P1), prefill/terminal tail, callback/position/QPC, 정상 생성·시작·정지·재시작·해제 검증. 실제 32/64/68/72f 후보를 A04에서 시험할 수 있게 설계; 강제 협상/미지원값 PASS 금지. 기존 WASAPI 및 ASIO P2 68f 기준 유지. P1 원본 보존과 독립 transport 연결 인터페이스 준비; A03에서 P1→P2 전수 검증.
- 기존 WASAPI 성공 소스·SYS·ABI v1 불변. A02/A03 독립 경로 우선, A06 전 승인된 점유 정책 실제 집행. 기존 SYS 변경의 포괄 승인 없음. 기존 헌법, 복구·서명·증거 규범 유지. 단일 실행/설정 시간 제한 없음, 불필요한 승인 관문 추가 금지.
- 결과는 한영 문서와 고정 SHA로 제출. A02 실제 Windows 빌드/호스트 로드/P1 소유권 및 PCM 증거, 실패·OPEN 포함. 이번 승인 자체는 제품 변경, 라이선스 체결, 실측 또는 성능 PASS가 아니다.
