# SUB01~03 — 1ms 미만 계약 가능성 탐색
[English](SUB01_NEGOTIATION.md)

설계자 승인: 48kHz 16~32 frames(0.333~0.667ms) ASIO 상위 버퍼 주기 수준 도전. 52 frames 기존 우선 울트라 후보 및 R1~R5.2 동결. [보존 인덱스](FROZEN_RESEARCH_INDEX_KO.md).

별도 브랜치 codex/e02-subms-negotiation, 후보 cd823a6ab37c3ca60fba4e5f122e4b097e2a93ac, R5.2 driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 기반. Device.cpp의 3개 10000 HNS→2500 HNS(0.25ms) 선언만 변경, RAW/DEFAULT 및 MinPacketPeriod. 나머지 driver 43 blobs 동일. 1ms 미만 실제 허용 및 Windows 최소 주기는 미확정; 이 값은 탐색용 구현자 선택, 실제 최저 안전 동작 보장 아님. 기존 타이머/PCM/스케줄링 전혀 변경 없음. 제품 승인 금지. 별도 SubMsNegotiation.cpp 시험기: 기존 endpoint topology/format/activation 재사용, 새 entry point는 identify-only/negotiate-only만 허용, GetDevicePeriod, IsFormatSupported, exclusive/event Initialize, GetBufferSize. alignment 실패 때만 재활성화/정렬 재시도 및 HRESULT/요청값/실제값 기록. Start, P0 제출, P1/P2, ARM/ETW, PCM 장기 시험 없음. 기존 원제품(1ms, 실제 52 R5.2 binary가 아님) 대조 및 후보 각각 52,49,48,40,36,32,24,16,12의 9회 초기화; 모든 계약 거절도 유효 연구 결과, PCM PASS로 기록 금지. GetDevicePeriod 실패/기록 불완전/신원 불일치 중단. 기존 R5.2 cache 복제 44 blobs 검증, 새 probe 1회 build, driver 1회 build/sign, 기존 장치만 업데이트, 원제품 복구 확인. 기존 signer/trust/30분 여유, 시스템 설정 변경 없음. 현장 build 및 실행 전. 저프레임 타이머 회복 후속은 협상 결과에 근거해 별도 설계.
