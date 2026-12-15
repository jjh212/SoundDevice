# SH01 — 공유모드 최소 주기 계약 변경 및 8주파수×3계열 통합 실측 구현지시서
[English](SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE.md) · [독점 Golden](../EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md) · [기존 공유 성공](T02_68F180_INDEPENDENT_REVIEW_T03_DIRECTIVE_KO.md)

2026-12-16 KST · 설계자 승인 · 독립 검증자 최초 지시. 기준 7585d0bfe96cfca8d3898150815cd14996b81879. WASAPI 공유(앱 직접 지정) 및 Windows 공유(기본 출력 상속)의 공통 엔진 취득 경로 개발. 독점 알고리즘 Golden 동결, 기존 공유 68f 성공본 보존.

## 1. 목적함수 및 설계 확정
Sound Device는 가장 빠르고 정확하며 안정적인 PCM 취득·공급만 담당한다. 재생용 중간 버퍼, DSP, 출력 클럭 동기화 및 DAC 출력은 Sound Processor 범위이며 본 제품에 추가하지 않는다.
두 공유모드의 최소 지원 목표 Hmin=round-half-up(32*Fs/48000), 실제 Windows Audio Engine/ACX 공급 H에 대해 S=H. 최소 지원 목표와 엔진 유도 목표는 별개. 32/48/64f 계열을 비교한 후 안정적으로 지원 가능한 최저 유도 주기를 선택한다. 68f는 기존 성공/복귀 기준. 32f/64f 리듬게임 버퍼와 엔진 주기의 정합성을 높여 게임과 다른 앱 동시 재생에서 불필요한 대기·버퍼링을 줄이는 목적이다. 불일치 자체를 PCM 손실로 간주하지 않는다. 개별 앱 버퍼 강제 변경, 재생 중단, 앱별 PCM 분리/재혼합 금지.

## 2. STEP 01 — 계약 변경 및 실제 협상 능력 확인
- 공유 Golden 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC를 별도 후보 기반으로 고정. 기존 WASAPI-SH/WIN-SH v1.0.0 보존. 독점 ASIO v1.1.0 및 WASAPI-EX v1.0.0 알고리즘/기존 바이너리 보존. 후보 식별 SH01-rc.1, 모드별 버전 승격은 독립 판정 이후. 최종 독점/공유 통합은 본 범위 밖.
- 기존 Device.cpp 실제 경로 product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp의 SdLabPacketConstraints base/RAW/DEFAULT 10000→5000hns(1ms→0.5ms). 독점 R3에서 승인된 선언 방식을 재사용. 공통 장치 속성 변경임을 명시하고 기존 독점 공급 경로 코드를 변경하지 않는다. R3 독점 알고리즘을 공유에 통째로 이식하거나 기존 성공 패키지를 덮어쓰지 않는다. 실제 적용 및 캐시/복구 속성 확인. 0.5ms 선언은 OS 최소 능력 제약으로, 32f 고정 또는 실제 최소값 32f 보장이 아니다.
- 기존 [CapabilityByRate.csv](../../../experiments/STEP08/T01/20261213-190045_8c8c29eb/derived/CapabilityByRate.csv): 8rate fundamental=1f, min=45/48/89/96/177/192/353/384f, default=max=441/480/882/960/1764/1920/3528/3840f. 변경 후 실제 동일 endpoint/mix format에서 IAudioClient3::GetSharedModeEnginePeriod의 default/fundamental/min/max 및 GetCurrentSharedModeEnginePeriod, GetDevicePeriod, 실제 인터페이스 제약을 8rate 모두 확인. 1f 유지 및 목표 32계열 합법 여부 기록. 실제 엔진 최소가 설계 목표보다 낮더라도 Requester는 본 시험 목표 미만 요청하지 않는다. 협상 합법성은 min<=H<=max 및 H%fundamental==0.
- PcmAppObserveRequesterFirstTest.cpp의 기존 IAudioClient3 경로 및 성공 선행 준비 활용, 고정68 요청을 시험 파라미터화. 현재 실제 형식에서 EVENTCALLBACK InitializeSharedAudioStream, Start 및 실제 engine period 확인. 기존 ACX AllocateRtPackets의 실제 packet bytes/blockAlign, PcmSubmit/PcmPublish/consumer record에서 S=H 확인. 기존 고정값/검사 때문에 실제 S=H를 차단할 때만 최소 수정, 변경 근거 명시. 최초 matrix 전 기존 공급 스케줄러/타이머/클럭 회수 알고리즘의 임의 고도화 금지. 신규 시험 측정기만 필요한 만큼 확장.
- STEP01 계약 확인 후 동일 실행기에서 STEP02 자동 진행. 협상 거부/형식 불일치/주기 잠금/상이 협상은 해당 조건 결과에 남기고 안전한 다른 조건을 계속한다. 목표가 합법이어도 실제 초기화/Start/current/ACX H 확인 전 성공 아님. 최소값을 맞추려고 임의 OS/registry/HPET/timer resolution/전원 조정 금지.

## 3. STEP 02 — 24조건 실측
|Fs (Hz)|32계열 H|48계열 H|64계열 H|
|---:|---:|---:|---:|
|44100|29|44|59|
|48000|32|48|64|
|88200|59|88|118|
|96000|64|96|128|
|176400|118|176|235|
|192000|128|192|256|
|352800|235|353|470|
|384000|256|384|512|

