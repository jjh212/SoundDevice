# STEP05·06·07 — 1·2·3차 공급 안정성 통합 고도화 구현지시서
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_DIRECTIVE.md)

## 목적함수 — 설계자 확정
**1·2·3차에서 확인된 공급 안정성 결함을 모두 해결하고 기존 무손실·최저지연 성능을 보존한다.** 개별 결함별 빌드/재시험 반복 금지. 하나의 원인분석·통합 수정 후보·독립 검토·증분 빌드 및 기존 단계별 검증으로 묶는다. [C-S3-01 전제 검수 및 C-S3-02 제출](https://github.com/jjh212/SoundDevice/blob/f7ada6843ed671dbb64e5e92869326c8408c32bc/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY_KO.md). 본 지시는 기존 S3-01 단독 수정 범위를 대체한다. 원본 성공 산출물 및 STEP08 지시 보존.

## 독립 판정
제출 변경은 한영 보고서2개뿐. C-S3-01 원안 기각: 시험기 L1005–1030의 마지막 full zero-tail은 ReleaseBuffer(o.n,0), 완료 대기 후 Stop; 미래 next 부재는 정상 종료와 지연을 구분하지 못한다. StreamEngine.cpp L606–637 완료 알림을 보류하면 정상 종료/공급 자체를 지연시킬 수 있다. EOS 없는 full-packet을 PCM 값으로 추론 금지. PcmDelivery.cpp L674–683 B01은 gLock 획득 및 synthetic 관측 후이므로 B01 부재를 callback 자체 부재로 확정할 수 없다. 이전 보고의 '콜백 부재'는 '유효 등록 관측 부재'로 정정한다. C-S3-02는 실제 k+1 callback in-flight 경쟁의 근거 및 안전한 동기화가 확인되는 경우에만 통합 후보에 채택할 수 있다. 단독 해결로 불승인; 실제 앱/OS 제출 지연·소실이나 이미 등록된 PCM의 timer gap을 해결하지 못한다. 1.146167ms 2T 산술 잔여/기타 지터 잔여는 보장된 유예값 아님. 기존 R5.2 750us floor/400us wake cap/EWMA1/8/T/8 회수 및 52 경로 보존을 기본으로 한다. 실제 원자료 접근 제한은 유지(이전 독립 검토 및 제출 보고 참조).

## 통합 결함 대응표
| 항목 | 실제 관측 | 목표 |
|---|---|---|
| G01 48k16 Ultra A52 연속성 | 1차2 gap(2.1762/2.2863ms), 2차1(2.1925), 3차2(2.2102/2.4876), 합5 | >2T 0 |
| G02 44.1k Float Ultra B05 | 1차1 gap2.2211ms, 2차0, 3차 미실행 | >2T 0 |
| G03 48k16 LowLatency A72 | 1차 B53 1회, debt1.7567ms 회수 확인, max jitter1.0039ms; 2차 B53 0, 3차 미실행 | 실제 기한 초과 원인 해소, >2T0, 기존 지터 목표 충족. B53 보호 분기 자체 삭제/은폐 금지 |
| G04 A52 B31 D-U01-R2-S3-01 | 3차 약172초, generation158770 미등록, StateFault/ReasonSubmissionInvalid, 전체 180초 미완료 | 중단/late/submission invalid0, 180초 완료, exact100%, 정상 종료/복구 |
| G05 공급 타이밍 성능 | 기존 R2/R6.2 지터/phase/지연 등 미달 및 3차 미실행 | 기존 모드별 목표 충족, 임의 완화 금지, 정확성/안정성 우선 |

1차 gap3, 2차1, 3차2 총6, B31 1, B53 1(보호 동작 관측이며 그 자체 PCM 손실 오류 아님). 1차 gap의 P0 pre-release는 직전 P1보다 .9295/.9822/.9560ms 선행; 실제 callback 등록 시각과 구별. P1에서 이미 생긴 gap을 P2 지연으로 오인 금지. 3차 B31과 2T gap은 별도 사건. 3차 DSD512는 정상 제품 사용 환경이며 극한 부하로 면책 금지.

## 구현 요구
1. 동결 driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e 및 기존 결과/소스/원자료 재사용. G01~05 각각 최초 불일치 경계와 공통/개별 원인, 직접 변경 위치를 한 표에 매핑. 기존 R5.2 이후 변경 파일과 실제 schedule/timer/notification/slot admission 경로 집중 검토. 기존 전체 연구 재개 금지.
2. 실제 StreamEngine.cpp L550–800의 wake estimator, floor rearm, overdue recovery, debt 회수, deadline 및 완료 통지와 PcmDelivery의 gLock/slot 진입을 연결 분석. 현재 cap/format 일반화/측정 부하의 영향을 근거 없이 원인으로 확정하지 않는다. 등록 지연, timer wake 지연, lock 경쟁, notify/producer 지연을 구분한다. C-S3-02 적용은 정확한 in-flight 근거·lifecycle/epoch·wrap·EOS·deadline·정상 종료 안전성 입증 시에만 허용. 단순 미등록 대기, late 허용, stale slot/무음 삽입, timeout 확대, gate 완화, B53/B31 로그 억제 금지. 기존 프레임52/72/480/4800 및 1ms 계약 유지. 변경된 timing의 실제 영향과 기존 성공 기술 보존 근거 제시.
3. G01~05를 하나의 후보에 필요한 최소 수정으로 구현하도록 승인한다. 근거 없는 수정 금지; 자료만으로 구분 불가한 경우 원인을 확정하지 말고 부족한 관측 및 최소 분리 방법을 명시한다. 새 측정기/시험기 개발 금지. 기존 OS 진단으로만 확인 가능한 경우 필요한 최소 범위(기존 A52/B05/A72 측정과 연계 가능 여부, 추가 실행/시간 비용, 실패 구별 근거, 원본 보존)를 한 번에 제출하여 검증자 판단. 별도 현장 실행은 현재 승인하지 않는다. 확실한 결함 수정은 불필요한 원인분리 반복으로 지연시키지 않는다.
4. 빌드 전 하나의 후보 diff와 G01~05 대응표, 예상 효과/회귀 위험, 기존 성능 보존 및 자체검수 결과를 일괄 제출. 기존 tester EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 그대로. 검증자는 제품 소스/시험기/빌드 수정 금지. 승인 후 필요한 driver 증분 빌드를 한 번에 묶고 동일 산출물로 기존 1차→2차→3차 검증(이미 유효한 동등 증거 재사용, 변경 영향 범위 확인, 별도 결함별 반복 금지). 현재 새 빌드/실측 승인 없음. 기존 서명 만료 기록과 60분 여유·복구 안전 gate 유지; 불충족 시 정당한 승인 서명 절차만 허용. 
5. 완료: 정상 PCM100%, 변형/누락/중복/역순0, 공급중단/late/>2T0, 기존 목표 지터/클럭/지연 및 정상 종료/복구 충족. G01~05 실제 해결 또는 미해결을 각기 판정, 관측을 숨기거나 미실행 PASS 금지. 이전 전체 HOLD 및 STEP08 대기 유지. 통합 구현자는 1회 보고, 독립 검증자가 다음 단계 결정. 신규 일정/예산 확대 없음.

기준 자료: [1차 독립 검증](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md), [2차 독립 검증](STAGE2_U01_R2_LOW_LOAD_REVIEW_KO.md), [3차 원인분석](STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_KO.md), [3차 독립 판정](STAGE3_U01_R2_HIGH_LOAD_REVIEW_KO.md). 검증자는 본 문서만 등록한다.
