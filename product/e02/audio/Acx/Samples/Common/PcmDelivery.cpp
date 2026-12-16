// DSDPCM Sound Device: bounded inverted-call PCM delivery.
// The normal path never waits for a consumer or allocates PCM storage.
#include "private.h"
#include "public.h"
#include "PcmDelivery.h"

#if defined(SDPCM_SYNTHETIC_TRACE)
void SdPcmTraceCompletion(ULONGLONG session, ULONGLONG sequence, ULONGLONG before);
#endif

using namespace sdpcm;
namespace sdpcm_impl {
// Candidate STEP05-07 cap: 384kHz stereo 32-bit at the fixed HQ 100ms target.
// Actual packet admission/MDL/length checks remain mandatory. ABI v1 unchanged.
constexpr ULONG PayloadCap = 307200;
constexpr ULONG CreditCap = 8;
constexpr ULONG OutputBytes = sizeof(Record) + PayloadCap;
static_assert(sizeof(Record) == 96 && OutputBytes == 307296, "v1 capacity candidate");
static_assert(sdpcm::uint64_t(OutputBytes) * CreditCap == 2458368ull, "bounded retained output");
constexpr ULONG AcxEos = 0x200;
constexpr ULONG PoolTag = 'cPdS';

struct DeviceEntry {
    LIST_ENTRY link;
    WDFDEVICE device;
    ULONG running;
    BOOLEAN online;
};
struct RequestContext { PVOID mapped; };
WDF_DECLARE_CONTEXT_TYPE_WITH_NAME(RequestContext, GetPcmRequest);
struct ControlContext {
    WDFDEVICE device;
    WDFQUEUE pending;
    WDFWORKITEM drain;
    WDFFILEOBJECT file;
    ULONG ownerPid;
    Caps caps;
    Status status;
    PcmSource* source;       // identity only, never dereferenced by control callbacks
    PcmSource* copyingSource;
    ULONG registrations;
    ULONG inFlight;
    ULONG terminalState;
    ULONG stopWaiters; // pins the terminal event to its epoch until STOP completes
    BOOLEAN retiring;
    BOOLEAN unknownGap;
    BOOLEAN drainPending; // latched before enqueue; cleared only after synchronous purge/start
    KEVENT terminalEvent;
    KEVENT copyIdle;
};
WDF_DECLARE_CONTEXT_TYPE_WITH_NAME(ControlContext, GetPcmControl);

KSPIN_LOCK gLock;
KMUTEX gLifecycle;
LIST_ENTRY gDevices;
ULONG gDeviceCount;
sdpcm::uint64_t gSessionId;
ControlContext* gControl;

class Lock {
    KIRQL old_;
public:
    Lock() { KeAcquireSpinLock(&gLock, &old_); }
    ~Lock() { KeReleaseSpinLock(&gLock, old_); }
    Lock(const Lock&) = delete;
    Lock& operator=(const Lock&) = delete;
};
class Lifecycle {
public:
    Lifecycle() { KeWaitForSingleObject(&gLifecycle, Executive, KernelMode, FALSE, nullptr); }
    ~Lifecycle() { KeReleaseMutex(&gLifecycle, FALSE); }
};
DeviceEntry* FindDevice(WDFDEVICE device) {
    for (auto p = gDevices.Flink; p != &gDevices; p = p->Flink) {
        auto entry = CONTAINING_RECORD(p, DeviceEntry, link);
        if (entry->device == device) return entry;
    }
    return nullptr;
}
DeviceEntry* SoleDevice() {
    return gDeviceCount == 1 ? CONTAINING_RECORD(gDevices.Flink, DeviceEntry, link) : nullptr;
}
// Separate diagnostic provider, no PCM payload and no kernel pointers.
// Disabled in production builds. All data snapshots occur under gLock.
// A failed diagnostic write has no influence on admission or delivery.
#if defined(SDPCM_SYNTHETIC_TRACE)
static const GUID SourceDiagProvider = {0x418598c2,0x65d4,0x4bc2,{0xab,0x07,0x74,0x45,0x9f,0x12,0x87,0x69}};
static REGHANDLE gSourceDiag = 0;
static ULONGLONG gSourceDiagId = 0, gSourceDiagSeq = 0;
static const EVENT_DESCRIPTOR SourceDiagEvent = {1,0,0,4,0,0,0};
enum : ULONG { DiagCreate=1, DiagConfigure=2, DiagRun=3, DiagStop=4,
    DiagProtect=5, DiagPacket=6, DiagArm=7, DiagRejectStart=8,
    DiagRejectAttach=9, DiagBind=10, DiagDestroy=11, DiagAccepted=12,
    DiagInitialUnsubmitted=13 };
static void SourceDiag(PcmSource* s, ULONG kind, ULONG packet, ULONG bytes,
                       ULONG flags, ULONG detail, NTSTATUS result, ControlContext* control=nullptr)
{
    if (!gSourceDiag || !EtwEventEnabled(gSourceDiag, &SourceDiagEvent)) return;
    auto c = control ? control : gControl;
    auto e = s ? FindDevice(s->device) : SoleDevice();
    const ULONGLONG tick = KeQueryPerformanceCounter(nullptr).QuadPart;
    const ULONGLONG seq = ++gSourceDiagSeq;
    const ULONGLONG id = s ? s->diagId : 0;
    const ULONGLONG run = s ? s->diagRun : 0;
    const ULONGLONG session = c ? c->caps.session_id : 0;
    ULONG mode[4]{};
    if (s) RtlCopyMemory(mode, &s->diagMode, sizeof(mode));
    const ULONG words[] = {
        1, kind, (ULONG)seq, (ULONG)(seq>>32), (ULONG)tick, (ULONG)(tick>>32),
        (ULONG)id, (ULONG)(id>>32), (ULONG)run, (ULONG)(run>>32),
        (ULONG)session, (ULONG)(session>>32),
        e ? e->running : MAXULONG, e ? (ULONG)e->online : 0, gDeviceCount,
        c ? (ULONG)c->status.state : MAXULONG, c && s && c->source == s ? 1u : 0u,
        s ? (ULONG)s->running : 0, s ? (ULONG)s->protectedContent : 0,
        s ? (ULONG)s->formatValid : 0, s ? (ULONG)s->submissionFault : 0,
        s ? s->format.sampleRate : 0, s ? (ULONG)s->format.channels : 0,
        s ? (ULONG)s->format.containerBits : 0, s ? (ULONG)s->format.validBits : 0,
        s ? s->format.encoding : 0, s ? (ULONG)s->format.blockAlign : 0,
        s ? s->format.channelMask : 0, s ? s->packetCount : 0,
        s ? s->packetBytes : 0, packet, bytes, flags, detail, (ULONG)result,
        s ? s->diagPinType : MAXULONG, s ? s->diagCodecPinType : MAXULONG,
        s ? (ULONG)s->diagOffload : 0, mode[0],mode[1],mode[2],mode[3],
        s ? (ULONG)s->diagPackets : 0, s ? (ULONG)(s->diagPackets>>32) : 0
    };
    EVENT_DATA_DESCRIPTOR data{};
    data.Ptr=(ULONGLONG)(ULONG_PTR)words;data.Size=sizeof(words);
    (void)EtwWrite(gSourceDiag, &SourceDiagEvent, nullptr, 1, &data);
}
#define SOURCE_DIAG(...) SourceDiag(__VA_ARGS__)
#else
#define SOURCE_DIAG(...) ((void)0)
#endif


bool Active(const ControlContext* c) {
    return c && c->file && (c->status.state == StateArmed || c->status.state == StateRunning);
}
bool Accepts(const ControlContext* c) {
    return c->file && !c->retiring && c->status.state <= StateRunning;
}
ULONG Queued(ControlContext* c) {
    ULONG count = 0;
    WdfIoQueueGetState(c->pending, &count, nullptr);
    return count;
}
void FinishIfDrained(ControlContext* c) {
    if (c->status.state != StateDraining || c->drainPending || c->inFlight || c->registrations || Queued(c))
        return;
    auto& s = c->status;
    if (s.accepted_frames != s.published_frames || s.accepted_records != s.published_records) {
        s.first_missing_frame = s.published_frames;
        s.missing_frames = s.accepted_frames - s.published_frames;
        if (c->terminalState != StateFault) {
            c->terminalState = StateFault;
            s.reason = ReasonInternal;
        }
    } else if (c->unknownGap) {
        s.first_missing_frame = Unknown;
        s.missing_frames = Unknown;
    } else {
        s.first_missing_frame = Unknown;
        s.missing_frames = 0;
    }
    s.pending_requests = 0;
    s.in_flight_requests = 0;
    s.state = c->terminalState;
    KeSetEvent(&c->terminalEvent, IO_NO_INCREMENT, FALSE);
}
void Terminate(ControlContext* c, State state, Reason reason,
               sdpcm::uint64_t packet = Unknown, bool unknownGap = false) {
    if (!c || !c->file || c->status.state >= StateDraining) return;
    c->status.state = StateDraining;
    c->status.reason = reason;
    c->status.terminal_qpc = KeQueryPerformanceCounter(nullptr).QuadPart;
    c->status.fault_acx_packet = state == StateFault ? packet : Unknown;
    c->terminalState = state;
    c->unknownGap = unknownGap ? TRUE : FALSE;
    c->source = nullptr;
    // A zero queue count does not prove framework cancellation is complete.
    // Reserve the drain before enqueue, including an empty manual queue.
    c->drainPending = TRUE;
    WdfWorkItemEnqueue(c->drain);
}
void CompleteOwned(ControlContext* c, WDFREQUEST request, NTSTATUS status,
                   ULONG_PTR bytes, bool published, ULONG frames
#if defined(SDPCM_SYNTHETIC_TRACE)
                   , ULONGLONG* before = nullptr
#endif
                   ) {
    // Never complete an IRP under gLock. In-flight ownership persists until completion returns.
#if defined(SDPCM_SYNTHETIC_TRACE)
    if (before) *before = KeQueryPerformanceCounter(nullptr).QuadPart;
#endif
    WdfRequestCompleteWithInformation(request, status, bytes);
    Lock guard;
    if (published) {
        ++c->status.published_records;
        c->status.published_frames += frames;
        c->copyingSource = nullptr;
        KeSetEvent(&c->copyIdle, IO_NO_INCREMENT, FALSE);
    }
    --c->inFlight;
    FinishIfDrained(c);
}
EVT_WDF_WORKITEM DrainWork;
void DrainWork(WDFWORKITEM work) {
    auto c = GetPcmControl((WDFDEVICE)WdfWorkItemGetParentObject(work));
    {
        Lock guard;
        if (c->status.state != StateDraining || !c->drainPending) return;
    }
    // Framework owns queued cancellation, including cancellation races. A
    // dequeued request is ours and completes outside the lock in CompleteOwned.
    // The passive worker does not hold gLock or run on the default IOCTL queue.
    WdfIoQueuePurgeSynchronously(c->pending);
    WdfIoQueueStart(c->pending);
    {
        Lock guard;
        // No old-epoch queue operation follows this point. Registrations and
        // driver-owned completion returns are independently counted.
        c->drainPending = FALSE;
        FinishIfDrained(c);
    }
}

bool IsOwner(ControlContext* c, WDFREQUEST request, const Input& input, bool caps) {
    return c->file && c->file == WdfRequestGetFileObject(request) &&
           WdfRequestGetRequestorMode(request) == UserMode &&
           c->ownerPid == WdfRequestGetRequestorProcessId(request) &&
           input.session_id == (caps ? 0 : c->caps.session_id);
}
EVT_WDF_DEVICE_FILE_CREATE FileCreate;
void FileCreate(WDFDEVICE device, WDFREQUEST request, WDFFILEOBJECT file) {
    auto c = GetPcmControl(device);
    NTSTATUS result = STATUS_ACCESS_DENIED;
    // WdfFileObjectGetFileName requires PASSIVE_LEVEL, before acquiring gLock.
    auto name = WdfFileObjectGetFileName(file);
    {
        Lock guard;
        if (WdfRequestGetRequestorMode(request) == UserMode && name && !name->Length &&
            !c->retiring && c == gControl && SoleDevice() && !c->file &&
            !c->drainPending && !c->registrations && !c->inFlight && !c->stopWaiters &&
            gSessionId != Unknown) {
            c->file = file;
            c->ownerPid = WdfRequestGetRequestorProcessId(request);
            c->caps.session_id = ++gSessionId;
            c->status = {};
            c->status.version = Version;
            c->status.struct_bytes = sizeof(Status);
            c->status.session_id = c->caps.session_id;
            c->status.state = StateOpen;
            c->status.first_missing_frame = Unknown;
            c->status.fault_acx_packet = Unknown;
            c->source = nullptr;
            c->copyingSource = nullptr;
            c->unknownGap = FALSE;
            KeClearEvent(&c->terminalEvent);
            result = STATUS_SUCCESS;
        }
    }
    WdfRequestComplete(request, result);
}
EVT_WDF_FILE_CLEANUP FileCleanup;
void FileCleanup(WDFFILEOBJECT file) {
    auto c = GetPcmControl(WdfFileObjectGetDevice(file));
    bool owner = false;
    {
        Lock guard;
        owner = c->file == file;
        if (owner) Terminate(c, StateStopped, ReasonClientStop);
    }
    if (!owner) return;
    // PASSIVE, no gLock/default queue serialization; pending/active ownership drains independently.
    KeWaitForSingleObject(&c->terminalEvent, Executive, KernelMode, FALSE, nullptr);
    {
        Lock guard;
        if (c->file == file) {
            c->file = nullptr;
            c->ownerPid = 0;
        }
    }
}

void PostReceive(ControlContext* c, WDFREQUEST request, const Input& input, size_t outBytes) {
    NTSTATUS result = STATUS_INVALID_DEVICE_STATE;
    bool reserved = false;
    {
        Lock guard;
        if (!IsOwner(c, request, input, false)) result = STATUS_ACCESS_DENIED;
        // A valid same-epoch re-post can race source STOP before registration.
        // Match the existing cancellation path after registration: reject
        // with zero bytes, never admit a request after the terminal latch.
        else if (outBytes == OutputBytes && c->status.state >= StateDraining)
            result = STATUS_CANCELLED;
        else if (Accepts(c)) {
            if (outBytes != OutputBytes) result = STATUS_INVALID_BUFFER_SIZE;
            else if (Queued(c) + c->inFlight + c->registrations >= CreditCap)
                result = STATUS_QUOTA_EXCEEDED;
            else {
                ++c->registrations;
                reserved = true;
            }
        }
    }
    if (!reserved) {
        WdfRequestComplete(request, result);
        return;
    }
    PMDL mdl = nullptr;
    PVOID mapped = nullptr;
    result = WdfRequestRetrieveOutputWdmMdl(request, &mdl);
    if (NT_SUCCESS(result)) {
        if (!mdl || mdl->Next || MmGetMdlByteCount(mdl) != OutputBytes)
            result = STATUS_INVALID_BUFFER_SIZE;
        else {
            mapped = MmGetSystemAddressForMdlSafe(mdl, NormalPagePriority | MdlMappingNoExecute);
            if (!mapped) result = STATUS_INSUFFICIENT_RESOURCES;
        }
    }
    bool forwarded = false;
    {
        Lock guard;
        if (!Accepts(c) || !IsOwner(c, request, input, false)) result = STATUS_CANCELLED;
        else if (NT_SUCCESS(result)) {
            GetPcmRequest(request)->mapped = mapped;
            result = WdfRequestForwardToIoQueue(request, c->pending);
            forwarded = NT_SUCCESS(result);
            if (!forwarded && result != STATUS_CANCELLED)
                Terminate(c, StateFault, ReasonBufferOrMapping);
        } else {
            Terminate(c, StateFault, ReasonBufferOrMapping);
        }
        --c->registrations;
        if (!forwarded) ++c->inFlight;
        FinishIfDrained(c);
    }
    if (!forwarded) CompleteOwned(c, request, result, 0, false, 0);
}
EVT_WDF_IO_QUEUE_IO_DEVICE_CONTROL Ioctl;
void Ioctl(WDFQUEUE queue, WDFREQUEST request, size_t outBytes, size_t inBytes, ULONG code) {
    auto c = GetPcmControl(WdfIoQueueGetDevice(queue));
    Input input{};
    PVOID buffer = nullptr;
    NTSTATUS result = STATUS_INVALID_PARAMETER;
    if (inBytes == sizeof(Input) &&
        NT_SUCCESS(WdfRequestRetrieveInputBuffer(request, sizeof(Input), &buffer, nullptr))) {
        RtlCopyMemory(&input, buffer, sizeof(input));
        if (input.version == Version && input.struct_bytes == sizeof(Input))
            result = STATUS_SUCCESS;
    }
    if (!NT_SUCCESS(result)) {
        WdfRequestComplete(request, result);
        return;
    }
    if (code == Receive) {
        PostReceive(c, request, input, outBytes);
        return;
    }
    ULONG_PTR bytes = 0;
    bool wait = false;
    Caps caps{};
    Status snapshot{};
    {
        Lock guard;
        if (!IsOwner(c, request, input, code == GetCaps)) result = STATUS_ACCESS_DENIED;
        else switch (code) {
        case GetCaps:
            if (outBytes < sizeof(Caps)) result = STATUS_BUFFER_TOO_SMALL;
            else { caps = c->caps; bytes = sizeof(Caps); }
            break;
        case GetStatus:
            if (outBytes < sizeof(Status)) result = STATUS_BUFFER_TOO_SMALL;
            else {
                snapshot = c->status;
                snapshot.pending_requests = Queued(c);
                snapshot.in_flight_requests = c->inFlight;
                bytes = sizeof(Status);
            }
            break;
        case Arm: {
            auto entry = SoleDevice();
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG preMask=(c->retiring?1u:0u)|(c!=gControl?2u:0u)|(!entry?4u:0u)|
                (entry&&!entry->online?8u:0u)|(entry&&entry->running>1?16u:0u)|
                (c->status.state!=StateOpen?32u:0u);
#endif
            if (c->retiring || c != gControl || !entry || !entry->online ||
                entry->running > 1 || c->status.state != StateOpen ||
                Queued(c) < c->caps.min_arm_credits)
                result = STATUS_INVALID_DEVICE_STATE;
            else c->status.state = StateArmed;
#if defined(SDPCM_SYNTHETIC_TRACE)
            const ULONG mask=preMask?preMask:(result==STATUS_INVALID_DEVICE_STATE?64u:0u);
            SOURCE_DIAG(nullptr,DiagArm,MAXULONG,0,0,mask,result,c);
#endif
            break;
        }
        case Stop:
            if (c->stopWaiters == MAXULONG) { result = STATUS_QUOTA_EXCEEDED; break; }
            ++c->stopWaiters;
            Terminate(c, StateStopped, ReasonClientStop);
            wait = true;
            break;
        default:
            result = STATUS_INVALID_DEVICE_REQUEST;
            break;
        }
    }
    if (wait && NT_SUCCESS(result)) {
        KeWaitForSingleObject(&c->terminalEvent, Executive, KernelMode, FALSE, nullptr);
    }
    if (bytes && NT_SUCCESS(result)) {
        result = WdfRequestRetrieveOutputBuffer(request, bytes, &buffer, nullptr);
        if (NT_SUCCESS(result))
            RtlCopyMemory(buffer, code == GetCaps ? static_cast<PVOID>(&caps) : static_cast<PVOID>(&snapshot), bytes);
        else bytes = 0;
    }
    // Hold the epoch through the STOP completion itself; cleanup may run in
    // parallel, but FileCreate cannot reset terminalEvent while a waiter exists.
    if (wait) WdfObjectReference(c->device);
    WdfRequestCompleteWithInformation(request, result, NT_SUCCESS(result) ? bytes : 0);
    if (wait) {
        { Lock guard; --c->stopWaiters; }
        WdfObjectDereference(c->device);
    }
}

NTSTATUS CreateControl(WDFDRIVER driver, ControlContext** output) {
    DECLARE_CONST_UNICODE_STRING(sddl, L"D:P(A;;GA;;;SY)(A;;GA;;;BA)");
    DECLARE_CONST_UNICODE_STRING(name, L"\\Device\\DSDPCM-SoundDevice-PCM-v1");
    DECLARE_CONST_UNICODE_STRING(link, L"\\DosDevices\\Global\\DSDPCM-SoundDevice-PCM-v1");
    auto init = WdfControlDeviceInitAllocate(driver, &sddl);
    if (!init) return STATUS_INSUFFICIENT_RESOURCES;
    NTSTATUS s = WdfDeviceInitAssignName(init, &name);
    if (!NT_SUCCESS(s)) { WdfDeviceInitFree(init); return s; }
    WdfDeviceInitSetDeviceType(init, 0x8000);
    WdfDeviceInitSetCharacteristics(init, FILE_DEVICE_SECURE_OPEN, TRUE);
    WdfDeviceInitSetExclusive(init, TRUE);
    WDF_FILEOBJECT_CONFIG fileConfig;
    WDF_FILEOBJECT_CONFIG_INIT(&fileConfig, FileCreate, WDF_NO_EVENT_CALLBACK, FileCleanup);
    WDF_OBJECT_ATTRIBUTES attr;
    WDF_OBJECT_ATTRIBUTES_INIT(&attr);
    attr.ExecutionLevel = WdfExecutionLevelPassive;
    attr.SynchronizationScope = WdfSynchronizationScopeNone;
    WdfDeviceInitSetFileObjectConfig(init, &fileConfig, &attr);
    WDF_OBJECT_ATTRIBUTES_INIT_CONTEXT_TYPE(&attr, RequestContext);
    WdfDeviceInitSetRequestAttributes(init, &attr);
    WDF_OBJECT_ATTRIBUTES_INIT_CONTEXT_TYPE(&attr, ControlContext);
    attr.SynchronizationScope = WdfSynchronizationScopeNone;
    WDFDEVICE device = nullptr;
    s = WdfDeviceCreate(&init, &attr, &device);
    if (!NT_SUCCESS(s)) { if (init) WdfDeviceInitFree(init); return s; }
    auto c = GetPcmControl(device);
    c->device = device;
    c->caps = {};
    c->caps.version = Version;
    c->caps.struct_bytes = sizeof(Caps);
    LARGE_INTEGER freq;
    KeQueryPerformanceCounter(&freq);
    c->caps.qpc_frequency = freq.QuadPart;
    c->caps.max_payload_bytes = PayloadCap;
    c->caps.max_pending_requests = CreditCap;
    c->caps.max_retained_output_bytes = sdpcm::uint64_t(OutputBytes) * CreditCap;
    c->caps.min_arm_credits = 2;
    KeInitializeEvent(&c->terminalEvent, NotificationEvent, TRUE);
    KeInitializeEvent(&c->copyIdle, NotificationEvent, TRUE);

    WDF_IO_QUEUE_CONFIG q;
    WDF_IO_QUEUE_CONFIG_INIT(&q, WdfIoQueueDispatchManual);
    q.PowerManaged = WdfFalse;
    WDF_OBJECT_ATTRIBUTES_INIT(&attr);
    attr.ExecutionLevel = WdfExecutionLevelDispatch;
    attr.SynchronizationScope = WdfSynchronizationScopeNone;
    s = WdfIoQueueCreate(device, &q, &attr, &c->pending);
    if (!NT_SUCCESS(s)) { WdfObjectDelete(device); return s; }
    WDF_WORKITEM_CONFIG work;
    WDF_WORKITEM_CONFIG_INIT(&work, DrainWork);
    work.AutomaticSerialization = FALSE;
    WDF_OBJECT_ATTRIBUTES_INIT(&attr);
    attr.ParentObject = device;
    s = WdfWorkItemCreate(&work, &attr, &c->drain);
    if (!NT_SUCCESS(s)) { WdfObjectDelete(device); return s; }
    WDF_IO_QUEUE_CONFIG_INIT_DEFAULT_QUEUE(&q, WdfIoQueueDispatchParallel);
    q.PowerManaged = WdfFalse;
    q.EvtIoDeviceControl = Ioctl;
    WDF_OBJECT_ATTRIBUTES_INIT(&attr);
    attr.ExecutionLevel = WdfExecutionLevelPassive;
    attr.SynchronizationScope = WdfSynchronizationScopeNone;
    s = WdfIoQueueCreate(device, &q, &attr, WDF_NO_HANDLE);
    if (!NT_SUCCESS(s)) { WdfObjectDelete(device); return s; }
    s = WdfDeviceCreateSymbolicLink(device, &link);
    if (!NT_SUCCESS(s)) { WdfObjectDelete(device); return s; }
    *output = c;
    return STATUS_SUCCESS;
}

bool SourceValid(const PcmSource* s) {
    return s->formatValid && s->packetCount == 2 && s->packetBytes &&
           s->packetBytes <= PayloadCap && s->firstOffset <= s->allocationBytes &&
           s->packetBytes <= s->allocationBytes - s->firstOffset &&
           s->format.blockAlign && s->packetBytes % s->format.blockAlign == 0;
}

void SourceFault(PcmSource* s, Reason reason, ULONG packet, bool unknownGap = true) {
    s->submissionFault = TRUE;
    auto c = gControl;
    if (Active(c) && c->source == s) Terminate(c, StateFault, reason, packet, unknownGap);
}
} // namespace sdpcm_impl
using namespace sdpcm_impl;

