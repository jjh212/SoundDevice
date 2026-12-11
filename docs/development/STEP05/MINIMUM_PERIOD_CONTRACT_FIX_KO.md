# 설계자 결정 — 최소 주기 선언 1ms FIX
[English](MINIMUM_PERIOD_CONTRACT_FIX.md)

2026-12-11 KST. 설계자 결정: “1ms로 고정하는것이 합리적이겠다.” HQ03의 1/2/4/8/16/32/64/100ms 선언 비교를 종료하며 공통 최소 주기 선언은 10000 HNS(1ms)로 유지한다. 기존 제품 Device.cpp blob 3bb580dbe5bd34df10be5646dadb0342dda017b7의 Base/RAW/DEFAULT 세 선언값 10000 유지. 울트라·저지연 FIX 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 불변. 제품 코드·바이너리 변경 없음.

근거: [HQ03 결과](HQ03_CONTRACT_SWEEP_RESULT_KO.md), [독립 검토](HQ03_INDEPENDENT_REVIEW_KO.md), [HQ02-B 결과](HQ02B_FRAME_SCREEN_RESULT_KO.md). 4800 frames 고정 8/8 PCM PASS, 계약 상향의 재현 가능한 종합 품질 우위 미입증. HQ02-B 1ms의 jitter P99/max .587800/.659500ms, phase P-P .782800ms, abs ppm .801335; HQ03 16ms .587000/.635000ms, .895600ms, 6.093526ppm. 서로 다른 단일60초 시험으로 인과/동등성 입증 아님. Windows 보고 최소/기본 주기는 선언값과 구분; 1ms 선언에서 1.0204/10ms 관측, 현재 호스트/형식/API 한정. 실제 공유모드 호환성 미검증.

이 설계 선택에 따라 HQ04 1ms 대 16ms 추가 계약 비교는 수행하지 않는다. 16ms 등 연구 자료와 패키지 보존. 다음 연구는 1ms 계약 하의 유력 고음질 프레임 4800의 장시간/실제 DSD512 동시 부하 안정성에 집중하되 세부 일정 및 검증 승인 별도. 4800 frames/19200B 확장 계약은 연구 후보이지 최종 제품 FIX 아님. 미디어 프레임 보류. 독립 검증의 원자료 재현 및 최종 제품/모드 승인 HOLD, 통합 지연 기준 미충족 사실 보존. 설계자 계약 결정은 독립 제품 승인 대체 아님.