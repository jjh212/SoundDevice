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
// Startup-only metadata. No PCM or address export; never changes admission.
void PcmSourceDiagStartup(PcmSource*, ULONG kind, ULONG packet, ULONG current, ULONG flags, ULONG state, NTSTATUS status);
void PcmDiagTimer(PVOID stream, ULONG branch, ULONG packet, ULONG current, ULONGLONG detail, NTSTATUS result);
#endif
void PcmPublish(PcmSource* source, ULONG packet, const UCHAR* payload);
