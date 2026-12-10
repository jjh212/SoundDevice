# Sound Device — 공개 PCM 소비 계약 v1
[English](CONTRACT.md) | 한국어

2026-12-10 KST. 인수/STEP02 승인 `89d392678be0a3e698c964323f8d759d4cde3c8a`, 기존 제품 `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [전체 지시](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [STEP02 승인](../STEP02/REVIEW_KO.md) · [STEP03 지시](DIRECTIVE_KO.md). 본 문서는 구현자 확정 설계 후보이며 독립 승인 전 실행 제품 ABI가 아니다. 규범어 MUST=필수, MAY=선택. 실제 전달 구현은 STEP04, 성능 검증은 STEP04/05. 기존 E02 소스 변경 금지.

## 1. 경계·구조
기존 ACX 렌더 ProcessPacket에서 유효하게 제출된 PCM을 취득하는 지점 P1 → 사전 제출된 비동기 METHOD_OUT_DIRECT 수신 요청의 MDL 기반 출력 버퍼에 헤더+원본 PCM 직접 복사 → 요청 완료 → 독립 소비 프로그램 P2. P2는 소비자가 완료를 관측하고 유효 바이트를 읽을 수 있는 시점이다. PCM payload의 목표 복사는 P1→사용자 버퍼 1회; 페이지 매핑, 요청/헤더 관리 및 완료 비용은 별도이며 실제 1회 및 성능은 구현 후 확인. RT 취득 중 사용자 대기/파일 I/O/동적 할당/장시간 잠금 금지. 사전 매핑·검증된 요청을 사용한다. 공유 메모리/Ring, ETW, 파일 저장, 가상 마이크, WASAPI Loopback을 제품 전달로 사용하지 않는다. 샘플 변환/믹싱/출력 없음.
v1은 단일 제품 인스턴스·단일 권한 있는 소비자 파일 핸들·단일 활성 렌더 스트림의 단일 epoch(세션) 계약이다. 두 DSDPCM 제품과 외부 프로그램은 각각 동일 계약을 사용할 수 있지만 동시 fan-out 및 여러 독립 렌더 스트림 믹싱은 보장하지 않는다. 복수 제품 인스턴스는 모호하게 선택하지 않고 공급 연결을 거부; 활성 세션 중 두 번째 렌더 소스가 RUN에 진입하면 공급 FAULT(MULTIPLE_SOURCES). 일반 재생 제어를 가로채지 않는다. 제품 렌더 엔드포인트에 의도적으로 공급된 PCM만 대상이며 다른 앱/장치의 재생을 무단 수집하지 않는다. 소비자의 출력은 별도 물리/다른 엔드포인트로, 자기 재취득 및 원본 중복 재생 금지.

## 2. 발견·권한·IOCTL ABI
별도의 WDF control device, 고정 로컬 Win32 경로 `\\.\DSDPCM-SoundDevice-PCM-v1` (NT device/DOS link는 STEP04에서 생성, 제품 장치명 아님). 하나의 제품 인스턴스에만 결합하며 장치 제거 시 연결 무효. CreateFileW OPEN_EXISTING, GENERIC_READ|GENERIC_WRITE, share=0, FILE_FLAG_OVERLAPPED, 상속 금지. 접근 허용 기본값 SYSTEM/관리자, 명시적으로 승인된 로컬 소비자 SID만 설치 정책에서 최소 권한 추가; Everyone/익명/네트워크 원격 접근 금지. 공개 ABI는 무조건적 접근 권한이 아님. FILE_DEVICE_SECURE_OPEN, ACL, 접근 비트 및 파일별 세션 검증, 추가 open/공유/핸들 탈취 방지; 명시 ARM 없이는 PCM 공급하지 않음. 실제 권한/서명 검증은 후속 단계.
모든 정수 little-endian, u16/u32/u64는 unsigned 고정 폭. 오프셋 표가 정본이며 포인터·native size_t·컴파일러 padding·raw kernel address 없음. x64 ABI, 언어 독립 byte layout; 구현 시 size/offsetof 정적 검증. 예약 필드는 0, 알 수 없는 버전/플래그/길이 거부. 장치 타입 0x8000(실제 device object type과 일치), CTL_CODE 기준:
| Operation | Function | Method | Access | IOCTL |
|---|---:|---|---|---|
| GET_CAPS | 0x800 | BUFFERED | READ | 0x80006000 |
| GET_STATUS | 0x801 | BUFFERED | READ | 0x80006004 |
| ARM | 0x802 | BUFFERED | READ+WRITE | 0x8000E008 |
| RECEIVE | 0x803 | OUT_DIRECT | READ | 0x8000600E |
| STOP | 0x804 | BUFFERED | READ+WRITE | 0x8000E010 |
모든 입력 정확히 16 bytes: offset 0 u32 version=1, 4 u32 struct_bytes=16, 8 u64 session_id. GET_CAPS 최초/반복 입력 session_id=0; 나머지는 해당 핸들의 GET_CAPS 반환 ID와 일치. GET_CAPS/GET_STATUS의 성공 bytesReturned는 각각 48/104, ARM/STOP은 0. 출력은 지정 크기 이상, 불필요 바이트 반환 금지. 잘못된 버전/길이/권한/상태는 명시 I/O 오류, 성공 PCM 없음. 정상 OVERLAPPED 대기는 ERROR_IO_PENDING. 실패 완료 payload 사용 금지. 제어 상태/오류는 GET_STATUS로 확인. session_id는 드라이버 로드 기간의 비영점 단조 64비트 ID; 재로드/재접속 시 이전 핸들·기록·요청 재사용 금지. 한 핸들 한 epoch; ID 고갈 시 실패.
| Offset | Type | GET_CAPS output (48 bytes) |
|---:|---|---|
| 0 | u32 | version=1 |
| 4 | u32 | struct_bytes=48 |
| 8 | u64 | session_id |
| 16 | u64 | qpc_frequency |
| 24 | u32 | max_payload_bytes |
| 28 | u32 | max_pending_requests |
| 32 | u64 | max_retained_output_bytes |
| 40 | u32 | min_arm_credits=2 |
| 44 | u32 | reserved=0 |

## 3. 수신 레코드 ABI
RECEIVE 출력은 정확히 한 개의 유효 ACX packet record. 버퍼는 96+max_payload_bytes 이상(이 v1에서는 초과 할당 허용하지 않고 정확히 그 크기 요청), 실제 반환 길이 96+payload_bytes. 모든 산술 overflow/길이/정렬 확인. 헤더와 PCM은 완료 전에 모두 기록, 헤더 전체 초기화; 잔여 버퍼는 반환 길이에 포함하지 않는다. 소비자는 성공 완료 후만 접근한다.
| Offset | Type | Field |
|---:|---|---|
| 0 | u32 | version = 1 |
| 4 | u32 | header_bytes = 96 |
| 8 | u64 | session_id |
| 16 | u64 | record_seq |
| 24 | u64 | first_frame |
| 32 | u64 | p1_qpc |
| 40 | u64 | qpc_frequency |
| 48 | u32 | acx_packet (raw 32-bit) |
| 52 | u32 | flags (EOS = 0x1) |
| 56 | u32 | frame_count |
| 60 | u32 | payload_bytes |
| 64 | u32 | sample_rate_hz |
| 68 | u16 | channels |
| 70 | u16 | container_bits |
| 72 | u16 | valid_bits |
| 74 | u16 | block_align |
| 76 | u32 | encoding (1 = integer PCM, 3 = IEEE float) |
| 80 | u32 | channel_mask |
| 84 | u32 | reserved = 0 |
| 88 | u32 | avg_bytes_per_sec |
| 92 | u32 | reserved = 0 |
| 96 | byte[payload_bytes] | native interleaved PCM |
정수 PCM은 원본 native bytes(8bit unsigned, 그 외 signed PCM, 유효비트/컨테이너 패딩 포함), IEEE float는 비트패턴 그대로(32/64bit 지원 여부 별도). channel_mask=협상된 WAVEFORMATEXTENSIBLE 값, 없으면 0(순서 미지정; 추정 금지), 원본 채널 순서 보존. PCM/float 이외 거부. sample_rate/channels/container_bits/valid_bits/block_align/avg_bytes_per_sec 및 format tag/subformat은 실제 ACX 협상 포맷으로 검증; byte-addressable container, valid_bits<=container_bits, block_align=channels*container_bits/8, avg=rate*align, float valid=container. 포맷은 세션 내 불변; 변경 시 FAULT 및 새 핸들. 실제 지원 포맷 확장은 STEP06, 현재 R20 실측 48k PCM16 stereo 외 PASS 주장 금지.
record_seq=0부터 각 성공 레코드 1 증가, first_frame=0부터 이전 frame_count 누적, payload_bytes=frame_count*block_align. ACX raw packet 번호는 제출 유효성 대조용이며 modulo wrap은 별도 처리; 64비트 계약 순번·프레임 카운터 wrap 금지. EOS zero-length는 유일한 0-frame record, EOS 플래그 및 유효한 포맷·시퀀스 포함. 완료 통지의 관측 순서가 뒤바뀔 수 있으므로 소비자는 record_seq 순으로 정렬 후 실제 소비, 중복/누락/역순 전달 및 stale session 검출 시 FAIL/중단. 정상 세션 내 sequence/first_frame/format 불일치 금지.

## 4. P1 유효성·EOS·보호(D-STEP02-01/02)
STEP04는 기존 SetRenderPacket/ProcessPacket 연결을 보존하면서 성공적으로 승인된 제출 번호·flags·valid bytes를 패킷 슬롯/세대와 동기화해 기록한다. 중복/late/overrun/미제출 또는 유효성 불명 패킷을 복사하지 않는다. 정상 full packet의 유효 길이는 m_PacketSize; ACX EOS(0x200)인 경우 EosPacketLength가 유효 바이트(0 허용), 0<=길이<=m_PacketSize 및 block_align 배수만 허용. EOS 없는 EosPacketLength 무시. 기타 flags 거부(실제 지원 추가는 계약 개정). offset과 실제 MDL 범위 검증. stale/패딩/재사용 버퍼를 PCM으로 공급하지 않음. EOS 마지막 valid bytes를 정확히 1회 공급하고 그 후 ENDED(EOS), 추가 PCM 금지. 오류는 정지된 정확한 prefix와 원인으로 보고하고 원본 재생을 임의 변형하지 않는다. P1 accepted_records/frames는 유효한 packet을 실제 취득할 때 증가, 공급 실패 시에도 이미 취득한 packet을 포함. P1 이전 제출 오류는 P1 PCM 성공으로 세지 않는다.
기존 DRM guard 및 OS 보호 권한 준수: CopyProtect/디지털 출력 금지 등 공급 금지 권한이 있거나 권한 해석/검증 실패 시 fail-closed; 보호 PCM, 미승인 내용 및 기존 보호 제한 우회 금지. 보호 상태 변경과 복사/완료는 동기화된 권한 경계로 직렬화; 금지 적용 후 신규 복사/성공 공급 금지, 미완료 요청·임시 데이터 폐기/안전 해제. 이미 합법적으로 완료된 데이터의 회수 보장 아님. ETW는 명시 승인된 합성 시험에만 격리, 정상 제품 PCM 파일 저장 제거/격리, 초기화·매핑·자원 실패를 성공으로 숨기지 않음. 기존 Capture/가상 마이크를 소비 경로로 사용하지 않고 STEP04에서 불필요 노출 제거(D-STEP02-03), STEP09/10 실제 패키지/설치 검증.

## 5. 소유권·대기열·자원
소비자는 각 RECEIVE마다 별도 OVERLAPPED/출력 버퍼를 할당하며 pending 동안 변경/읽기/해제/재사용 금지. 드라이버는 제어 입력을 검증된 커널 로컬 값으로 복사, 출력 길이/MDL mapping을 사전 확인, 제한된 manual queue에 FIFO 보유. queue 소유 요청은 WDF 취소; dequeue 후 한 소유자만 짧은 nonpaged copy/완료; 취소 경쟁은 소유권으로 결정하며 단 한 번 완료. 완료 직후 드라이버는 버퍼/MDL 접근 금지. 성공 관측 후 소비자가 읽고 처리 완료 후 새 RECEIVE로 재등록. 요청 완료가 도착 알림이며 별도 polling/timer batching/공유 event/중간 PCM FIFO 없음. 정상 공급에서 P1 스케줄링을 소비자 때문에 지연시키지 않음. no-credit/매핑/길이 실패는 FAULT, silently drop/overwrite/silence/retry-as-success 금지.
GET_CAPS에서 실제 구현의 max_payload_bytes, max_pending_requests, max_retained_output_bytes(queued+in-flight 출력 총 bytes)를 공개한다. 모두 유한·양수, max_pending_requests>=2, max_retained_output_bytes>=2*(96+max_payload_bytes); 32bit Win32 length와 64bit 산술 검증. STEP04가 실제 지원 포맷·최대 ACX packet allocation, MDL/pool 예산으로 상한 산정·문서화하며 실제 packet이 cap 초과 시 ARM/stream admission 실패 또는 FAULT, 무단 분할/절단 금지. 등록 시 cap 검증 및 초과 요청 거부, I/O manager의 선행 페이지 pinning 비용과 권한 제한도 고려. 최소 arm credits 2는 한 완료 중 다음 요청 확보를 위한 프로토콜 최소치이지 지연/안정 보증 아님. 소비자는 사전 게시한 N>=2 요청으로 ARM; 초기 권고 N=ceil(허용 소비자 재등록 지연/관측 packet 주기)+1, caps 범위 내에서 검증. R20 명목 1.5ms에서 예컨대 8 credits는 약 12ms 명목 credit window이지 측정된 보호 시간/고정 버퍼 크기 아님. STEP04/05/07 실제 포맷/부하에서 N과 점유·지연 조정. queue에 대기 데이터 없음; 생산자가 항상 소비자보다 빠른 무한 조건에서 무손실 보장 불가능, 실패를 명시하고 세션 종료.

## 6. 상태·종료·복구
state: 0=OPEN, 1=ARMED, 2=RUNNING, 3=DRAINING, 4=ENDED, 5=STOPPED, 6=FAULT.
reason: 0=NONE, 1=EOS, 2=CLIENT_STOP, 3=SOURCE_PAUSE_OR_STOP, 4=NO_CREDIT, 5=BUFFER_OR_MAPPING, 6=SUBMISSION_INVALID, 7=EOS_INVALID, 8=FORMAT_UNSUPPORTED_OR_CHANGED, 9=PROTECTION, 10=MULTIPLE_SOURCES, 11=DEVICE_REMOVED_OR_POWER, 12=INTERNAL, 13=SOURCE_RELEASE, 14=CLIENT_CANCEL.
OPEN → GET_CAPS → prepost RECEIVE → ARM(정상 수신 요청 >=2, 단일 제품, 아직 source RUN 아님, 권한 확인) → ARMED → 첫 유효 취득 RUNNING. ARM은 한번만, 기존 RUN 중 attach 거부. ARM 실패는 OPEN 또는 실제 자원/보호 실패 FAULT, 성공으로 위장 금지. OPEN/ARMED/RUNNING에서 RECEIVE 허용, terminal/DRAINING 신규 요청 거부. ARMED 무재생 대기는 정상, 사용자 timeout은 소비자 정책이며 데이터 손실로 해석하지 않음.
EOS → ENDED, 사용자 STOP → STOPPED(CLIENT_STOP), source pause/stop/release → STOPPED(해당 reason); PnP 제거/전원 손실, 보호, 다중 source, invalid submission, no credit 등은 FAULT. RUN 중 임의 Stop/Pause는 P1 경계의 prefix 종료이며 전체 앱 원본 완료를 의미하지 않는다. STOP은 소비 공급만 중지, 원래 재생/시스템 설정 변경 없음; 종료 원인 첫 발생 latch. DRAINING: 신규 packet 공급 차단, 이전에 정상 확정한 prefix 완료, 그 외 queued RECEIVE STATUS_CANCELLED(Win32 ERROR_OPERATION_ABORTED) 및 0 bytes, 획득 중 요청을 안전하게 종료; fault를 성공 record로 대체하지 않음. 이미 권한 금지/취소로 확정되지 않은 in-flight payload는 성공으로 반환 금지. terminal 상태는 모든 driver-owned 요청 해제/완료 후 공개. STOP은 반환 전 quiesce를 보장하되 PASSIVE 제어 경로에서만 기다리고 RT path에서 대기 금지. GET_STATUS는 독립 제어 경로로, data credits 없어도 읽을 수 있는 일관된 snapshot. 종료 후 close 전까지 terminal 상태·원인·카운터 유지; 제거로 접근 불가 시 I/O 실패를 명시하고 성공 간주 금지. STOP 반복은 terminal 상태를 바꾸지 않음.
| Offset | Type | GET_STATUS output (104 bytes) |
|---:|---|---|
| 0 | u32 | version=1 |
| 4 | u32 | struct_bytes=104 |
| 8 | u64 | session_id |
| 16 | u32 | state |
| 20 | u32 | reason |
| 24 | u64 | accepted_records |
| 32 | u64 | accepted_frames |
| 40 | u64 | published_records |
| 48 | u64 | published_frames |
| 56 | u64 | first_missing_frame |
| 64 | u64 | missing_frames |
| 72 | u32 | pending_requests |
| 76 | u32 | in_flight_requests |
| 80 | u64 | terminal_qpc |
| 88 | u64 | fault_acx_packet (raw u32 widened; unknown=UINT64_MAX) |
| 96 | u32 | status_flags (reserved=0) |
| 100 | u32 | reserved=0 |
accepted_records/frames=P1 valid acquisitions(제로 EOS record 포함), published_records/frames=성공 완료로 공급된 연속 prefix; 모두 0부터 증가. terminal_qpc=첫 종료 latch QPC, 미종료=0. first_missing_frame/missing_frames: fault에서 처음 미공급 P1 frame index/확정 미공급 P1 frame 수(모르는 수는 UINT64_MAX), 손실 없는 정상 terminal에서는 first_missing_frame=UINT64_MAX, missing_frames=0. P1 이전 gap 또는 알려지지 않은 손실 시 두 값 UINT64_MAX 허용, 이유 필수; P0 손실량을 임의 추정 금지. terminal fault에는 accepted/published 불일치가 있을 수 있으며 알려진 P1 차이는 카운터로 보존. 소비자는 terminal snapshot만으로 PCM 성공 판정하지 않고 outstanding completion 전부 drain, seq/frame totals와 published 비교; mismatch/FAULT는 실패. 정상 STOP/EOS에서 accepted=published(기록 및 프레임), EOS record 검증. pending 개수와 in-flight 개수는 snapshot이며 ARM 시 driver가 실제 credit을 재검증. 대기 요청 취소는 credit 제거, 할당 완료 전 취소로 이미 취득한 레코드를 공급할 수 없으면 CLIENT_CANCEL FAULT; dequeue 후 완료 성공 가능하면 결과를 반드시 소비/검증. 소비자 timeout/강제 종료/handle cleanup은 더 이상 신규 공급 금지, 큐 정리/자원 해제; 종료 상태 접근이 불가능하면 검증 실패/중단으로 기록. 새 핸들로 재접속/재-ARM, source가 RUN 아닌 상태에서 새 epoch 시작(순번 0), pause/resume도 새 epoch; 이전 prefix와 무손실 연속이라고 주장하지 않음. 재생 재개에 필요한 consumer/source 조율은 STEP04/07. 복구 성공은 실제 시험으로 판정.

## 7. 측정 및 인수
P1 QPC=유효 packet/권한/길이 확정 직후 PCM 복사 전 KeQueryPerformanceCounter, record의 frequency는 해당 세션 QueryPerformanceFrequency와 동일 확인. P2 QPC=소비자가 GetOverlappedResult/IOCP 등 실제 성공 완료를 관측한 직후(QueryPerformanceCounter), consumer scheduling 포함; driver complete 직전 시각은 선택 진단값이지 P2 아님. T12=(P2-P1)/frequency, 기존 P0 제출 관측과 정확한 frame mapping으로 T01/T02 계산, 기존 R20 frame-weighted 비교 유지. P1/P2 실제 전체 PCM byte sequence/metadata/순번 비교, missing/duplicate/reorder/extra=0, zero EOS 및 오류·종료 검증. 테스트 정상 조건과 실제 부하, 지연 분포·표본수·CPU/memory·credits를 기록. 명목 주기/버퍼 깊이를 측정 지연으로 대체 금지. STEP04에 실제 인터페이스 및 독립 수신기 연결, D-STEP02-01/02/03 필수 조치. STEP05 수치 검증, STEP06 포맷, STEP07 지속·부하·전환·복구, STEP08 앱, STEP09/10 실제 패키지·설치. 이번 단계는 계약 문서만; 미구현/미측정 PASS 없음.