#if defined(SDPCM_SYNTHETIC_TRACE)
void PcmSourceDiagRegister(){
    if(!NT_SUCCESS(EtwRegister(&SourceDiagProvider,nullptr,nullptr,&gSourceDiag))) gSourceDiag=0;
}
void PcmSourceDiagUnregister(){if(gSourceDiag){EtwUnregister(gSourceDiag);gSourceDiag=0;}}
void PcmSourceDiagDescribe(PcmSource* s,const GUID* mode,ULONG pin,ULONG codec,BOOLEAN offload){
    Lock guard; s->diagId=++gSourceDiagId; if(mode)s->diagMode=*mode;
    s->diagPinType=pin;s->diagCodecPinType=codec;s->diagOffload=offload;
    SOURCE_DIAG(s,DiagCreate,MAXULONG,0,0,0,STATUS_SUCCESS);
}
void PcmSourceDiagDestroy(PcmSource* s){Lock guard;SOURCE_DIAG(s,DiagDestroy,MAXULONG,0,0,0,STATUS_SUCCESS);}

void SdPcmTraceP1(const sdpcm::Record&, const void*);
void SdPcmTraceBoundary(const ULONG*, ULONG);
namespace {
// Synthetic diagnostic only. All calls within the existing gLock.
// Preserve first 24 events; retain the latest 32 subsequent rows in fixed
// nonpaged storage. Flush that window on the first failure. No extra ETW
// writes during ordinary steady-state supply. No kernel addresses/PCM bytes.
constexpr ULONG BoundaryHistoryCap = 32;
static ULONG boundaryHistory[BoundaryHistoryCap][26] = {};
static ULONG boundaryNext = 0, boundaryCount = 0;
void TraceBoundary(PcmSource* s, ULONG branch, ULONG packet, ULONG current,
                   ULONG flags, ULONG eosBytes, NTSTATUS result)
{
    static ULONGLONG session = 0;
    static ULONG seq = 0;
    auto c = gControl;
    if (!Active(c) || (c->source && c->source != s)) return;
    if (session != c->caps.session_id) {
        session = c->caps.session_id; seq = 0; boundaryNext = 0; boundaryCount = 0;
    }
    const ULONG idx = (s->packetCount && s->packetCount <= 2 && branch != 20 && branch != 21)
        ? (branch == 3 ? current : packet) % s->packetCount : MAXULONG;
    const PcmSubmission empty{};
    const auto& slot = idx != MAXULONG ? s->slots[idx] : empty;
    const ULONGLONG qpc = KeQueryPerformanceCounter(nullptr).QuadPart;
    const ULONG words[] = {
        1, ++seq, branch, (ULONG)qpc, (ULONG)(qpc >> 32),
        (ULONG)session, (ULONG)(session >> 32), packet, current, s->nextPacket,
        s->running, s->packetCount, idx, slot.valid, slot.packet, flags,
        eosBytes, s->packetBytes, s->format.blockAlign, s->eosSubmitted,
        s->submissionFault, (ULONG)c->status.accepted_records, (ULONG)result,
        slot.bytes, slot.flags, c->source == s
    };
    if (!NT_SUCCESS(result)) {
        const ULONG first = (boundaryNext + BoundaryHistoryCap - boundaryCount) % BoundaryHistoryCap;
        for (ULONG i=0; i<boundaryCount; ++i)
            SdPcmTraceBoundary(boundaryHistory[(first+i)%BoundaryHistoryCap], RTL_NUMBER_OF(words));
        boundaryCount=0;
        SdPcmTraceBoundary(words, RTL_NUMBER_OF(words));
    } else if (seq <= 24 || branch == 32 || branch == 53 || branch == 54 || branch == 55 || branch == 56 || branch == 57 || branch == 58 || (branch >= 59 && branch <= 88)) {
        SdPcmTraceBoundary(words, RTL_NUMBER_OF(words));
    } else {
        RtlCopyMemory(boundaryHistory[boundaryNext], words, sizeof(words));
        boundaryNext=(boundaryNext+1)%BoundaryHistoryCap;
        if (boundaryCount<BoundaryHistoryCap) ++boundaryCount;
    }
}
// Only compare known synthetic tokens, no raw ring contents exported.
// A match is an observation, never an admission decision.
void ObserveSyntheticSlots(PcmSource* s, ULONG current, ULONG flags,
                           const UCHAR* ring0, const UCHAR* ring1)
{
    auto c=gControl;
    if (!Active(c) || c->source!=s || s->protectedContent || !s->running ||
        !SourceValid(s) || current!=s->nextPacket || flags!=0 ||
        s->packetCount!=2 || s->format.sampleRate!=48000 ||
        s->format.channels!=2 || s->format.blockAlign!=4 ||
        s->format.containerBits!=16 || s->format.validBits!=16 || s->format.encoding!=1 ||
        !ring0 || !ring1) return;
    const ULONG frames=s->packetBytes/4;
    if (s->packetBytes!=frames*4 || (frames!=72 && frames!=68 && frames!=64 && frames!=60 &&
        frames!=56 && frames!=52 && frames!=49 && frames!=48 && frames!=144 && frames!=384 && frames!=768 && frames!=1536 && frames!=3072 && frames!=4800 && frames!=480 && frames!=1200 && frames!=2400 && frames!=3600)) return;
    const UCHAR* const ring[2]={ring0,ring1};
    // Compare each expected generation to its native physical slot.
    // Diagnostic rows 40/41: packet=candidate, flags=matched frames,
    // eos_bytes=sampled frames, slot fields=actual registration state.
    constexpr ULONG seed=0xa5a5a5a5u ^ 0x01020305u;
    for (ULONG i=0;i<2;++i) {
        ULONG gen=current+i, matches=0;
        const UCHAR* bytes=ring[gen%2];
        for (ULONG j=0;j<frames;++j) {
            ULONG actual=0;
            RtlCopyMemory(&actual,bytes+j*4,sizeof(actual));
            const ULONG expected=((gen*frames+j+1u)*0x9e3779b1u)^seed;
            if (actual==expected) ++matches;
        }
        TraceBoundary(s,40+i,gen,current,matches,frames,STATUS_SUCCESS);
    }
}
}
void PcmDiagTimer(PVOID stream, ULONG branch, ULONG packet, ULONG current,
                  ULONGLONG detail, NTSTATUS result)
{
    Lock guard;
    auto c=gControl;
    if (!Active(c) || !c->source || c->source->diagnosticStream!=stream) return;
    // 50: completion return + pre-notify QPC; 52/53: overdue HNS; 54: reservation extension; 55: clock debt repayment HNS; 56: exact low-frame rebase HNS; 57: sampled wake lead HNS; 58: early-wake guard remainder HNS.
    // H32 R3: 59 original due, 60 selected deadline, 61 entry, 62 applied lead,
    // 63 debt, 64 peak debt, 65 arm sample, 66 last notify return, 67/68 pause debt/peak.
    // 69 bounded refill rearm delay, 70 unresolved refill snapshot, 71 sampled refill state,
    // 72 unadjusted nominal deadline, 73 safety floor, 74 rearm due (HNS except state).
    // detail is encoded in flags/eos_bytes low/high words.
    TraceBoundary(c->source,branch,packet,current,(ULONG)detail,(ULONG)(detail>>32),result);
}
 // SH01 rc.3 allocation-only observation before the source is attached.
 // B75/76: request/return bytes,count,status; B77: MDL bytes,offset;
 // B78: actual packet bytes and bounds observation (not a new gate).
