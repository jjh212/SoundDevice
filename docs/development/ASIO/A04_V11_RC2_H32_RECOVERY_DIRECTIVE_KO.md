# ASIO v1.1.0-rc.2 — H32 실패 2조건 클럭 회복 고도화 구현지시서
[English](A04_V11_RC2_H32_RECOVERY_DIRECTIVE.md) · [rc.1 결과](A04_V11_RC1_MATRIX30_RESULT_KO.md) · [기존 32조건 지시](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE_KO.md) · [WASAPI R3 성공 기술](A06_02_R3_H32_IMPLEMENTATION_KO.md)

2026-12-15 KST · 독립 검증자 · 설계자 승인: 32f 계열 44.1/192kHz만 고도화, 나머지 로직 보존, WASAPI 독점 성공 기술 참고, 진행. 기준 738c0cec9981da6329230922b9c0169c3ed81254. rc.1 전체 채택 보류 및 v1.0.0 Golden 유지. A06-03~06 대기.

## 1. 기존 성과 및 실패 원인 범위
rc.1: 실제 협상 및 PCM exact/normal terminal 32/32, P01 정상 시간축 30/32. 32행 성능 CSV의 매핑·합계(165840749f, 675296 records, 960.2989353s) 및 콘솔 32행 exact/terminal 기록을 독립 대조했다. NativeDriver.cpp 실행기 내장 원본을 비교하여 getter/createBuffers만 변경된 사실 및 공개 CaptureCore/AsioSupply의 validHostFrames 정책을 확인했다. 원본 압축의 독립 추출/PCM 재비교는 이번 검증 환경에서 불가하여 기존 구현자 검수 기록을 인수한다. 성공 30조건 재시험 없음.

| 실제 Fs/H=S | P1 공급률 % | 누적 부채 ms | 회수 ms | 잔여 ms | peak ms | P1/P2 >2T | wake clip/samples |
|---|---:|---:|---:|---:|---:|---|---|
|44100/29|99.688537|1343.8885|1250.6102|93.2783|104.4865|218/228|28133/45022|
|192000/128|99.935985|172.8522|154.0150|18.8372|57.1384|135/136|20745/44944|

실제 R3Schedule.h SHA256 a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b: 회수=min(T/8,D,base-safe), 일시 extension은 D 미적립. AdaptiveWake.h 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e: EWMA alpha1/8, clipping 및 lead cap=min(T/2,500us), T/8 활성, T/16 비활성. NativeDriver::run은 실제 callback 반환 후 plan, selected를 변경하지 않는 첫 타이머 선행 예약 및 bounded cancellable QPC tail wait를 수행한다. 44.1k wake clip 62.49%, 192k 46.16%; clip은 성공 조건에도 존재한다. 실패는 공급 지연 발생과 회복 부족이며, 특정 OS 원인 또는 T/8 회수 상한 자체가 원인으로 확정된 것은 아니다.

## 2. WASAPI 성공 기술 참고 및 단일 후보
WASAPI-EX R3 제품 40c1af2506a141348081195d11a6f4a7741f7967, StreamEngine.cpp blob 4e299573b4d3d236e6e4fb155d8b762bf5cf73c1, 764~819행 직접 확인: 실제 overdue와 일시 안전 연장 분리, T/8 회수, 실제 safety floor와 선택 기한 분리, 실제 slack에 따른 선행 예약. H32 8/8 P01 및 종료 D=0. ASIO의 사용자 모드 wake/tail과 WASAPI ACX 커널 refill/notify는 다르다. WASAPI의 조기 공급/슬롯 정책이나 T/8 lead 상한을 그대로 이식하지 않는다.

