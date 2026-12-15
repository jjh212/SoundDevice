# ASIO v1.1.0-rc.6 — 48·88.2kHz 예방적 선행 예약 400us 상한 고도화 구현지시서
[English](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_DIRECTIVE.md) · [rc.5 결과](A04_V11_RC5_PREVENTIVE_WAKE_RESULT_KO.md) · [rc.4 결과](A04_V11_RC4_SUPPLY_STABILITY_RESULT_KO.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-16 KST · 독립 검증자 · 설계자 승인: 48kHz/32f 및 88.2kHz/59f 두 조건의 예방적 선행 예약 상한을 400us로 조정. 기준 3a8e17ded0b78925e40ee4645b8a7e4aa877c297. rc.5 P01 2/2 PASS 인정, 두 정책 채택 보류 및 rc.1 성공 정책 보존. rc.4 44100/29·384000/256 채택 승인과 rc.2 192000/128 보존 불변. 기존 30조건 수정·현장 재시험 금지. 기존 v1.0.0 Golden 및 rc.1~5 후보/증거 보존. 누적 성공 32/32는 여러 DLL의 실측 근거이며 단일 DLL 전수 실측 아님.

## 1. 목적함수 및 근거
| 항목 | 48000/32 rc.1→rc.4→rc.5 | 88200/59 rc.1→rc.4→rc.5 |
|---|---|---|
| P1/P2 >2T |61/64→124/127→128/294|34/36→90/96→38/45|
| P2 >2T excess ms |10.704667→10.796367→34.154800|3.216335→9.168926→3.296818|
| P2 short gaps |63→125→2664|43→196→919|
| Peak debt ms |40.7451→1.8703→1.2137|40.0616→1.6591→.6432|
| Added/repaid ms |128.6465→75.5883→220.5421|105.3090→83.6821→21.4750|
| P2 jitter P99 ms |.396733→.394227→.666567|.393800→.400900→.405668|
| T02 P99 ms |.044386→.038700→.363593|.035600→.050300→.049050|
| CPU % |.296779→.440024→.765498|.377432→.439908→.601508|

모두 P01 PASS 및 종료 부채0. rc.5 예방적 500us 상한에서 48k P1 대비 P2 간격 회귀가 크며 88.2k는 P03이 rc.1에 근접했으나 short gap/CPU가 증가했다. 기존 약333us와 500us 사이의 400us 상한이 공급 안정성과 부채 예방의 균형을 개선할지 검증한다. 400us는 신규 절충 가설이며 원인 확정이나 성공 보장 아님. 공급 안정성(P03) 우선, P01 절대 유지, P02 및 P04~06 함께 평가.

## 2. 단일 후보 구현 범위
- 실제 rc.5 현장 소스 및 DLL SHA256 8019932e2b8187f41115787cf77b6b3890b24c1c0b8f04244621785ee93ff9af 신원 확인 후 별도 경로 복사. 실행기 1ea8f0833bd86c1a215814c60ba063f46dfd5d4438c3a9a49b60d19599e38c7d, Rc4WakePolicy.h 2598c9097820e365d1a3907a422020816866617c202ecff0f0568f935bea3f09, NativeDriver.cpp 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 확인. 원본 불변.
- 실제 negotiated (Fs,H)=(48000,32) 또는 (88200,59)만 D=0/D>0 preventive 상한을 min(T,floor(QPF/2500)) ticks로 변경(400us). QPF10MHz에서 4000ticks. 두 조건의 초기 기존 base cap은 그대로 유지하며 정책 적용 후 400us 상한을 허용한다. 실제 lead는 기존 EWMA(1/8), clipping 및 hysteresis가 결정하며 고정 lead 아님. estimator 입력 clipping과 실제 lead 상한 모두 적용, estimate/lead 즉시 clamp 및 정상 reset 유지. 진단 expandedCap은 실제 적용 상한과 일치.
- 기존 30조건 정책 유지: 44100/29 preventive500us+T/4, 384000/256 debtOnly500us+T/8, 192000/128 debtOnly500us+T/8, 나머지27 baseline. 정확한 rate,H 쌍으로 분기. 공통 경로에서 필요한 최소 정책/상한 인자 변경만 허용. 기존 500us 기본 동작과 비대상 관측값 동등성 검증.
- R3Schedule.h/Rc3RepaymentPolicy.h 불변. 대상 T/8 회수 및 최소 안전 floor ceil(T/2), selected deadline, actual completion/ownership, rational nominal, overdue 적립과 임시 연장 분리 보존. 기존 timer arm/first observation/guard exclusion/cancellable tail/stop/fault 동작 유지. 대상 요청 lead/tail은 최대400us, 나머지 기존 상한 유지. 실제 OS 선점 경과 별도 기록. S=H/PCM/format/order/transport/ABI/협상/terminal 보존. 추가 spin/예약 전략/MMCSS/전역 timer resolution/HPET/전원 변경 금지.
- 기존 rc.5 진단 및 측정기 정의 재사용. D=0/D>0 실제 cap/lead/clip/entry lateness, overdue/extension/added/repaid/final, tail/CPU, P1/P2 간격과 전달 경계 기록. 신규 hot-path 파일 기록 금지. 기존 기능검사 및 정확히 2변경/30보호, 8rate×1..4096 선택자, cap/clamp/reset, deadline/안전 검증. 실제 소스 diff와 비대상 기능 동등성 확보, 타이밍 동일성 주장 금지.

## 3. 단일 실행
48000/32→88200/59 순서, PCM32LE stereo 각30초, 순수60초, 동일 후보 DLL. 기존 환경·신호·측정기·판정식 그대로. 한 명령 빌드/임시 등록/2조건 순차 실측/복구/증거 포장. 안전한 성능 실패 기록 후 다음 조건 진행, 안전/복구 실패 기존 규범. 부하·수동 타이밍·중간 승인·기존30조건 실측·자동 추가 후보/재시험 금지.

## 4. 판정 및 제출
P01 무손실·정상 시간축 공급 및 정상 terminal/복구, 종료 부채0 유지. P03 공급 안정성 우선, rc.1 성공 기준 및 rc.4/5 경과 비교, P02~06 전수 기록. P1/P2 >2T 횟수와 초과량, short gap, 최대 간격, 지터/전달/CPU 상충 명시. 신규 숫자 합격관문 없음. rc.4/5 대비 개선만으로 rc.1 대비 열등 정책 자동 채택 금지. 조건별 채택/보류 권고, 미개선 시 rc.1 성공 정책 보존. 자동 통합·수정·재시험·Golden 승격 금지. 실제 diff/hash, DLL/측정기/runner 현장 해시, P01~06 CSV 및 원자료, 기능검사·복구, native 7z -t7z -v400m Full/Review SHA256, 한영 결과 및 고정 검증요청 링크 제출. 비공개 SDK/소스/raw 공개 금지.
검증자는 rc.5 실행기 실제 선택자 변경, CSV, 현장 로그 대조 완료. 압축 원자료 직접 추출/재해시는 접근 제한으로 구현자 원자료 검수 기록 인수. 본 문서 등록은 제품 수정 또는 실측 완료가 아니다.
