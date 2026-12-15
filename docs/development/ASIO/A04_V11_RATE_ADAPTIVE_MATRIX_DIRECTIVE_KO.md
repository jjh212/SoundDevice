# ASIO v1.1.0-rc.1 — 주파수별 최소 버퍼 가변 협상 및 32조건 통합 실측 구현지시서
[English](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE.md) · [Golden 관리대장](../CAPTURE_MODE_GOLDEN_REGISTRY_KO.md) · [기존 Adaptive 승인](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · [ASIO 일정표](SCHEDULE_KO.md)

2026-12-15 KST · 독립 검증자 · 설계자 착수 승인: "다시 이것부터 해결하고 가자", "깃에 등록하고... 가자." 기존 인수 기준 a2074e97da031c645e5e7c3dcbf479850b9a5828. 본 지시가 이전 A06-03 우선 재개 및 추가 실험 금지의 ASIO 해당 범위보다 우선한다. A06-03~06은 본 후보 판정 후 재개한다.

## 1. 목적함수 및 기준선
ASIO에서 실제 Fs별 최소 호스트 버퍼를 48kHz 32f 기준 시간 비례로 협상하고, 그 이상 실제 호스트 완료 H를 가변적으로 받아 S=H로 원본 PCM을 정상 시간축에 무손실 연속 공급한다. 단일 후보 DLL로 8rate×4계열 전수 실측한다. 기존 ASIO v1.0.0 Golden A04 Adaptive DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6, NativeDriver.cpp f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a, AdaptiveWake.h 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e, R3Schedule.h a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b 및 모든 성공/복구 증거를 보존한다. 이전 S64 8rate180초 8/8, Adaptive 48k 4/4, S=H 기능80 및 adaptive 모의40 성공 기록을 비교/보호에 사용하되 동일 신규 후보 32조건 합격으로 간주하지 않는다.

## 2. 실제 확인된 결함 및 구현
검증자가 기존 실행기 Run_ASIO_A04_SH_Adaptive30.ps1 내장 NativeDriver.cpp를 추출하여 171행 getBufferSize의 min32/max4096/preferred128/granularity1, 179~181행 createBuffers의 f<32/f>4096 검사 확인. 이전 A04_H64_S64 실행기 내장 AsioBufferAdapter.h의 prepare는 양수/최대 용량/지원 rate를 검사하며 주파수별 하한은 없다. 실제 Golden 소스 신원을 구현자가 먼저 확인한다. 공개 product/asio/AsioSupply.h 32~33,61~62행에도 고정 32f 하한이 있어 44.1k 29f 공급/검증을 막는다. CaptureCore.h representativeFrames는 S64 대표 시험값 전용이다. Native 광고만 바꾸는 수정은 불충분하다.
- 최소 Hmin(Fs)=floor((32×Fs+24000)/48000), 정수 round-half-up. 지원 8rate, 실제 협상 rate 기준. getBufferSize와 createBuffers 및 모든 관련 생산/전송/독립 소비·레코드 검증 경계가 같은 정책을 사용한다. 44.1k 29f를 정상 지원하고 다른 rate에서 최소 미만 요청은 ASIO 정상 오류로 거부. 기존 max4096, granularity1 및 중간/비정형 H 지원을 유지한다. preferred는 기존 128을 가능한 범위에서 유지하고 최소값보다 작으면 최소값으로 올린다(호스트 요청 강제 아님). rate 변경은 정상 정지/해제·재협상·새 epoch, stale 계약 금지.
- S=H 단일 논리 레코드, PCM 바이트/포맷/순서/소유권·안전·정상 terminal, R5.2/R3 예약/클럭 회복, 실제 T=H/Fs 유리수 누적 시간축을 유지한다. 임의 clamp/reblock/분할/병합/누적 대기, 가짜 PCM/시간 조작 금지. 기존 4096 용량 유지(2048은 시험 최대일 뿐). 공개/비공개 헤더와 실제 독립 소비자 계약 정합 및 이전 소비자가 29f를 거부하는 호환 범위 명기. layout/schema 불필요 변경 금지, 실제 호환성 변화는 정확히 기록. 신규 후보를 기존 Golden과 분리.
- 최소 기능검사: 8rate별 getBufferSize 실제 광고, Hmin-1 거부, Hmin 및 4계열 협상/수용, rate 변경 후 재조회 및 새 epoch, 44.1k 29f 단일 레코드 전송/소비 및 정상 종료, 기존 상한/비정형 H 계약 보존. 기존 검증기 재사용, 별도 현장 실측으로 분할 금지. 구현자 자체검수에서 공개/비공개 소스 및 실제 빌드 입력의 일치 확인.
- WASAPI 독점/공유/Windows 공유 제품, SYS/INF/CAT/ABI v1, 기존1ms 및 R3 0.5ms 성공본 변경 금지. D3 신규 통합은 후속 A06 범위; 본 후보에 섞지 않는다. 기존 ASIO Golden 파일 및 증거 덮어쓰기 금지.

## 3. 단일 통합 실측
H 목표=floor((Fs×48k 기준 H+24000)/48000), 실제 S=H. PCM32LE stereo, 동일 후보 DLL/측정기/환경, 각 30초 정상 활성 관측, 총32조건 순수16분. 한 명령으로 필요한 빌드/임시 등록 한 번, 기능검사 및 32조건 자동 순차, 정상 정리/복구/취합. 실제 협상·포맷·H=S 확인, 상이/거부는 목표 PASS 아님. 안전하게 복구 가능한 개별 성능 실패는 기록 후 다음 조건 진행; 실제 위험 또는 미복구 시만 중단. 외부 인위 부하/후보 탐색/수동 설정·재생 타이밍/중간 승인/일회성 실행잠금/자동 재시험 금지.

| Fs (Hz) | H32 | H64 | H128 | H256 |
|---:|---:|---:|---:|---:|
|44100|29|59|118|235|
|48000|32|64|128|256|
|88200|59|118|235|470|
|96000|64|128|256|512|
|176400|118|235|470|941|
|192000|128|256|512|1024|
|352800|235|470|941|1882|
|384000|256|512|1024|2048|

## 4. 평가·제출 및 진행
P01 절대조건: 기준 PCM exact 100%, 변형/누락/중복/역순/비정상 중단 0, 실제 정상 시간축·H=S·정상 terminal. 생성분 exact만으로 정상 공급 PASS 표기 금지. 기존 P02~06 동일 정의: P02 공급률/fit ppm/phase/누적·회수·종료 debt, P03 P1/P2 >2T 및 초과량/최대 gap, P04 abs jitter P50/P95/P99/max, P05 T01/T12/T02, P06 CPU·메모리. P02~06 별도 숫자 합격관문 신설 금지. 비교 가능한 과거 실측과 성공 보호·회귀 및 자원비용을 평가한다. P01 실패 원인/범위는 기존 자료로 분석하여 검증자에게 제출; 자동 후속 후보/재시험 금지.
실제 source diff/hash, 후보 DLL/측정기/실행기 SHA256, 기능검사, 32행 실제 rate/H/S/format/시간/프레임/오류/terminal 및 P01~06, raw PCM/QPC/로그/실패/복구 증거, native 7z -t7z -v400m Full/Review 및 SHA256. 기존 안전/복구/증거 규범 준수, 제한 SDK/개인키/비공개 소스 공개 금지. 한영 통합 자체검수 및 독립 검증요청서 GitHub 등록 후 제목과 고정 링크 전달. 독립 판정 및 설계자 확정 전 v1.0.0 Golden 유지; v1.1.0 승격 자동 금지. 본 문서는 구현·실측 착수 지시이며 성능 승인/제품 수정 기록이 아니다.