각 30초 순수 정상 관측, 총 24조건/720초. 한 후보 SYS, 동일 공유 엔진 경로, 한 명령 자동 순차 실행(32계열 8rate→48계열 8rate→64계열 8rate). 공통 엔진 성능 매트릭스는 24조건이며 두 라우팅 모드별 48조건으로 중복하지 않는다. 실제 앱 직접 지정/기본 출력 상속 및 다중 앱 호환성의 별도 검증은 후속 범위. 기존 68f 전수/독점 반복 시험 없음. 비트 심도는 ASIO 비교와 동일 PCM32 stereo 목표, 실제 공유 mix format/엔진 출력 포맷을 확인(Windows float32 등 실제 표현 차이 별도 기록). 무리한 변환/실제 포맷을 숨긴 대체 시험 금지. 실제 협상 형식이 다르면 명시하고 목표 형식 및 경계의 증거를 분리한다.
- 기존 시험기 기반 자동 IAudioClient3 공유 render host를 사용해 재배포 가능한 결정적 비영 신호를 정상 연속 제출. 실제 합법 target을 정확히 요청, 기존 선행 준비와 수신기 준비/시작 경계를 기록. 다른 앱 수동 시작/재시작 또는 타이밍 맞춤 요구 금지. 대상 endpoint 정확히 식별, 일반 앱 강제 종료 금지. 외부 부하 없음. 포맷 변경/클라이언트 해제 및 재협상을 자동 수행, 원래 설정 복구. 기존 신호 경계 및 실제 측정 규약 유지.
- 요청 H, 현재 engine H, 실제 ACX packet H, 실제 P1/P2 S를 각각 기록. 목표 H와 실제 H가 다르면 TARGET_PASS 아님; 관측된 실제 값의 별도 성과로 기록. 해당 시험에서 대체 프레임으로 자동 합격 처리하거나 1f 탐색/후속 후보 추가 금지. 다른 세션에 의해 period/format locked이면 HRESULT와 현재 상태 기록, 강제 해제하지 않는다.
- P01: 실제 믹서 이후 P1→P2 전 구간 PCM bytes/format/channel/order/seq/frame exact100%, 변형/누락/중복/역순/설명되지 않은 불연속 0, 정상 시간축 연속 공급, 정상 종료/복구. 준비/steady/drain, partial final packet, epoch, 최초 등록 경계 별도. 종단 누락 및 소스 공급 불충분을 숨기지 않는다. 실제 평균 공급률, 누적 위상/회수, 적용 가능한 clock debt와 종료 상태 기록. 믹서 전 P0와 믹서 후 PCM 동일성을 가정하지 않는다. P0 신호 변환/믹싱 여부 및 매칭 증거가 있는 경우만 T01/T02 산출, 없으면 NOT_MEASURED 및 이유. 기존 P1/P2/T12, P02 clock, P03 >2T 횟수/초과량·short/max gap, P04 jitter P50/P95/P99/max, P05 측정 가능한 T01/T12/T02, P06 CPU/메모리 전수 기록. T=실제 H/Fs. P01 외 새 수치 합격관문 없음. 기존 동일 경계 비교 우선, 물리 DAC 지연으로 해석 금지.

## 4. 단일 실행 및 제출
기존 유효 인증서 재사용, 필요한 빌드·서명·설치 1회, 계약 확인과 24조건 자동 순차, 안전한 실패 기록 및 계속, 정상 복구와 자료 자동 취합. 일회성 잠금/중간 승인/불필요한 재서명 금지. 실제 안전 실패·미복구는 헌법에 따른다. 기존 시험기/설정/Balanced 및 계측 정의 재사용, 동일 후보와 실제 환경/포맷/해시/계약 기록. 기존 성공 소스/서명 패키지/증거 훼손 금지.
GitHub 한영 동일 커밋 검증요청서: 실제 source diff, 제품/runner/tester/SYS/INF/CAT SHA256, 변경 전후 capability, 실제 target/current/ACX/S 및 P01~06 24행 결과, 원자료/실패 로그/복구 및 정책별 비교. native 7z -t7z -v400m Full/Review와 SHA256, 보호 자료 비공개. 공개 불가 원자료는 보존 위치 및 제한 명시. 구현 후 독립 검증 요청, 추가 알고리즘 변경/새 실험/Golden 자동 승격 금지.

## 5. STEP 03 — 실측 후 설계 확정(현재 미승인 구현)
P01 통과 후보에서 공급 안정성 우선 및 지연/자원 비용 비교 후 최소 안정 유도 목표 선택. 필요 시 실패/열세 조건만 고도화. 실제 합법적인 1f 격자에 따른 최솟값 우선 협상 정책, 기존 엔진 주기 잠금 수용, requester 상시 운용 및 다중 앱 처리 설계는 결과 이후 확정. 32/48/64 계열 시험이 모든 중간 H의 실측 성공을 의미하지 않는다. 공유 신규 Golden 및 독점 최종 바이너리 통합, A06-03~06은 후속. 본 지시서 등록은 구현/실측 완료가 아니다.
