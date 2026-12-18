// DSDPCM Sound Device: public PCM consumer ABI v1.
#pragma once
// MSVC /kernel defines _KERNEL_MODE. Do not import VC user CRT headers
// into WDK kernel translation units (km/crt/crtdefs.h is already in use).
#if !defined(_KERNEL_MODE)
#include <stdint.h>
#include <stddef.h>
#endif

namespace sdpcm {
#if defined(_KERNEL_MODE)
using uint16_t = unsigned short;
using uint32_t = unsigned int;
using uint64_t = unsigned long long;
static_assert(sizeof(uint16_t) == 2 && sizeof(uint32_t) == 4 &&
              sizeof(uint64_t) == 8, "Kernel ABI integer widths");
#endif
constexpr uint32_t Version = 1;
constexpr uint32_t GetCaps = 0x80006000, GetStatus = 0x80006004;
constexpr uint32_t Arm = 0x8000E008, Receive = 0x8000600E, Stop = 0x8000E010;
constexpr uint32_t Eos = 1;
constexpr uint64_t Unknown = ~uint64_t{0};
constexpr wchar_t DevicePath[] = L"\\\\.\\DSDPCM-SoundDevice-PCM-v1";
enum State : uint32_t {
    StateOpen, StateArmed, StateRunning, StateDraining, StateEnded,
    StateStopped, StateFault
};
enum Reason : uint32_t {
    ReasonNone, ReasonEos, ReasonClientStop, ReasonSourcePauseOrStop,
    ReasonNoCredit, ReasonBufferOrMapping, ReasonSubmissionInvalid,
    ReasonEosInvalid, ReasonFormatUnsupportedOrChanged, ReasonProtection,
    ReasonMultipleSources, ReasonDeviceRemovedOrPower, ReasonInternal,
    ReasonSourceRelease, ReasonClientCancel
};
struct Input {
    uint32_t version, struct_bytes;
    uint64_t session_id;
};
struct Caps {
    uint32_t version, struct_bytes;
    uint64_t session_id, qpc_frequency;
    uint32_t max_payload_bytes, max_pending_requests;
    uint64_t max_retained_output_bytes;
    uint32_t min_arm_credits, reserved;
};
struct Record {
    uint32_t version, header_bytes;
    uint64_t session_id, record_seq, first_frame, p1_qpc, qpc_frequency;
    uint32_t acx_packet, flags, frame_count, payload_bytes, sample_rate_hz;
    uint16_t channels, container_bits, valid_bits, block_align;
    uint32_t encoding, channel_mask, reserved0, avg_bytes_per_sec, reserved1;
};
struct Status {
    uint32_t version, struct_bytes;
    uint64_t session_id;
    uint32_t state, reason;
    uint64_t accepted_records, accepted_frames, published_records, published_frames;
    uint64_t first_missing_frame, missing_frames;
    uint32_t pending_requests, in_flight_requests;
    uint64_t terminal_qpc, fault_acx_packet;
    uint32_t status_flags, reserved;
};
static_assert(sizeof(Input) == 16, "Input ABI");
static_assert(sizeof(Caps) == 48, "Caps ABI");
static_assert(sizeof(Record) == 96, "Record ABI");
static_assert(sizeof(Status) == 104, "Status ABI");
#if defined(_KERNEL_MODE)
// The supported MSVC compiler supplies this constant-expression intrinsic;
// avoid the VC stddef/vcruntime header solely for offsetof.
#define SDPCM_OFFSET(T, F, N) static_assert(__builtin_offsetof(T, F) == N, #T "." #F)
#else
#define SDPCM_OFFSET(T, F, N) static_assert(offsetof(T, F) == N, #T "." #F)
#endif
SDPCM_OFFSET(Input,version,0); SDPCM_OFFSET(Input,struct_bytes,4); SDPCM_OFFSET(Input,session_id,8);
SDPCM_OFFSET(Caps,version,0); SDPCM_OFFSET(Caps,struct_bytes,4); SDPCM_OFFSET(Caps,session_id,8);
SDPCM_OFFSET(Caps,qpc_frequency,16); SDPCM_OFFSET(Caps,max_payload_bytes,24);
SDPCM_OFFSET(Caps,max_pending_requests,28); SDPCM_OFFSET(Caps,max_retained_output_bytes,32);
SDPCM_OFFSET(Caps,min_arm_credits,40); SDPCM_OFFSET(Caps,reserved,44);
SDPCM_OFFSET(Record,version,0); SDPCM_OFFSET(Record,header_bytes,4);
SDPCM_OFFSET(Record,session_id,8); SDPCM_OFFSET(Record,record_seq,16);
SDPCM_OFFSET(Record,first_frame,24); SDPCM_OFFSET(Record,p1_qpc,32);
SDPCM_OFFSET(Record,qpc_frequency,40); SDPCM_OFFSET(Record,acx_packet,48);
SDPCM_OFFSET(Record,flags,52); SDPCM_OFFSET(Record,frame_count,56);
SDPCM_OFFSET(Record,payload_bytes,60); SDPCM_OFFSET(Record,sample_rate_hz,64);
SDPCM_OFFSET(Record,channels,68); SDPCM_OFFSET(Record,container_bits,70);
SDPCM_OFFSET(Record,valid_bits,72); SDPCM_OFFSET(Record,block_align,74);
SDPCM_OFFSET(Record,encoding,76); SDPCM_OFFSET(Record,channel_mask,80);
SDPCM_OFFSET(Record,reserved0,84); SDPCM_OFFSET(Record,avg_bytes_per_sec,88);
SDPCM_OFFSET(Record,reserved1,92);
SDPCM_OFFSET(Status,version,0); SDPCM_OFFSET(Status,struct_bytes,4);
SDPCM_OFFSET(Status,session_id,8); SDPCM_OFFSET(Status,state,16);
SDPCM_OFFSET(Status,reason,20); SDPCM_OFFSET(Status,accepted_records,24);
SDPCM_OFFSET(Status,accepted_frames,32); SDPCM_OFFSET(Status,published_records,40);
SDPCM_OFFSET(Status,published_frames,48); SDPCM_OFFSET(Status,first_missing_frame,56);
SDPCM_OFFSET(Status,missing_frames,64); SDPCM_OFFSET(Status,pending_requests,72);
SDPCM_OFFSET(Status,in_flight_requests,76); SDPCM_OFFSET(Status,terminal_qpc,80);
SDPCM_OFFSET(Status,fault_acx_packet,88); SDPCM_OFFSET(Status,status_flags,96);
SDPCM_OFFSET(Status,reserved,100);
#undef SDPCM_OFFSET
}
