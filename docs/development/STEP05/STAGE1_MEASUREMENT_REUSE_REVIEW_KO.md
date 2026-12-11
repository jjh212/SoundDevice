# STEP05·06·07 — 재사용 대응 독립 검토 및 제한 범위 구현 재개 승인
[English](STAGE1_MEASUREMENT_REUSE_REVIEW.md)

2026-12-11 KST. [구현자 대응](https://github.com/jjh212/SoundDevice/blob/a9c52bc4319c1c9ab0f0fd833b77a58ed1f15db6/docs/development/STEP05/STAGE1_MEASUREMENT_REUSE_RESPONSE_KO.md), [재사용 지시](STAGE1_MEASUREMENT_REUSE_MATRIX_KO.md). 연구 후보 23cb2db62b1b3050189684434ecc3b778bc15911. 대응 제출은 한영 문서 2개만 추가, 후보 HEAD 보존. HQ04 tester, 현재 tester, E02 common, PcmClient.h, SaveData.cpp, HQ04/R52/R62/STEP04 runner 및 E02 기존 trace 분석 소스 10개 blob 직접 확인, 제출 SHA 일치.

## 판정 및 범위
1. 기존 취득/공급/기준신호/ETL/비교/협상/클럭/자원/실행기 재사용 대응 적합. 기존 계측기나 소비자 재작성 및 프레임 재탐색 금지. 기존 후보 보존.
2. 기존 HQ04/R62 T01/T12/T02 및 phase 후처리 실행 원본 미확보는 인정. 원본 추가 탐색을 구현 재개의 선결조건으로 두지 않는다. 이미 있는 Submissions.csv/P2_observations.csv/P1.etl 및 확정 정의를 그대로 사용. 현재 tester delayQuantile/writeDelayMetrics 및 phase 추가는 기존 계측의 후처리 통합으로만 제한 허용; 불필요한 공통화/재작성/별도 측정기 금지. T01/T02 실제 signal frame 가중 higher, T12 전체 record higher, clock 기존 jitter index 유지, phase full-signal P1 relative nominal, tail 규칙 유지. 검증자는 weighted higher rank의 산술 동등성을 전개 표본과 비교한 소규모 합성 케이스 875/875 통과(소스 알고리즘 산술 검산이며 C++ 빌드/실측/과거 raw 재현 아님). 실제 과거 원자료 동등성 HOLD, 접근 시 오프라인 비교; 재실험 금지. 현재 산출 추가의 제한적 사용 승인과 실측 최종 채택은 구별.
3. 정상 control/STOP/재개는 PcmClient.h 및 기존 runner 그대로 사용. runIdleControls 및 runNoCredit의 malformed IOCTL/8·9 credit/정확 cancel/no-repost/의도적 fault prefix 직접 시험은 정상 API가 막는 시험에 한정하여 허용. 불필요한 전면 리팩터링 금지. ControlRequest의 pending storage 실제 completion까지 보존, 안전 종료/복구 및 단일 completion 확인. no-credit P2는 STOP 이후 관측이므로 성능 지표로 사용 금지. 기존 정상 exactNormal 완화 금지. 현재 미검증 actual EOS/active cancel/power/release/reconnect 및 이전 결함은 승인된 F-03/C09 범위 내에서 실제 증거 확보; 가짜 EOS 금지.
4. 남은 작업은 실제 미충족 기능 및 기존 runner의 통합 실행/판정 연결에 한정. 40표현/32매핑, 1ms/4모드 FIX, 60/180/180초, 보완 최대240초 및 F-01~05 유지. 실제 성능 기준 검토와 전체 gate, 동일 artifact/부하/원자료/신원/안전 확인 유지. 설계자 결정권 보존. 새 연구/계획 확장 및 반복 대응표 작성 불필요. 완성 소스와 runner, 실제 잔여 및 사전 기준을 제출해 현장 승인 판단. 구현자 구현/테스트→검증자 분석/브리핑→설계자 채택/종료.
 
재사용 검토 PASS, 제한 범위 구현 재개 승인. 현장 실행 및 제품 최종 승인 아님. Windows compile/sign/install/실측 및 과거 raw 독립 재현 미검증. 검증자 제품 소스 변경 없음.
