# Sound Device — Public PCM consumer contract v1
English | [한국어](CONTRACT_KO.md)

2026-12-10 KST. Intake/STEP02 approval `89d392678be0a3e698c964323f8d759d4cde3c8a`, existing product `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [STEP02 approval](../STEP02/REVIEW.md) · [STEP03 directive](DIRECTIVE.md). Implementer-selected design candidate, not a running product ABI before independent approval. MUST=mandatory, MAY=optional. Actual delivery STEP04, performance STEP04/05. Do not change existing E02 source.

## 1. Boundary and architecture
P1 = acquisition of valid submitted PCM at existing ACX render ProcessPacket → direct copy of header and native PCM into MDL-backed output buffer of preposted asynchronous METHOD_OUT_DIRECT receive request → request completion → independent consumer P2. P2 is when the consumer observes completion and can read valid bytes. Target one P1-to-user payload copy; mapping, request/header and completion overhead separate; actual copy count and performance require implementation evidence. No user wait, file I/O, dynamic allocation or lengthy lock in RT acquisition. Use premapped validated requests. No shared-memory ring, ETW, file saving, virtual microphone or WASAPI Loopback as product transport. No sample conversion/mixing/output.
v1: one product instance, one authorized consumer file handle, one active render stream, one epoch (session). Either DSDPCM product or an external program can use same contract, but concurrent fan-out or mixing independent render streams not guaranteed. Reject ambiguous multiple product instances; second render source entering RUN during active session faults supply (MULTIPLE_SOURCES). Do not intercept ordinary playback control. Only PCM intentionally routed to product render endpoint; no unauthorized collection from other apps/devices. Consumer output uses separate physical/other endpoint; prevent feedback/self-recapture and original duplicate playback.

## 2. Discovery, access and IOCTL ABI
Separate WDF control device, fixed local Win32 path `\\.\DSDPCM-SoundDevice-PCM-v1` (NT device/DOS link created in STEP04, not product display name). Bind only one product instance; device removal invalidates connection. CreateFileW OPEN_EXISTING, GENERIC_READ|GENERIC_WRITE, share=0, FILE_FLAG_OVERLAPPED, noninheritable. Default access SYSTEM/administrators, explicitly authorized local consumer SID only via least-privilege install policy; no Everyone/anonymous/remote network access. Public ABI is not unconditional authorization. FILE_DEVICE_SECURE_OPEN, ACL/access bits/per-file session validation; prevent additional opens/sharing/handle theft; no PCM without explicit ARM. Actual access/signature verification later.
All integers little-endian, u16/u32/u64 unsigned fixed-width. Offset tables normative, no pointers/native size_t/compiler padding/raw kernel addresses. x64 ABI, language-independent byte layout; implementation static size/offsetof checks. Reserved fields zero, reject unknown version/flags/length. Device type 0x8000 (matches actual device object type), CTL_CODE:
| Operation | Function | Method | Access | IOCTL |
|---|---:|---|---|---|
| GET_CAPS | 0x800 | BUFFERED | READ | 0x80006000 |
| GET_STATUS | 0x801 | BUFFERED | READ | 0x80006004 |
| ARM | 0x802 | BUFFERED | READ+WRITE | 0x8000E008 |
| RECEIVE | 0x803 | OUT_DIRECT | READ | 0x8000600E |
| STOP | 0x804 | BUFFERED | READ+WRITE | 0x8000E010 |
All inputs exactly 16 bytes: offset 0 u32 version=1, 4 u32 struct_bytes=16, 8 u64 session_id. GET_CAPS initial/repeated input session_id=0; others match GET_CAPS ID for same handle. Successful bytesReturned 48/104 for GET_CAPS/GET_STATUS respectively, 0 for ARM/STOP. Output at least specified size, no extraneous returned bytes. Invalid version/length/access/state returns explicit I/O error, no successful PCM. Normal OVERLAPPED pending is ERROR_IO_PENDING. Do not use failed completion payload. GET_STATUS reports control state/error. session_id nonzero monotonic 64-bit ID within driver load; never reuse old handles/records/requests across reload/reconnect. One epoch per handle; fail on exhaustion.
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

## 3. Receive record ABI
RECEIVE output exactly one valid ACX packet record. Output buffer must be exactly 96+max_payload_bytes (no oversized allocations in v1); actual returned length 96+payload_bytes. Validate arithmetic overflow/length/alignment. Write complete initialized header and PCM before completion; unused buffer tail not returned. Consumer accesses only after successful completion.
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
Integer PCM preserves native bytes (8-bit unsigned, other signed PCM, including valid/container padding); IEEE float preserves bits (32/64-bit support separately verified). channel_mask negotiated WAVEFORMATEXTENSIBLE value, otherwise 0 (unspecified order; do not infer), preserve native channel order. Reject other encodings. Validate sample_rate/channels/container_bits/valid_bits/block_align/avg_bytes_per_sec and format tag/subformat against actual negotiated ACX format; byte-addressable container, valid_bits<=container_bits, block_align=channels*container_bits/8, avg=rate*align, float valid=container. Format immutable per session; change faults, new handle required. Additional format support STEP06; no PASS beyond measured R20 48k PCM16 stereo.
record_seq starts 0, increments once per successful record; first_frame starts 0, sums prior frame_count; payload_bytes=frame_count*block_align. Raw ACX packet number for submission validity; handle modulo wrap separately; no 64-bit contract counter wrap. Zero-length EOS is sole zero-frame record, with EOS flag and valid format/sequence. Completion observations can be reordered; consumer orders by record_seq before consuming, fails/stops on duplicate/gap/reordered delivery/stale session. No sequence/first_frame/format mismatch in normal session.

## 4. Valid P1, EOS and protection (D-STEP02-01/02)
STEP04 preserves existing SetRenderPacket/ProcessPacket connection, synchronizes successful submitted packet number/flags/valid bytes with slot/generation. Do not copy duplicate/late/overrun/unsubmitted/unknown-validity packet. Valid normal full packet length m_PacketSize; for ACX EOS(0x200), EosPacketLength is valid bytes (zero allowed), require 0<=length<=m_PacketSize and block_align multiple. Ignore EosPacketLength without EOS. Reject other flags (additional actual support requires contract revision). Check offset and actual MDL bounds. No stale/padding/reused buffer supplied as PCM. Supply last EOS valid bytes exactly once then ENDED(EOS), no further PCM. Report exact delivered prefix and reason on error without changing original playback samples. P1 accepted_records/frames increment at actual valid acquisition even if subsequent supply fails; pre-P1 submission errors not counted as valid P1 PCM.
Honor existing DRM guard and OS protection rights: fail closed for CopyProtect/digital-output prohibition or interpretation/validation failure; no protected PCM, unauthorized content or bypass of restrictions. Serialize protection state change and copy/completion at permission boundary; no new copy/successful supply after prohibition takes effect, discard and safely release uncompleted requests/temporary data. No promise to retract already lawfully completed data. Isolate ETW to explicitly authorized synthetic tests; remove/isolate normal product PCM file saving; never hide initialization/mapping/resource failure as success. No Capture/virtual microphone consumer path; remove unnecessary exposure in STEP04 (D-STEP02-03); verify actual package/install STEP09/10.

## 5. Ownership, queue and resources
Consumer allocates distinct OVERLAPPED/output buffer per RECEIVE; no modify/read/free/reuse while pending. Driver copies control input to validated kernel-local values, validates output size/MDL mapping ahead of time, retains in bounded FIFO manual queue. WDF cancels queue-owned requests; after dequeue one owner performs short nonpaged copy/completion; ownership resolves cancellation race, exactly one completion. No buffer/MDL access after completion. Consumer reads after success, reposts only after processing. Request completion is notification, no polling/timer batching/shared event/intermediate PCM FIFO. Do not delay P1 scheduling waiting for consumer in normal supply. No credit/mapping/length failure faults, no silent drop/overwrite/silence/retry-as-success.
GET_CAPS reports actual implementation max_payload_bytes, max_pending_requests, max_retained_output_bytes (total queued+in-flight output bytes). Finite positive, max_pending_requests>=2, max_retained_output_bytes>=2*(96+max_payload_bytes); validate 32-bit Win32 length and 64-bit arithmetic. STEP04 derives/documents caps from supported formats/max ACX allocation and MDL/pool budget; actual packet exceeding cap causes ARM/stream admission failure or FAULT, no implicit splitting/truncation. Enforce admission limits; account for I/O manager's preceding page pinning and restricted access. Minimum arm credits 2 is protocol minimum for next request while one completes, not latency/stability guarantee. Prepost N>=2 before ARM; initial guidance N=ceil(allowed consumer repost delay/observed packet period)+1 within caps, verify. Example eight credits at R20 nominal 1.5ms correspond to about 12ms nominal credit window, not measured protection time or fixed buffer size. Tune N, utilization and latency for actual formats/load in STEP04/05/07. No queued PCM data; unlimited producer faster than consumer cannot be lossless, explicitly fault and end session.

## 6. State, termination and recovery
state: 0=OPEN, 1=ARMED, 2=RUNNING, 3=DRAINING, 4=ENDED, 5=STOPPED, 6=FAULT.
reason: 0=NONE, 1=EOS, 2=CLIENT_STOP, 3=SOURCE_PAUSE_OR_STOP, 4=NO_CREDIT, 5=BUFFER_OR_MAPPING, 6=SUBMISSION_INVALID, 7=EOS_INVALID, 8=FORMAT_UNSUPPORTED_OR_CHANGED, 9=PROTECTION, 10=MULTIPLE_SOURCES, 11=DEVICE_REMOVED_OR_POWER, 12=INTERNAL, 13=SOURCE_RELEASE, 14=CLIENT_CANCEL.
OPEN → GET_CAPS → prepost RECEIVE → ARM (>=2 valid queued requests, single product, source not already RUN, authorized) → ARMED → first valid acquisition RUNNING. ARM once only; reject attachment during existing RUN. ARM failure remains OPEN or FAULT for actual resource/protection failure, never fake success. RECEIVE allowed OPEN/ARMED/RUNNING; reject new in terminal/DRAINING. Waiting in ARMED without playback normal; user timeout consumer policy, not inferred loss.
EOS → ENDED; user STOP → STOPPED(CLIENT_STOP); source pause/stop/release → STOPPED(reason); removal/power loss, protection, multiple sources, invalid submission, no credit etc. → FAULT. Arbitrary Stop/Pause during RUN terminates P1 prefix, not entire app original completion. STOP stops consumer supply only, no original playback/system settings change; latch first terminal reason. DRAINING: block new packet supply, complete previously committed valid prefix, all other queued RECEIVE STATUS_CANCELLED(Win32 ERROR_OPERATION_ABORTED) with 0 bytes, safely terminate in-flight requests; never substitute successful record for fault. Never return success for in-flight payload not committed before permission prohibition/cancellation. Expose terminal state after releasing/completing all driver-owned requests. STOP returns after quiescence, waits only at PASSIVE control path, no RT wait. GET_STATUS independent control path, coherent snapshot available without data credit. Retain terminal state/reason/counters until close; if removal prevents access, explicit I/O failure, not success. Repeated STOP does not alter terminal state.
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
accepted_records/frames=P1 valid acquisitions (including zero EOS record), published_records/frames=contiguous prefix supplied by successful completion; both start 0 and increase. terminal_qpc=first terminal latch QPC, 0 before termination. first_missing_frame/missing_frames: first unprovided P1 frame index and known unprovided P1 frame count on fault (unknown=UINT64_MAX); normal loss-free terminal first_missing_frame=UINT64_MAX, missing_frames=0. For pre-P1 gap or unknown loss both may be UINT64_MAX, reason required, no guessed P0 loss. Terminal fault may have accepted/published mismatch, preserve known P1 difference in counters. Consumer does not infer success from terminal snapshot alone: drain all outstanding completions, compare seq/frame totals with published; mismatch/FAULT fails. Normal STOP/EOS accepted=published (records/frames); validate EOS record. Pending/in-flight counts snapshot; driver revalidates actual credit at ARM. Cancel queued request removes credit; if a P1 acquired record cannot be supplied due to cancellation before completion, CLIENT_CANCEL FAULT. After dequeue, successful completion may win, must consume/verify result. Consumer timeout/abort/handle cleanup blocks new supply, drains queue/releases resources; inaccessible terminal state means failed/interrupted verification. Reconnect/re-ARM new handle, new epoch from zero while source not RUN; pause/resume likewise new epoch, no claim of lossless continuity across epochs. Consumer/source coordination for resume STEP04/07; verify recovery by actual test.

## 7. Measurement and acceptance
P1 QPC=KeQueryPerformanceCounter immediately after packet validity/permission/length confirmed and before PCM copy; record frequency verified equal to session QueryPerformanceFrequency. P2 QPC=QueryPerformanceCounter immediately after actual successful completion observation by consumer (GetOverlappedResult/IOCP etc.), including scheduling; optional pre-completion driver timestamp diagnostic only, not P2. T12=(P2-P1)/frequency; compute T01/T02 with actual existing P0 submission observation and exact frame mapping; preserve R20 frame-weighted method. Compare actual full P1/P2 PCM byte sequences/metadata/order; missing/duplicate/reorder/extra=0; verify zero EOS/error/termination. Record actual normal/load conditions, latency distributions/sample counts/CPU/memory/credits. No nominal period/buffer depth as measured latency. STEP04 actual interface and independent receiver, mandatory D-STEP02-01/02/03 actions. STEP05 numeric verification, STEP06 formats, STEP07 duration/load/transitions/recovery, STEP08 apps, STEP09/10 actual package/install. This stage contract only; no unimplemented/unmeasured PASS.
