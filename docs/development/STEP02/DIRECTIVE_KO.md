# Sound Device — STEP 02 구현지시서
[English](DIRECTIVE.md) | 한국어

## 목적함수
**기존 E02 드라이버단 PCM 직접 취득을 제품에 적용하고 정상 취득 기능을 완결한다.**

## 상위 규범 및 확정 신원
저장소 jjh212/SoundDevice, 브랜치 `codex/e02-product-development`. [전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [개발 일정표](../../E02_DEVELOPMENT_SCHEDULE_KO.md) · [헌법](../../../AGENTS_KO.md).
기존 STEP 01 진행 승인에 따른 개정 지시이다.

## 반드시 활용할 것
기존 E02 성공 소스 `e9f17440b470903353c3358d7d1b35f9d2e2d28f`, 독립 재검증 `2725fdc602c4256a4f9cf46115e6e9176df09e39`, [STEP 01 진행 승인](../STEP01/PROGRESSION_KO.md), R20 72 frames 성공 증거, 기존 ACX 렌더 엔드포인트 및 `CRenderStreamEngine::ProcessPacket`.

## 구현·확인 범위
제품 소스에서 기존 정상 취득 구현과 실제 P1 경계가 보존되어 있는지 확인한다. 이미 요구를 충족하면 소스 변경·재빌드·재시험 없이 근거를 제출한다. 부족한 취득 연결이나 직접 결함만 수정한다. 실제 포맷, 정확성, 연속성 및 기존 성능의 유효 증거를 활용하고 변경된 경로 또는 필수 미확인 사항만 실제 확인한다. 종전 공유 취득 강제 [지시 원문](https://github.com/jjh212/SoundDevice/blob/a43591c6f8e9b29d1228fc215ac8ef0a6980bd88/docs/development/STEP02/DIRECTIVE_KO.md)은 역사 기록으로 보존한다.

## 금지사항
공유 모드 강제, 모든 포맷에 72 frames 강제, 기존 Loopback 회귀, P1→P2 전달 선행 구현, STEP 01 원자료 재생성 금지. 전체 구현지시서의 공통 금지 및 보존 규범을 유지한다.

## 완료 조건
실제 P1 취득 경계·정확성·연속성·포맷·기존 성능의 유효 근거 확인; 부족한 연결만 수정; 공유 모드 강제 없음

고정 제품 SHA, 실제 변경 또는 변경 불필요 근거, 자체검수·실제 확인 결과 및 잔여 결함을 GitHub에 등록하고 독립 검증을 요청한다. 단계 진행은 검증자가 결정한다. 기존 유효 증거 활용, 실제 미검증 PASS 금지. 시간 예산은 별도 일정표에서 관리한다.
