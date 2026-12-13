# STEP08 — T01 Windows 믹서 최종 PCM 경계 원인 감사 및 진단 실측 준비
[English](T01_MIXER_BOUNDARY_DIAG_IMPLEMENTATION.md)

2026-12-13 KST. [검증자 지시](T01_SHARED_68F_REQUEST_INDEPENDENT_REVIEW_KO.md) 77fcefb5b2387881f50868d43bde987a9a100b4d.
목적함수: Windows Audio Engine이 믹싱을 완료한 최종 PCM만 68f 기준으로 무손실 공급. 자체 믹서/앱별 취득/관리 금지. 기존 1ms 선언, ABI, 단일 소비자, 독점·보호 콘텐츠 계약 및 공급 알고리즘 보존. 현재 T01 정합 미달, T02 보류.

## 1. 기존 증거 및 소스 감사
- 실제 공유 68f 단독 구간 159664 frames/2348 records 정확 일치. 전체 시험 103 실패 시도/3회 reason10 및 100회 ARM Win32=22. 기존 결과 보존. 앱 session 수와 ACX source 수는 동일 개념 아님. 초기 재생 안내 누락/메시지 미인지 문제는 구현자 책임이며 사용자 조작 오류 아님.
- 기존 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0. RenderCircuit.cpp L560–615, 648–665: host sink 및 device bridge source pin, 포맷과 pin 연결; 현재 render circuit 생성 경로에는 별도 ACXAUDIOENGINE element를 설치하는 호출이 확인되지 않는다. CircuitHelper.cpp의 일반 engine 연결 helper 존재가 이 제품에서 실행되었다는 증거 아님.
- RenderCircuit.cpp L714–829: create callback SignalProcessingMode는 RAW assert 및 미사용, pin 종류 조회 후 동일 CRenderStreamEngine 생성. StreamEngine.cpp L865–914: 실제 협상 format 저장, mode/host-role 신원은 기존 PcmSource에 없음. L929–1100: 할당 및 RUN/STOP/protection/PcmSubmit/PcmPublish 연계. 이 정보로 RAW==exclusive, 동일 pin==최종 mixer source라고 확정할 수 없다.
- PcmDelivery.cpp L317–323,614–634,771–795: 전역 장치 running count와 source identity로 보호. 기존 TraceBoundary L450–485는 Active(c) 및 선택 source 조건에서만 기록, 실패 시 두 번째 source 및 ARM 이전/실패 사이 이력 누락. 기존 P1 PCM trace는 유효/비보호/선택된 source에서만 존재. 실제 복수 source의 생성/세대/format/overlap 및 최종 mixer 경계는 현재 자료로 미확정.
- Microsoft [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming), [ACX Multi Circuit Composition](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-multi-circuit-composition), [Audio Signal Processing Modes](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/audio-signal-processing-modes): processing mode/stream bridge는 WASAPI 공유/독점 식별자가 아니다. 일반 ACX 구조 설명을 이 장치의 실제 최종 PCM 경계 증거로 대체하지 않는다.

