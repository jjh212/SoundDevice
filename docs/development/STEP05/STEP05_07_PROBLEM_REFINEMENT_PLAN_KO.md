# STEP5, 6, 7 문제점 해결 시험 고도화
[English](STEP05_07_PROBLEM_REFINEMENT_PLAN.md) | 한국어

2026-12-12 KST. 독립 검증자 계획. 저장소 jjh212/SoundDevice, 신규 브랜치 `codex/step05-07-problem-refinement`.
[헌법](../../../AGENTS_KO.md) · [전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](../../E02_DEVELOPMENT_SCHEDULE_KO.md) · [STEP05](DIRECTIVE_KO.md) · [STEP06](../STEP06/DIRECTIVE_KO.md) · [STEP07](../STEP07/DIRECTIVE_KO.md).
본 계획은 개별 기술 개선의 순서와 시험 범위를 재구성한다. 제품 설계·합격 기준·STEP 순서를 변경하지 않는다. 제품 소스 변경 및 현장 실행은 본 등록에서 수행하지 않는다.

## 1. 목적함수
PCM 정확성 100% 및 안정적인 연속 공급을 절대조건으로 취득·전달 지연, 지터 및 클럭 오차와 자원 비용을 최소화한다. 문제별 단일 가설과 최소 변경을 시험하고 성공 기술을 동결·누적한 후 최종 통합한다. 한 번에 모든 미달 항목을 수정하거나 매 후보마다 전 모드·전 포맷을 반복하지 않는다. 이전 성공 기술의 성능 및 안전성을 훼손하는 개선은 채택하지 않는다.

