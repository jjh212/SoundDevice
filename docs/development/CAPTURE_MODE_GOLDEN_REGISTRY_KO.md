# DSDPCM Sound Device — 4개 취득 모드 독립 버전 및 Golden 관리대장
[English](CAPTURE_MODE_GOLDEN_REGISTRY.md)
2026-12-15 KST · 설계자 지시: ASIO, WASAPI 독점, WASAPI 공유(앱 직접 지정), Windows 공유(기본 출력 상속)의 독립 버전 및 현재까지 최선의 성공본 Golden 지정.
기존 승인과 실제 성공 신원을 기준으로 최초 관리 번호 v1.0.0을 부여한다. 이는 취득 모드별 기술 기준선의 버전이며 제품 출시 버전/INF DriverVer/ABI/표준 v1.0과 별개다. Golden은 검증된 범위에서의 현재 최선의 동결 개발 기준이지 전 포맷/모든 앱/통합 릴리스 승인 또는 실제 현재 설치 상태가 아니다.



## 2026-12-16 최신 결정 — 독점 알고리즘 Golden 지정
[독점 알고리즘 동결 및 독립 버전 관리](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md). **ASIO 알고리즘 v1.1.0 / WASAPI-EX 알고리즘 v1.0.0 Golden 확정.** 각 누적 P01 32/32. ASIO 신규 단일 DLL 신원 미확정, 기존 v1.0.0 바이너리 Golden 보존. WASAPI 기존 R3 SYS 및 1ms 성공본 보호. 아래 기존 Golden 표는 바이너리 신원 기록이며 이 최신 알고리즘 지정과 구별한다. 공유 2종 기존 v1.0.0 그대로. 세부 H 시험 추후, 공유 설계 논의 우선.

## 2026-12-16 ASIO 고도화 종결 기록 (Golden 변경 없음)
[ASIO v1.1.0 성능 고도화 종결 및 채택 정책](ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md). 누적 P01 32/32, rc.1 29·rc.2 1·rc.4 2조건 채택. 최종 단일 DLL 통합/신원 및 Golden 지정은 미완료. 아래 기존 Golden 4종 그대로 유지. 공유모드 신규 설계 논의 착수, 기존 68f 성공본 보호.

## 현재 Golden
|모드|독립 버전|Golden 기술|제품 신원|실측 근거|
|---|---|---|---|---|
|ASIO|ASIO v1.0.0|A04 R5.2·R3 Adaptive|DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|[A04 독립 승인](ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md), 48k PCM32 stereo 32/64/128/256f 각30초 P01 4/4 PASS, 최종 debt0; [A05](ASIO/A05_30S_INTEGRATED_RESULT_KO.md) 실제 앱 정상 공급 관측|
|WASAPI 독점|WASAPI-EX v1.0.0|A06-02-R3|제품 40c1af2506a141348081195d11a6f4a7741f7967, SYS SHA256 43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10|[R3 독립 승인](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE_KO.md), 0.5ms H32 8rate 각30초 P01 8/8 PASS|
|WASAPI 공유|WASAPI-SH v1.0.0|T02 FirstRelease|제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC|[T02 독립 승인](STEP08/T02_68F180_INDEPENDENT_REVIEW_T03_DIRECTIVE_KO.md), DJMAX 앱 직접 지정 48k PCM24 stereo 68f 180초 정상, P1/P2 9833888f exact(준비/드레인 포함), 2T 초과0|
|윈도우 공유|WIN-SH v1.0.0|T01 FirstRelease|제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC|[T01 독립 승인](STEP08/T01_FIRST_RELEASE15_INDEPENDENT_REVIEW_DIRECTIVE_KO.md), YouTube Windows 기본 출력 경로 48k PCM24 stereo 68f 15초 1/1 epoch PASS, 1553256f exact(준비/드레인 포함)|

