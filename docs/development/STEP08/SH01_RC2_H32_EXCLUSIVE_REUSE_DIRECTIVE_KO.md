# SH01-rc.2 — WASAPI 독점 R3 성공 알고리즘 적용 및 공유 32f 계열 8주파수 실측 구현지시서
[English](SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE.md) · [rc.1 지시](SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE_KO.md) · [rc.1 실측 결과](https://github.com/jjh212/SoundDevice/blob/32a6305848a8f7ebc6a95b65d8df899e7a4948e0/docs/development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_RESULT_KO.md) · [독점 Golden](../EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md)

2026-12-16 KST · 설계자 확정: WASAPI 독점모드 최적화 그대로 적용, 목표 32f 유지. 실패하더라도 먼저 32f 성공 기술을 적용·검증하고 필요 시 후속 판단한다. 최초부터 48/64f로 완화 금지.

## 1. rc.1 독립 검수 및 결정
제품 98540ef6b512fa67be6d9455a35388505b1fbad6의 공유 Golden 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 대비 실제 변경 파일은 Device.cpp 하나, base/RAW/DEFAULT 5000hns. StreamEngine.cpp blob 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47 동일. 결과 보고서와 비공개 SH01_rc1_24cell_independent_metrics.csv의 24행을 대조했다. 23 초기화/실제 목표 H=S 관측(중단 4 포함), 19 정상 30초 관측, 100721286 취득 프레임 일치 보고. 32계열 0 PASS/4 HOLD/4 FAIL; 48계열 0 PASS/0 HOLD/8 FAIL; 64계열 1 trace PASS*/7 HOLD/0 FAIL. 48계열 정상 관측 7조건 공급률 79.2557~83.9291%, 64계열 99.9262~100.0007%. 32계열 44.1/29 초기화 0x88890016, 88.2/59 및 176.4/118 B13, 384/256 B11(reason6). 32계열 48/96/192/352.8k 정상 관측이지만 회복 미확정. 44.1/44·59 실제 PCM16, 나머지 초기화 21조건 float32. 8rate 최소 H 23/24/45/48/89/96/177/192, fundamental1. 원자료 7z 직접 materialize 권한 부재로 원시 ETL/PCM/바이너리 재검증 불가; 구현자 보고 및 CSV와 Git 소스 직접 대조 범위의 판정. KS topology 귀속 및 복구 비교 OPEN, 내부 최종 부채 미계측; 기존 복구 성공 보고를 인정하여 후속 실험 진행 허용. rc.1 채택/Golden 승격 없음. 기존 1ms/68f 및 독점 Golden 보호. 

## 2. 구현 — 이미 성공한 R3 기술 그대로 재사용
- 기반 rc.1 제품 98540ef6b512fa67be6d9455a35388505b1fbad6. 독점 R3 성공 제품 40c1af2506a141348081195d11a6f4a7741f7967, SYS 43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10, StreamEngine.cpp blob 4e299573b4d3d236e6e4fb155d8b762bf5cf73c1. 독점 R3의 검증된 H32 분기, 관련 상태 초기화/수명주기, PcmDelivery refill 상태 및 안전 검증 의존부를 소스 단위로 직접 재사용한다. 공유 기반의 나머지 성공 경로 및 공개 ABI 유지. 기존 독점 Golden 소스/패키지 변경 금지.
- R3의 절대 rational deadline, 실제 overdue+T 부채, 임시 안전 예약 B54 부채 제외, 정상 통지 T/2 및 비정상 T 안전 간격, 정상·nonoverdue 조건 T/8 제한 회수, EWMA 적응형 선행 예약과 cap=min(T/2,500us), lead 제한 T/8 및 slack/2, 실제 refill state 기반 generation당 최대 1회 defer, 안전한 early dispatch, 정상 lifecycle reset 및 실제 부채 계측을 그대로 보존. 신규 수학/타이머/회수 알고리즘·임의 상수 조정·스케줄러 전면 교체 금지.
- 기존 R3 H32 활성화는 StreamEngine.cpp 1157~1159의 integer PCM32, 2 slots, blockAlign8, 실제 32계열 period<1ms 조건. 공유 실제 float32를 지원하도록 표현 조건을 최소 확장하되 실제 형식/원본 bytes, MDL/slot/offset/packet size 검증, refill 소유권, 실제 H=S를 보존한다. 실제 협상 PCM16 등은 별도로 정확히 기록하고 해당 표현 안전성에 맞는 최소 호환 적용만 허용. 정수/float 변환·가짜 슬롯·가짜 완료·강제 재혼합 금지. 각 조건 실제 H32 분기 진입 및 종료 내부 부채 기록. 공통 ACX 경계에서 독점/공유를 추정하지 않는다.
- 44.1/29 초기화 HRESULT 원인(실제 mix 형식, 요청/지원/현재 주기, buffer/format/session 계약) 분석 및 필요한 최소 협상 수정. 협상 실패를 스케줄러 실패와 구분. 합법 29f를 더 큰 H로 대체하지 않는다. B11/B13 reason6 실제 submission/slot/refill 순서 추적 및 R3 보호 재사용. 실제 원인 확인 없이 측정 오류 무시/안전 검사 완화 금지. 48계열 공급 실패는 rc.1 기록 보존, 이번에는 수정·재시험 범위 밖. 

## 3. 실측 — 단일 후보 8조건
| Fs (Hz) | H=S |
|---:|---:|
|44100|29|
|48000|32|
|88200|59|
|96000|64|
|176400|118|
|192000|128|
|352800|235|
|384000|256|

각 정상 30초, 8조건/240초. 한 명령으로 동일 후보 빌드/기존 인증서 서명/설치 1회 및 자동 순차 실측/복구/취합. rc.1과 동일 공유 호스트·환경·비영 신호·실측 경계. 실제 engine H, ACX H, P1/P2 S, 실제 표현과 H32 활성화 확인. 44.1 협상 및 B11/B13 실패 원인·수정 근거와 실제 결과 함께 제출. P01 전 구간 P1→P2 PCM exact100%, 정상 연속 시간축 공급 및 정상 종료/복구; 실제 내부 부채 최종/peak 및 trace 비교, P02~P06 전수 기록, 새 수치 gate 없음. P0 매칭 미입증이면 T01/T02 NOT_MEASURED. 48/64계열·독점 반복·외부 부하·중간 승인·사용자 수동 타이밍·새 후보 자동 탐색 금지. 현재 성공 68f 및 독점 Golden 보존, rc.1 결과 불변. 기존 0.5ms 계약 유지, KS 정확 귀속/복구 비교는 동일 실행에서 가능한 증거 보강, 절차 별도 분할 금지.

## 4. 판정 및 제출
8조건 전수 결과 및 rc.1 동조건 비교, 실제 R3 재사용 소스 diff와 활성화/부채·refill 계측, source/SYS/INF/CAT/runner/tester SHA256, 실제 복구, 한영 동일 커밋 보고서, 7z native -t7z -v400m Full/Review 및 SHA256. P01 미충족 시 실제 실패 원인 및 기존 성공 기술 활용 가능한 개선점을 제시하고 독립 검증 요청. 32f 목표를 임의 포기하거나 48/64f 자동 채택하지 않는다. 최종 주기 완화는 32f 고도화 결과 검토 후 설계자 판단. 신규 Golden 및 최종 독점/공유 통합은 미승인.