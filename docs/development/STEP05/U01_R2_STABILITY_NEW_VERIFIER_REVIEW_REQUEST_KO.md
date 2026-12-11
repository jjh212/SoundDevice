# STEP05·06·07 — 신규 검증자 인수 및 저부하 고도화 결과 검수 요청

## 목적함수
기존 성공 PCM 무손실 및 저지연 성능을 보존하면서 공급 연속성과 안정성을 확보한다. 설계자는 검증자 교체를 결정했다. 본 문서는 신규 검증자가 기존 증거와 미결 사항을 인수하고 독립 판정을 내리기 위한 검수 요청이며 신규 구현/실행 승인이 아니다.

## 확정 자료
- 저장소 jjh212/SoundDevice, 개발 브랜치 codex/e02-product-development, 인수 HEAD 54dab88f202fa7788adca58b7b0543fa47fd9ff2.
- 동결 원본 U01-R2 driver 1cc792f2c234e2e0985143571127f1b17b3d6677; C01/C02 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce.
- [구현자 저부하 실측 제출](https://github.com/jjh212/SoundDevice/blob/26ef8b889217bae1833a8491e06cbd027ec447b6/docs/development/STEP05/U01_R2_STABILITY_LOW_LOAD_RESULT_KO.md)
- [전임 독립 검토](https://github.com/jjh212/SoundDevice/blob/fd09e8f9b7f7a38b2195f32d0bd027f82337f0e7/docs/development/STEP05/U01_R2_STABILITY_LOW_LOAD_INDEPENDENT_REVIEW_KO.md)
- [전임 최종 정정 및 3차 준비 승인 철회](https://github.com/jjh212/SoundDevice/blob/54dab88f202fa7788adca58b7b0543fa47fd9ff2/docs/development/STEP05/U01_R2_STABILITY_LOW_LOAD_REFINEMENT_DIRECTIVE_KO.md)
- 원자료 ZIP SHA256 0860E30480761ADA91A62B1D22B94128C3CC7527967F01236B7AEECD0C0991BB. 원시 Stage1 표기 불변, 설계자 실제 저부하 시험 진술에 따라 2차 자료로 분류, 별도 1차 생략. RunStatus SHA256 15D6138388029B7ED82B4A1B5E7AE6814CCAD8B248D32F02E9B67C6C5761112F. 원시 exit2, normal42/45, controls3/3, RECOVERY_HOLD.

## 검수 대상
1. 기존 제출의 PCM45/45, 55,641,739 frames exact, >2T 1→4, A52 max jitter/phase 악화, A4800 P99 jitter 목표 미달, G01~05+B12/B25, B31 저부하 미관측을 원자료 및 기존 기준과 대조한다. 전임자의 독립 직접 원자료 검증 주장은 후속 문서에서 철회됐으므로 그대로 승계하지 않는다. 구현자 보고와 직접 검증을 구별한다.
2. C01/C02 후보 채택 여부 및 다음 통합 고도화 범위를 독립 판정한다. 단일 run 비교로 수정 인과 확정 금지. 기존 성공 제품 및 PCM 계약 보호, 임의 목표 완화/보호 제거 금지.
3. 복구: 보고된 원본 SYS/INF 복귀와 live endpoint 미확인, 신규 서명 복구본 미확인, 원시 HOLD 구별. 안전 복구 경로를 검토한다. 제품·시험기 변경이나 빌드·설치·실측은 현 요청 범위 아님.
4. 설계자 결정: 별도 1차 생략. 전임 최종 지시는 실패 후보의 2차 반복 및 3차 실행 금지로 변경됨. 신규 검증자가 향후 통합 보완 및 2·3차 진행 기준을 명확히 정리하여 구현자에게 전달한다. 불필요한 반복 실험과 설계자 개입 최소화.

## 현 상태
구현자는 대기 지시 이후 제품/시험기/기존 실행기 변경, 빌드, 설치, 실측을 하지 않았다. 대기 전 3차 연결 초안 Git blob 8784400ac4ff15b22fc39341cd72228c6b200d84는 브랜치에 반영하지 않은 미검증 초안이며, 현재 철회된 3차 준비 권한을 근거로 실행하지 않는다. 신규 검수 및 지시 전 전체 HOLD, STEP08 대기. 본 요청 등록은 문서만 추가한다.
