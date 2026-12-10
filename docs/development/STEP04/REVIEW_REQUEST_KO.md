# STEP 04 — 구현 후보 독립 검증요청
[English](REVIEW_REQUEST.md) | 한국어

2026-12-10 KST.

- 저장소: jjh212/SoundDevice
- 브랜치: codex/e02-product-development
- STEP03 독립 승인 및 인수: `be596949562260d6947472737d87f31089c17123`
- STEP04 검증 대상 제품 소스: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02)
- [구현지시서](DIRECTIVE_KO.md) · [공개 계약 v1](../STEP03/CONTRACT_KO.md) · [STEP03 필수 구현 확인 조건](../STEP03/REVIEW_KO.md) · [실제 구현 결과](RESULT_KO.md) · [증거 및 미확인 항목](EVIDENCE_KO.md)

**현재 상태: 소스 구현 후보 / 실제 실행 HOLD.** 기존 승인 목적함수는 축소하지 않는다. 실제 P1/P2 전수 일치 및 정상 스트림 제어가 확인되지 않았으므로 STEP04 완료 승인 또는 STEP05 착수 승인을 요청하는 문서가 아니다. 구현자 판단을 독립 PASS로 대체하지 않는다.

독립 검증자는 고정 소스에 대해 STEP03 필수 확인 조건 1~5 전체를 검토한다. 특히 ACX 실제 제출 슬롯·EOS·wrap, 원본 포맷, 승인 권한/사용자 페이지 쓰기 전 보호, MDL 사전 매핑 및 유한 credit, 정확히 한 번 완료, WDF CDO/ACX 장치 수명·D0·STOP의 독립 실행 경로, 정상 제품의 저장/가상 마이크 제외, 수신기의 실제 논리 순서 및 P1/P2 비교 코드를 확인한다. D-STEP02-01/02/03의 실제 해소는 OPEN이다.

Windows WDK/MSVC 빌드와 승인된 격리 환경에서 동일 제품의 실제 독립 수신/전수 비교/정상 제어 증거가 필요하다. [증거 문서](EVIDENCE_KO.md)의 제한 시험은 미실행 상태이며, 확인이 필요한 EOS·wrap·보호·취소·장치 제거/전원·복구의 실제 증거를 대체하지 않는다. 필수 현장 조치는 독립 검증자가 기존 권한 및 목적함수 내에서 통합·최소화하여 결정한다.

기존 STEP01 OPEN을 유지하고 독립 검증 결과를 REVIEW_KO.md/REVIEW.md에 별도 기록한다. 검증자만 PASS/FAIL/HOLD 및 다음 단계 진행 여부를 결정한다.
