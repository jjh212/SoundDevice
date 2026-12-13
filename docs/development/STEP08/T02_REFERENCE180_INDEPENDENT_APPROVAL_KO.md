# STEP08 — T02 독립 참조 공유모드 180초 시험 승인
[English](T02_REFERENCE180_INDEPENDENT_APPROVAL.md)

2026-12-14 KST. 인수 HEAD 5a4a77e6a487e69321f1aa060a320373aee6c655. [구현 보고](T02_REFERENCE180_IMPLEMENTATION_KO.md), [T02 지시](T02_APP_SHARED_DIRECTIVE_KO.md).

## 목적함수 및 판정
Sound Device를 애플리케이션에서 직접 지정한 공유모드의 정상 PCM 취득 및 무손실 공급 확인. DJMAX 실제 호환성은 NOT_TESTED_ANTICHEAT로 분리한다. 기존 안전 규범에 따른 독립 참조 경로의 180초 시험을 승인한다. 실제 DJMAX PASS나 제품 최종 합격 승인이 아니다.

## 독립 확인
- 공식 DJMAX Steam 공지 https://steamcommunity.com/app/960170/announcements/ 의 XIGNCODE 동시 실행 명시 및 기존 STEP08 금지 규범 대조. 테스트 서명 환경에서 실제 DJMAX 실행을 요구하지 않는다. 우회 금지. 프로세스 이름 확인만으로 안티치트 부재를 증명하지 않는다.
- 56c51e7ea543140a0d30d82e05fff9a7b1cdc811 대비 기존 제품 파일 변경 없음. 신규 관측기 PcmAppShared180Test.cpp(882e319cbeca204af8953c385c61e6cc0216f860/blob36bd6ca3708aea8e103a2a59d19c7fdc2f5237bc), 실행기8e2e4d4dee4d64e4462b0772ca2a426ba6fbd41b/blob0108ccaf9ed96d35d6ec4cd1d172475dbb212130 및 한영 문서만 추가. 관측기180초, 명시적 InitializeSharedAudioStream, Acer 기본 출력 확인, 독립 requester 경로, Enter 이후 관측 및 DJMAX NOT_TESTED 구분 확인. 실행기 FirstRelease15 제품3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, 기존 SYS5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC 고정 및 기존 복구/7z 경로 확인. Windows 빌드/실행/실제 서명 검증은 아직 수행되지 않았다.

## 실행 지시
게임은 정상 UI로 종료하고 Acer X34 P 기본 출력을 유지한다. 독립 프로그램이 Sound Device 직접 지정 공유 재생을 자동 준비하고 기존 드라이버 로딩 및 안내, 설정 완료 Enter 후180초 관측. 기존 6단계 중 실제 DJMAX 선행 재생만 대체 신호 자동 관리로 변경. 추가 타이밍 입력 없음. 24bit/48kHz 초기 조건 및 실제 선택 주파수 매핑 유지. 기존 관측 내 자유 포맷 변경·복귀, P01 무손실100% 및 정상 공급, 실제 대상 경로 확인. P02~06 기존 자동 수집만 기록, 별도 시험/고도화 금지. 참조 시험 정상 동작 시 추가 개발 없이 참조 경로 완료로 보고하며 DJMAX 실제 호환성 미검증은 보존. 기존 T01 미검증 항목도 유지. 참조 결과로 실제 앱 합격을 대체하지 않는다.
실제 결함만 수정. 불필요한 재빌드/재서명/승인 절차 금지. 한영 결과 및 고정 링크 제출. 검증자는 제품 및 시험 소스를 변경하지 않았다. ASIO는 별도 설계 제안이며 본 지시에서 추가하지 않는다.
