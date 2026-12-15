# ASIO v1.1.0-rc.4 — 문제 4조건 공급 안정성·순간 부채 고도화 구현지시서
[English](A04_V11_RC4_SUPPLY_STABILITY_DIRECTIVE.md) · [rc.3 결과](A04_V11_RC3_44100_RECOVERY_RESULT_KO.md) · [rc.2 결과](A04_V11_RC2_H32_RECOVERY_RESULT_KO.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-16 KST · 독립 검증자 · 설계자 승인: 공급 안정성 우선, 문제 4조건만 고도화. 기준 a2d0636141240fba994384fa6b61e925e51225e2. rc.1~rc.3 누적 P01 성공 32/32를 인정한다(서로 다른 DLL). rc.3 최종 성공 후보 및 v1.0.0 Golden 보존. 신규 Golden 승격/공유모드 설계/A06 통합은 본 실측 판정 이후 설계자 결정.

## 1. 목적함수 및 실측 기준
| 실제 Fs/H=S | 기준 | P1/P2 >2T | 최대 부채 ms | P2 jitter P99 ms | T02 P99 ms | CPU % |
|---|---|---:|---:|---:|---:|---:|
|44100/29|rc.3|259/326|2.5381|.657496|.164346|.689996|
|48000/32|rc.1|61/64|40.7451|.396733|.044386|.296779|
|88200/59|rc.1|34/36|40.0616|.393800|.035600|.377432|
|384000/256|rc.1|118/128|49.4906|.409839|.046000|.328118|

모두 종료 부채0 및 P01 PASS. 기존 32조건 중 위 4조건만 수정한다. 44.1kHz는 2T 초과/short gap(2510)/지터/전달 지연/CPU 악화와 누적 부채929.0107ms가 문제이며, 48/88.2/384kHz는 최대 순간 부채가 문제다. 32f 계열 P2 >2T 합계911건, 64/128/256f 계열 15/1/0건. 48kHz v1.0.0 Golden 최대 부채2.1902ms는 참고값이며 신규 합격관문 아님. 공급 안정성(P03) 우선, 부채 생성 예방(P02) 및 P04~06의 동반 효과 평가. P01 절대 유지. 기존 28조건(192000/128 포함) 변경 및 재실측 금지.

## 2. 단일 후보 구현 — 검증된 선행 예약 기술의 예방적 적용
실제 rc.3 현장 소스 및 DLL SHA256 e3f6f19f64abd44c6fc774952c4a5249b4cd664fbd55fc7261b974e6391c7362를 신원 확인 후 별도 경로 복사. NativeDriver.cpp e8fdd442fc52d8a1dfc627b4441d8aad6b0546f4ebee2e57c24af42a15f96b7b, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb, Rc3RepaymentPolicy.h c425685c69ee10e2e4978e75095dc04c1ef90a98707c9132c98d3b8c7571e618 확인. 기존 소스/실행기/바이너리/증거 불변.

기존 실제 코드에서 first timer arm의 관측 excess를 EWMA(1/8)로 학습하며, base cap=min(floor(T/2),500us), recovery cap=min(T,500us). rc.2는 실제 44100/29 또는 192000/128의 D>0일 때만 확대하고 D=0이면 즉시 복귀한다. rc.3은 44100/29에 T/4 회수 추가. 타이머 관측 excess는 arm overhead 및 스케줄링을 포함하며 직접적인 원인 증명은 아니다.

- **44100/29:** 실제 협상된 이 쌍에서만 D=0에서도 확대 cap=min(T,500us)를 허용하여 기존 debt-active 보정의 예방적 적용을 검증한다. 고정 500us lead 강제 아님: 기존 EWMA/활성·비활성 hysteresis에 따라 실제 lead가 결정된다. D>0의 rc.3 경로, T/4 회수, 실제 안전 floor 및 deadline 불변. 초기/종료 상태 정상 reset.
- **48000/32, 88200/59, 384000/256:** rc.2에서 검증된 D>0 적응형 확대 cap을 해당 실제 협상 쌍에만 적용. D=0이면 base cap 복귀 및 estimate/lead clamp. T/8 회수 불변. QPF 10MHz에서 base 약333us→최대500us. 나머지 28조건의 기존 분기와 정책 불변(192000/128은 기존 rc.2 D>0 확대 그대로). 대상은 계열명이 아니라 실제 rate,H의 정확한 쌍.
- 실제 selected 이후 callback, 기존 ceil(T/2) 및 기타 기존 안전 floor, actual completion/ownership, rational nominal, overdue 적립/일시 연장 분리, T/8·T/4 회수 알고리즘, stop/fault, PCM/transport/ABI/협상/terminal 보존. R3Schedule.h 및 Rc3RepaymentPolicy.h 수정 금지. 기존 cancellable tail 경로만 사용, 요청 lead/tail 최대500us, 실제 OS 선점 경과시간 별도 기록. 추가 spin, 반복 예약 전략, timer resolution/HPET/전원/MMCSS 변경, 강제 debt reset 금지.
- 진단은 정책별 cap 적용/실제 lead, first arm clip 및 selected 대비 실제 entry, D=0/D>0 분리, overdue/extension/added/repaid/final, tail/CPU, P1/P2 간격과 P2 전달 지연으로 최소 집계. 기존 진단의 debt-active/expanded 의미 보존 또는 별도 명시. hot-path 파일 기록 금지. 기존 기능검사와 정확한 4대상/28비대상 분기 검사(192k 기존 정책 포함), 정상 reset/안전 deadline/상한 검증. 원본 보존과 diff 제출. 다른 후보/알고리즘 동시 도입 금지.

## 3. 단일 실행 — 4조건
44100/29, 48000/32, 88200/59, 384000/256 순서, 각각 PCM32LE stereo 30초, 총 순수 실측120초, 동일 후보 DLL. 기존 환경·측정기·신호·정의 유지. 한 명령으로 빌드/임시 등록/4조건 실행/복구/증거 포장. 안전한 성능 실패는 기록하고 다음 조건 진행, 안전/복구 실패는 기존 규범. 별도 부하/수동 타이밍/중간 승인/기존 28조건 실측/자동 반복 금지.

## 4. 판정 및 제출
P01 PCM exact100%, 정상 시간축 공급, 정상 종료/복구 및 실제 H=S 유지. 종료 부채 회복 보존. 신규 수치 합격관문 신설 없음. 44.1kHz는 P1/P2 >2T, excess 및 short gap 중심, P02/P04~06 함께 비교. 48/88.2/384kHz는 최대 부채 감소 및 P03 보존/개선 중심. P1과 P2를 구분하여 실제 callback/전달 원인 추론, 단일 관측으로 OS 원인 확정 금지. 4조건별 개선/회귀/유지 판정 및 채택 권고; 기존 성공보다 열등한 변경 자동 채택 금지. CPU/지터/전달 지연 비용 포함 종합판정, 개선하지 않은 조건은 기존 성공 정책 보존을 권고하되 자동 소스 수정/재시험 금지. 동일 DLL 32조건 신규 실측 주장 금지. 실제 소스 diff/hash, 현장 바이너리/측정기/runner hash, P01~06 CSV 및 원자료, 기능검사/복구, native 7z -t7z -v400m Full/Review SHA256, 한영 결과와 고정 검증요청 링크 제출. 비공개 SDK/소스/원자료 공개 금지. 검증자 지시 등록은 제품 수정·시험 완료가 아니다.
