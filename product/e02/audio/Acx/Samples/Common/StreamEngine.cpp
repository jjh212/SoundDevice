/*++

    THIS CODE AND INFORMATION IS PROVIDED "AS IS" WITHOUT WARRANTY OF ANY
    KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
    IMPLIED WARRANTIES OF MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR
    PURPOSE.

Module Name:

    StreamEngine.cpp

Abstract:

    Virtual Streaming Engine - this module controls streaming logic for
    the device.

Environment:

    Kernel mode

--*/

// ZwWaitForSingleObject is declared by ntifs.h, not wdm.h/ntddk.h.
#include <ntifs.h>
#include "private.h"
#include "public.h"
#include <devguid.h>
#include <ks.h>
#include <mmsystem.h>
#include <ksmedia.h>
#include "streamengine.h"

#ifndef __INTELLISENSE__
#include "streamengine.tmh"
#endif

_Use_decl_annotations_
PAGED_CODE_SEG
CStreamEngine::CStreamEngine(
    _In_ ACXSTREAM Stream,
    _In_ ACXDATAFORMAT StreamFormat,
    _In_ BOOL Offload,
    _In_opt_ CSimPeakMeter *CircuitPeakmeter
)
    : m_PacketsCount(0),
    m_PacketSize(0),
    m_FirstPacketOffset(0),
    m_NotificationTimer(NULL),
    m_CurrentState(AcxStreamStateStop),
    m_CurrentPacket(0),
    m_CompletedPackets(0),
    m_Position(0),
    m_Stream(Stream),
    m_StreamFormat(StreamFormat),
    m_StartTime(0),
    m_StartPosition(0),
    m_GlitchAdjust(0),
    m_ToneFrequency(DEFAULT_FREQUENCY),
    m_Offload(Offload),
    m_pCircuitPeakmeter(CircuitPeakmeter)
{
    PAGED_CODE();

    KeQueryPerformanceCounter(&m_PerformanceCounterFrequency);
    RtlZeroMemory(m_Packets, sizeof(m_Packets));
}

