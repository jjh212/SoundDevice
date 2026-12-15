// DSDPCM Sound Device: internal ACX-to-consumer boundary.
#pragma once
#include "PcmContract.h"

struct PcmFormat {
    ULONG sampleRate, encoding, channelMask, avgBytesPerSec;
    USHORT channels, containerBits, validBits, blockAlign;
};
struct PcmSubmission {
    ULONG packet, bytes, flags;
    BOOLEAN valid;
};
struct PcmSource {
    WDFDEVICE device;
    PcmFormat format;
    PcmSubmission slots[2];
    ULONG packetCount, packetBytes, allocationBytes, firstOffset, nextPacket;
    BOOLEAN running, protectedContent, formatValid, eosSubmitted, submissionFault;
    // Fresh allocation only: 0 closed, 1 awaiting first release, 2 first release is generation 1.
    UCHAR startupRelease;
#if defined(SDPCM_SYNTHETIC_TRACE)
    PVOID diagnosticStream; // identity only, never exported
    ULONGLONG diagId, diagRun, diagPackets;
    GUID diagMode;
    ULONG diagPinType, diagCodecPinType;
    BOOLEAN diagOffload;
#endif
};
void PcmInitialize();
NTSTATUS PcmAttachDevice(WDFDEVICE device);
void PcmDevicePower(WDFDEVICE device, BOOLEAN online);
void PcmDetachDevice(WDFDEVICE device);
void PcmConfigureSource(PcmSource* source, ULONG count, ULONG bytes,
                        ULONG allocationBytes, ULONG firstOffset);
void PcmStartSource(PcmSource* source);
void PcmStopSource(PcmSource* source, sdpcm::Reason reason, BOOLEAN reset);
void PcmSetProtection(PcmSource* source, BOOLEAN blocked);
NTSTATUS PcmSubmit(PcmSource* source, ULONG currentPacket, ULONG packet, ULONG flags, ULONG eosBytes, NTSTATUS sourceStatus
#if defined(SDPCM_SYNTHETIC_TRACE)
    , const UCHAR* ring0, const UCHAR* ring1
#endif
);
#if defined(SDPCM_SYNTHETIC_TRACE)
void PcmSourceDiagRegister();
void PcmSourceDiagUnregister();
void PcmSourceDiagDescribe(PcmSource*, const GUID*, ULONG, ULONG, BOOLEAN);
void PcmSourceDiagDestroy(PcmSource*);
void PcmDiagTimer(PVOID stream, ULONG branch, ULONG packet, ULONG current, ULONGLONG detail, NTSTATUS result);
void PcmDiagAllocation(PcmSource* source, ULONG branch, ULONG packet, ULONG count, ULONG value0, ULONG value1, NTSTATUS result);
#endif
// H32 scheduling observation only: 0 unavailable/startup/EOS/fault,
// 1 current owned, next not registered; 2 both generations registered;
// 3 current generation not registered. No ownership mutation or admission.
ULONG PcmH32RefillState(PcmSource* source, ULONG current);
void PcmPublish(PcmSource* source, ULONG packet, const UCHAR* payload);