## 2. 최소 진단 후보
진단 전용 드라이버 source 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d. 승인 HEAD 대비 드라이버 6파일 변경, 새 관측기와 빌드/실행기만 추가. 제품 채택 후보 아님.
- SDPCM_SYNTHETIC_TRACE 빌드에만 별도 ETW provider {418598c2-65d4-4bc2-ab07-74459f128769}, EventID1, schema v1 44 ULONG. driver load/unload 등록·해제. 원본 kernel 주소/오디오 payload/앱별 취득 없음. 기존 gLock 내부 metadata, 이벤트 활성화 시만 기록, 기존 선택/보호/수명주기/ABI 동작 변경 없음. 기존 SourceValid, ARM, ReasonMultipleSources, protection 및 P1/P2 복사 조건 유지.
- create(1), configure(2), run(3), stop(4), protection(5), sampled packet(6), ARM(7), explicit start reject(8), attach reject(9), bind(10), destroy(11), authorized P1 metadata(12). ID 및 RUN generation, QPC/sequence, consumer session, 실제 running count 및 상태, source selected/running/protected, format/packet bytes, packet generation/flags/status, ACX processing GUID, pin/codec pin type/offload, completed packet count. ARM detail bits 1 retiring,2 control mismatch,4 no sole device,8 offline,16 running>1,32 state not open,64 insufficient credits(기타 조건이 충족되어 실제 거부일 때). 기존 queue 조건 추가 조회 없음.
- 각 RUN의 첫 4개/64개 단위/오류·EOS packet metadata 및 허용된 P1의 sampled identity. 모든 패킷 metadata를 전수 기록하지 않는다. 선택/승인되지 않은 source PCM 내용은 읽거나 덤프하지 않는다. 기존 P1/P2 원본 대조는 그대로. source ID/consumer session/packet/QPC를 기존 허용된 P1 header와 연결한다. 보호 규범을 유지하기 위해 불명확한 source payload identity는 미확인으로 남긴다. 이 metadata만으로 최종 믹서 소유권을 확정하지 않는다.
- source observer product/e02/tools/PcmAppObserveMixerBoundaryTest.cpp, commit 65f2a5d1cd847e19afd2128ffbd988fcd19ede1d, blob 2b8c8eaf7de26d5972ac78e5fe77637f9b189910. 독립 180s 전 구간 SourceLifecycle.etl/CSV/Status; consumer ARM 실패에도 기록, ETW lost/malformed/sequence discontinuity 검사. Trace start 이전에 이미 생성된 stream은 create event 부재 가능, 이후 packet snapshot으로 ID·mode·세대 등 확인. 진단 이벤트 부재 또는 손실은 미확인. 실제 최종 mixer identity는 REVIEW_REQUIRED. 기존 180s/ESC/재시도/P01~P06/팝틱/엔진 current·capability/KS 조회 유지.
- [진단 증분 빌드](Build_STEP08_T01_MixerBoundary.ps1) commit 65f2a5d1cd847e19afd2128ffbd988fcd19ede1d/blob 96c217855803d9c3be90fd4b5aa1e2bf8e07a8fe. 기존 frozen 44파일 map 및 후보 변경 6개 확인, 기존 성공 캐시 원본 별도 복제, 기존 인증서만 재사용. 새 드라이버 서명은 진단 코드 변경에 필요한 1회이며 인증서 재발급 금지.
- [실행기](Run_STEP08_T01_MixerBoundary.ps1) commit a1b7bce642a7d607f91490afb6b968d5ccc5797e/blob 724ec98fc6f9ca0eac993096fd8e743241f7d06e. 새 root D:/SoundDeviceLab/STEP08_T01_MixerBoundary, 기존 복구/파일 hash 검증, 기존 모의시험, 설치/복구, 원자료 및 Review native 7z(-t7z); CaptureReview.7z, Review.7z, raw .7z.001 직접 400MiB 분할 및 7z t. 원음 로컬 보존. 기존 압축 재생성 없음.

## 3. 단일 현장 시험 — 사용자 시간 맞춤 조작 제거
Sound Device 기본 출력 및 48kHz, 비보호 YouTube를 실제 재생한 상태로 Enter. 이후 180초간 같은 포맷/재생 유지. 사용자에게 중간 재생 지시나 시간 맞춤 조작 없음. 자동 0~30초 Chrome baseline, 30~100초 제한된 68f request(기존 식별 가능 저레벨 비제로 PCM, 제품 상시 기능 아님), 100~180초 자동 해제 및 복귀. 시간 배분은 구현자가 원인 구분을 위해 선정한 관측 구간, 합격 한도 아님. ESC 부분 저장. 요청 실패도 180초 관측 계속. 원래 T01 합격 시험이 아닌 진단 시험이다.
분석: 실제 request HRESULT/current, source create/run/stop/format/packet overlap, ARM mask, 보호 및 authorized P1/P2 session/time correlation. 단일 지속 source 여부, 실제 중첩 경계, 다른 path 존재를 확인. 최종 PCM 경계 미확정이면 supported architecture 또는 추가 최소 증거 보고. 이 단계에서 running 제한 삭제/임의 source 선택/자체 mixing 또는 68f 분할 금지. 실제 원인 확인 후 필요한 최소 제품 수정과 독점 회귀, 공유 68f/전환/정확성 검증. 상시 requester 미승인, 별도 설계자 결정 필요.

## 4. 상태와 한계
Git 변경 범위 9파일, source/runner pin 및 native 7z 정적 확인. Windows 빌드/실제 ETW 등록/모의시험/현장 측정은 수행하지 않았다. 진단 trace 추가가 스케줄링 및 자원에 미치는 영향은 실제 측정에서 구분해야 한다. 본 진단은 보호되지 않은 선택된 P1 외의 PCM 데이터를 공개하지 않으며, 실제 최종 믹서 출력에 대한 독립적 payload 정체 입증을 보장하지 않는다. 진단 관측 자체 실패 가능성을 그대로 보고한다. 제품 수정 완료나 T01 PASS를 주장하지 않는다. T02~T08 범위 유지.