## 2. 기준 소스 결정
기준 제품 SHA [1cc792f2](https://github.com/jjh212/SoundDevice/commit/1cc792f2c234e2e0985143571127f1b17b3d6677) (U01-R2), product/e02 44 blobs, 실제 1차·2차·3차 장기 시험 이력이 있는 비교 기반. 기존 시험기 f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용. R5.2 driver wake EWMA 1/8 cap400us, 실제 notify 후 750us 보호, T/8 부채 회수와 R6.2 NORMAL/Pro Audio/7 credits를 보존한다. 이것은 현재 확인된 실측과 안전·회귀 이력에 근거한 개발 기반 선택이지 모든 지표의 최고치 또는 통합 합격 주장이 아니다. R6.2 60초 성공값은 목표 기준으로 유지하고 서로 다른 부하·기간의 비교는 기술 인과 확정에 쓰지 않는다.

| 후보 | 근거 및 결정 |
|---|---|
| U01-R2 1cc792f2 | 기존 2차 A52 exact100%, >2T 1, jitter P99/max .480067/1.109167ms, phase4.4598ms, abs1.812801ppm, T02 P99 2.7982ms; 3차 A52 B31 중단 이력. 가장 적절한 기존 실측 기반으로 선택. |
| f4aeed9a C01/C02 | A52 >2T 1, max1.277467ms, phase8.956033ms; B12/B25 신규 2/1건. 변경 미채택. |
| 53215489 clamp | A52 >2T 5, drift1162.3496ms; 회복 훼손. 제외. |
| e2a0cb67 MappedArm | A52 >2T 3, phase5.1173ms, 비울트라 개선/회귀 혼재. 참고만. |
| fb2bb4f2 E02 불변 주기 캐시 | 산술 동등성 독립 검토 완료, 단독 성능 실측 미확정. B01에 포함되었지만 효과 분리 불가. 자원 최적화 후보로 별도 검증 후 채택. |
| D01 | BugCheck 0x20; 위험 바이너리 재설치 금지, 별도 연구 기록 보존. |
| 6453b2a1 B01 | A52 >2T 3, jitter .488967/1.219467ms, phase5.4094ms, T02 P99 2.8528ms. 추가 선행 보정 미채택. |

[기존 저부하](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE2_U01_R2_LOW_LOAD_RESULT_KO.md) · [고부하](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_RESULT_KO.md) · [MappedArm 독립 검증](https://github.com/jjh212/SoundDevice/blob/04b718a7dea89668a5635eec3f2ec9755985bf5b/docs/development/STEP05/U01_R2_MAPPED_ARM_STAGE2_INDEPENDENT_FIELD_REVIEW_KO.md) · [E02](https://github.com/jjh212/SoundDevice/blob/04b718a7dea89668a5635eec3f2ec9755985bf5b/docs/development/STEP05/U01_R2_E02_PERIOD_CACHE_INDEPENDENT_REVIEW_KO.md) · [D01](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW_KO.md) · [B01](https://github.com/jjh212/SoundDevice/blob/12a2dd0910905680158eaf06d3d35ab22fd0aa7a/docs/development/STEP05/U01_B01_A52_FIELD_RESULT_KO.md).
현재 제품개발 브랜치 f5dfa7d9의 44 blobs 중 6개가 기준과 다르고, reoptimization 04b718a7 및 B01 6453b2a1은 각 2개가 다르다. 따라서 해당 HEAD를 무조건 최신 성공 소스로 간주하지 않는다. 새 브랜치에는 기준 제품을 그대로 유지하고 04b718a7의 개정 한영 헌법·전체 지시서 4개를 원문 blob 그대로 인수한다.

## 3. 개별 기술 고도화 순서 및 실험
| ID | 개선 대상 및 가설 | 직접 시험 | 채택 목표 |
|---|---|---|---|
| P01 | B31 공급 중단. producer wake/ReleaseBuffer, SetRenderPacket 진입, 등록·gLock, 현재 generation 전환을 분리. 정확히 진행 중인 등록 경쟁이면 C-S3-02의 안전한 최소 해결책을 검토. 생산 자체 지연이면 다른 대안을 선정. | A52 48k16 stereo exclusive/event 저부하 180s 및 안전·정상 동작 확인 뒤 해당 문제의 제한된 고부하 A52 180s. | 전체 180s PCM100%, B31/정상 FAULT/timeout/late/중단 0, 정상 종료. 부채·지터·지연 회귀 없음. |
| P02 | 장기 클럭·위상: 순간 지연과 누적 부채 분리, 기존 EWMA/회수/보호를 유지하면서 안전한 회복 효율 개선. B54는 부채로 간주하지 않음. | A52 180s 저부하, 필요 시 회귀가 예상되는 다른 Ultra 매핑 대표 시험. | abs ppm≤9.25, phase P-P≤4.02ms, 드리프트·회수 검증. 기존 P01 유지. |
| P03 | >2T 공급 간격: e_i-e_(i-1)≤T. arm/due/expiry/entry/P1 시간축과 앞선 조기 공급·후행 지연 분리. 기존 WDF 고해상도 타이머·R5.2 보호 유지, B01·clamp 반복 금지. | A52 180s 저부하; 기존 발생 조건 44.1k/48f, 88.2k/96f, 192k/288f 각 기존 B05/B12/B25 3s screen, 관련 변경 시에만. 필요하면 해당 모드 장기 시험. | >2T 0, 공급중단 0, P02 유지. 단기 screen은 장기 합격 아님. |
| P04 | 지터 P99/max: P1 공급 시간축만 우선 개선. Ultra, L72, M480, HQ4800를 별도 하위 실험으로 나누며 타이머 만료·위상·보호의 기여에 맞는 기술만 선택. | 미달 모드 하나씩 A52/A72/A480/A4800 각 180s 저부하. 공통 변경일 때 영향 모드만 추가. | U .486/.953ms; L/M/HQ .6/1.0ms. P01~P03 유지. |
| P05 | 지연 T01/T12/T02: T01은 취득·예약 경계, T12는 PcmPublish/요청 완료/IOCP/receiver scheduling 경계로 분리. 실제 병목에 해당하는 최소 변경. T02는 종합 결과. | A52 180s 저부하 중심, 수정의 영향이 있는 L/M/HQ만 추가. | 아래 모드별 T01/T12/T02 목표; P01~P04 유지. |
| P06 | 자원 최적화: E02 불변 주기 캐시 등 실제 동등성 입증 가능 후보. 필요한 경우에만 별도 실험. | 동일 PCM 및 부하 A52 180s, 변경 영향 모드 대표 조건. | CPU time/WS/private 등 동일 조건 실측 개선, PCM/기존 지연·클럭·지터·공급 성공 보존. 임의 절대 자원 한도 없음. |

P01 제한 고부하는 기존 3차 전체 시험이 아니라 B31 재현·해결용 개별 시험으로 명확히 기록한다. 실제 설치 안전·저부하 정상 동작이 확보되어야 하며 기존 최종 3차 진입 조건을 대체하지 않는다. P01에서 C-S3-01 무조건 대기/미등록 슬롯 소비는 금지. C-S3-02는 실제 진행 증거, 수명·동기화·정상 종료·deadline을 입증할 때만 적용한다. 원인 미확정인 경우 해결되었다고 주장하지 않는다.

P02/P03/P04의 시간축은 물리적으로 결합되어 있다. 분리 실험은 목적 및 변경 범위를 분리하는 것이지 측정 지표를 무시하는 것이 아니다. 같은 변경이 다른 지표도 개선할 경우 해당 증거를 재사용한다. P05에서 receiver ready→switch-in은 기존 진단의 주요 관측 지연이지 OS 내부 원인 확정이 아니다. 실제 WDF completion과 IOCP 관측을 구분하며 시험기의 우선순위/credits를 바꿔 제품 개선으로 표시하지 않는다. P06은 목표 직접 기여가 있는 경우에만 수행하며 불필요한 후보 실험을 강제하지 않는다.

## 4. 기존 고정 목표
모든 수치 단위 ms, ppm 별도. [기존 승인 기준](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN_KO.md) 유지.
| 지표 | 울트라 52f | 저지연 72f | 미디어 480f | 고음질 4800f |
|---|---:|---:|---:|---:|
| T01 P50/P99/max | 2.04/2.66/3.48 | 3.1/3.5/4.1 | 20.1/20.5/21.1 | 200.1/200.5/201.1 |
| T12 P50/P99/max | .036/.451/.758 | .10/.50/1.0 | .10/.50/1.0 | .10/.50/1.0 |
| T02 P50/P99/max | 2.09/2.78/3.51 | 3.2/4.0/5.1 | 20.2/21.0/22.1 | 200.2/201.0/202.1 |
| jitter P99/max | .486/.953 | .6/1.0 | .6/1.0 | .6/1.0 |
| abs ppm | 9.25 | 20 | 5 | 5 |
| phase P-P | 4.02 | 6 | 2 | 2 |

모든 시험에서 PCM·포맷·순서 100%, 변형/누락/추가/중복/역순/정상 FAULT/timeout/late/중단/디지털 결함/ETW loss/malformed 0, 정상 종료 및 복구는 불변 필수조건. >2T 0은 최종 필수 기준이며 P03 이전에도 수치 기록·회귀 확인한다. 개별 후보의 채택은 해당 대상 목표 달성 및 이미 확보한 성능의 실질적 회귀 없음에 근거한다. 아직 해결하지 않은 지표의 미달은 OPEN/FAIL 그대로 추적하며 전체 PASS로 바꾸지 않는다. 통제되지 않은 단일 표본의 미세 변화는 인과 또는 개선으로 단정하지 않으며 필요한 재현성 확인만 한다. 임의 허용오차나 기준 변경 없음.

## 5. 시험 실행 및 누적 규칙
- 고정 1ms 선언, 48k 기준 52/72/480/4800, 실제 8 rates×5 stereo 표현 40개·32 frame mappings, ABI v1 Direct I/O/Inverted Call, P0/P1/P2 경계, 원본 copy/slot/epoch/credits/lifecycle 보존. 1ms와 T를 혼동하지 않는다. 다른 주파수는 기존 FIX mapping만 사용.
- 저부하 YouTube(별도 DAC)+웹서핑, 고부하 foobar+oxmuseEngine DSD512(별도 DAC)+웹서핑. 합성 PCM만 취득; 부하 재생은 시험 신호 아님. 기존 시험기 및 실행 흐름·유효 signer·복구 재사용. 임의 시스템/전원/해상도 변경, 재발급, 인증서 재입력, 영구 실행 잠금 및 실행별 재승인 금지. 현재 개정 헌법 우선.
- 각 후보는 직전 채택 SHA에서 단일 가설/최소 diff로 생성한다. 기존 자료로 가설·변경 경계·반증 기준 확정 → 자체검수 → 필요한 증분 빌드 및 기존 인증서 서명 → 해당 조건의 실측 → 독립 판정. 안전에 필요한 승인·복구만 유지. 시험기 변경으로 성능을 가장하지 않는다. 60s 등 짧은 screen은 필요한 경우에만 사용하며 180s 목표를 대체하지 않는다.
- 성공 후보는 고정 SHA와 실제 결과로 동결하여 다음 후보의 출발점으로 사용한다. 실패 후보는 기록 및 증거를 남기고 직전 채택 SHA로 되돌린다. 채택 불가 기술을 강제 결합하지 않는다. 필요한 경우 동등 부하의 비교 실측/재실행 허용, 불필요한 자동 반복 금지.
- 원인 분석을 위한 추가 계측은 기존 자료로 결정 불가하고 실제 수정 결정에 직접 필요할 때만 기존 도구로 최소 수행. 진단 실행과 성능 시험 구분. 안전·PCM 실패 시 해당 시험 중단 및 복구, 미실행 명시.
- 시험별 source/runner/tester/package SHA, actual negotiated frames/format, 조건·기간·표본수, 기존 Results/Clock/Delay/Boundary/Resources/terminal, raw hash/manifest, 변경 효과·회귀·채택 판단 및 잔여를 한영 Git 기록으로 보존. 큰 원본의 위치·해시·접근 제한 명시. 검증자는 실제 증거와 diff를 확인하고 PASS/FAIL/HOLD 판정만 수행하며 제품 소스 수정하지 않는다.

## 6. 최종 통합 검증
개별 기술 누적 완료 후 최종 하나의 바이너리를 동결한다. 1차 무부하 생략 유지. 기존 2차 저부하 A4 각180s, B39 및 C01 두 회/기존 controls와 필수 잔여 수명주기 검증을 승인된 계약대로 시행한다. 모든 기존 목표 충족 및 독립 PASS 후 동일 바이너리로 3차 고부하를 시행한다. 2차/3차는 개별 시험의 합격을 단순 합산하는 것이 아니라 실제 동일 통합 산출물을 검증한다. 기존 유효 증거는 재사용한다. STEP08은 05~07의 필수 완료 후 진행한다. 계획 등록 자체는 개별 성능 또는 제품의 PASS가 아니다.

## 7. 구현자 전달
P01부터 시작하여 기존 고부하 B31 원자료와 소스에 근거한 최소 후보를 선정한다. P02~P06 소스를 동시에 수정하지 않는다. 기존 고도화 기술과 안전 계약을 유지하며 해당 문제의 실측과 회귀 결과를 하나의 보고서로 제출한다. 다음 기술 착수는 독립 검증자가 판정한다. 설계자에게 필요한 현장 실행 외의 중복 확인·절차를 요구하지 않는다. 새로운 설계 변경이 필요한 경우만 별도 승인 대상으로 한다.
