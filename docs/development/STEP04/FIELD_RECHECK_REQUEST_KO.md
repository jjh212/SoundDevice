# STEP04 — 확정 명칭 적용·최소 시험 준비 독립 재검증 요청
[English](FIELD_RECHECK_REQUEST.md) | 한국어

2026-12-10 KST. jjh212/SoundDevice / codex/e02-product-development. 인수 `0754e875c447d1fe475633b65c690dd4c87846f4`, 고정 제품 [`519c78c05c3fd7150df8f7b303c9487e4e9e4275`](https://github.com/jjh212/SoundDevice/commit/519c78c05c3fd7150df8f7b303c9487e4e9e4275), 스크립트 [`8efcf18130942add0a6cbbc9665539b5ea0d88fd`](https://github.com/jjh212/SoundDevice/commit/8efcf18130942add0a6cbbc9665539b5ea0d88fd) (blob `fde5628c1e50bd0513f9b4f42191de6f4b7bbef1`).

**[구현 결과·자체검수·단일 현장 실행 명령](FIELD_MINIMUM_KO.md)**

[NAMING](NAMING_KO.md), [FIELD_SCOPE](FIELD_SCOPE_KO.md)에 따라 확정 명칭을 소스에 적용하고, 기존 이중 빌드를 단일 합성 시험 빌드 및 기존 산출물 재사용으로 축소했다. 검증자는 실제 변경 3개 및 내부 식별자·기존 PCM/ABI·비교 gate 보존, 단일 빌드/소스/시험 호출, 캐시 신원·시험 서명·실제 표시 확인·설치/복구 전제와 원자료 보존을 직접 확인한다.

Windows 빌드, PowerShell 실행, 실설치 표시, 실제 P1/P2 및 정상 제어 미확인. 기존 HOLD 및 OPEN 유지. 이전 이중 빌드 명령과 새 현장 명령 모두 현재 실행 승인 없음. 검증자가 개정 절차 승인 후 단일 현장 명령을 제공한다. 별도 명칭 빌드·일반 제품 통합 빌드·설계자 반복 작업 없음. STEP09 최종 빌드/패키징 및 STEP10 최종 표시 확인 유지. STEP04 목적함수 완결 및 STEP05 진행 승인 요청이 아닌 소스·준비 재검증 요청.
