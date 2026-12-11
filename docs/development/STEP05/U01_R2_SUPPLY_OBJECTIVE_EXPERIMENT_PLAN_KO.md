# STEP05·06·07 — 네 가지 목적함수 중심 공급 안정성 통합 고도화 실험계획서
[English](U01_R2_SUPPLY_OBJECTIVE_EXPERIMENT_PLAN.md) | 한국어

2026-12-12 KST. 설계자 최신 전면 재정립 지시 적용. [종전 실험설계](U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN_KO.md)의 기술 선정은 폐기하고 실패/검증 기록 보존. 원복·성공 기술 보존·원인 분석은 준비 과정이며 고도화 성과가 아니다. 합격 기준은 이미 확정되어 있으며 본 계획에서 재정의하지 않는다.

## 1. 목적함수
1. 공급 안정성: 부하 환경에서 PCM 공급 간격 불규칙 및 공급 중단 제거.
2. 지터: 실제 공급 시점의 시간적 편차 최소화.
3. 클럭 정확성: 정확한 공급률 및 누적 지연 회복 능력 확보.
4. 고부하 공급 안정성: 고부하에서도 다음 실제 PCM 패킷의 정상 취득 및 전달 보장.
기존 무손실·최저지연 성능 및 성공 기술은 채택 제약이다. 단순 코드 최적화, 호출 감소, 기존 기술 변형 자체는 목적이 아니다.

