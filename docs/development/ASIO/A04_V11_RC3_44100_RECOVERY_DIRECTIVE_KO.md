# ASIO v1.1.0-rc.3 — 44.1kHz 29f 단독 클럭 부채 회수 고도화 구현지시서
[English](A04_V11_RC3_44100_RECOVERY_DIRECTIVE.md) · [rc.2 결과](A04_V11_RC2_H32_RECOVERY_RESULT_KO.md) · [rc.2 지시](A04_V11_RC2_H32_RECOVERY_DIRECTIVE_KO.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-15 KST · 독립 검증자 · 설계자 승인: 44.1kHz 29f 단독 T/4 회수 고도화 진행. 기준 90e0043afa7ea248459dd47833768c059eef4599. rc.2의 192kHz 128f P01 PASS를 인정하고 보존한다. rc.1 30조건과 합산 성공 증거 31/32. 44.1kHz 29f 정상 시간축 회복 HOLD. ASIO v1.0.0 Golden 유지, A06-03~06 대기.

## 1. 검증 근거 및 목적
rc.2 actual H=S/PCM exact/normal terminal 2/2, 7085067f/90651 records/60.0191149s. 독립 검증자는 제출 성능 CSV 및 현장 콘솔, 실행기 내장 NativeDriver.cpp/AdaptiveWake.h의 실제 소스 비교를 완료했다. 압축 원본 직접 추출/재해시 및 PCM 재비교는 접근 제한으로 미실시, 구현자 원본 검수 기록을 인수한다.
| Fs/H | rc.1→rc.2 P1 공급률 % | peak debt ms | final debt ms | rc.2 T/8 도달/회수 횟수 | 판정 |
|---|---|---|---|---|---|
|44100/29|99.688537→99.995143|104.4865→2.2923|93.2783→0.8201|6320/7739|HOLD|
|192000/128|99.935985→99.999883|57.1384→1.9283|18.8372→0|828/1026|PASS|

44.1kHz 실제 누적 부채 1343.8885→579.1783ms, 회수 578.3582ms, 잔여 0.8201ms. 회수 중 81.66%가 기존 T/8 상한에 도달했다. 상한 도달은 추가 회수 가능 slack의 존재를 보장하지 않으나 회수 상한 고도화의 실측 근거다. rc.2 선행 예약 성공 기술을 유지하고 해당 조건에 한하여 회수 상한 확대가 실효 회수량 및 정상 시간축 회복을 개선하는지 검증한다.

## 2. 구현 범위 — 단일 후보
- 실제 rc.2 현장 소스 및 DLL SHA256 085a44e533b9472de4815a18906b22890957f70e41863f665620266bb8e1675b 기반, 별도 경로에 복사하여 수정. 기존 Golden/rc.1/rc.2 파일 및 증거 불변. rc.2 NativeDriver.cpp SHA256 c19e0e26f261c1ea02c041deebbad25858a1a0bc5fe83d8a1c3951f5f4793f5e, AdaptiveWake.h 86c4bb2b4320c6df3214bd95fa12852cf5dbe476494369e7abd8d58f8fdb1106, R3Schedule.h a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b 신원 확인.
- 실제 협상 (Fs,H)=(44100,29)에서만 R3의 회수 상한을 floor(T/8)에서 floor(T/4)로 변경. QPC 10MHz 예시 821→1643ticks(82.1→164.3us). 실제 QPF 및 기존 정수 산술 사용. 회수량=min(상한,실제 남은 부채,base-safe). 다른 모든 Fs/H는 T/8과 rc.2의 기존 로직 그대로. 특히 192000/128의 rc.2 선행 예약 및 회수 로직 변경 금지. 대상 식별은 실제 rate/H 기준, 같은 rate의 다른 H에는 미적용.
- 기존 R3 실제 overdue 적립, 일시 안전 연장 부채 미적립, overdue 계획 당일 중복 회수 금지, ceil(T/2) 최소 완료 간격, absolute rational nominal, selected 및 실제 완료 보호 유지. rc.2 adaptive cap 정책 및 EWMA/학습 제외/stop·fault 취소/500us bounded tail 경로 유지. 추가 예약/스핀/전역 설정 변경 없음. S=H, PCM byte/format/order, ownership, transport/ABI, getter/createBuffers 및 정상 terminal 불변. 부채 강제 0 처리, 정지 후 가짜 회수, 시간축/측정기 판정식 변경 금지.
- 기존 회수 진단에서 실제 적용 상한을 반영하도록 T/8 도달 표시를 대상별 상한 도달로 정합하고 의미/단위를 보고한다. 필요 최소 집계로 실제 cap, 회수량, cap 도달/회수 횟수, cap 초과 실제 회수 가능 slack, overdue/extension, added/repaid/final, wake/lead 및 P02~06 기록. 이전 통계와 비교 가능성 유지. 기존 기능검사 재사용, 두 대상 및 비대상 분기/안전 경계/회계 산술 자체검수. 기존 성공 31조건은 실제 diff와 분기·기능검사로 보존 증명하며 신규 현장 실측 금지. 다른 후보 병행 금지.

## 3. 실측 — 한 번, 한 조건
| Fs | H=S | Format | 관측 |
|---:|---:|---|---:|
|44100|29|PCM32LE stereo|30초|

기존 rc.2 측정 환경·정의 및 결정적 신호 사용. 단일 실행 명령으로 필요 빌드/임시 등록/자동 30초 실측/정상 복구/증거 취합. 부하·수동 타이밍·중간 승인·192kHz 재시험·32조건 반복·자동 추가 후보/재시험 금지. 기존 안전 및 복구 규범 적용.

## 4. 평가 및 제출
P01 기존 절대조건: PCM exact100%, 변형/누락/중복/역순/비정상 중단0, 실제 H=S, 정상 시간축 공급·정상 terminal. 회복 목표는 정상 공급 및 종료 부채 회수. P02~06 기존 정의 전수 기록, rc.1/rc.2 44.1kHz 동등 조건 비교. 별도 숫자 합격관문 신설 없음. 특히 회수량/상한 도달, P2 2T 초과, 지터, T02, CPU와 순간 부채를 함께 확인. 정상 공급 회복 여부는 실측 판정한다. 실제 source diff/hash, 후보 DLL/실행기/측정기 SHA256, 원자료 PCM/QPC/CSV/회수 통계 및 복구, native 7z -t7z -v400m Full/Review SHA256, 한영 결과 및 독립 검증요청 고정 링크 제출. 비공개 소스/원자료 공개 금지. 성공 시 기존 31조건 보존과 합산 성공 범위 판정 요청(단일 DLL 32조건 실측과 혼동 금지). Golden 자동 승격 금지. 본 문서는 검증자 지시 등록으로 제품 구현/실측 완료가 아니다.