void PcmDiagAllocation(PcmSource* source, ULONG branch, ULONG packet, ULONG count,
                       ULONG value0, ULONG value1, NTSTATUS result)
{
    if (!source || source->format.sampleRate!=44100) return;
    Lock guard;
    TraceBoundary(source,branch,packet,count,value0,value1,result);
}
#define TRACE_BOUNDARY(...) TraceBoundary(__VA_ARGS__)
#else
#define TRACE_BOUNDARY(...) ((void)0)
#endif

void PcmInitialize() {
    KeInitializeSpinLock(&gLock);
    KeInitializeMutex(&gLifecycle, 0);
    InitializeListHead(&gDevices);
}
NTSTATUS PcmAttachDevice(WDFDEVICE device) {
    PAGED_CODE();
    Lifecycle lifecycle;
    auto entry = static_cast<DeviceEntry*>(ExAllocatePool2(POOL_FLAG_NON_PAGED, sizeof(DeviceEntry), PoolTag));
    if (!entry) return STATUS_INSUFFICIENT_RESOURCES;
    entry->device = device;
    ControlContext* created = nullptr;
    bool needControl;
    { Lock guard; needControl = gControl == nullptr; }
    if (needControl) {
        NTSTATUS s = CreateControl(WdfDeviceGetDriver(device), &created);
        if (!NT_SUCCESS(s)) { ExFreePoolWithTag(entry, PoolTag); return s; }
    }
    {
        Lock guard;
        InsertTailList(&gDevices, &entry->link);
        ++gDeviceCount;
        if (created) gControl = created;
        if (gDeviceCount != 1) Terminate(gControl, StateFault, ReasonMultipleSources);
    }
    if (created) WdfControlFinishInitializing(created->device);
    return STATUS_SUCCESS;
}
void PcmDevicePower(WDFDEVICE device, BOOLEAN online) {
    Lock guard;
    auto entry = FindDevice(device);
    if (!entry) return;
    const BOOLEAN wasOnline = entry->online;
    entry->online = online;
    // Initial offline/duplicate exit is not a new D0 loss. On an actual D0
    // transition all existing OPEN/ARMED/RUNNING epochs become terminal.
    if (wasOnline && !online && gDeviceCount == 1)
        Terminate(gControl, StateFault, ReasonDeviceRemovedOrPower);
}
void PcmDetachDevice(WDFDEVICE device) {
    PAGED_CODE();
    Lifecycle lifecycle;
    DeviceEntry* entry = nullptr;
    ControlContext* retiring = nullptr;
    {
        Lock guard;
        entry = FindDevice(device);
        if (!entry) return;
        RemoveEntryList(&entry->link);
        if (--gDeviceCount == 0) {
            retiring = gControl;
            gControl = nullptr;
            if (retiring) {
                retiring->retiring = TRUE;
                Terminate(retiring, StateFault, ReasonDeviceRemovedOrPower);
            }
        }
    }
    ExFreePoolWithTag(entry, PoolTag);
    if (retiring) {
        // No wait for user handle closure. Drain driver-owned requests, then delete the CDO.
        KeWaitForSingleObject(&retiring->terminalEvent, Executive, KernelMode, FALSE, nullptr);
        WdfWorkItemFlush(retiring->drain);
        WdfObjectDelete(retiring->device);
    }
}
void PcmConfigureSource(PcmSource* s, ULONG count, ULONG bytes, ULONG allocationBytes, ULONG firstOffset) {
    Lock guard;
    s->startupRelease = (count == 2 && s->packetCount == 0 && !s->running &&
        s->nextPacket == 0 && !s->slots[0].valid && !s->slots[1].valid &&
        !s->submissionFault && !s->eosSubmitted) ? 1 : 0;
    s->packetCount = count;
    s->packetBytes = bytes;
    s->allocationBytes = allocationBytes;
    s->firstOffset = firstOffset;
    SOURCE_DIAG(s,DiagConfigure,MAXULONG,bytes,0,allocationBytes,STATUS_SUCCESS);
    if (!count) {
        s->nextPacket = 0;
        s->eosSubmitted = FALSE;
        s->submissionFault = FALSE;
        RtlZeroMemory(s->slots, sizeof(s->slots));
    }
}
void PcmStartSource(PcmSource* s) {
    Lock guard;
    if (s->running) return;
    s->running = TRUE;
    auto entry = FindDevice(s->device);
    if (entry) ++entry->running;
#if defined(SDPCM_SYNTHETIC_TRACE)
    ++s->diagRun;s->diagPackets=0;
#endif
    SOURCE_DIAG(s,DiagRun,MAXULONG,0,0,0,STATUS_SUCCESS);
    auto c = gControl;
    if (!Active(c)) return;
    TRACE_BOUNDARY(s, 20, MAXULONG, MAXULONG, 0, 0, STATUS_SUCCESS);
    if (!entry || !entry->online || gDeviceCount != 1) {
        Terminate(c, StateFault, ReasonDeviceRemovedOrPower);
    } else if (entry->running != 1 || c->source) {
        SOURCE_DIAG(s,DiagRejectStart,MAXULONG,0,0,(ULONG)ReasonMultipleSources,STATUS_INVALID_DEVICE_STATE);
        Terminate(c, StateFault, ReasonMultipleSources);
    } else if (s->protectedContent) {
        Terminate(c, StateFault, ReasonProtection);
    } else if (!SourceValid(s)) {
        Terminate(c, StateFault, ReasonFormatUnsupportedOrChanged);
    } else if (s->submissionFault) {
        Terminate(c, StateFault, ReasonSubmissionInvalid, Unknown, true);
    } else {c->source = s;SOURCE_DIAG(s,DiagBind,MAXULONG,0,0,0,STATUS_SUCCESS);}
    TRACE_BOUNDARY(s, 21, MAXULONG, MAXULONG, 0, 0, STATUS_SUCCESS);
}
void PcmStopSource(PcmSource* s, Reason reason, BOOLEAN reset) {
    Lock guard;
    if (s->running) {
        auto entry = FindDevice(s->device);
        if (entry && entry->running) --entry->running;
        s->running = FALSE;
    }
    s->startupRelease = 0; // Never re-open on pause/resume or counter wrap.
    SOURCE_DIAG(s,DiagStop,MAXULONG,0,reset,(ULONG)reason,STATUS_SUCCESS);
    if (Active(gControl) && gControl->source == s)
        Terminate(gControl, StateStopped, reason);
    if (reset) {
        s->nextPacket = 0;
        s->eosSubmitted = FALSE;
        s->submissionFault = FALSE;
        RtlZeroMemory(s->slots, sizeof(s->slots));
    }
}
void PcmSetProtection(PcmSource* s, BOOLEAN blocked) {
    PAGED_CODE();
    ControlContext* wait = nullptr;
    {
        Lock guard;
        s->protectedContent = blocked;
        SOURCE_DIAG(s,DiagProtect,MAXULONG,0,blocked,0,STATUS_SUCCESS);
        auto c = gControl;
        if (blocked && c) {
            if (c->copyingSource == s) {
                wait = c;
                WdfObjectReference(c->device);
            }
            if (Active(c) && c->source == s) Terminate(c, StateFault, ReasonProtection);
        }
    }
    // No new user-page writes after the gate closes. Previously authorized committed
    // success completion must return before the protection callback returns.
    if (wait) {
        KeWaitForSingleObject(&wait->copyIdle, Executive, KernelMode, FALSE, nullptr);
        WdfObjectDereference(wait->device);
    }
}
NTSTATUS PcmSubmit(PcmSource* s, ULONG currentPacket, ULONG packet, ULONG flags, ULONG eosBytes, NTSTATUS sourceStatus
#if defined(SDPCM_SYNTHETIC_TRACE)
    , const UCHAR* ring0, const UCHAR* ring1
#endif
) {
    Lock guard;
#if defined(SDPCM_SYNTHETIC_TRACE)
    ObserveSyntheticSlots(s,currentPacket,flags,ring0,ring1);
#endif
    TRACE_BOUNDARY(s, 1, packet, currentPacket, flags, eosBytes, STATUS_SUCCESS);
    if (!s->packetCount || s->packetCount > 2 || s->eosSubmitted) {
        TRACE_BOUNDARY(s, 10, packet, currentPacket, flags, eosBytes, STATUS_INVALID_DEVICE_STATE);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return STATUS_INVALID_DEVICE_STATE;
    }
    // Field 07 observed two distinct accepted submissions with raw packet 1:
    // one before RUN, then one during RUN, both while E02 current == 0.
    // The first pre-roll primes E02's initial render generation; the RUN
    // notification identifies the next generation. Keep this startup case
    // distinct from a real duplicate of an already registered generation.
    // The render counter, ring index, payload, and completion remain E02's.
    // Subtraction is modulo 2^32, including MAXULONG -> 0.
    const ULONG ahead = packet - currentPacket;
    const ULONG delta = packet - s->nextPacket;
    const bool preroll = !s->running && ahead == 0 && delta == 0;
    if (ahead >= 0x80000000u || delta >= 0x80000000u ||
        (ahead == 0 && !preroll)) {
        TRACE_BOUNDARY(s, 11, packet, currentPacket, flags, eosBytes, STATUS_DATA_LATE_ERROR);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return STATUS_DATA_LATE_ERROR;
    }
    if (ahead > 1 || delta >= s->packetCount) {
        TRACE_BOUNDARY(s, 12, packet, currentPacket, flags, eosBytes, STATUS_DATA_OVERRUN);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return STATUS_DATA_OVERRUN;
    }
    // Only the observed initial, full-packet, two-slot pre-roll case.
    // Never reinterpret an EOS, a later generation or a RUN duplicate.
    const bool initialPrime = !s->running && currentPacket == 0 &&
        s->nextPacket == 0 && packet == 1 && s->packetCount == 2 &&
        flags == 0 && NT_SUCCESS(sourceStatus) &&
        !s->slots[0].valid && !s->slots[1].valid;
    const ULONG generation = initialPrime ? currentPacket : packet;
    auto& slot = s->slots[generation % s->packetCount];
    if (slot.valid) {
        TRACE_BOUNDARY(s, 13, packet, currentPacket, flags, eosBytes, STATUS_DATA_OVERRUN);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return STATUS_DATA_OVERRUN;
    }
    if (flags != 0 && flags != AcxEos) {
        TRACE_BOUNDARY(s, 14, packet, currentPacket, flags, eosBytes, STATUS_INVALID_PARAMETER);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return STATUS_INVALID_PARAMETER;
    }
    ULONG bytes = flags == AcxEos ? eosBytes : s->packetBytes;
    if (bytes > s->packetBytes || !s->format.blockAlign || bytes % s->format.blockAlign) {
        TRACE_BOUNDARY(s, 15, packet, currentPacket, flags, eosBytes, STATUS_INVALID_PARAMETER);
        SourceFault(s, flags == AcxEos ? ReasonEosInvalid : ReasonSubmissionInvalid, packet);
        return STATUS_INVALID_PARAMETER;
    }
    // Never register a generation that the acquisition callback rejected.
    if (!NT_SUCCESS(sourceStatus)) {
        TRACE_BOUNDARY(s, 16, packet, currentPacket, flags, eosBytes, sourceStatus);
        SourceFault(s, ReasonSubmissionInvalid, packet);
        return sourceStatus;
    }
    slot.packet = generation;
    slot.bytes = bytes;
    slot.flags = flags;
    slot.valid = TRUE;
    if (flags == AcxEos) s->eosSubmitted = TRUE;
    // Only an explicit successful first release of generation 1 is evidence.
    // A valid pre-RUN generation 0 takes the unchanged existing path.
    if (s->startupRelease != 0)
        s->startupRelease = (s->startupRelease == 1 && s->running &&
            currentPacket == 0 && s->nextPacket == 0 && packet == 1 &&
            generation == 1 && flags == 0 && !s->slots[0].valid &&
            !s->submissionFault && !s->eosSubmitted && !s->protectedContent) ? 2 : 0;
    TRACE_BOUNDARY(s, initialPrime ? 3 : 2, packet, currentPacket, flags, eosBytes, STATUS_SUCCESS);
    return STATUS_SUCCESS;
}