## 2. 기준 제품 및 증거
- 기준 제품 1cc792f2c234e2e0985143571127f1b17b3d6677. 작업 브랜치 codex/e02-u01-r2-integrated-stability [회귀 커밋 b2ee48e8](https://github.com/jjh212/SoundDevice/commit/b2ee48e8961e70b76d09c2f97a2229941b98542e), product tree 5e2bacc7c573e1ffc109820bd356c75a4d65cef9, 44개 파일 원본 동일. 문서 브랜치의 별도 역사 제품 tree는 덮어쓰지 않음.
- 실패 53215489 및 C01/C02/B25 이력 보존. C02/B25와 연산 캐시를 선결 채택하지 않는다.
- [1차 독립 증거](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md), [2차 실측](STAGE2_U01_R2_LOW_LOAD_RESULT_KO.md), [3차 실패 경계](STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_KO.md), [고부하 시간축](evidence/S3_158770_timeline.csv), [R6.4](R64_TIMELINE_RESULT_KO.md), [직전 실패 검증](U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md).

|기준 2차|jitter P99/MAX ms|abs ppm|phase P-P ms|>2T|
|---|---|---:|---:|---:|
|A52|.480067/1.109167|1.812801|4.4598|1|
|A72|.5011/.9531|.717783|1.2802|0|
|A480|.5929/1.0427|1.157285|1.11|0|
|A4800|.6299/1.1022|1.269040|1.1466|0|
기준본은 모든 모드 장기 평균 ppm 목표 이내. 클럭 회복 기술을 변형할 이유가 되지 않는다. 순간 위상, 지터, 공급 불연속, 고부하 미등록 generation이 직접 해결 대상.

## 3. 목적함수별 기술 과제
|과제|실제 확인된 문제와 원인 분리|직접 해결 기술 후보 및 채택 조건|
|---|---|---|
|A 공급 안정성|A52 기준 1차 gap 2.1762/2.2863ms, B05 2.2211ms, 2차 A52 2.1925ms(2T 초과25.833us), 해당 T12 .0554ms. P1 이전 지연이며 P2 수신 병목 아님. P0 pre-release, 실제 등록, timer callback/직렬화, gLock, notify를 구분.|실행 지연 경로 분리: timer dispatch 대기가 지배적이면 기존 high-resolution one-shot의 실제 실행을 지연시키는 직렬화 작업의 분리; lock 대기가 지배적이면 해당 작업의 임계구역 축소. WDF callback rundown·단일 실행·STOP/PAUSE·보호/소유권 유지. 증거 없는 AutomaticSerialization 해제, gLock 제거 금지.|
|B 지터|A52 max, A480 max, A4800 P99/max 기준 미달. 실제 nominal deadline, arm, wake, P1 지점의 오차 분리. HQ에는 Ultra 보상 경로 미적용.|기한 전달 오차 제거: non-Ultra의 결정된 target을 실제 arm 기준 상대시간으로 전달하는 방식은 소스상 후보지만 실제 영향이 입증되어야 한다. dispatch 편차가 지배적이면 A의 직접 원인 제거를 우선한다. HQ에 Ultra 정책 무단 확대 금지. 과거 C02를 자동 승계하지 않음.|
|C 클럭 정확성|기준 A52 ppm1.812801은 충족, phase4.4598ms 미달. 실제 누적 오차/순간 위상/회복량 구분. 직전 실패 B56−B55=1162.4969ms, drift1162.3496ms는 보상 능력 훼손 사례.|클럭 회복 여유 확보: A/B의 실제 지연 원인을 제거하여 debt 발생량을 줄이고 기존 R5.2 회수 능력을 사용. 별도 회복 손실 원인이 입증될 때만 그 경계를 직접 수정. 기존 누적 byte→HNS 절대시간, 750us guard, 400us wake cap, EWMA1/8, T/8 회수 보존. cap/floor/debt 수치 재탐색 금지.|
|D 고부하 공급 안정성|기존 S3 158769 notify 반환→158770 B31 .9535ms. 다음 P0 기록 및 유효 등록 없음, B01은 락+synthetic 관측 뒤. 실제 callback 미호출과 in-flight 경쟁을 구분할 필요.|패킷 소유권 handoff 또는 refill 지연 제거: 실제 정상 제출과 소비가 경쟁한다면 generation/epoch 일치의 원자적 등록-소비 인계로 해당 경쟁을 제거한다. 제출 자체가 지연된다면 producer/ACX notify/refill 경계의 지배 지연을 직접 감소시킨다. StreamPassCallback에서 PcmPublish 및 WDF completion 반환 후 notify가 실행되는 실제 의존관계를 검토; 이 비용이 직접 원인일 경우에만 payload copy 완료·권한·순서·정상 종료를 유지하는 completion/notify 분리 후보 선정. C-S3-01 미래 generation 기다리기 기각 유지. stale/무음 삽입/late 허용/실패 세대 재시도 금지.|

위 기술은 원인별 후보이지 원인이 입증된 구현안이 아니다. 특히 source가 실제로 제출하지 않은 PCM을 드라이버가 정확하게 생성할 수 없으므로 임의 무손실 보장을 주장하지 않는다. 기존 R6.4 수신 지연의 ~87% Ready→switch-in 관측은 P2 경계에 한정되며 P1/B31 원인으로 확장하지 않는다.

## 4. 실험 절차
### P0 준비(현장 실행 없음)
기준본/실패본, 기존 정상·실패 자료를 연결. P0 pre-ReleaseBuffer와 B02 실제 등록, B30/31, B50 notify, B53~58, P1/P2 QPC, Clock/Resources/terminal을 비교. B53은 overdue+period, B56은 실제 추가, B55는 회수, B54는 extension이며 debt로 중복 산입하지 않는다. 정상 trace window 및 실패 flush 범위를 검토한다. 소스·자료·산술로 구분 가능한 원인을 먼저 처리한다.

### P1 원인 분리(필요한 경우에만)
기존 자료에 timer arm→callback 진입, 직렬화/lock 대기, producer ready/run 및 ReleaseBuffer 경계 전수 정보 없음. 기존 R6.4 WPR/xperf 시스템 추적 절차와 기존 PCM 측정기를 활용할 수 있는지 검토한다. 먼저 이미 확보된 자료에서 event coverage, event loss, QPC 정렬 확인. 직접 확인이 불가능할 때만 기존 진단의 최소 저부하 사용을 검토한다. 신규 계측기/시험기 금지, 과거와 동일한 성능시험 반복 금지, 3차 선행 금지. 진단이 포착하지 못한 원인은 미확정으로 유지하고 관련 코드 변경을 보류한다. 진단 실행이 필요해도 기존 안전·권한·시간 범위를 유지하며 실제 부하 및 계측 교란을 기록한다. 원인 확인을 위한 진단은 성능 합격으로 사용하지 않는다.

### P2 직접 해결 기술 구현
네 과제별 실제 최초 불일치 경계, 원인 증거, 기술 선택, 예상 영향, 보존 계약을 하나의 대응표로 연결. 입증된 원인에 직접 대응하는 변경만 단일 신규 후보에 묶는다. 회귀 직후 상태만 별도로 빌드/실험하지 않는다. 후보에 실제 고도화 기술이 없으면 진행하지 않는다. 이전 실패 및 동일 후보 반복 금지. 단순 불변 연산 사전계산은 직접 개선 근거 없으므로 제외. 기존 프로그램의 44 파일 source map, diff, 포맷·수명주기·권한·slot/epoch·wrap·EOS·취소 및 direct copy/ABI를 자체검수한다.

### P3 2차 저부하 통합 실험
기존 일괄 승인 절차에 따라 단일 증분 빌드·기존 시험기 재사용·안전 복구 준비 후 진행. 1차 SKIPPED_BY_DESIGNER, 재실행 금지. YouTube 별도 물리 DAC + 웹서핑, 기존 A52/A72/A480/A4800 각180초, 기존 B39+C01 2회 및 controls 3, 보완 벽시계 최대180초. 기존 매트릭스/순서/측정기/판정 정의 유지. 정상 45개/제어3, 총 명목 정상 신호843초. 기존 시험기 f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 안전 중단 시 잔여 HOLD. 성능 미달을 숨기거나 안전한 시험의 결과를 임의 삭제하지 않음. B/C 단기 결과는 장기 성능 승인 아님. 한 번의 통합 비교로 개별 변경의 인과를 확정하지 않는다.

### P4 3차 고부하
2차 모든 필수 관문 통과 및 검증자의 명시 승인 이후에만 동일 바이너리로 기존 3차 시험계약 수행. foobar2000+oxmuseEngine DSD512+웹서핑. A52 180초 전체 정상 취득·전달 및 다른 기존 모드/보완 시험. 기존 S3 B31의 재발 유무를 실제 확인한다. 2차 B31=0만으로 고부하 해결 주장 금지. 수정 발생 시 2차 적합성 재확립. STEP08 대기.

## 5. 합격 기준 — 기존 확정 규정 그대로 적용
[2차 필수 관문](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md), [R6.2 목표](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md), [R2/F04](FINAL_05_07_EXECUTION_PLAN_R2_KO.md), [일괄 수행 지시](U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)의 기존 수치·측정 정의·판정 유지. 신규 합격 기준, 목표 완화, 새로운 승인 관문 없음. 기존 무손실·저지연·4모드/1ms·40 표현/32 매핑·ABI·7 credits 및 정상/제어 계약 보존. 전체 기존 목표와 2차/3차 결과를 네 목적함수에 대응시킨다. 실제 미해결/미측정은 FAIL/HOLD, 원복/준비를 PASS로 대체하지 않는다.

## 6. 안전 및 결과 등록
직전 endpoint GUID 변경 RECOVERY_HOLD 유지. 실제 현재 설치/endpoint/라우팅과 기존 유효 rollback package를 읽기 전용으로 확인하고, 기존 복구 계약을 만족하는 경우에만 설치한다. 기존 signer 0E68E3B06A37FF62454387597B7BB463242015CB 유효성·60분 여유·12GiB·격리/권한/신뢰 및 실제 복구 신원 gate 유지. 안전 복구 불가 시 현장 설치 HOLD, 가능한 소스 작업 진행. 강제 제거/보안 설정 변경/만료 signer 우회 금지.
실제 실험·결과·소스/runner·빌드·산출물·원자료의 신원·해시·실패·복구를 Git에 등록하고, 대용량/민감 원본의 미등록 여부 명시. 분할 원본 실제 byte length/SHA 및 복원본 manifest 검증. 실험 완료 시 검증자에게 복사 가능한 제목과 고정 커밋 링크 제공. 현재 제품 회귀와 본 계획 등록만 완료. 원인 규명 및 직접 고도화의 효과는 아직 입증되지 않음. 신규 구현·빌드·실측 없음.