## 모드별 동결 신원과 성공 범위
### ASIO v1.0.0
- 고정 실측 보고 82ae9c3264082fd7357948de05d23b8fb6509a7d, 독립 승인 4ae89646e0b6cc999fdc203ac73d07c06ab4e3c6. 비공개 제품 소스는 현장 기록 NativeDriver.cpp SHA256 f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a, AdaptiveWake.h 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e, R3Schedule.h a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b. 보고서 SHA를 비공개 제품 source commit으로 혼동하지 않는다. A04 5762016f exact, 실제 H=S, 최종 debt0. H32 순간 간격 회귀 잔존.
- 이전 S64 8rate 180초 8/8 DLL c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e 및 C03 direct 23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073은 역사적 성공/복귀 참조로 보존. Golden 단일 DLL의 32조합 전수 완료 아님; 실제 앱 독립 raw PCM 비교 OPEN.
### WASAPI-EX v1.0.0
- R3 H32 8rate 29/32/59/64/118/128/235/256f, 실제 0.5ms 계약, 최종 debt0, 유효 신호41447365f 전량 관측, P1=P2 41448286f exact. 서명 SYS 위, INF A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190, CAT F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616. 실측 a47735d6dfb3f03d37f326a0b0dd13b50e04efe9, 승인 15514966ed6ff2190f9ecb72d9768580bca343f4.
- **동일 모드의 기존 성공 보호 기준**: 1ms H64/H128/H256 각8rate 24/24 PASS, SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8, [실측](ASIO/A06_02_MATRIX_FIELD_REVIEW_REQUEST_KO.md) 9043a2a867f8bdb7547b0c03b3f4c3d9795dba62. R3가 이 경로를 보존하는 소스 근거와 실제 동일 바이너리의 통합 재검증은 별개. 32/32는 서로 다른 성공 바이너리의 합산 증거. 기존1ms 보호 기준을 덮어쓰거나 R3를 64/128/256 실측 PASS로 승격하지 않는다. R1/R2 미채택본은 보존.
### WASAPI-SH v1.0.0
- 앱이 직접 Sound Device 선택, 비독점, Windows 기본 출력 별도 물리 DAC. T02 39ff5327657edefd947d4645f3db4f784a483f03; 실제 앱 세션과 비영 PCM 및 68f 정상 공급 증거. 동일 SYS의 INF 63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082, CAT BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F. 성공 68f는 기존 test-only silent requester 선행 준비 조건 포함. requester 상시 제품 기능 승인 아님. 실제 앱 Initialize 인수/원음/최종 mixer/포맷 전환/정식 출시 호환성 OPEN.
### WIN-SH v1.0.0
- Windows 기본 출력 Sound Device, 앱 기본 출력 상속(YouTube/Chrome). FirstRelease15 성공의 동일 SYS/INF/CAT 신원. 68f 실제 성공 구간은 15초이고 전체 T01 포맷 전환 및 최종 혼합 경계 미완결; 180초 68f 성공으로 표기하지 않는다. test-only requester 포함. 별도 기존 Stable180 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0의 [독립 승인](STEP08/T01_STABLE180_INDEPENDENT_REVIEW_T02_DIRECTIVE_KO.md) 180초 12/12 epoch PASS 및 11회 포맷 전환 복귀는 역사적 호환성 보호 기준으로 보존(68f 정합 미달, 전환 공백 있음). 신규 FirstRelease와 이전 Stable180 성과를 같은 바이너리로 합치지 않는다.
- 두 공유 모드는 동일한 실제 제품 해시를 공유해도 독립 모드 버전/실측/승인 이력을 유지한다. 다른 모드 변경으로 자동 버전 상승/Golden 승격 금지. 0.5ms R3 공통 장치 계약이 공유에 미치는 영향은 OPEN.

## 버전 관리 규칙
- 모드별 독립 MAJOR.MINOR.PATCH. MAJOR: 계약·호환성의 본질적 변경; MINOR: 승인된 기능/알고리즘 고도화; PATCH: 계약 유지 결함 수정. 최초 v1.0.0은 관리 시작 번호. 후보는 예를 들어 ASIO v1.1.0-rc.1처럼 별도 고유 식별하며 실제 변경 성격에 맞게 번호 부여. 후보와 Golden을 혼동하지 않는다.
- 각 후보는 모드, 버전, 이전 Golden, 실제 제품/파일 신원 및 SHA256, 시험기/실행기/계약/실제 조건, P01~06와 실측 기록, 독립 판정/승인 링크, OPEN 및 실패 이력 기록. 특정 파일이 여러 모드 공통이면 해당 영향만 명시. 모드별 P01 통과 및 실제 목적함수 달성, 이전 성공 보존의 증거에 따라 독립 검증 및 설계자 확정 아래 Golden 승격. P02~06 새 수치 관문 없음. 가장 최근 커밋이나 실패 후보가 Golden을 자동 대체하지 않는다.
- Golden 이력은 덮어쓰지 않는다. 아래 변경 이력에 실제 고정 SHA/해시와 승인 근거를 추가하며 이전 성공본은 복귀 기준으로 보존. 승인된 범위의 필요 시험만 수행하고 기존 성공을 불필요하게 반복하지 않는다.
- 물리 소스 분리, 제품 공통 ABI 변경, 재빌드/서명/설치, 새로운 Git 브랜치/태그 생성, 비공개 바이너리 업로드를 이 지정만으로 수행하지 않는다. 이번에는 기존 고정 SHA/바이너리 해시/승인 링크를 통한 문서 레지스트리 지정이며 파일 자체가 Git에 존재하거나 별도 사본 생성되었다고 주장하지 않는다. 각 Golden은 현 단계 개발 기준이며 Capture Standard v1.0 제정 또는 최종 릴리스 승인 아님.

## Golden 변경 이력
|일자|모드|이전|신규|결정|
|---|---|---|---|---|
|2026-12-15|ASIO|없음|ASIO v1.0.0|A04 adaptive 승인본 최초 지정|
|2026-12-15|WASAPI 독점|없음|WASAPI-EX v1.0.0|R3 승인본 최초 지정, 기존1ms24 성공 보호|
|2026-12-15|WASAPI 공유|없음|WASAPI-SH v1.0.0|T02 승인본 최초 지정|
|2026-12-15|윈도우 공유|없음|WIN-SH v1.0.0|T01 FirstRelease 정상 epoch 승인본 최초 지정|
|2026-12-16|ASIO 알고리즘|v1.0.0|v1.1.0|채택 정책 Golden 동결; 기존 바이너리 Golden 보존|
설계자 오늘 범위 종료 및 특허 검토 전환 유지. 추가 실험/구현 착수 없음. 검증자 문서만 등록.