단일 rc.2 가설: **실제 부채가 남은 구간에서 기존 선행 예약 추정/보상 상한의 포화로 인한 추가 지연을 줄여, 기존 T/8 회수 기회를 확보한다.** T/4 회수 변경은 이번에 하지 않는다.
- 실제 negotiated (Fs,H)=(44100,29) 또는 (192000,128)에서만 고도화 분기 활성. 다른 모든 Fs/H, 32f 계열의 다른 6조건과 상위 계열 24조건은 rc.1 실행 로직 그대로. 동일 주파수의 큰 H에도 적용 금지.
- 기존 R3 debt 적립/회수, T/8 회수 상한, ceil(T/2) 안전 간격, rational nominal, 안전한 실제 완료/소유권 및 selected 이후에만 callback 원칙 보존. 안전 간격 완화, PCM/프레임/시간축 조작, 종료 부채 강제 초기화 금지.
- 기존 R5.2 선행 예약 알고리즘을 기반으로, 대상 조건에서 실제 D>0인 경우에 한하여 추정값/lead 상한을 기존 min(T/2,500us)에서 최대 min(T,500us)까지 적응적으로 활용하는 회복 구간 정책을 단일 구현한다. 기존 EWMA alpha/활성·비활성 문턱/학습 제외/stop·fault 취소 보존. D=0이면 기존 상한/정책으로 복귀(추정값과 lead 정합, stale 상태 없음). 실제 잔여 시간으로 선행 예약을 제한하고 selected 이전 callback 금지. 기존 bounded tail wait의 실제 상한을 500us 이내 유지하며 추가 반복 예약/무한 spin/전역 timer 설정 금지. WASAPI의 safety/selected 분리 원칙 적용: ASIO timer wake 자체는 callback이 아니므로 안전 floor 전 wake가 가능하되 실제 callback은 selected와 완료 간격 모두 충족해야 한다. 다른 회수 상한/후보를 병행하지 않는다.
- 기존 raw 및 회계로 실제 late wake, overdue, extension, 회수 가능 slack, T/8 cap binding 여부를 원인 분석에 활용. 새 진단은 필요 최소 집계(실제 적용 lead, clip, debt-active, repay 기회/상한 제한, added/repaid/final, actual entry vs selected)만 기록하며 PCM 경로 변경/과도한 hot-path logging 금지. 기존 계측 및 시험기 재사용. 가설과 실제 효과 구분.

## 3. 실험
| Fs | H=S | 조건별 실측 |
|---:|---:|---:|
|44100|29|30초|
|192000|128|30초|

rc.1 실제 소스/후보 DLL SHA256 5924bc8d0798da2c4b401a058e05706230eff353dc58c01c29411d9deaf5efe3 및 원본 증거 보존. 별도 경로 rc.2 단일 후보, 단일 명령으로 필요한 빌드/임시 등록/두 조건 자동 순차 실측/정리/압축. PCM32LE stereo, 기존 환경/측정 정의, 동일 후보 DLL, 순수60초. 외부 부하/다른 주파수·H 실측/후보 탐색/수동 타이밍/중간 승인/자동 재시험 금지. 다른 30조건은 실제 소스 diff, 분기 및 기존 기능검사로 보존 확인(신규 현장 반복 없음). 실제 안전상 중단 사유 발생 시 기존 복구 절차 적용.

## 4. 판정 및 제출
P01 정상 시간축·PCM exact100%·H=S·정상 terminal 절대조건. P02 실제 공급률/phase/debt 회수 및 종료 잔여, P03~06 기존 정의 전수 기록 및 rc.1 해당 조건 비교. 성공 목적: 두 실패 조건 정상 공급 복구 및 종료 부채 회수. P02~06 새로운 수치 관문 없음. 두 조건 PASS 시 rc.1 기존 30조건의 보존 증거와 함께 후속 독립 판정 요청; 다른 DLL의 증거를 단일 32조건 재실측으로 표기하지 않는다. 실패 시 원인·기존 증거 보존, 자동 변경/재시험 없음.
실제 private source diff/hash, 후보 DLL/실행기/측정기 SHA256, 두 조건 원자료와 CSV/PCM/QPC/회수·wake 통계/복구, native 7z -t7z -v400m Full/Review 및 SHA256. 한영 결과/독립 검증 요청 GitHub 고정 링크. ASIO v1.0.0 Golden, rc.1 성공 30조건 및 WASAPI/공유 Golden 보호. 제품 승격은 독립 검증과 설계자 결정 후. 본 커밋은 검증자 문서 등록이며 제품 구현/실측 완료 아님.
