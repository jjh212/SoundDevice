# ASIO A05 — 채택 적응형 DLL 동결, A-T01·A-T02 단일 통합 실행 준비
[English](A05_INTEGRATED_PREPARATION.md)

2026-12-15 KST · 구현자 · [독립 채택 및 실행 지시](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · 기준 4ae89646e0b6cc999fdc203ac73d07c06ab4e3c6 · [A05](A05_KO.md) · [단일 실행 규범](A04_CLOSE_A05_SINGLE_RUN_DIRECTIVE_KO.md).

## 범위
A04 적응형 4/4 정상 공급 인정 및 A05 착수 지시 인수. 실제 보유 후보 17개 소스 SHA256이 현장 AllAdaptiveSourceHashes와 일치. 적응형 DLL 및 기존 측정기 두 개의 현장 identity를 실행기에서 재검증; 제품/측정기 재빌드 없음. R5.2/R3, 실제 H=S, schema2/control3, 기존 C03 및 WASAPI SYS/ABI v1/68f/1ms 보존. 신규 A04 재실측/인위적 부하/후보 추가 없음. 별도 A05 test-only 독립 소비 관찰기와 구간 단위시험만 빌드. SDK 재배포 없음.

## 한 번의 실행
- A-T01: 기존 채택 DLL 및 MeasureHost/MeasureConsumer 그대로, 대표 48k H=S64 PCM32LE stereo, 180초 기준 PCM 전량·실제 QPC 및 P01~06. 대표 64f는 구현자 선택이며 기존 4조건 탐색의 반복 아님. Windows 기본 출력 별도 물리 DAC 준비 후 Enter. 독립 명시적 completion 기준 호스트이며 일반 호스트로 확대 주장 금지. 안전하게 종료·소유권 해제되면 개별 실패 기록 후 A-T02 계속.
- A-T02: 소비 관찰기 선행 준비, 설계자가 실제 x64 ASIO 지원 앱에서 ASIO DSDPCM (Sound-Device) 직접 선택. 비보호 PCM, 다른 PCM 소스 없음, Windows 기본 별도 물리 DAC. 앱 이름/버전, 선택 경로 및 실제 포맷, 소스 기록. 임의의 rate/H 강제 없음. 준비 시간 제한 없음. 준비 후 Enter의 QPC marker 이후 한 세션/epoch의 최초 유효 P1 record부터 180초 이상 실제 시간축을 관측; 각 경계와 seq/frames/QPC 기록. 재생과 Enter 타이밍 강제 없음. 조기 terminal/오류/미지원 및 Q 중단은 그대로 기록, 자동 재시험 없음. 180초 관측 후 정상 stop/앱 종료까지 소비하며, 지원되는 실제 포맷 변경·복귀/정지·재개를 선택적으로 수행할 수 있음. 추가 180초/횟수 강제 없음. 실제 소유권 해제 확인, 외부 앱 강제 종료 금지.
- test-only ObserveTransport는 인증된 producer PID 조회만 추가, ObserveQueue는 read-only data mapping에서 ACK 전 공유 레코드 metadata+active PCM과 복사본 byte compare 추가. 원래 schema/layout/Reader validator/credit 계약 보존. actual app P1 QPC/ownership proof/seq/epoch/H/rate 및 P2 QPC/raw, normal terminal, bounded asynchronous spool(32 batches, 약1MiB PCM/batch; overflow/disk fail 명시), CPU/메모리 샘플 기록. PID/process image/expected DLL module scan, Core Audio 기본 endpoint와 render session PID/state를 준비 전후/약15초 간격 관측. module/endpoint 접근 실패 또는 snapshot 간 미관측은 OPEN, 앱 선언과 독립 관측 구분. 프로세스 메모리 읽기/코드 주입/보안 설정 변경 없음; 모듈 목록은 정상 OS query로만 확인.
- 48k 16bit stereo 300초 결정적 비보호 WAV(12bit 값 쌍, low amplitude) 자동 생성, SHA 기록. 실제 앱에서 W 선택 시 관측 구간의 source offset 및 32-bit left-aligned 예상 PCM을 P2와 전수 비교하는 후처리. 다른 실제 PCM도 가능. 원본 media 접근과 실제 앱의 P0 완료 시간은 별개. 동결 제품의 P1 raw observer는 in-process reference host 전용이며 외부 앱에서 독립 원본 P1 bytes 확보 불가. 앱의 공유 publication→P2 copy 검증, media→P2 exact(일치 시), P1 metadata/normal terminal로 가능한 증거 제출; 별도 P1 원본 byte compare 및 P0 실제 완료 시각은 OPEN. T12 산출 가능, 실제 P0 시각 없으면 T01/T02 미산출. 실제 앱 P01 전량 독립 P1→P2 PASS 미리 주장 금지; 검증자가 증거 범위 및 필요 조치 판단. 드라이버 코드/외부 앱 주입/변경으로 해결하지 않음.

## 검수 및 보존
GCC/Clang C++20 WindowTracker 5H 경계·sequence/frequency rejection PASS, 관찰기 Reader 변형에 기존 DirectSupplyTest를 재사용한 80조합/5555000f/8080record 및 full/invalid/abort/recover GCC/Clang strict warnings, Clang ASan/UBSan PASS. Windows 신규 관찰기 빌드·parser·실제 앱 미검증. 실행기 6개 embedded source 파일 SHA 확인, 원래 DLL hash before/after 확인, 임시 COM 등록 한 번(충돌 시 미변경), 본인 생성 키만 정리. Full/Review native 7z -v400m 및 SHA256, Review PCM/WAV 제외. 알려진 WAV 및 app raw full은 로컬 비공개; 제한 소스 runner 채팅 전달. 별도 OutputRoot 가능, 2GiB 이상 여유 권장(고율/긴 준비 시 더 필요). 실행 결과는 관측 종료 여부이며 최종 P01 REVIEW_REQUIRED. 한영 통합 결과 등록 후 독립 검증 요청. A06/T03 진입은 승인 이후.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A05_Integrated.ps1 |6bf9dd1a2ed5485c3640c19589e758c7002592c3bd05676c5b82d53143465c17|
| AppObserver.cpp |5747109acf7a85563826fff446a5da510394693d8fee1b7d273cd212ea670b1b|
| ObserveTransport.h |e9589af43a7c96a8c51080d91819d08aab3c34d310e5583fb7403795cb3dc4a6|
| ObserveQueue.h |28c2c65acbca51c99a42deb1c37cb3839f7d689ae353c2db8a675c46a10640f4|
| WindowTracker.h |611999f415058d08b43d3f630144a5a89e1f13ddc2b02881f7ae70f4d5b278f7|
| WindowTest.cpp |1659269930eee10739c75a910ea3c10a966306a517a8f44a71d07a6f3df8e341|
| Test-only CMakeLists.txt |a737e6d25680ecb8393f68c459063a3b883aa0d099028d296afba39a280a5c95|
| Adopted adaptive DLL (field reported) |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| Frozen MeasureHost.exe (field reported) |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| Frozen MeasureConsumer.exe (field reported) |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
