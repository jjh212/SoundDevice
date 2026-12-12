# STEP05·06·07 — P02-C02D 복구 재검사 독립 검토 및 P02 계속 고도화
[English](P02_C02D_RECOVERY_INDEPENDENT_REVIEW.md) | 한국어

[구현자 검증요청](https://github.com/jjh212/SoundDevice/blob/b7fb20e3245c43c842a3fcf999a27ffd4cd88e4b/docs/development/STEP05/PROBLEM_REFINEMENT/P02_RESULT_KO.md) · [기존 독립 지시](P02_C02D_INDEPENDENT_REVIEW_KO.md).

## 판정
**복구 핵심 기능 구현자 실측 PASS / 실행기 소스 및 보고서 정합 검토 PASS / 실측 원자료 독립 확인 HOLD.** 이전 기능 복구 실패가 재발했다는 판정이 아니다. 보고된 결과는 기존 HOLD 해소 조건을 충족한다. 단, 검증자에게 실제 결과 ZIP의 바이트 접근이 불가능하므로 독립 실측 확인을 완료했다고 주장하지 않는다. P02 성능 미완료.

## 확인 근거
- 4c90eb6f→b7fb20e3 변경은 P02 결과서 한영 및 복구 실행기 313줄 추가뿐이며 제품·측정기 소스 수정 없음.
- Run_P02_C02D_Recovery.ps1 Git blob 83227420c7726f90ab822efb4d36171d9e17cd7b 직접 확인. 기존 rollback 파일 및 DriverStore SYS/INF/CAT 해시, 장치/서비스/토폴로지 확인, 기존 동결 recovery/endpoint tester 해시, 기존 BeforeFunctionalSettings 고정, 48k/16bit stereo/72f 3초 시험, P1_P2_AND_SYNTHETIC_SIGNAL PASS, 필수 원자료, B11/13/31, terminal state/reason 및 세션·accepted/published·missing·pending/inflight·fault/gap, 전후 DeviceFormat 및 기본 3역할 비교를 검사한다. 재설치·서명·제품 변경·설정 쓰기 없음. 검사 실패 시 exit2, 성공 경로 exit0. 이는 소스 검사이며 실제 실행을 대신하지 않는다.
- 구현자 제출 기록: STEP07_P02_C02D_Recovery_20261213-010308_ff763a17, exit0, PCMExactAndClean=true, FunctionalSettingsMatch=true; P1/P2 2001 records/144072 frames exact, 정상 state5/reason3, pending/inflight0, B11/13/31 없음, 이전 terminal unavailable 재발 없음. AfterFunctionalPCM identity oem104.inf/ROOT/MEDIA/0002/Running 및 원래 DeviceFormat/기본 3역할 일치. 앱 실제 라우팅·독점 우선순위·loaded-memory attestation 미측정. 이전 stopAndDrain 예외의 직접 원인은 미확정. 모두 구현자 보고 범위.
- 사용자 지시에 따라 Space Library /DSDPCM에서 정확한 복구 ZIP 1개를 확인했으며 크기 1358482 bytes가 보고와 일치. 파일 ID와 Library canonical ID를 이용한 raw-file materialization 모두 authorized raw-byte path 부재로 실패. 현재 대화 첨부 및 작업 컨테이너에 해당 ZIP 없음. SHA256 9504B34363C0BDF7F9764383AF8A815650A76FA4CABA8BA6894C496DBEE0DA56, 27 entries 및 26/26 manifest와 terminal/Results/설정 자료는 구현자 보고로만 인용. 이 접근 제한은 제품 기술 결함이 아니다.

## 계속 지시
1. 복구 시험 재실행, 드라이버 재설치, 재서명, 재부팅, C02D 32조합 반복 금지. 이미 생성한 동일 복구 ZIP 또는 그 기존 원자료의 접근 가능한 제출본만 확인하면 독립 HOLD 해소 판정 가능. 추가 시험·새 합격 기준은 없다. 앱 라우팅/독점 우선순위의 기존 미검증 범위는 이번 복구 핵심 기능과 구별하여 STEP08에서 추적한다.
2. 기존 P01 원본 1cc792f2 및 C01 실패·C02D 시간축 학습을 유지하여 P02 실제 개선 후보의 가설 선정과 구현을 계속한다. 새 설치·실측은 기존 복구 HOLD 독립 해소 후 진행. M/HQ due→callback entry 편차 및 U 보호·부채 회수의 결합에 집중한다. 과거 실패 반복·불필요한 추가 진단 및 측정기/기준 변경 금지. 다음 유효 후보는 P01+P02 32×30초 및 자동 분할 계약 유지. P03 미착수.