ULONG PcmH32RefillState(PcmSource* s, ULONG current) {
    Lock guard;
    if (!s || !s->running || s->packetCount != 2 || !SourceValid(s) ||
        s->submissionFault || s->protectedContent || s->eosSubmitted ||
        s->startupRelease || current == 0) return 0;
    const auto& slot=s->slots[current%2];
    if (s->nextPacket!=current || !slot.valid || slot.packet!=current) return 3;
    if (slot.flags || slot.bytes!=s->packetBytes) return 0;
    const ULONG next=current+1;
    const auto& refill=s->slots[next%2];
    return refill.valid && refill.packet==next && !refill.flags &&
        refill.bytes==s->packetBytes ? 2u : 1u;
}

void PcmPublish(PcmSource* s, ULONG packet, const UCHAR* payload) {
    WDFREQUEST request = nullptr;
    ControlContext* c = nullptr;
    ULONG frames = 0;
    ULONG_PTR written = 0;
    NTSTATUS result = STATUS_CANCELLED;
    bool published = false;
#if defined(SDPCM_SYNTHETIC_TRACE)
    ULONGLONG session = 0, sequence = 0, before = 0;
#endif
    {
        Lock guard;
        if (!s->packetCount || s->packetCount > 2) return;
        ULONG index = packet % s->packetCount;
        auto& slot = s->slots[index];
        bool valid = s->nextPacket == packet && slot.valid && slot.packet == packet;
        // Only once after fresh allocation: render interval 0 precedes the
        // first explicitly released generation 1. Do not read unowned PCM.
        // This is not proof that slot 0 contained silence or no valid data.
        const bool initialUnsubmitted =
            s->startupRelease == 2 && packet == 0 && s->nextPacket == 0 &&
            s->packetCount == 2 && !slot.valid && s->slots[1].valid &&
            s->slots[1].packet == 1 && s->slots[1].flags == 0 &&
            s->slots[1].bytes == s->packetBytes && s->running &&
            !s->submissionFault && !s->eosSubmitted && !s->protectedContent &&
            SourceValid(s);
        s->startupRelease = 0;
        if (initialUnsubmitted) {
            auto entry = SoleDevice();
            auto control = gControl;
            if (entry && entry->online && entry->device == s->device &&
                entry->running == 1 &&
                (!Active(control) || (control->status.state == StateArmed &&
                    (!control->source || control->source == s) &&
                    control->status.accepted_records == 0))) {
                // Explicit diagnostic boundary; no fake record, no PCM access,
                // no fault clearing, no change to normal render progression.
                TRACE_BOUNDARY(s,32,packet,packet,0,0,STATUS_SUCCESS);
#if defined(SDPCM_SYNTHETIC_TRACE)
                ++s->diagPackets;
                SOURCE_DIAG(s,DiagInitialUnsubmitted,packet,0,0,1,STATUS_SUCCESS);
#endif
                s->nextPacket = packet + 1;
                return;
            }
        }
        TRACE_BOUNDARY(s, valid && !s->submissionFault ? 30 : 31, packet, packet,
            slot.flags, slot.bytes, valid && !s->submissionFault ? STATUS_SUCCESS : STATUS_DATA_ERROR);
        s->nextPacket = packet + 1; // wraps at the raw ACX generation boundary
        PcmSubmission submission = slot;
#if defined(SDPCM_SYNTHETIC_TRACE)
        ++s->diagPackets;
        if(s->diagPackets<=4 || (s->diagPackets%64)==0 || !valid || submission.flags)
            SOURCE_DIAG(s,DiagPacket,packet,submission.bytes,submission.flags,valid?1u:0u,valid?STATUS_SUCCESS:STATUS_DATA_ERROR);
#endif
        if (slot.valid && slot.packet == packet) slot.valid = FALSE;
        c = gControl;
        // STEP08: ARM may occur after RUN. Bind at the next actual P1
        // packet under the existing lock; do not replay or reset the source.
        // No saved source pointer is needed before this callback.
        if (Active(c) && c->status.state == StateArmed && !c->source && s->running) {
            auto entry = SoleDevice();
            if (!entry || !entry->online || entry->device != s->device) {
                Terminate(c, StateFault, ReasonDeviceRemovedOrPower);
                return;
            }
            if (entry->running != 1) {
                SOURCE_DIAG(s,DiagRejectAttach,packet,submission.bytes,submission.flags,(ULONG)ReasonMultipleSources,STATUS_INVALID_DEVICE_STATE);
                Terminate(c, StateFault, ReasonMultipleSources);
                return;
            }
            if (s->protectedContent) {
                Terminate(c, StateFault, ReasonProtection);
                return;
            }
            if (!SourceValid(s)) {
                Terminate(c, StateFault, ReasonFormatUnsupportedOrChanged);
                return;
            }
            if (!valid || s->submissionFault) {
                SourceFault(s, ReasonSubmissionInvalid, packet);
                // SourceFault cannot terminate an unbound epoch.
                Terminate(c, StateFault, ReasonSubmissionInvalid, packet, true);
                return;
            }
            c->source = s;
            SOURCE_DIAG(s,DiagBind,packet,submission.bytes,submission.flags,0,STATUS_SUCCESS);
            TRACE_BOUNDARY(s, 21, packet, packet, 0, 0, STATUS_SUCCESS);
        }
        if (!Active(c) || c->source != s) return;
        if (s->protectedContent) {
            Terminate(c, StateFault, ReasonProtection);
            return;
        }
        if (!valid || s->submissionFault) {
            SourceFault(s, ReasonSubmissionInvalid, packet);
            return;
        }
        if (!SourceValid(s)) {
            Terminate(c, StateFault, ReasonFormatUnsupportedOrChanged, packet);
            return;
        }
        ULONG offset = index == 0 ? s->firstOffset : 0;
        if (!payload || offset > s->allocationBytes ||
            submission.bytes > s->allocationBytes - offset ||
            submission.bytes > s->packetBytes || submission.bytes % s->format.blockAlign ||
            (!submission.bytes && submission.flags != AcxEos)) {
            Terminate(c, StateFault, ReasonBufferOrMapping, packet, true);
            return;
        }
        frames = submission.bytes / s->format.blockAlign;
        if (c->status.accepted_records == Unknown ||
            c->status.accepted_frames > Unknown - frames || c->copyingSource) {
            Terminate(c, StateFault, ReasonInternal, packet, true);
            return;
        }
        Record h{};
        h.version = Version;
        h.header_bytes = sizeof(Record);
        h.session_id = c->caps.session_id;
        h.record_seq = c->status.accepted_records++;
        h.first_frame = c->status.accepted_frames;
        c->status.accepted_frames += frames;
        h.p1_qpc = KeQueryPerformanceCounter(nullptr).QuadPart;
        h.qpc_frequency = c->caps.qpc_frequency;
        h.acx_packet = packet;
        h.flags = submission.flags == AcxEos ? Eos : 0;
        h.frame_count = frames;
        h.payload_bytes = submission.bytes;
        h.sample_rate_hz = s->format.sampleRate;
        h.channels = s->format.channels;
        h.container_bits = s->format.containerBits;
        h.valid_bits = s->format.validBits;
        h.block_align = s->format.blockAlign;
        h.encoding = s->format.encoding;
        h.channel_mask = s->format.channelMask;
        h.avg_bytes_per_sec = s->format.avgBytesPerSec;
        c->status.state = StateRunning;
#if defined(SDPCM_SYNTHETIC_TRACE)
        session = h.session_id;
        sequence = h.record_seq;
        if(s->diagPackets<=4 || s->diagPackets%64==0 || h.flags || h.record_seq==0)
            SOURCE_DIAG(s,DiagAccepted,packet,h.payload_bytes,h.flags,(ULONG)h.record_seq,STATUS_SUCCESS);
        SdPcmTraceP1(h, payload); // test-build only; actual validated P1, before user-buffer copy
#endif
        NTSTATUS pop = WdfIoQueueRetrieveNextRequest(c->pending, &request);
        if (!NT_SUCCESS(pop)) {
            Terminate(c, StateFault, pop == STATUS_NO_MORE_ENTRIES ? ReasonNoCredit : ReasonInternal, packet);
            return;
        }
        ++c->inFlight;
        auto mapped = static_cast<UCHAR*>(GetPcmRequest(request)->mapped);
        if (WdfRequestIsCanceled(request)) {
            Terminate(c, StateFault, ReasonClientCancel, packet);
        } else if (!mapped) {
            result = STATUS_INSUFFICIENT_RESOURCES;
            Terminate(c, StateFault, ReasonBufferOrMapping, packet);
        } else {
            // The authorization decision and all user-page writes share the same
            // gate. No unapproved PCM is written even before completion.
            c->copyingSource = s;
            KeClearEvent(&c->copyIdle);
            RtlCopyMemory(mapped, &h, sizeof(h));
            if (h.payload_bytes) RtlCopyMemory(mapped + sizeof(h), payload, h.payload_bytes);
            written = sizeof(h) + h.payload_bytes;
            published = true;
            result = STATUS_SUCCESS;
            if (h.flags & Eos) Terminate(c, StateEnded, ReasonEos);
        }
    }
    if (request) CompleteOwned(c, request, result, written, published, frames
#if defined(SDPCM_SYNTHETIC_TRACE)
                              , published ? &before : nullptr
#endif
                              );
#if defined(SDPCM_SYNTHETIC_TRACE)
    // Log after publishing bookkeeping releases gLock and copyIdle.
    if (published) SdPcmTraceCompletion(session, sequence, before);
#endif
}
