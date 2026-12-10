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
NTSTATUS PcmSubmit(PcmSource* source, ULONG currentPacket, ULONG packet, ULONG flags, ULONG eosBytes, NTSTATUS sourceStatus);
void PcmPublish(PcmSource* source, ULONG packet, const UCHAR* payload);
