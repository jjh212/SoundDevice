# STEP05·06·07 — D-U01-R2-S3-01 원인분리 독립 검토 및 최소 수정 구현 승인
[English](STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_REVIEW.md)

**관측 실패 경계 분석 적합. C-S3-01 최소 수정 후보 구현 승인. 실제 결함 해소/현장 실행/통합 완료는 미승인.**
[제출](https://github.com/jjh212/SoundDevice/blob/2a1bc6d03f55dc08999270734845a4725216de77/docs/development/STEP05/STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_KO.md) 및 [기존 해결 지시](STAGE3_U01_R2_HIGH_LOAD_REVIEW_KO.md). 제출은 한영 문서와 파생 CSV 총3개 추가뿐. 설계자가 지정한 DSD512 실시간 변환은 제품 정상 사용 환경이며 극한 부하를 실패 면책 사유로 삼지 않는다.

## 독립 판단
- [파생 시간축](evidence/S3_158770_timeline.csv) 직접 산술 재검산(10MHz): B50(158768) 기준 B01/02(158769) -.9078/-.9075ms, P1(158768) -.0394ms, B30(158769) .9798ms, P1 .9811ms, B50(158769)1.0318ms, B31(158770)1.9853ms. 마지막 정상 P1 간격1.0205ms, 마지막 notify trace→B31 .9535ms. P0(158770) 및 B01/02 부재는 제출 원자료 분석 결과; PcmDelivery.cpp L441–480의 실패 직전32행 flush 구조와 합치. 실제 ZIP은 앞선 검증에서 접근 거부되어 독립 원자료 재해시/ETL decode는 아직 못 했다. 파생표·소스 확인과 구현자 원자료 검수는 구분한다.
- 실제 StreamEngine.cpp L606–637 및 L1059–1099, PcmDelivery.cpp L675–775: RUN에서 current와 동일한 신규 제출은 late로 거부; 정상 slot 등록 후에만 P1 허용. 다음 generation 미등록인 상태로 current 증가 시 합법적 선행 등록 기회를 상실한다. B31에서 기다리거나 late 허용하는 것은 부적합. B50 성공은 앱 wake/ReleaseBuffer/ACX callback 성공 증거 아님. 근본 OS/앱/notification 지연 원인은 미확정. P1→P2 최종 전달은 보고값 .0467/.0682ms; 현재 자료로 P2 원인 근거 없음.
- R5.2 48k16/52 직접 경로, floor750us, wake cap400us, EWMA1/8, T/8 회수 및 B31 보호 유지 확인. 과거 전체 고도화 재연구 금지. 해당 기존 floor는 제출 readiness 보장이 아님.

## 구현 승인 범위와 필수 제약
동결 driver1cc792f2c234e2e0985143571127f1b17b3d6677에서 별도 후보 분기. 기존 48k16/52 정상 steady-state active render에서만 C-S3-01의 미등록 next-generation 조건부 유예 검토·최소 구현을 우선 승인한다. 다른 포맷/모드에 무조건 일반화하지 않는다. 현재 generation 유효/다음 generation 미등록/동일 source·epoch·RUN·정상 full-packet 조건에서만 기존 one-shot 재예약. next 등록이면 기존 경로 그대로. 기존 코드의 보호·정상 종료·제어·preroll·EOS·pause/stop·release 경로 변경 금지.
- 완료 notification이 다음 제출의 선행조건인 정상 경로에서 교착·불필요한 대기를 만들지 않음을 실제 기존 계약과 상태전이로 확인. 미등록 next만으로 정상 current를 무조건 차단하지 않는다. 해당 조건을 안전하게 구별하지 못하면 후보를 채택하지 말고 이유 및 대안 제출. readiness 조회~소비~current 증가 사이 source/epoch/slot 경쟁과 wrap·EOS를 검토하며 재예약 중 lifecycle 변경 시 즉시 기존 정책으로 전환. lock 보유 wait/rearm/notify 금지.
- 고정 지연 상수 추가 또는 기존 floor/lead/debt 상향 금지. 상한은 직전 실제 P1과 기존 2T/지연/지터 계약, 기존 notify spacing 및 비용 여유를 함께 반영한 단일 절대 deadline으로 설계; 반복 재예약으로 기한 연장 금지. A52 T=1.083333ms, 2T=2.166667ms. 관측 마지막 정상 P1 간격1.0205ms에서 2T만 고려한 산술 잔여1.146167ms는 실행 가능한 보장 유예값이 아니다(다음 패킷 spacing/실제 wake·처리·지연 계약도 필요). 한도 소진 시 기존 fail-closed/오류 명시, stale slot/무음/late 허용/timeout 확대/판정 완화 금지. 정상 steady-state 성능 악화 없는 최소 변경.
- 기존 PcmStep04Test.exe 및 기존 시험계약/측정/목표 유지, 신규 계측기 금지. 제품 소스/내부 헤더에 필요한 변경만; ABI/포맷/프레임/기존 성공 바이너리 및 원자료 보존. 변경 diff, 상태/기한/동기화 근거 및 자체검수 결과를 한 번에 제출. 검증자 직접 소스 수정/빌드 없음.
- 다음은 최소 후보 독립 확인 후 1차 복귀와 필요한 변경 영향·회귀 확인, 이후 동일 산출물 2/3차 순차 승인. 성공 조건: 기존 정확성100%, late/중단/>2T 0, 고부하 A52 180초 정상 종료 및 기존 성능/복구. 현 단계는 구현 승인만이며 새 빌드/현장 실행 승인 아님. 기존 서명 만료 기록 및 60분 안전여유 준수, 불충족 시 정상 승인된 서명 절차 확보 필요; 보안 우회 금지. 전체 HOLD 및 STEP08 지시 보존.
