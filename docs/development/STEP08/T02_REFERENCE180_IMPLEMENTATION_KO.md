# STEP08 — T02 DJMAX 미실행 및 앱 직접 지정 공유모드 180초 독립 참조 시험 준비
[English](T02_REFERENCE180_IMPLEMENTATION.md)

2026-12-14 KST. [T02 지시](T02_APP_SHARED_DIRECTIVE_KO.md) 56c51e7ea543140a0d30d82e05fff9a7b1cdc811. 기존 [STEP08 전체 지시](DIRECTIVE_KO.md) L32/L69: 테스트 서명 상태 안티치트 게임 시험 및 우회 금지, 허용된 독립 프로그램으로 경로만 확인.
DJMAX RESPECT V의 공식 Steam 공지(https://steamcommunity.com/app/960170/announcements/, 2026-12-14 확인)는 XIGNCODE와 게임 클라이언트의 동시 실행을 명시한다. 따라서 현재 테스트 서명 환경에서 DJMAX 실제 시험은 NOT_TESTED_ANTICHEAT. 제품/게임/안티치트/Windows 보안 설정을 변경하지 않으며 게임 실행을 요구하지 않는다. 독립 참조 시험의 결과를 DJMAX 호환성 PASS로 승격하지 않는다.

## 제품 및 시험 범위
FirstRelease15 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, signed SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC, INF 63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082, CAT BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F 재사용. 기존 signer 및 복구 패키지 검증 유지. 제품 소스/빌드/재서명 없음. 기존 signed package 없거나 신원 불일치하면 대체 빌드 없이 중단. T01 잔여 미검증 항목 보존.
Windows 기본 출력 Acer X34 P (AMD High Definition Audio Device) 유지, 독립 시험 프로그램이 Sound Device를 직접 지정하여 실제 WASAPI shared InitializeSharedAudioStream으로 997/1499Hz 비보호 참조 신호 재생. 최초24bit/48kHz, 공간 음향 OFF, 기존 1ms 선언 및 rate별62/68/125/136/250/272/500/544f 자동 매핑 유지. 180초. DJMAX v2.811.9252, 버퍼64, 음량10%, 백그라운드 재생/연주음 ON 설정은 실제 게임 시험 미실행으로 적용/검증되지 않음.

## 변경 및 검수
- 기존 FirstRelease 관측기 기반 별도 테스트 소스 PcmAppShared180Test.cpp, 882e319cbeca204af8953c385c61e6cc0216f860/blob36bd6ca3708aea8e103a2a59d19c7fdc2f5237bc. 180초, 명시적 대상 shared requester 활성, Chrome/기타 대상 세션 제외, Acer 기본 console/multimedia endpoint의 read-only before/sample/after 검사 및 실제 포맷 전환 자동 요청/복귀. 기본 장치 설정 직접 변경 없음. 기존 P1/P2 전수 비교, mapping, P02~06, ESC, ARM, B32 원자료 및 전환 기록 유지. endpoint 샘플은 연속적 전수 증거가 아니며 최종 mixer identity 및 실제 시작 PCM slot0 유효성은 별도 근거 필요.
- 기존 실행기 재사용형 Run_STEP08_T02_Reference180.ps1, 8e2e4d4dee4d64e4462b0772ca2a426ba6fbd41b/blob0108ccaf9ed96d35d6ec4cd1d172475dbb212130. 기존 제품 signed package 고정, user-mode observer만 필요한 빌드, 기존 복구·native7z. 설치 직전 일반 프로세스 이름에 DJMAX/XIGNCODE 관련 흔적이 있으면 설치 금지. 게임 종료는 정상 UI로만 하며 자동 종료/메모리 검사/우회 없음. 이름 검사 자체는 완전한 안티치트 탐지 증명이 아님. 기존 동시 실행/미복구 방지 유지.
- Git 비교에서 제품 기존 파일 변경 없음, 신규 테스트 소스와 실행기만 추가. 정적 source pin/period/role/서명 재사용 확인. Windows 빌드 및 실측 미수행. 

## 실행 및 판정
게임을 정상 종료하고 Acer를 기본 출력으로 유지한 상태에서 단일 명령. 자동 시험 신호 준비→기존 드라이버 로딩 및 안내→Sound Device 포맷 설정 완료 Enter→180초. 게임 재생 타이밍/추가 입력 없음. 관측 중 지원 포맷 자유 변경은 같은 시험으로 기록하며 미발생은 미검증. 이 대체 경로에서는 독립 프로그램이 재생을 자동 관리하므로 실제 DJMAX 선행 재생 단계는 적용 불가. D:\SoundDeviceLab\STEP08_T02_Reference180 결과. 실제 측정의 P01, 정상 공급/매핑/라우팅과 전환을 검토; P02~06 별도 gate 금지. 실제 DJMAX T02는 미실행으로 유지, 제품 수정은 하지 않았다.
