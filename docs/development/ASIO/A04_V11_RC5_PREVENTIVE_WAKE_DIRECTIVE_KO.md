# ASIO v1.1.0-rc.5 — 48·88.2kHz 두 조건 예방적 선행 예약 고도화 구현지시서
[English](A04_V11_RC5_PREVENTIVE_WAKE_DIRECTIVE.md) · [rc.4 결과](A04_V11_RC4_SUPPLY_STABILITY_RESULT_KO.md) · [rc.3 결과](A04_V11_RC3_44100_RECOVERY_RESULT_KO.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-16 KST · 독립 검증자 · 설계자 승인: rc.4에서 미채택된 두 조건만 예방적 선행 예약 고도화 진행. 기준 39ce6aada26486efd527b287cef908a4c652bf31. rc.4 P01 4/4 PASS 인정. 공급 안정성 우선 원칙에 따라 44100/29 및 384000/256의 rc.4 정책 채택 승인, 48000/32 및 88200/59의 rc.4 정책 채택 보류(기존 rc.1 성공 정책 보존). 누적 P01 성공 32/32는 여러 DLL 실측 근거이며 단일 DLL 전수 실측 아님. v1.0.0 Golden 및 모든 성공 후보/증거 불변. 신규 Golden 확정은 후속 독립 판정과 설계자 결정에 따름.

## 1. 목적함수 및 기존 실측 비교
| 실제 Fs/H=S | 항목 | rc.1 성공 기준 | rc.4 미채택 |
|---|---|---:|---:|
|48000/32|P1/P2 >2T|61/64|124/127|
|48000/32|P2 >2T excess ms|10.704667|10.796367|
|48000/32|Peak debt ms|40.7451|1.8703|
|48000/32|Added/repaid ms|128.6465|75.5883|
|48000/32|P2 short gaps|63|125|
|48000/32|P2 jitter P99 ms|.396733|.394227|
|48000/32|T02 P99/max ms|.044386/2.6921|.038700/.9061|
|48000/32|CPU %|.296779|.440024|
|88200/59|P1/P2 >2T|34/36|90/96|
|88200/59|P2 >2T excess ms|3.216335|9.168926|
|88200/59|Peak debt ms|40.0616|1.6591|
|88200/59|Added/repaid ms|105.3090|83.6821|
|88200/59|P2 short gaps|43|196|
|88200/59|P2 jitter P99 ms|.393800|.400900|
|88200/59|T02 P99/max ms|.035600/.5378|.050300/.4220|
|88200/59|CPU %|.377432|.439908|

모든 기존 관측 P01 PASS, 종료 D=0. rc.4에서 최대 부채는 95% 이상 감소했으나 P03 회귀로 채택하지 않았다. 44100/29의 preventive 정책은 P1/P2 >2T 259/326→142/243, added debt929.0107→224.7570ms. 해당 성공 기술을 두 조건에 적용하여 부채 발생 예방과 공급 간격 안정성을 함께 개선할 수 있는지 검증한다. 44100/29의 T/4 회수와 타겟별 조건이 다르므로 이식 효과는 가설이다. rc.4의 44.1k/384k 채택은 실제 제품 통합 완료를 뜻하지 않는다.

## 2. 단일 후보 구현
- 실제 rc.4 현장 소스 및 DLL SHA256 3305ab77de3de839fdbf52704088e068cc0029df85463c9a15bf2f2e20cb6ca1 신원 확인, 별도 경로 복사. NativeDriver.cpp 8f92d3a61e41c868e6700375349b01f1f9a68e7d303c3f806801a02e6a0cff22, Rc4WakePolicy.h 8a3c8bf80326890463147ba98f5e850942fca0554b539e53b950b251f5b3d945, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618. 모든 원본 보존.
- 실제 협상 (48000,32), (88200,59)만 Rc4WakePolicy::policy의 debtOnly에서 preventive로 변경. D=0 및 D>0 모두 확대 cap=min(T,500us) 허용, 실제 lead는 기존 EWMA 1/8 및 hysteresis가 결정. 고정 500us lead 강제 금지. QPF10MHz 기준 base3333/3344ticks→최대5000ticks. 44.1k의 성공 방식과 동일한 cap 정책, T/8 회수 유지.
- 보호할 기존 30조건: 44100/29 preventive+T/4 그대로, 384000/256 debtOnly+T/8 그대로, 192000/128 rc.2 debtOnly+T/8 그대로, 나머지 27조건 기존 baseline 그대로. 같은 주파수의 다른 H에 확대 금지. 정책 선택자 및 기능검사/필수 측정기 식별의 최소 변경만 허용. 기존 rc.4 진단 재사용. R3Schedule.h/AdaptiveWake.h/Rc3RepaymentPolicy.h 및 실제 timer/callback 경로 수정 금지.
- 기존 selected 이후 callback, ceil(T/2) 및 기존 안전 floor, 실제 완료·ownership, rational nominal, overdue 부채 적립 및 일시 연장 분리, S=H/PCM/format/order/transport/ABI/getter/createBuffers, stop/fault/terminal 보존. 기존 500us 이내 cancellable tail, 정상 reset. 전원/HPET/전역 timer resolution/MMCSS/추가 spin 변경 금지. 진단에서 D=0/D>0 분리, actual lead/clips/entry lateness/overdue/extension/added/repaid/final/tail/CPU, P1/P2 간격 및 T02 기록. 추가 hot-path 파일 기록 금지.
- 기존 기능검사 재사용 및 정책 테스트 갱신: 실제 2변경/30보호, 전체 8rate×1..4096 selector 검사, 기존 타겟 정책 및 비대상 EWMA 동등성, cap/reset/deadline 보호. 기존 성공 조건 신규 현장 실측 금지. 보호 근거는 소스 diff와 기능검사이며 실행 타이밍 동일성 주장이 아님.

## 3. 단일 실행
48000/32→88200/59, PCM32LE stereo 각30초, 총 순수 실측60초, 동일 후보 DLL. rc.4 환경·신호·측정기/판정식 유지. 한 명령으로 빌드/임시 등록/2조건 연속 실측/복구/증거 포장. 안전한 성능 실패 기록 후 다음 조건 실행, 안전/복구 실패는 기존 규범. 부하·수동 타이밍·중간 승인·나머지 30조건 실측·자동 반복/후보 추가 금지.

## 4. 판정 및 제출
P01 절대조건 및 종료 D=0 회복 유지. P03 공급 안정성 우선, P02 순간 부채 및 발생량 개선, P04~06 전수 비교. 신규 수치 합격관문 없음. rc.1 성공 정책을 채택 비교 기준으로, rc.4 미채택 결과를 개선 경과 비교로 사용. P1/P2 >2T 빈도·초과량·최대 간격·짧은 간격 및 지터/전달/CPU의 상충을 명시하고 조건별 채택/보류 권고. rc.4 대비 개선만으로 rc.1 대비 공급 안정성이 열등한 조건 자동 채택 금지. 개선되지 않으면 rc.1 baseline 정책 보존 권고. 자동 소스 통합/수정/재시험/Golden 승격 금지. 실제 diff/hash, 현장 DLL/측정기/실행기 hash, 원자료 및 P01~06 CSV, 기능검사·복구 증거, native 7z -t7z -v400m Full/Review SHA256, 한영 결과와 고정 검증요청 링크 제출. 비공개 SDK/소스/raw 공개 금지.
검증 근거: rc.4 실제 실행기 내장 정책/NativeDriver 변경분 및 CSV/현장 로그를 독립 대조했다. 압축 원자료 직접 추출/재해시는 접근 제한으로 구현자의 원자료 검수 기록을 인수했다. 본 지시는 검증자 문서이며 제품 소스 수정/시험 완료가 아니다.