_Use_decl_annotations_
PAGED_CODE_SEG
CStreamEngine::~CStreamEngine()
{
    PAGED_CODE();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::AllocateRtPackets(
    _In_    ULONG           PacketCount,
    _In_    ULONG           PacketSize,
    _Out_   PACX_RTPACKET* Packets
)
{
    NTSTATUS status = STATUS_SUCCESS;
    PACX_RTPACKET packets = NULL;
    PVOID packetBuffer = NULL;
    ULONG i;
    ULONG packetAllocSizeInPages = 0;
    ULONG packetAllocSizeInBytes = 0;
    ULONG firstPacketOffset = 0;
    size_t packetsSize = 0;

    PAGED_CODE();

    if (PacketCount > MAX_PACKET_COUNT)
    {
        ASSERT(FALSE);
        status = STATUS_INVALID_PARAMETER;
        goto exit;
    }

    status = RtlSizeTMult(PacketCount, sizeof(ACX_RTPACKET), &packetsSize);
    if (!NT_SUCCESS(status))
    {
        ASSERT(FALSE);
        goto exit;
    }

    packets = (PACX_RTPACKET)ExAllocatePool2(POOL_FLAG_NON_PAGED, packetsSize, DeviceDriverTag);
    if (!packets)
    {
        status = STATUS_NO_MEMORY;
        ASSERT(FALSE);
        goto exit;
    }

    //
    // We need to allocate page-aligned buffers, to ensure no kernel memory leaks
    // to user space. Round up the packet size to page aligned, then calculate
    // the first packet's buffer offset so packet 0 ends on a page boundary and
    // packet 1 begins on a page boundary.
    //
    status = RtlULongAdd(PacketSize, PAGE_SIZE - 1, &packetAllocSizeInPages);
    if (!NT_SUCCESS(status))
    {
        ASSERT(FALSE);
        goto exit;
    }
    packetAllocSizeInPages = packetAllocSizeInPages / PAGE_SIZE;
    packetAllocSizeInBytes = PAGE_SIZE * packetAllocSizeInPages;
    firstPacketOffset = packetAllocSizeInBytes - PacketSize;

    for (i = 0; i < PacketCount; ++i)
    {
        PMDL pMdl = NULL;

        ACX_RTPACKET_INIT(&packets[i]);

        packetBuffer = ExAllocatePool2(POOL_FLAG_NON_PAGED, packetAllocSizeInBytes, DeviceDriverTag);
        if (packetBuffer == NULL)
        {
            status = STATUS_NO_MEMORY;
            goto exit;
        }

        pMdl = IoAllocateMdl(packetBuffer, packetAllocSizeInBytes, FALSE, TRUE, NULL);
        if (pMdl == NULL)
        {
            status = STATUS_NO_MEMORY;
            goto exit;
        }

        MmBuildMdlForNonPagedPool(pMdl);

        WDF_MEMORY_DESCRIPTOR_INIT_MDL(&((packets)[i].RtPacketBuffer), pMdl, packetAllocSizeInBytes);

        packets[i].RtPacketSize = PacketSize;
        if (i == 0)
        {
            packets[i].RtPacketOffset = firstPacketOffset;
        }
        else
        {
            packets[i].RtPacketOffset = 0;
        }
        m_Packets[i] = packetBuffer;

        packetBuffer = NULL;
    }

    *Packets = packets;
    packets = NULL;
    m_PacketsCount = PacketCount;
    m_PacketSize = PacketSize;
    m_FirstPacketOffset = firstPacketOffset;

exit:
    if (packetBuffer)
    {
        ExFreePoolWithTag(packetBuffer, DeviceDriverTag);
    }
    if (packets)
    {
        FreeRtPackets(packets, PacketCount);
    }
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
VOID
CStreamEngine::FreeRtPackets(
    _Frees_ptr_ PACX_RTPACKET   Packets,
    _In_        ULONG           PacketCount
)
{
    ULONG i;
    PVOID buffer;

    PAGED_CODE();

    for (i = 0; i < PacketCount; ++i)
    {
        if (Packets[i].RtPacketBuffer.u.MdlType.Mdl)
        {
            buffer = MmGetMdlVirtualAddress(Packets[i].RtPacketBuffer.u.MdlType.Mdl);
            IoFreeMdl(Packets[i].RtPacketBuffer.u.MdlType.Mdl);
            ExFreePool(buffer);
        }
    }

    ExFreePool(Packets);
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::PrepareHardware()
{
    NTSTATUS                status = STATUS_UNSUCCESSFUL;
    WDF_TIMER_CONFIG        timerConfig;
    WDF_OBJECT_ATTRIBUTES   timerAttributes;
    PSTREAM_TIMER_CONTEXT   timerCtx;

    PAGED_CODE();

    //
    // If already in this state, do nothing.
    //
    if (m_CurrentState == AcxStreamStatePause)
    {
        // Nothing to do.
        status = STATUS_SUCCESS;
        goto exit;
    }

    if (m_CurrentState != AcxStreamStateStop)
    {
        // Error out.
        status = STATUS_INVALID_STATE_TRANSITION;
        goto exit;
    }

    //
    // Stop to Pause.
    //
    WDF_TIMER_CONFIG_INIT(&timerConfig, CStreamEngine::s_EvtStreamPassCallback);
    timerConfig.AutomaticSerialization = TRUE;
    timerConfig.UseHighResolutionTimer = WdfTrue;
    timerConfig.Period = 0;

    WDF_OBJECT_ATTRIBUTES_INIT(&timerAttributes);
    WDF_OBJECT_ATTRIBUTES_INIT_CONTEXT_TYPE(&timerAttributes, STREAM_TIMER_CONTEXT);
    timerAttributes.ParentObject = m_Stream;
    // WDF timer cleanup runs at PASSIVE_LEVEL before parent stream cleanup.
    // This is also the lifetime anchor when the timer is unused by D01.
    if (m_DeferRenderCatchup)
        timerAttributes.EvtCleanupCallback = DeadlineTimerCleanup;

    status = WdfTimerCreate(&timerConfig, &timerAttributes, &m_NotificationTimer);
    if (!NT_SUCCESS(status))
    {
        goto exit;
    }

    timerCtx = GetStreamTimerContext(m_NotificationTimer);
    timerCtx->StreamEngine = this;

    m_CurrentState = AcxStreamStatePause;
    status = STATUS_SUCCESS;

exit:
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::ReleaseHardware()
{
    PAGED_CODE();

    //
    // If already in this state, do nothing.
    //
    if (m_CurrentState == AcxStreamStateStop)
    {
        // Nothing to do.
        goto exit;
    }

    //
    // Just assert we are in the correct state. 
    // On the way down we always want to succeed.
    //
    ASSERT(m_CurrentState == AcxStreamStatePause);

    //
    // Pause to Stop.
    //
    StopDeadlineWorker();
    if (m_NotificationTimer)
    {
        WdfTimerStop(m_NotificationTimer, TRUE);
        WdfObjectDelete(m_NotificationTimer);
        m_NotificationTimer = NULL;
    }

    KeFlushQueuedDpcs();

    m_Position = 0;
    m_GlitchAdjust = 0;
    m_CurrentPacket = 0;
    m_CompletedPackets = 0;

    m_CurrentState = AcxStreamStateStop;

exit:
    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::Pause()
{
    NTSTATUS status = STATUS_UNSUCCESSFUL;

    PAGED_CODE();

    if (m_CurrentState == AcxStreamStatePause)
    {
        // Nothing to do.
        status = STATUS_SUCCESS;
        goto exit;
    }

    if (m_CurrentState != AcxStreamStateRun)
    {
        // Error out.
        status = STATUS_INVALID_STATE_TRANSITION;
        goto exit;
    }

    m_PeakMeter.StopStream();
    if (m_pCircuitPeakmeter)
    {
        m_pCircuitPeakmeter->StopStream();
    }

    //
    // Run to Pause.
    //
    StopDeadlineWorker();
    WdfTimerStop(m_NotificationTimer, TRUE);

    // Save the position we paused at.
    UpdatePosition();

    m_CurrentState = AcxStreamStatePause;
    status = STATUS_SUCCESS;

exit:
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::Run()
{
    NTSTATUS status = STATUS_UNSUCCESSFUL;

    PAGED_CODE();

    if (m_CurrentState == AcxStreamStateRun)
    {
        // Nothing to do.
        status = STATUS_SUCCESS;
        goto exit;
    }

    if (m_CurrentState != AcxStreamStatePause)
    {
        status = STATUS_INVALID_STATE_TRANSITION;
        goto exit;
    }

    if (m_DeadlineEligible)
    {
        status = StartDeadlineWorker();
        if (!NT_SUCCESS(status))
            goto exit; // No silent switch to the old backend.
    }

    m_PeakMeter.StartStream();
    if (m_pCircuitPeakmeter)
    {
        m_pCircuitPeakmeter->StartStream();
    }

    //
    // Pause to Run.
    //
    // Save the time and position - if we ran and paused previously, the StartTime and StartPosition will allow
    // us to continue scheduling packet completions correctly, while still reporting absolute position from the
    // start of the stream.
    //
    m_StartTime = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
    m_StartPosition = m_Position;

    // Reset time we've lost to glitches
    m_GlitchAdjust = 0;
    m_LastRenderNotifyHns = 0;
    m_R5WakeDueHns = 0;
    m_R5FloorHns = 0;
    m_R5WakeLeadHns = 0;

    ScheduleNextPass();

    m_CurrentState = AcxStreamStateRun;
    if (m_DeadlineThread)
        KeSetEvent(&m_DeadlineStart, IO_NO_INCREMENT, FALSE);
    status = STATUS_SUCCESS;

exit:
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::GetPresentationPosition(
    _Out_   PULONGLONG      PositionInBlocks,
    _Out_   PULONGLONG      QPCPosition
)
{
    ULONG blockAlign;
    LARGE_INTEGER qpc;

    PAGED_CODE();

    blockAlign = AcxDataFormatGetBlockAlign(m_StreamFormat);

    // Update the position based on the current time
    UpdatePosition();
    qpc = KeQueryPerformanceCounter(NULL);

    *PositionInBlocks = m_Position / blockAlign;
    *QPCPosition = (ULONGLONG)qpc.QuadPart;

    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::GetLinearBufferPosition(
    _Out_   PULONGLONG      Position
)
{
    UNREFERENCED_PARAMETER(Position);
    PAGED_CODE();
    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::SetCurrentWritePosition(
    _In_   ULONG      Position
)
{
    UNREFERENCED_PARAMETER(Position);
    PAGED_CODE();
    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::SetLastBufferPosition(
    _In_   ULONG      Position
)
{
    UNREFERENCED_PARAMETER(Position);
    PAGED_CODE();
    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::AssignDrmContentId(
    ULONG          DrmContentId,
    PACXDRMRIGHTS  DrmRights
)
{
    PAGED_CODE();

    UNREFERENCED_PARAMETER(DrmContentId);
    UNREFERENCED_PARAMETER(DrmRights);
    
    //
    // At this point the driver should enforce the new DrmRights.
    //
    // HDMI render: if DigitalOutputDisable or CopyProtect is true, enable HDCP.
    // 
    // From MSDN:
    //
    // This sample doesn't forward protected content, but if your driver uses 
    // lower layer drivers or a different stack to properly work, please see the 
    // following info from MSDN:
    //
    // "Before allowing protected content to flow through a data path, the system
    // verifies that the data path is secure. To do so, the system authenticates
    // each module in the data path beginning at the upstream end of the data path
    // and moving downstream. As each module is authenticated, that module gives
    // the system information about the next module in the data path so that it
    // can also be authenticated. To be successfully authenticated, a module's 
    // binary file must be signed as DRM-compliant.
    //
    // Two adjacent modules in the data path can communicate with each other in 
    // one of several ways. If the upstream module calls the downstream module 
    // through IoCallDriver, the downstream module is part of a WDM driver. In 
    // this case, the upstream module calls the AcxDrmForwardContentToDeviceObject
    // function to provide the system with the device object representing the 
    // downstream module. (If the two modules communicate through the downstream
    // module's content handlers, the upstream module calls AcxDrmAddContentHandlers
    // instead.)
    //
    // For more information, see MSDN's DRM Functions and Interfaces.
    //

    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::GetHWLatency(
    _Out_   ULONG* FifoSize,
    _Out_   ULONG* Delay
)
{
    PAGED_CODE();

    *FifoSize = 128;
    *Delay = 0;

    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
CSimPeakMeter *
CStreamEngine::GetPeakMeter()
{
    PAGED_CODE();

    return &m_PeakMeter;
}

_Use_decl_annotations_
VOID
CStreamEngine::s_EvtStreamPassCallback(
    _In_    WDFTIMER        Timer
)
{
    CStreamEngine* This;
    PSTREAM_TIMER_CONTEXT timerCtx;

    // Get our stream engine pointer from the timer context
    timerCtx = GetStreamTimerContext(Timer);
    This = timerCtx->StreamEngine;

    This->HandleStreamWake();
}

// Research D01 worker uses a synchronization EX_TIMER directly, without an
// expiry callback or a shared work-item thread. Stop has index 0 in both waits.
// The first RUN clock starts only after the dedicated worker is ready.
NTSTATUS CStreamEngine::StartDeadlineWorker()
{
    PAGED_CODE();
    ASSERT(!m_DeadlineThread && !m_DeadlineTimer);
    if (m_DeadlineThread || m_DeadlineTimer)
        return STATUS_INVALID_DEVICE_STATE;

    KeInitializeEvent(&m_DeadlineStop, NotificationEvent, FALSE);
    KeInitializeEvent(&m_DeadlineReady, NotificationEvent, FALSE);
    KeInitializeEvent(&m_DeadlineStart, NotificationEvent, FALSE);
    m_DeadlineTargetHns = 0;
    m_DeadlineLocalWaitUsed = false;
    m_DeadlineTimer = ExAllocateTimer(nullptr, nullptr, EX_TIMER_HIGH_RESOLUTION);
    if (!m_DeadlineTimer)
        return STATUS_INSUFFICIENT_RESOURCES;

    OBJECT_ATTRIBUTES attributes;
    InitializeObjectAttributes(&attributes, nullptr, OBJ_KERNEL_HANDLE, nullptr, nullptr);
    NTSTATUS status = PsCreateSystemThread(&m_DeadlineThread, SYNCHRONIZE,
        &attributes, nullptr, nullptr, DeadlineThreadStart, this);
    if (!NT_SUCCESS(status))
    {
        ExDeleteTimer(m_DeadlineTimer, TRUE, TRUE, nullptr);
        m_DeadlineTimer = nullptr;
        m_DeadlineThread = nullptr;
        return status;
    }

    // The handle is private and has SYNCHRONIZE access. Establish an object
    // reference for the nonalertable rundown wait before releasing Start.
    status = ObReferenceObjectByHandle(m_DeadlineThread, SYNCHRONIZE, *PsThreadType,
        KernelMode, reinterpret_cast<PVOID*>(&m_DeadlineThreadObject), nullptr);
    if (!NT_SUCCESS(status))
    {
        KeSetEvent(&m_DeadlineStop, IO_NO_INCREMENT, FALSE);
        (void)ZwWaitForSingleObject(m_DeadlineThread, FALSE, nullptr);
        ZwClose(m_DeadlineThread);
        m_DeadlineThread = nullptr;
        ExDeleteTimer(m_DeadlineTimer, TRUE, TRUE, nullptr);
        m_DeadlineTimer = nullptr;
        return status;
    }
    // No locks held by the worker while signaling Ready or waiting for Start.
    (void)KeWaitForSingleObject(&m_DeadlineReady, Executive, KernelMode, FALSE, nullptr);
    return STATUS_SUCCESS;
}

VOID CStreamEngine::StopDeadlineWorker()
{
    PAGED_CODE();
    if (!m_DeadlineThread)
    {
        ASSERT(!m_DeadlineTimer);
        return;
    }
    KeSetEvent(&m_DeadlineStop, IO_NO_INCREMENT, FALSE);
    // An indefinite nonalertable KernelMode wait on the referenced thread
    // object completes only after thread termination.
    const NTSTATUS status = KeWaitForSingleObject(m_DeadlineThreadObject,
        Executive, KernelMode, FALSE, nullptr);
    ASSERT(status == STATUS_SUCCESS);
    UNREFERENCED_PARAMETER(status);
    ObDereferenceObject(m_DeadlineThreadObject);
    m_DeadlineThreadObject = nullptr;
    ZwClose(m_DeadlineThread);
    m_DeadlineThread = nullptr;
    ExDeleteTimer(m_DeadlineTimer, TRUE, TRUE, nullptr);
    m_DeadlineTimer = nullptr;
    m_DeadlineTargetHns = 0;
    m_DeadlineLocalWaitUsed = false;
}

VOID CStreamEngine::DeadlineTimerCleanup(WDFOBJECT Object)
{
    PAGED_CODE();
    auto context = GetStreamTimerContext((WDFTIMER)Object);
    if (context->StreamEngine)
        context->StreamEngine->StopDeadlineWorker();
}

VOID CStreamEngine::DeadlineThreadStart(PVOID Context)
{
    auto self = static_cast<CStreamEngine*>(Context);
    // PsCreateSystemThread starts in a critical region; this is an ordinary
    // passive thread, not a DPC and not a shared system worker.
    KeLeaveCriticalRegion();
    PVOID startObjects[] = { &self->m_DeadlineStop, &self->m_DeadlineStart };
    KeSetEvent(&self->m_DeadlineReady, IO_NO_INCREMENT, FALSE);
    const NTSTATUS start = KeWaitForMultipleObjects(2, startObjects, WaitAny,
        Executive, KernelMode, FALSE, nullptr, nullptr);
    if (start == STATUS_WAIT_1)
    {
        PVOID waitObjects[] = { &self->m_DeadlineStop, self->m_DeadlineTimer };
        while (KeWaitForMultipleObjects(2, waitObjects, WaitAny,
            Executive, KernelMode, FALSE, nullptr, nullptr) == STATUS_WAIT_1)
        {
            if (KeReadStateEvent(&self->m_DeadlineStop))
                break;
            self->HandleStreamWake();
        }
    }
    PsTerminateSystemThread(STATUS_SUCCESS);
}

BOOLEAN CStreamEngine::ArmStreamTimer(LONGLONG Delay, ULONGLONG AbsoluteWakeHns)
{
    if (!m_DeadlineTimer)
        return WdfTimerStart(m_NotificationTimer, Delay);

    // Retain the selected absolute QPC-derived wake deadline. Recompute at
    // the actual arm, rather than adding worker/trace computation time.
    const ULONGLONG now = KSCONVERT_PERFORMANCE_TIME(
        m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
    const ULONGLONG remaining = AbsoluteWakeHns > now ? AbsoluteWakeHns - now : 1;
    if (m_R5WakeDueHns)
        m_R5WakeDueHns = now + remaining;
    return ExSetTimer(m_DeadlineTimer, -(LONGLONG)remaining, 0, nullptr);
}

VOID CStreamEngine::HandleStreamWake()
{
    // R5.2 wake observation is kept before any local deadline wait.
    auto This = this;
    if (m_DeadlineTimer && KeReadStateEvent(&m_DeadlineStop))
        return;
    if (This->m_R5FloorHns)
    {
        ULONGLONG now = KSCONVERT_PERFORMANCE_TIME(
            This->m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
        if (This->m_R5WakeDueHns)
        {
            ULONGLONG excess = now > This->m_R5WakeDueHns ? now - This->m_R5WakeDueHns : 0;
            // R5.2: widen the observed wake-excess estimator range only.
            // Keep the actual 750us processing guard and debt policy unchanged.
            if (excess > 4000) excess = 4000;
            This->m_R5WakeLeadHns = (7 * This->m_R5WakeLeadHns + excess + 4) / 8;
            This->m_R5WakeDueHns = 0; // exclude guard re-arms from estimator
#if defined(SDPCM_SYNTHETIC_TRACE)
            if ((This->m_CompletedPackets & 1023ull) == 0)
            {
                const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&This->m_CurrentPacket,-1,-1);
                PcmDiagTimer(This->m_Stream,57,current,current,This->m_R5WakeLeadHns,STATUS_SUCCESS);
            }
#endif
        }
        // At most one local wait per packet, <=40us, only on the dedicated
        // passive worker. Larger guard remainders retain the cancellable
        // high-resolution re-arm. Never clamp the initial advance to the floor.
        if (m_DeadlineTimer && !m_DeadlineLocalWaitUsed)
        {
            const ULONGLONG target = now < m_R5FloorHns ?
                m_R5FloorHns : m_DeadlineTargetHns;
            const ULONGLONG remainder = target > now ? target - now : 0;
            if (remainder && remainder <= 400)
            {
                m_DeadlineLocalWaitUsed = true;
                if (KeReadStateEvent(&m_DeadlineStop))
                    return;
                KeStallExecutionProcessor((ULONG)((remainder + 9) / 10));
                now = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart,
                    KeQueryPerformanceCounter(NULL));
            }
        }
        if (now < This->m_R5FloorHns)
        {
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&This->m_CurrentPacket,-1,-1);
            PcmDiagTimer(This->m_Stream,58,current,current,This->m_R5FloorHns-now,STATUS_SUCCESS);
#endif
            const ULONGLONG arm = KSCONVERT_PERFORMANCE_TIME(
                This->m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
            const ULONGLONG remaining = This->m_R5FloorHns > arm ? This->m_R5FloorHns-arm : 1;
            const BOOLEAN pending = ArmStreamTimer(-(LONGLONG)remaining, This->m_R5FloorHns);
            ASSERT(pending == FALSE);
            UNREFERENCED_PARAMETER(pending);
            return;
        }
        This->m_R5FloorHns = 0;
    }

    // A stop racing with a pass is joined before teardown; do not start
    // another pass if cancellation was already observed.
    if (m_DeadlineTimer && KeReadStateEvent(&m_DeadlineStop))
        return;
    This->StreamPassCallback();
}

// This is run every time the stream timer fires
_Use_decl_annotations_
VOID
CStreamEngine::StreamPassCallback()
{
    ULONGLONG completedPacket;
    ULONGLONG qpcCompleted;

    // Process the packet (e.g. save render to file/generate capture data)
    ProcessPacket();

    // We've completed a packet! Increment our currently active packet
    completedPacket = (ULONG)InterlockedIncrement((LONG*)&m_CurrentPacket) - 1;
    ++m_CompletedPackets;
    // Save the time at which we moved to the next packet
    qpcCompleted = (ULONGLONG)KeQueryPerformanceCounter(NULL).QuadPart;

    InterlockedExchange64(&m_LastPacketStart.QuadPart, m_CurrentPacketStart.QuadPart);
    InterlockedExchange64(&m_CurrentPacketStart.QuadPart, qpcCompleted);

    // Tell ACX we've completed the packet.
#if defined(SDPCM_SYNTHETIC_TRACE)
    const NTSTATUS notifyStatus=AcxRtStreamNotifyPacketComplete(m_Stream,completedPacket,qpcCompleted);
    if (m_DeferRenderCatchup)
        m_LastRenderNotifyHns = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
    PcmDiagTimer(m_Stream,50,(ULONG)completedPacket,
        (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1),qpcCompleted,notifyStatus);
#else
    (void)AcxRtStreamNotifyPacketComplete(m_Stream, completedPacket, qpcCompleted);
    if (m_DeferRenderCatchup)
        m_LastRenderNotifyHns = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
#endif

    // Schedule when our new current packet will finish
    ScheduleNextPass();
}

_Use_decl_annotations_
VOID
CStreamEngine::ScheduleNextPass()
{
    LONGLONG delay = 0;
    ULONG bytesPerSecond;
    ULONGLONG nextPacket = 0;
    ULONGLONG nextPacketStartPosition = 0;
    ULONGLONG nextPacketPositionFromLastPause = 0;
    ULONGLONG nextPacketTimeFromLastPauseHns = 0;
    ULONGLONG nextPacketTime = 0;
    ULONGLONG currentTime;
    BOOLEAN inTimerQueue = FALSE;

    // Get the number of bytes per second from our stored stream format
    bytesPerSecond = GetBytesPerSecond();

    // Calculate the absolute position of the beginning of the next packet from the beginning of the stream
    nextPacket = m_CompletedPackets + 1;
    nextPacketStartPosition = nextPacket * m_PacketSize;

    // Adjust next packet position to account for the last time we resumed from Pause
    nextPacketPositionFromLastPause = nextPacketStartPosition - m_StartPosition;

    // Convert from bytes to HNS (to prevent truncation, multiply first then divide)
    nextPacketTimeFromLastPauseHns = nextPacketPositionFromLastPause * HNS_PER_SEC / bytesPerSecond;

    // Next packet time is Time @ resume from Pause, offset for lost time due to glitch, with next packet time added
    nextPacketTime = m_StartTime + m_GlitchAdjust + nextPacketTimeFromLastPauseHns;

    currentTime = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));

    // Preserve the original R5.2 48k/16-bit path before the Ultra extension.
    // The original byte-rate/packet test is independent of allocation caches.
    const bool legacyLowFrameCandidate = m_DeferRenderCatchup &&
        bytesPerSecond == 192000 && (m_PacketSize == 208 || m_PacketSize == 196 || m_PacketSize == 192);
    const bool lowFrameCandidate = legacyLowFrameCandidate ||
        (m_DeferRenderCatchup && m_R52LowFrameCandidate);
    const ULONGLONG lowFrameFloor = 7500;
    // Preserve the live negotiated byte-rate lookup and exact cumulative
    // deadline above. Only reuse immutable divisions for the same geometry.
    const bool usePeriodCache = m_DeferRenderCatchup &&
        m_RenderPeriodBytesPerSec && m_RenderPeriodBytesPerSec == bytesPerSecond &&
        m_RenderPeriodPacketSize == m_PacketSize;
    delay = -(LONGLONG)(nextPacketTime - currentTime);

    // If the delay isn't negative, this means we lost some time (e.g. broken into kernel debugger). Update
    // our glitch adjust to account for that lost time, and attempt to schedule again
    if (delay >= 0)
    {
        // An overdue virtual render completion must not immediately consume
        // the next slot and notify ACX again before the client can refill.
        // Preserve the existing capture path and all on-time scheduling.
        if (m_DeferRenderCatchup)
        {
            const ULONGLONG packetPeriod = usePeriodCache ? m_RenderPeriodHns :
                (ULONGLONG)m_PacketSize * HNS_PER_SEC / bytesPerSecond;
            const ULONGLONG positivePeriod = packetPeriod ? packetPeriod : 1;
            if (lowFrameCandidate && m_LastRenderNotifyHns &&
                m_LastRenderNotifyHns >= m_StartTime && m_LastRenderNotifyHns <= currentTime)
            {
                const ULONGLONG earliest = m_LastRenderNotifyHns + lowFrameFloor;
                const ULONGLONG target = earliest > currentTime ? earliest : currentTime + 1;
                const ULONGLONG adjustment = target - nextPacketTime;
                m_GlitchAdjust += adjustment;
                delay = -(LONGLONG)(target - currentTime);
#if defined(SDPCM_SYNTHETIC_TRACE)
                const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1);
                PcmDiagTimer(m_Stream,56,current,current,adjustment,STATUS_SUCCESS);
#endif
            }
            else
            {
            // Rebase the next deadline to now + one negotiated packet period.
            // No packet number, payload, slot validity, or completion is invented.
            m_GlitchAdjust += (ULONGLONG)delay + positivePeriod;
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1);
            PcmDiagTimer(m_Stream,53,current,current,(ULONGLONG)delay,STATUS_SUCCESS);
#endif
            delay = -(LONGLONG)positivePeriod;
            }
        }
        else
        {
            m_GlitchAdjust += delay;
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1);
            PcmDiagTimer(m_Stream,52,current,current,(ULONGLONG)delay,STATUS_SUCCESS);
#endif
            StreamPassCallback();
            return;
        }
    }

    // R3: preserve R1 overdue recovery, but recover accumulated virtual
    // clock debt on future reservations when actual notification spacing
    // permits it. Do not accelerate below the experimental spacing floor.
    if (m_DeferRenderCatchup && nextPacketTime > currentTime &&
        m_LastRenderNotifyHns && m_LastRenderNotifyHns >= m_StartTime &&
        m_LastRenderNotifyHns <= currentTime)
    {
        const ULONGLONG numerator = (ULONGLONG)m_PacketSize * HNS_PER_SEC;
        const ULONGLONG denominator = 2ull * bytesPerSecond;
        const ULONGLONG halfPeriod = usePeriodCache ? m_RenderHalfPeriodHns :
            (numerator + denominator - 1) / denominator;
        // Apply the 650us research floor only for packet periods >= 1ms.
        // Preserve R2 half-period rule for shorter periods outside this study.
        const ULONGLONG period = usePeriodCache ? m_RenderPeriodHns :
            numerator / bytesPerSecond;
        const ULONGLONG r3FloorHns = (period >= 10000 && halfPeriod < 6500) ? 6500 : halfPeriod;
        const ULONGLONG floorHns = lowFrameCandidate && r3FloorHns < lowFrameFloor ? lowFrameFloor : r3FloorHns;
        const ULONGLONG earliest = m_LastRenderNotifyHns + floorHns;
        const ULONGLONG future = currentTime + 1;
        const ULONGLONG safeDeadline = earliest > future ? earliest : future;
        if (safeDeadline > nextPacketTime)
        {
            const ULONGLONG extension = safeDeadline - nextPacketTime;
            nextPacketTime = safeDeadline;
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1);
            PcmDiagTimer(m_Stream,54,current,current,extension,STATUS_SUCCESS);
#else
            UNREFERENCED_PARAMETER(extension);
#endif
        }
        else if (m_GlitchAdjust && nextPacketTime > safeDeadline)
        {
            // Repay at most 1/8T per packet, never more than existing debt
            // or the available time before the minimum safe deadline.
            ULONGLONG repayment = period / 8;
            const ULONGLONG slack = nextPacketTime - safeDeadline;
            if (repayment > slack) repayment = slack;
            if (repayment > m_GlitchAdjust) repayment = m_GlitchAdjust;
            if (repayment)
            {
                m_GlitchAdjust -= repayment;
                nextPacketTime -= repayment;
#if defined(SDPCM_SYNTHETIC_TRACE)
                const ULONG current=(ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket,-1,-1);
                PcmDiagTimer(m_Stream,55,current,current,repayment,STATUS_SUCCESS);
#endif
            }
        }
        delay = -(LONGLONG)(nextPacketTime - currentTime);
    }

    // R5.2: compensate observed wake excess for Ultra and legacy 49; leave the R4
    // clock/debt math and the first RUN reservation unchanged. Recompute
    // relative time at arm, and protect actual processing with the callback floor.
    m_R5FloorHns = 0;
    m_R5WakeDueHns = 0;
    if (m_DeadlineTimer)
    {
        m_DeadlineTargetHns = currentTime + (ULONGLONG)(-delay);
        m_DeadlineLocalWaitUsed = false;
    }
    if (lowFrameCandidate && (legacyLowFrameCandidate ? m_PacketSize != 192 : m_R52WakeLeadAllowed) &&
        m_LastRenderNotifyHns &&
        m_LastRenderNotifyHns >= m_StartTime && m_LastRenderNotifyHns <= currentTime)
    {
        const ULONGLONG target = currentTime + (ULONGLONG)(-delay);
        const ULONGLONG arm = KSCONVERT_PERFORMANCE_TIME(
            m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));
        const ULONGLONG lead = m_R5WakeLeadHns;
        const ULONGLONG remaining = target > arm ? target-arm : 1;
        const ULONGLONG wait = remaining > lead ? remaining-lead : 1;
        m_R5FloorHns = m_LastRenderNotifyHns + lowFrameFloor;
        m_R5WakeDueHns = arm + wait;
        delay = -(LONGLONG)wait;
    }

    // Start the timer for our next pass! Note the timer isn't periodic.
    inTimerQueue = ArmStreamTimer(delay,
        m_R5WakeDueHns ? m_R5WakeDueHns : m_DeadlineTargetHns);

    // We shouldn't be scheduling our next pass if the timer was previously still pending
    ASSERT(inTimerQueue == FALSE);
}

_Use_decl_annotations_
VOID
CStreamEngine::UpdatePosition()
{
    ULONGLONG currentTime;
    ULONG bytesPerSecond;

    if (m_CurrentState != AcxStreamStateRun)
    {
        return;
    }
    bytesPerSecond = GetBytesPerSecond();
    currentTime = KSCONVERT_PERFORMANCE_TIME(m_PerformanceCounterFrequency.QuadPart, KeQueryPerformanceCounter(NULL));

    // The scheduling adjustment is in HNS, not bytes. For the render
    // candidate apply it to elapsed time before conversion to byte position.
    // Keep the established capture path untouched.
    if (m_DeferRenderCatchup)
    {
        const ULONGLONG elapsed = currentTime >= m_StartTime ? currentTime - m_StartTime : 0;
        const ULONGLONG adjustment = m_GlitchAdjust;
        const ULONGLONG effective = elapsed >= adjustment ? elapsed - adjustment : 0;
        m_Position = m_StartPosition + effective * bytesPerSecond / HNS_PER_SEC;
    }
    else
    {
        m_Position = m_StartPosition - m_GlitchAdjust + (currentTime - m_StartTime) * bytesPerSecond / HNS_PER_SEC;
    }
}

_Use_decl_annotations_
ULONG
CStreamEngine::GetBytesPerSecond()
{
    ULONG bytesPerSecond;

    bytesPerSecond = AcxDataFormatGetAverageBytesPerSec(m_StreamFormat);

    return bytesPerSecond;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CStreamEngine::GetCurrentPacket(
    _Out_   PULONG          CurrentPacket
)
{
    ULONG currentPacket;
    PAGED_CODE();

    currentPacket = (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket, -1, -1);

    *CurrentPacket = currentPacket;

    return STATUS_SUCCESS;
}

_Use_decl_annotations_
PAGED_CODE_SEG
CRenderStreamEngine::CRenderStreamEngine(
    WDFDEVICE Device,
    ACXSTREAM Stream,
    ACXDATAFORMAT StreamFormat,
    BOOL Offload,
    CSimPeakMeter* CircuitPeakmeter
)
    : CStreamEngine(Stream, StreamFormat, Offload, CircuitPeakmeter), m_PcmSource{}
{
    PAGED_CODE();
    m_DeferRenderCatchup = true;
    m_PcmSource.device = Device;
#if defined(SDPCM_SYNTHETIC_TRACE)
    m_PcmSource.diagnosticStream = Stream;
#endif
    // Use the negotiated ACX format, not a nominal fixed sample rate.
    auto wf = (PWAVEFORMATEXTENSIBLE)AcxDataFormatGetWaveFormatExtensible(StreamFormat);
    if (!wf) return;
    const auto& f = wf->Format;
    auto& p = m_PcmSource.format;
    p.sampleRate = f.nSamplesPerSec;
    p.channels = f.nChannels;
    p.containerBits = f.wBitsPerSample;
    p.validBits = f.wBitsPerSample;
    p.blockAlign = f.nBlockAlign;
    p.avgBytesPerSec = f.nAvgBytesPerSec;
    // IEEE float's registered WAVE tag is 0x0003. ksmedia.h defines the
    // documented WAVE tag-to-subformat GUID mapping independently of the
    // optional mmreg.h FLOAT identifiers visible in this kernel build.
    constexpr USHORT IeeeFloatWaveTag = 0x0003;
    constexpr GUID IeeeFloatSubtype = { DEFINE_WAVEFORMATEX_GUID(IeeeFloatWaveTag) };
    if (f.wFormatTag == WAVE_FORMAT_EXTENSIBLE) {
        if (f.cbSize < 22) return;
        p.validBits = wf->Samples.wValidBitsPerSample;
        p.channelMask = wf->dwChannelMask;
        if (IsEqualGUID(wf->SubFormat, KSDATAFORMAT_SUBTYPE_PCM)) p.encoding = 1;
        else if (IsEqualGUID(wf->SubFormat, IeeeFloatSubtype)) p.encoding = 3;
        else return;
    } else if (f.wFormatTag == WAVE_FORMAT_PCM) p.encoding = 1;
    else if (f.wFormatTag == IeeeFloatWaveTag) p.encoding = 3;
    else return;
    m_PcmSource.formatValid =
        p.sampleRate && p.channels && p.containerBits && !(p.containerBits % 8) &&
        p.validBits && p.validBits <= p.containerBits &&
        (ULONG)p.channels * p.containerBits / 8 == p.blockAlign &&
        (ULONGLONG)p.sampleRate * p.blockAlign == p.avgBytesPerSec &&
        (p.encoding != 3 || (p.validBits == p.containerBits &&
                            (p.containerBits == 32 || p.containerBits == 64)));
}

_Use_decl_annotations_
PAGED_CODE_SEG
CRenderStreamEngine::~CRenderStreamEngine()
{
    PAGED_CODE();
    StopDeadlineWorker();
    DetachDelivery();
}

void CRenderStreamEngine::DetachDelivery()
{
    PcmStopSource(&m_PcmSource, sdpcm::ReasonSourceRelease, FALSE);
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::AllocateRtPackets(ULONG PacketCount, ULONG PacketSize, PACX_RTPACKET* Packets)
{
    PAGED_CODE();
    // Allocation/failure/reallocation starts with no reusable geometry.
    m_DeadlineEligible = false;
    m_RenderPeriodBytesPerSec = 0;
    m_RenderPeriodPacketSize = 0;
    m_RenderPeriodHns = 0;
    m_RenderHalfPeriodHns = 0;
    if (!PacketCount || !PacketSize) return STATUS_INVALID_PARAMETER;
    NTSTATUS status = CStreamEngine::AllocateRtPackets(PacketCount, PacketSize, Packets);
    if (NT_SUCCESS(status)) {
        PcmStopSource(&m_PcmSource, sdpcm::ReasonSourceRelease, TRUE);
        // Reconcile the actual allocated ACX MDLs and their offsets before
        // making any slot eligible for P1. An invalid bound disables supply,
        // not the original ACX render path.
        ULONG allocation = MAXULONG;
        for (ULONG i = 0; i < m_PacketsCount; ++i) {
            const auto& rt = (*Packets)[i];
            PMDL mdl = rt.RtPacketBuffer.u.MdlType.Mdl;
            ULONG offset = i == 0 ? m_FirstPacketOffset : 0;
            if (!mdl || MmGetMdlVirtualAddress(mdl) != m_Packets[i] ||
                rt.RtPacketOffset != offset || rt.RtPacketSize != m_PacketSize ||
                offset > MmGetMdlByteCount(mdl) ||
                m_PacketSize > MmGetMdlByteCount(mdl) - offset) {
                allocation = 0;
                break;
            }
            allocation = min(allocation, MmGetMdlByteCount(mdl));
        }
        // Cache only the added Ultra paths from the validated native format.
        // The original R5.2 path is selected directly in ScheduleNextPass.
        m_R52LowFrameCandidate = false;
        m_R52WakeLeadAllowed = false;
        const auto& f = m_PcmSource.format;
        const bool supportedRate = f.sampleRate == 44100 || f.sampleRate == 48000 ||
            f.sampleRate == 88200 || f.sampleRate == 96000 ||
            f.sampleRate == 176400 || f.sampleRate == 192000 ||
            f.sampleRate == 352800 || f.sampleRate == 384000;
        const bool supportedRepresentation = f.encoding == 1 ?
            ((f.containerBits == 16 && f.validBits == 16) ||
             (f.containerBits == 24 && f.validBits == 24) ||
             (f.containerBits == 32 && (f.validBits == 24 || f.validBits == 32))) :
            (f.encoding == 3 && f.containerBits == 32 && f.validBits == 32);
        if (allocation && m_PcmSource.formatValid && supportedRate &&
            supportedRepresentation && f.channels == 2 && f.blockAlign &&
            f.avgBytesPerSec && m_PacketSize % f.blockAlign == 0)
        {
            const ULONG frames = m_PacketSize / f.blockAlign;
            const ULONGLONG mapped = (52ull * f.sampleRate + 24000ull) / 48000ull;
            const ULONGLONG period = (ULONGLONG)m_PacketSize * HNS_PER_SEC / f.avgBytesPerSec;
            // Same unsigned arithmetic as ScheduleNextPass, calculated once
            // after validating the negotiated format and actual MDL bounds.
            const ULONGLONG numerator = (ULONGLONG)m_PacketSize * HNS_PER_SEC;
            const ULONGLONG denominator = 2ull * f.avgBytesPerSec;
            m_RenderPeriodHns = period;
            m_RenderHalfPeriodHns = (numerator + denominator - 1) / denominator;
            m_RenderPeriodPacketSize = m_PacketSize;
            m_RenderPeriodBytesPerSec = f.avgBytesPerSec;
            const bool legacy48k16 = f.sampleRate == 48000 && f.encoding == 1 &&
                f.containerBits == 16 && f.validBits == 16 && f.blockAlign == 4;
            m_R52LowFrameCandidate = !legacy48k16 && period >= 10000 && frames == mapped;
            m_R52WakeLeadAllowed = m_R52LowFrameCandidate;
            m_DeadlineEligible = period >= 10000 && frames == mapped;
        }
        PcmConfigureSource(&m_PcmSource, m_PacketsCount, m_PacketSize,
                           allocation, m_FirstPacketOffset);
    }
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
VOID CRenderStreamEngine::FreeRtPackets(PACX_RTPACKET Packets, ULONG PacketCount)
{
    PAGED_CODE();
    StopDeadlineWorker();
    m_DeadlineEligible = false;
    PcmStopSource(&m_PcmSource, sdpcm::ReasonSourceRelease, TRUE);
    PcmConfigureSource(&m_PcmSource, 0, 0, 0, 0);
    m_R52LowFrameCandidate = false;
    m_R52WakeLeadAllowed = false;
    m_RenderPeriodBytesPerSec = 0;
    m_RenderPeriodPacketSize = 0;
    m_RenderPeriodHns = 0;
    m_RenderHalfPeriodHns = 0;
    CStreamEngine::FreeRtPackets(Packets, PacketCount);
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::PrepareHardware()
{
    PAGED_CODE();
    // No normal product PCM recording/file initialization.
    return CStreamEngine::PrepareHardware();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::Run()
{
    PAGED_CODE();
    if (m_CurrentState != AcxStreamStatePause) return CStreamEngine::Run();
    // Register before the base timer can enter ProcessPacket.
    PcmStartSource(&m_PcmSource);
    NTSTATUS status = CStreamEngine::Run();
    if (!NT_SUCCESS(status))
        PcmStopSource(&m_PcmSource, sdpcm::ReasonSourcePauseOrStop, FALSE);
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::Pause()
{
    PAGED_CODE();
    NTSTATUS status = CStreamEngine::Pause(); // synchronously stops the existing timer
    if (NT_SUCCESS(status))
        PcmStopSource(&m_PcmSource, sdpcm::ReasonSourcePauseOrStop, FALSE);
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::ReleaseHardware()
{
    PAGED_CODE();
    NTSTATUS status = CStreamEngine::ReleaseHardware();
    PcmStopSource(&m_PcmSource, sdpcm::ReasonSourceRelease, TRUE);
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::AssignDrmContentId(ULONG DrmContentId, PACXDRMRIGHTS DrmRights)
{
    PAGED_CODE();
    UNREFERENCED_PARAMETER(DrmContentId);
    // Honor both copy and digital-output restrictions; malformed rights fail closed.
    bool valid = DrmRights && !DrmRights->Reserved &&
        (DrmRights->CopyProtect == 0 || DrmRights->CopyProtect == 1) &&
        (DrmRights->DigitalOutputDisable == 0 || DrmRights->DigitalOutputDisable == 1);
    PcmSetProtection(&m_PcmSource, !valid || DrmRights->CopyProtect || DrmRights->DigitalOutputDisable);
    return valid ? STATUS_SUCCESS : STATUS_INVALID_PARAMETER;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS CRenderStreamEngine::SetRenderPacket(ULONG Packet, ULONG Flags, ULONG EosPacketLength)
{
    PAGED_CODE();
    // The acquisition/ACX result belongs to the existing E02 renderer.
    // A consumer-side admission fault must not change that result.
    const ULONG currentPacket = (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket, -1, -1);
    const ULONG ahead = Packet - currentPacket;
    // The initial documented ACX pre-roll is independent of any consumer.
    // During RUN use the E02 current/next rule with unsigned wrap arithmetic.
    const bool initialPreroll = currentPacket == 0 && Packet == 0 &&
                                m_CurrentState != AcxStreamStateRun;
    NTSTATUS status = STATUS_SUCCESS;
    if ((ahead == 0 && !initialPreroll) || ahead >= 0x80000000u)
        status = STATUS_DATA_LATE_ERROR;
    else if (ahead > 1)
        status = STATUS_DATA_OVERRUN;
#if defined(SDPCM_SYNTHETIC_TRACE)
    const UCHAR* ring0=nullptr;
    const UCHAR* ring1=nullptr;
    if(m_PacketsCount==2 && m_Packets[0] && m_Packets[1]) {
        ring0=static_cast<const UCHAR*>(m_Packets[0])+m_FirstPacketOffset;
        ring1=static_cast<const UCHAR*>(m_Packets[1]);
    }
    (void)PcmSubmit(&m_PcmSource,currentPacket,Packet,Flags,EosPacketLength,status,ring0,ring1);
#else
    (void)PcmSubmit(&m_PcmSource, currentPacket, Packet, Flags, EosPacketLength, status);
#endif
    return status;
}

_Use_decl_annotations_
VOID CRenderStreamEngine::ProcessPacket()
{
    const ULONG currentPacket = (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket, -1, -1);
    // Same ring index, allocation and first-packet offset as the frozen E02.
    if (!m_PacketsCount || m_PacketsCount > MAX_PACKET_COUNT) return;
    const ULONG packetIndex = currentPacket % m_PacketsCount;
    PBYTE packetBuffer = (PBYTE)m_Packets[packetIndex];
    if (packetBuffer && packetIndex == 0)
        packetBuffer += m_FirstPacketOffset;
    PcmPublish(&m_PcmSource, currentPacket, packetBuffer);
}

_Use_decl_annotations_
PAGED_CODE_SEG
CCaptureStreamEngine::CCaptureStreamEngine(
    _In_    ACXSTREAM       Stream,
    _In_    ACXDATAFORMAT   StreamFormat
)
    : CStreamEngine(Stream, StreamFormat, FALSE, NULL),
    m_EnableWaveCapture(0)
{
    PAGED_CODE();

    m_CurrentPacketStart.QuadPart = 0;
    m_LastPacketStart.QuadPart = 0;

    RtlInitUnicodeString(&m_HostCaptureFileName, NULL);
    RtlInitUnicodeString(&m_LoopbackCaptureFileName, NULL);
}

_Use_decl_annotations_
PAGED_CODE_SEG
CCaptureStreamEngine::~CCaptureStreamEngine()
{
    PAGED_CODE();

    RtlFreeUnicodeString(&m_HostCaptureFileName);
    RtlFreeUnicodeString(&m_LoopbackCaptureFileName);
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CCaptureStreamEngine::PrepareHardware()
{
    NTSTATUS                status = STATUS_SUCCESS;
    PWAVEFORMATEXTENSIBLE   pwfext = NULL;

    PAGED_CODE();

    status = CStreamEngine::PrepareHardware();
    if (!NT_SUCCESS(status))
    {
        goto exit;
    }

    (void)ReadRegistrySettings();

    pwfext = (PWAVEFORMATEXTENSIBLE)AcxDataFormatGetWaveFormatExtensible(m_StreamFormat);
    if (pwfext == NULL)
    {
        // Cannot initialize reader or generator with a format that's not understood
        status = STATUS_NO_MATCH;
        ASSERT(FALSE);
        goto exit;
    }

    if (m_EnableWaveCapture)
    {
        status = m_WaveReader.Init(pwfext, &m_HostCaptureFileName);
        if (!NT_SUCCESS(status))
        {
            m_EnableWaveCapture = FALSE;
        }
    }

    if (!m_EnableWaveCapture)
    {
        status = m_ToneGenerator.Init(m_ToneFrequency, pwfext);
    }

exit:
    return status;
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CCaptureStreamEngine::ReleaseHardware()
{
    PAGED_CODE();

    if (m_EnableWaveCapture)
    {
        m_WaveReader.WaitAllWorkItems();
    }

    return CStreamEngine::ReleaseHardware();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CCaptureStreamEngine::GetCapturePacket(
    _Out_   ULONG* LastCapturePacket,
    _Out_   ULONGLONG* QPCPacketStart,
    _Out_   BOOLEAN* MoreData
)
{
    NTSTATUS status = STATUS_SUCCESS;
    ULONG currentPacket;
    LONGLONG qpcPacketStart;

    PAGED_CODE();

    currentPacket = (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket, -1, -1);
    qpcPacketStart = InterlockedCompareExchange64(&m_LastPacketStart.QuadPart, -1, -1);

    *LastCapturePacket = currentPacket - 1;
    *QPCPacketStart = (ULONGLONG)qpcPacketStart;
    *MoreData = FALSE;

    return status;
}

_Use_decl_annotations_
VOID
CCaptureStreamEngine::ProcessPacket()
{
    ULONG currentPacket;
    ULONG packetIndex;
    PBYTE packetBuffer;

    currentPacket = (ULONG)InterlockedCompareExchange((LONG*)&m_CurrentPacket, -1, -1);

    packetIndex = currentPacket % m_PacketsCount;
    packetBuffer = (PBYTE)m_Packets[packetIndex];

    // Packet 0 starts at an offset if the size isn't a multiple of page_size
    if (packetIndex == 0)
    {
        packetBuffer += m_FirstPacketOffset;
    }

    if (m_EnableWaveCapture)
    {
        m_WaveReader.ReadWaveData(packetBuffer, m_PacketSize);
    }
    else
    {
        m_ToneGenerator.GenerateSine(packetBuffer, m_PacketSize);
    }
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CCaptureStreamEngine::ReadRegistrySettings()
{
    NTSTATUS                    status;
    PDRIVER_OBJECT              DriverObject;
    HANDLE                      DriverKey;

    RTL_QUERY_REGISTRY_TABLE    paramTable[] = {
        // QueryRoutine     Flags                                           Name                        EntryContext                  DefaultType                                                     DefaultData                   DefaultLength
        { NULL,   RTL_QUERY_REGISTRY_DIRECT | RTL_QUERY_REGISTRY_TYPECHECK, L"EnableWaveCapture",       &m_EnableWaveCapture,         (REG_DWORD << RTL_QUERY_REGISTRY_TYPECHECK_SHIFT) | REG_DWORD,  &m_EnableWaveCapture,         sizeof(DWORD) },
        { NULL,   RTL_QUERY_REGISTRY_DIRECT | RTL_QUERY_REGISTRY_TYPECHECK, L"HostCaptureFileName",     &m_HostCaptureFileName,       (REG_SZ << RTL_QUERY_REGISTRY_TYPECHECK_SHIFT) | REG_SZ,        &m_HostCaptureFileName,       sizeof(UNICODE_STRING) },
        { NULL,   RTL_QUERY_REGISTRY_DIRECT | RTL_QUERY_REGISTRY_TYPECHECK, L"LoopbackCaptureFileName", &m_LoopbackCaptureFileName,   (REG_SZ << RTL_QUERY_REGISTRY_TYPECHECK_SHIFT) | REG_SZ,        &m_LoopbackCaptureFileName,   sizeof(UNICODE_STRING) },
        { NULL,   0,                                                        NULL,                       NULL,                         0,                                                              NULL,                         0 }
    };

    PAGED_CODE();

    DriverObject = WdfDriverWdmGetDriverObject(WdfGetDriver());
    DriverKey = NULL;
    status = IoOpenDriverRegistryKey(DriverObject, 
                                 DriverRegKeyParameters,
                                 KEY_READ,
                                 0,
                                 &DriverKey);

    if (!NT_SUCCESS(status))
    {
        ASSERT(FALSE);
        goto exit;
    }

    status = RtlQueryRegistryValues(RTL_REGISTRY_HANDLE,
                                  (PCWSTR) DriverKey,
                                  &paramTable[0],
                                  NULL,
                                  NULL);

    if (DriverKey)
    {
        ZwClose(DriverKey);
    }

exit:
    if (!NT_SUCCESS(status))
    {
        m_EnableWaveCapture = FALSE;
    }

    return status;
}
_Use_decl_annotations_
PAGED_CODE_SEG
CBufferedCaptureStreamEngine::CBufferedCaptureStreamEngine(
    _In_ ACXSTREAM          Stream,
    _In_ ACXDATAFORMAT      StreamFormat,
    _In_ CKeywordDetector* KeywordDetector

)
    : CCaptureStreamEngine(Stream, StreamFormat),
    m_KeywordDetector(KeywordDetector)
{
    PAGED_CODE();
}

_Use_decl_annotations_
PAGED_CODE_SEG
CBufferedCaptureStreamEngine::~CBufferedCaptureStreamEngine()
{
    PAGED_CODE();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CBufferedCaptureStreamEngine::Pause()
{
    PAGED_CODE();

    m_KeywordDetector->Stop();
    return CCaptureStreamEngine::Pause();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CBufferedCaptureStreamEngine::Run()
{
    PAGED_CODE();

    m_KeywordDetector->Run();
    return CCaptureStreamEngine::Run();
}

_Use_decl_annotations_
PAGED_CODE_SEG
NTSTATUS
CBufferedCaptureStreamEngine::GetCapturePacket(
    _Out_   ULONG* LastCapturePacket,
    _Out_   ULONGLONG* QPCPacketStart,
    _Out_   BOOLEAN* MoreData
)
{
    PAGED_CODE();

    // retrieve the packet from the fifo queue
    return m_KeywordDetector->GetReadPacket(m_PacketsCount, m_PacketSize, m_Packets, LastCapturePacket, QPCPacketStart, MoreData);
}

_Use_decl_annotations_
VOID
CBufferedCaptureStreamEngine::ProcessPacket()
{
    LARGE_INTEGER qpc;
    LARGE_INTEGER qpcFrequency;

    qpc = KeQueryPerformanceCounter(&qpcFrequency);

    // Add the next packet to the fifo queue
    m_KeywordDetector->DpcRoutine(qpc.QuadPart, qpcFrequency.QuadPart);
}

//Streamengine callbacks

VOID
EvtStreamDestroy(
    _In_ WDFOBJECT Object
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    ctx = GetStreamEngineContext((ACXSTREAM)Object);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;
    ctx->StreamEngine = NULL;
    delete streamEngine;
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamGetHwLatency(
    _In_ ACXSTREAM Stream,
    _Out_ ULONG* FifoSize,
    _Out_ ULONG* Delay
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->GetHWLatency(FifoSize, Delay);
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamAllocateRtPackets(
    _In_ ACXSTREAM        Stream,
    _In_ ULONG            PacketCount,
    _In_ ULONG            PacketSize,
    _Out_ PACX_RTPACKET* Packets
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->AllocateRtPackets(PacketCount, PacketSize, Packets);
}

PAGED_CODE_SEG
VOID
EvtStreamFreeRtPackets(
    _In_ ACXSTREAM     Stream,
    _In_ PACX_RTPACKET Packets,
    _In_ ULONG         PacketCount
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->FreeRtPackets(Packets, PacketCount);
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamPrepareHardware(
    _In_ ACXSTREAM Stream
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->PrepareHardware();
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamReleaseHardware(
    _In_ ACXSTREAM Stream
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->ReleaseHardware();
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamRun(
    _In_ ACXSTREAM Stream
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->Run();
}


PAGED_CODE_SEG
NTSTATUS
EvtStreamPause(
    _In_ ACXSTREAM Stream
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->Pause();
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamAssignDrmContentId(
    _In_ ACXSTREAM      Stream,
    _In_ ULONG          DrmContentId,
    _In_ PACXDRMRIGHTS  DrmRights
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine * streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = (CStreamEngine*)ctx->StreamEngine;

    return streamEngine->AssignDrmContentId(DrmContentId, DrmRights);
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamGetCurrentPacket(
    _In_ ACXSTREAM          Stream,
    _Out_ PULONG            CurrentPacket
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = static_cast<CStreamEngine*>(ctx->StreamEngine);

    return streamEngine->GetCurrentPacket(CurrentPacket);
}

PAGED_CODE_SEG
NTSTATUS
EvtStreamGetPresentationPosition(
    _In_ ACXSTREAM          Stream,
    _Out_ PULONGLONG        PositionInBlocks,
    _Out_ PULONGLONG        QPCPosition
)
{
    PSTREAMENGINE_CONTEXT ctx;
    CStreamEngine* streamEngine = NULL;

    PAGED_CODE();

    ctx = GetStreamEngineContext(Stream);

    streamEngine = static_cast<CStreamEngine*>(ctx->StreamEngine);

    return streamEngine->GetPresentationPosition(PositionInBlocks, QPCPosition);
}

