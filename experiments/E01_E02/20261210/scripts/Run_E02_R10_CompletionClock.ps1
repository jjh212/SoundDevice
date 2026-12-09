# R10: E02 49-frame bounded render-clock experiment; restore previous driver.
# Run only in the explicitly approved Windows test session; no boot/security changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$src = "$root\Microsoft"
$old = "$root\TestPackages_20261210-032006"
$ver = '10.0.28000.0'
$kits = "${env:ProgramFiles(x86)}\Windows Kits\10"
$sign = "$kits\bin\$ver\x64\signtool.exe"
$devcon = "$kits\Tools\$ver\x64\devcon.exe"
$inf2cat = Get-ChildItem "$kits\bin\$ver" -Filter Inf2Cat.exe -Recurse -File | Select-Object -First 1 -ExpandProperty FullName
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vsInstall = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -property installationPath | Select-Object -First 1
if (-not $vsInstall) { throw 'Visual Studio MSBuild installation not found' }
$msbuild = Join-Path $vsInstall 'MSBuild\Current\Bin\amd64\MSBuild.exe'
if (-not (Test-Path -LiteralPath $msbuild -PathType Leaf)) { throw "64-bit MSBuild unavailable: $msbuild" }
Write-Host "MSBUILD_X64=$msbuild"
$thumb = (Get-Content "$old\CertificateThumbprint.txt" -Raw).Trim()
if (-not (Test-Path "Cert:\CurrentUser\My\$thumb") -or -not (Test-Path "Cert:\LocalMachine\TrustedPublisher\$thumb")) { throw 'Existing test certificate unavailable' }
if (-not $msbuild -or -not $inf2cat) { throw 'Missing build/sign tools' }
if ((& git -C $src rev-parse HEAD).Trim() -ne 'bc620750290b6bd463a8168ade5e54255ab9cac7') { throw 'Source revision differs' }
if (-not (bcdedit.exe /enum | Select-String 'testsigning\s+Yes')) { throw 'Test signing not enabled' }
function Checked([string]$exe,[string[]]$a) { & $exe @a; if ($LASTEXITCODE -ne 0) { throw "Failed: $exe exit=$LASTEXITCODE" } }
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run from administrator PowerShell' }
$previous = "$root\E01_E02_1ms_20261210-035959"
if ((Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim() -ne $previous) { throw 'Unexpected baseline pointer; stop without changes' }
if (-not (Test-Path "$previous\E02\AudioCodec.inf") -or -not (Test-Path "$previous\E02\AudioCodec.sys") -or -not (Test-Path "$previous\E02\AudioCodec.cat")) { throw 'Known 67-frame fallback package missing' }
$work = "$root\E02_R10_CompletionClock_$(Get-Date -Format yyyyMMdd-HHmmss)"
New-Item -ItemType Directory -Path $work | Out-Null
Write-Host "LAB_WORK=$work"
$files = @(
 'audio/Acx/Samples/AudioCodec/Driver/Driver.cpp',
 'audio/Acx/Samples/Common/StreamEngine.cpp',
 'audio/Acx/Samples/Common/SaveData.h',
 'audio/Acx/Samples/Common/SaveData.cpp',
 'audio/Acx/Samples/AudioCodec/Driver/Device.cpp',
 'audio/Acx/Samples/Common/StreamEngine.h'
)
foreach ($f in $files) {
  $d = & git -C $src status --porcelain -- $f
  if ($d) { throw "Uncommitted source change: $f" }
  $backup = Join-Path "$work\Original" $f
  New-Item -ItemType Directory -Force -Path (Split-Path $backup) | Out-Null
  Copy-Item (Join-Path $src $f) $backup
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Patch([string]$rel,[string]$pattern,[string]$replacement) {
  $p = Join-Path $src $rel
  $s = [IO.File]::ReadAllText($p)
  $rx = New-Object Text.RegularExpressions.Regex($pattern)
  if ($rx.Matches($s).Count -ne 1) { throw "Patch anchor missing/ambiguous: $rel : $pattern" }
  $m = $rx.Match($s)
  $value = $replacement.Replace('@MATCH@',$m.Value)
  $s = $s.Substring(0,$m.Index) + $value + $s.Substring($m.Index+$m.Length)
  [IO.File]::WriteAllText($p,$s,$utf8)
}
$decl = @'

// SoundDeviceLab: temporary acquisition instrumentation.
NTSTATUS SdLabRegister();
void SdLabUnregister();
ULONGLONG SdLabNext();
void SdLabClock(ULONG packet, LONGLONG deadlineHns, LONGLONG targetHns,
                LONGLONG armQpc, LONGLONG waitHns, LONGLONG entryQpc, LONGLONG completedQpc);
'@
$method = @'
    void SdLabTrace(_In_reads_bytes_(count) PBYTE data, ULONG count,
                    ULONGLONG seq, LONGLONG qpc, ULONG total, ULONG offset, ULONG flags);

    void SdLabObserve(ULONG kind, ULONG packet, ULONG packetCount, ULONG before,
                      volatile LONG* current, ULONG status, ULONG flags, PBYTE data,
                      ULONG count, LONGLONG qpc, ULONGLONG timerSeq, ULONGLONG glitchAdjust);
'@
$impl = @'

// Test-only ETW event: sequence, raw QPC, native bytes, chunk offset/bytes, flags, PCM.
// Native PCM is recorded only when the original save-data protection guard permits it.
static const GUID SdLabGuid = { @GUID@ };
static REGHANDLE SdLabHandle = 0;
static volatile LONG64 SdLabSequence = 0;
static const EVENT_DESCRIPTOR SdLabEvent = {1,0,0,4,0,0,1};
NTSTATUS SdLabRegister() { return EtwRegister(&SdLabGuid, NULL, NULL, &SdLabHandle); }
void SdLabUnregister() { if (SdLabHandle) { EtwUnregister(SdLabHandle); SdLabHandle = 0; } }
ULONGLONG SdLabNext() { return (ULONGLONG)InterlockedIncrement64(&SdLabSequence); }
#pragma code_seg()
void CSaveData::SdLabTrace(PBYTE data, ULONG count, ULONGLONG seq, LONGLONG qpc,
                          ULONG total, ULONG offset, ULONG flags)
{
    if (m_fWriteDisabled || !SdLabHandle || !count || !EtwEventEnabled(SdLabHandle, &SdLabEvent)) return;
    struct SD_HEADER { ULONGLONG seq; LONGLONG qpc; ULONG total, offset, bytes, flags; };
    static_assert(sizeof(SD_HEADER) == 32, "ETW payload layout");
    while (count) {
        ULONG n = min(count, (ULONG)16384);
        SD_HEADER h = {seq, qpc, total, offset, n, flags};
        EVENT_DATA_DESCRIPTOR d[2] = {};
        d[0].Ptr = (ULONGLONG)(ULONG_PTR)&h; d[0].Size = sizeof(h);
        d[1].Ptr = (ULONGLONG)(ULONG_PTR)data; d[1].Size = n;
        (void)EtwWrite(SdLabHandle, &SdLabEvent, NULL, 2, d);
        count -= n; offset += n; data += n;
    }
}

// R10: metadata only; one fixed-size timing record per completed test packet.
static const EVENT_DESCRIPTOR SdLabClockEvent = {3,0,0,4,0,0,1};
void SdLabClock(ULONG packet, LONGLONG deadlineHns, LONGLONG targetHns,
                LONGLONG armQpc, LONGLONG waitHns, LONGLONG entryQpc, LONGLONG completedQpc)
{
    if (!SdLabHandle || !EtwEventEnabled(SdLabHandle, &SdLabClockEvent)) return;
    struct CLOCK_RECORD { ULONG packet, reserved; LONGLONG deadlineHns, targetHns,
                         armQpc, waitHns, entryQpc, completedQpc; };
    static_assert(sizeof(CLOCK_RECORD) == 56, "clock record layout");
    CLOCK_RECORD h = {packet,0,deadlineHns,targetHns,armQpc,waitHns,entryQpc,completedQpc};
    EVENT_DATA_DESCRIPTOR d = {};
    d.Ptr=(ULONGLONG)(ULONG_PTR)&h; d.Size=sizeof(h);
    (void)EtwWrite(SdLabHandle,&SdLabClockEvent,NULL,1,&d);
}

// R08: diagnostic only. No publication to a product consumer.
static volatile LONG64 SdLabObservationSequence = 0;
static const EVENT_DESCRIPTOR SdLabObservation = {2,0,0,4,0,0,1};
void CSaveData::SdLabObserve(ULONG kind, ULONG packet, ULONG packetCount, ULONG before,
                            volatile LONG* current, ULONG status, ULONG flags, PBYTE data,
                            ULONG count, LONGLONG qpc, ULONGLONG timerSeq, ULONGLONG glitchAdjust)
{
    if (m_fWriteDisabled || !SdLabHandle || !EtwEventEnabled(SdLabHandle, &SdLabObservation)) return;
    // Bounded temporary snapshot, not a new period or persistent queue. The test
    // reads accepted full 49-frame packets only; rejected calls are metadata-only.
    UCHAR snapshot[196] = {};
    if (!data || count > sizeof(snapshot)) count = 0;
    if (count) RtlCopyMemory(snapshot, data, count);
    ULONG after = (ULONG)InterlockedCompareExchange(current, -1, -1);
    struct OBS { ULONGLONG seq; LONGLONG qpc; ULONGLONG timerSeq; ULONGLONG glitchAdjust;
                 ULONG kind, packet, packetCount, before, after, status, flags, bytes; };
    static_assert(sizeof(OBS) == 64, "observation layout");
    OBS h = {(ULONGLONG)InterlockedIncrement64(&SdLabObservationSequence),qpc,timerSeq,glitchAdjust,
             kind,packet,packetCount,before,after,status,flags,count};
    EVENT_DATA_DESCRIPTOR d[2] = {};
    d[0].Ptr=(ULONGLONG)(ULONG_PTR)&h; d[0].Size=sizeof(h);
    d[1].Ptr=(ULONGLONG)(ULONG_PTR)snapshot; d[1].Size=count;
    (void)EtwWrite(SdLabHandle,&SdLabObservation,NULL,count?2:1,d);
}
'@
try {
  Patch $files[0] '(?m)^_Use_decl_annotations_\s*\r?\nvoid AudioCodecDriverUnload' ($decl+"`r`n@MATCH@")
  Patch $files[0] 'WPP_CLEANUP\(WdfDriverWdmGetDriverObject\(Driver\)\);' "SdLabUnregister();`r`n    @MATCH@"
  Patch $files[0] 'RETURN_NTSTATUS_IF_FAILED\(AcxDriverInitialize\(driver, &acxCfg\)\);' "@MATCH@`r`n    (void)SdLabRegister();"
  Patch $files[2] '(?m)^class\s+CSaveData\s*\{' ($decl+"`r`n@MATCH@")
  # Keep the original WriteData SAL annotation immediately above WriteData.
  Patch $files[2] '(?m)^\s*__drv_maxIRQL\(DISPATCH_LEVEL\)\s*\r?\n\s*void\s*\r?\n\s*WriteData\(' ("`r`n"+$method+"@MATCH@")
  Patch $files[3] '(?m)^\s*#define SAVEDATA_POOLTAG\s+' ($impl.Replace('@GUID@','0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}')+"`r`n@MATCH@")
  Patch $files[1] 'm_SaveData\.WriteData\(packetBuffer, m_PacketSize\);' (@'
const LONGLONG sdQpc = KeQueryPerformanceCounter(NULL).QuadPart;
    const ULONGLONG sdSeq = SdLabNext();
    m_SaveData.SdLabTrace(packetBuffer, m_PacketSize, sdSeq, sdQpc, m_PacketSize, 0, 0);
    m_SaveData.SdLabObserve(2, currentPacket, m_PacketsCount, currentPacket,
                           (volatile LONG*)&m_CurrentPacket, 0, 0, NULL, 0, sdQpc, sdSeq, m_GlitchAdjust);
    @MATCH@
'@)
  Patch $files[1] 'return status;\s*\}\s*_Use_decl_annotations_\s*VOID\s*CRenderStreamEngine::ProcessPacket\(' (@'
// R08: record actual submission identity/status without changing the return contract.
    // ACX owns callback lifetime. No new synchronization or completion policy is introduced.
    // Only accepted, non-EOS, exact-size ping-pong packets are snapshotted.
    PBYTE sdData = NULL;
    ULONG sdBytes = 0;
    const LONGLONG sdQpc = KeQueryPerformanceCounter(NULL).QuadPart;
    if (NT_SUCCESS(status) && Flags == 0 && m_PacketsCount == 2 && m_PacketSize == 196 &&
        (ULONG)InterlockedCompareExchange((volatile LONG*)&m_CurrentPacket, -1, -1) == currentPacket)
    {
        ULONG slot = Packet % m_PacketsCount;
        if (m_Packets[slot]) {
            sdData = (PBYTE)m_Packets[slot] + (slot == 0 ? m_FirstPacketOffset : 0);
            sdBytes = m_PacketSize;
        }
    }
    m_SaveData.SdLabObserve(1, Packet, m_PacketsCount, currentPacket,
                           (volatile LONG*)&m_CurrentPacket, (ULONG)status, Flags, sdData, sdBytes, sdQpc, 0, 0);
    @MATCH@
'@)
  $constraints = @'
// SoundDeviceLab: experimental render-only 1 ms minimum; no PCM transformation.
static const DEVPROPKEY SdLabPacketKey = {{0x9404f781,0x7191,0x409b,{0x8b,0x0b,0x80,0xbf,0x6e,0xc2,0x29,0xae}},2};
static struct {
    KSAUDIO_PACKETSIZE_CONSTRAINTS2 Base;
    KSAUDIO_PACKETSIZE_PROCESSINGMODE_CONSTRAINT Additional[1];
} SdLabPacketConstraints = {
    {10000, FILE_BYTE_ALIGNMENT, 0, 2,
        {{STATIC_AUDIO_SIGNALPROCESSINGMODE_RAW, 0, 10000}}},
    {{STATIC_AUDIO_SIGNALPROCESSINGMODE_DEFAULT, 0, 10000}}
};
'@
  Patch $files[4] '(?m)^UNICODE_STRING g_RegistryPath\s*=' ($constraints+"`r`n@MATCH@")
  Patch $files[4] 'RETURN_NTSTATUS_IF_FAILED\(AcxDeviceAddCircuit\(Device, devCtx->Render\)\);' @'
@MATCH@
    // Single-circuit symbolic link is available after AcxDeviceAddCircuit, before D0.
    {
        UNICODE_STRING acxLink = {};
        UNICODE_STRING audioLink = {};
        WDFSTRING link = AcxCircuitGetSymbolicLinkName(devCtx->Render);
        if (link) {
            WdfStringGetUnicodeString(link, &acxLink);
            if (acxLink.Length && acxLink.Buffer) {
                const GUID audioCategory = {0x6994ad04,0x93ef,0x11d0,{0xa3,0xcc,0x00,0xa0,0xc9,0x22,0x31,0x96}};
                NTSTATUS propertyStatus = IoGetDeviceInterfaceAlias(&acxLink, &audioCategory, &audioLink);
                if (NT_SUCCESS(propertyStatus)) {
                    propertyStatus = IoSetDeviceInterfacePropertyData(&audioLink,
                        &SdLabPacketKey, LOCALE_NEUTRAL, 0, DEVPROP_TYPE_BINARY,
                        sizeof(SdLabPacketConstraints), &SdLabPacketConstraints);
                    RtlFreeUnicodeString(&audioLink);
                }
                // Keep original device functional if property registration is not supported.
                // Negotiation probe will expose the result; do not fake a supported period.
                if (!NT_SUCCESS(propertyStatus)) {
                    KdPrint(("SoundDeviceLab E02 packet property status=0x%08x\n", propertyStatus));
                }
            }
        }
    }
'@
  # Only the experimental render stream is affected; capture and other formats retain stock scheduling.
  Patch $files[5] '(?m)^    PVOID\s+m_Packets\[MAX_PACKET_COUNT\];' (@'
    bool m_SdLabBoundedRenderClock = false;
    bool m_SdLabR10Armed = false;
    bool m_SdLabR10HaveCompletion = false;
    LONGLONG m_SdLabR10DeadlineHns = 0;
    LONGLONG m_SdLabR10TargetHns = 0;
    LONGLONG m_SdLabR10ArmQpc = 0;
    LONGLONG m_SdLabR10WaitHns = 0;
@MATCH@
'@)
  Patch $files[1] ': CStreamEngine\(Stream, StreamFormat, Offload, CircuitPeakmeter\)\s*\{\s*PAGED_CODE\(\);' ("@MATCH@`r`n    m_SdLabBoundedRenderClock = true;")
  # Reset the floor at each Run (including resume), not at every packet.
  Patch $files[1] '(?m)^    m_GlitchAdjust = 0;\s*\r?\n\s*ScheduleNextPass\(\);' @'
    m_GlitchAdjust = 0;
    m_SdLabR10Armed = false;
    m_SdLabR10HaveCompletion = false;
    ScheduleNextPass();
'@
  Patch $files[1] '(?m)^    ULONGLONG qpcCompleted;' @'
@MATCH@
    const LONGLONG sdEntryQpc = m_SdLabR10Armed ? KeQueryPerformanceCounter(NULL).QuadPart : 0;
'@
  Patch $files[1] '\(void\)AcxRtStreamNotifyPacketComplete\(m_Stream, completedPacket, qpcCompleted\);' @'
@MATCH@
    if (m_SdLabR10Armed)
    {
        m_SdLabR10HaveCompletion = true;
        SdLabClock((ULONG)completedPacket, m_SdLabR10DeadlineHns, m_SdLabR10TargetHns,
                   m_SdLabR10ArmQpc, m_SdLabR10WaitHns, sdEntryQpc, (LONGLONG)qpcCompleted);
        m_SdLabR10Armed = false;
    }
'@
  Patch $files[1] '(?m)^    if \(delay >= 0\)' @'
    // R10: same nominal clock and 0.8T, anchored to actual previous completion.
    // Do not recursively complete a packet or rebase the nominal clock.
    // First packet of each Run uses only its nominal deadline.
    if (m_SdLabBoundedRenderClock && !m_Offload && m_PacketsCount == 2 &&
        m_PacketSize == 196 && bytesPerSecond == 192000)
    {
        const LONGLONG floorHns = (LONGLONG)(((ULONGLONG)m_PacketSize * HNS_PER_SEC * 4ULL +
                                   (ULONGLONG)bytesPerSecond * 5ULL - 1ULL) /
                                   ((ULONGLONG)bytesPerSecond * 5ULL));
        LONGLONG targetHns = (LONGLONG)nextPacketTime;
        if (m_SdLabR10HaveCompletion)
        {
            const LONGLONG lastHns = (LONGLONG)KSCONVERT_PERFORMANCE_TIME(
                m_PerformanceCounterFrequency.QuadPart, m_CurrentPacketStart);
            const LONGLONG gapTarget = lastHns + floorHns;
            if (targetHns < gapTarget) targetHns = gapTarget;
        }
        const LARGE_INTEGER armQpc = KeQueryPerformanceCounter(NULL);
        const LONGLONG armHns = (LONGLONG)KSCONVERT_PERFORMANCE_TIME(
            m_PerformanceCounterFrequency.QuadPart, armQpc);
        const LONGLONG waitHns = targetHns > armHns ? targetHns - armHns : 1;
        delay = -waitHns;
        m_SdLabR10DeadlineHns = (LONGLONG)nextPacketTime;
        m_SdLabR10TargetHns = targetHns;
        m_SdLabR10ArmQpc = armQpc.QuadPart;
        m_SdLabR10WaitHns = waitHns;
        m_SdLabR10Armed = true;
        inTimerQueue = WdfTimerStart(m_NotificationTimer, delay);
        ASSERT(inTimerQueue == FALSE);
        return;
    }
    if (delay >= 0)
'@
  & git -C $src diff -- @files | Out-File "$work\R10_CompletionClock.patch" -Encoding utf8
  $env:MSBUILDDISABLENODEREUSE = '1'
  $pack = Join-Path $src 'audio/Acx/Samples/AudioCodec/Driver/x64/Release/AudioCodec'
  $sln = Join-Path $src 'audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln'
  Write-Host "`n=== E02 DIAGNOSTIC INCREMENTAL BUILD ==="
  Checked $msbuild @($sln,'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64','/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off','/p:EnableInf2cat=false','/v:minimal',"/flp:logfile=$work\E02_build.log;verbosity=normal")
  $dst = Join-Path $work 'E02'
  New-Item -ItemType Directory $dst | Out-Null
  foreach ($ext in @('sys','inf')) { Copy-Item "$pack\AudioCodec.$ext" $dst }
  Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,"$dst\AudioCodec.sys")
  Checked $inf2cat @("/driver:$dst",'/os:10_25H2_X64','/uselocaltime')
  Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,"$dst\AudioCodec.cat")
  Get-ChildItem $dst -File | Get-FileHash -Algorithm SHA256 | Export-Csv "$work\PackageHashes.csv" -NoTypeInformation
} finally {
  foreach ($f in $files) { Copy-Item (Join-Path "$work\Original" $f) (Join-Path $src $f) -Force }
  Write-Host 'Original source files restored.'
}

$run = Join-Path $work 'PCM_R10_CompletionClock'
New-Item -ItemType Directory $run | Out-Null
$devcmd = Join-Path $vsInstall 'Common7\Tools\VsDevCmd.bat'
$source = @'
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <initguid.h>
#include <functiondiscoverykeys_devpkey.h>
#include <wrl/client.h>
#include <mmreg.h>
#include <ks.h>
#include <ksmedia.h>
#include <evntrace.h>
#include <evntcons.h>
#include <avrt.h>
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include <stdexcept>
#include <cmath>
#include <cstdio>
#include <cwctype>
#include <atomic>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
using Microsoft::WRL::ComPtr;
namespace fs = std::filesystem;
constexpr UINT32 FS=48000, ALIGN=4;
const GUID G1={0xd5014711,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x01}};
const GUID G2={0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}};
const GUID PCM_GUID={1,0,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
static LONGLONG freq;
static LONGLONG qpc(){LARGE_INTEGER q; QueryPerformanceCounter(&q); return q.QuadPart;}
static double ms(LONGLONG t){return 1000.0*double(t)/double(freq);}
static void hr(HRESULT r,const char* op){if(FAILED(r)){char s[128];sprintf_s(s,"%s HRESULT=0x%08lX",op,(unsigned long)r);throw std::runtime_error(s);}}
static void win(ULONG r,const char* op){if(r!=ERROR_SUCCESS){char s[128];sprintf_s(s,"%s Win32=%lu",op,r);throw std::runtime_error(s);}}
struct Handle{HANDLE h=nullptr;~Handle(){if(h)CloseHandle(h);}};
struct Submit{UINT32 first,count;LONGLONG t,after,ready,getStart;};
struct Head{uint64_t seq;int64_t qpc;uint32_t total,offset,bytes,flags;};
static_assert(sizeof(Head)==32,"header layout");
struct Native{Head h{};std::map<uint32_t,std::vector<BYTE>> chunks;std::vector<BYTE> bytes;};
struct Obs {uint64_t seq;int64_t qpc;uint64_t timerSeq,glitchAdjust;uint32_t kind,packet,packetCount,before,after,status,flags,bytes;};
static_assert(sizeof(Obs)==64,"observation header");
struct Observation {Obs h;std::vector<BYTE> bytes;};
struct ClockRecord { uint32_t packet,reserved; int64_t deadlineHns,targetHns,armQpc,waitHns,entryQpc,completedQpc; };
static_assert(sizeof(ClockRecord)==56,"clock layout");
struct Capture{GUID guid{};std::map<uint64_t,Native> ev;std::map<uint64_t,Observation> observations;std::map<uint32_t,ClockRecord> clocks;uint64_t malformed=0;};
static Capture* cap=nullptr;
static VOID WINAPI callback(PEVENT_RECORD e){
    if(!cap||!IsEqualGUID(e->EventHeader.ProviderId,cap->guid))return;
    if(e->EventHeader.EventDescriptor.Id==3){
        try {
            ClockRecord h{};
            if(e->UserDataLength!=sizeof(h)){++cap->malformed;return;}
            memcpy(&h,e->UserData,sizeof(h));
            if(h.reserved||h.waitHns<1||h.armQpc<=0||h.entryQpc<h.armQpc||h.completedQpc<h.entryQpc||
               !cap->clocks.emplace(h.packet,h).second)++cap->malformed;
        }catch(...){++cap->malformed;}return;
    }
    if(e->EventHeader.EventDescriptor.Id==2){
        try {Obs h{};if(e->UserDataLength<sizeof(h)){++cap->malformed;return;}memcpy(&h,e->UserData,sizeof(h));
            if(!h.seq||h.bytes>196||e->UserDataLength!=sizeof(h)+h.bytes||(h.kind!=1&&h.kind!=2)){++cap->malformed;return;}
            auto p=static_cast<const BYTE*>(e->UserData)+sizeof(h);
            if(!cap->observations.emplace(h.seq,Observation{h,std::vector<BYTE>(p,p+h.bytes)}).second)++cap->malformed;
        }catch(...){++cap->malformed;}return;
    }
    if(e->EventHeader.EventDescriptor.Id!=1)return;
    try {
        if(e->UserDataLength<sizeof(Head)){++cap->malformed;return;}
        Head h;memcpy(&h,e->UserData,sizeof(h));
        if(!h.seq||!h.total||!h.bytes||h.total>16*1024*1024u||h.offset>h.total||h.bytes>h.total-h.offset||e->UserDataLength!=sizeof(Head)+h.bytes){++cap->malformed;return;}
        auto& n=cap->ev[h.seq];
        if(n.h.seq && (n.h.qpc!=h.qpc||n.h.total!=h.total||n.h.flags!=h.flags)){++cap->malformed;return;}
        n.h=h;
        auto p=static_cast<const BYTE*>(e->UserData)+sizeof(Head);
        if(!n.chunks.emplace(h.offset,std::vector<BYTE>(p,p+h.bytes)).second)++cap->malformed;
    }catch(...){++cap->malformed;}
}
struct Trace{
    std::vector<BYTE> store;EVENT_TRACE_PROPERTIES* p;TRACEHANDLE h=0;std::wstring name,file;uint64_t lost=0;
    Trace(const GUID& guid,const fs::path& path):store(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t)),name(L"SoundDeviceLab_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(qpc())),file(path.wstring()){
        p=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(store.data());
        if(name.size()>=256||file.size()>=1792)throw std::runtime_error("trace path too long");
        p->Wnode.BufferSize=(ULONG)store.size();p->Wnode.Flags=WNODE_FLAG_TRACED_GUID;p->Wnode.ClientContext=1;
        p->BufferSize=256;p->MinimumBuffers=32;p->MaximumBuffers=128;p->FlushTimer=1;p->LogFileMode=EVENT_TRACE_FILE_MODE_SEQUENTIAL;
        p->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
        memcpy(store.data()+p->LogFileNameOffset,file.c_str(),(file.size()+1)*sizeof(wchar_t));
        win(StartTraceW(&h,name.c_str(),p),"StartTrace");
        ULONG rc=EnableTraceEx2(h,&guid,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr);
        if(rc){stop();win(rc,"EnableTraceEx2");}
    }
    void stop(){if(h){ULONG r=ControlTraceW(h,name.c_str(),p,EVENT_TRACE_CONTROL_STOP);h=0;lost=uint64_t(p->EventsLost)+p->LogBuffersLost+p->RealTimeBuffersLost;if(r!=ERROR_SUCCESS)lost+=1;}}
    ~Trace(){stop();}
};
static Capture readTrace(const GUID& guid,const fs::path& file){
    Capture c;c.guid=guid;EVENT_TRACE_LOGFILEW l{};std::wstring path=file.wstring();l.LogFileName=path.data();l.ProcessTraceMode=PROCESS_TRACE_MODE_EVENT_RECORD;l.EventRecordCallback=callback;
    TRACEHANDLE t=OpenTraceW(&l);if(t==INVALID_PROCESSTRACE_HANDLE)win(GetLastError(),"OpenTrace");
    cap=&c;ULONG r=ProcessTrace(&t,1,nullptr,nullptr);cap=nullptr;CloseTrace(t);win(r,"ProcessTrace");return c;
}
struct Stats{double min=0,p50=0,p95=0,p99=0,max=0;};
static Stats stats(std::vector<double> v){if(v.empty())return {};std::sort(v.begin(),v.end());auto p=[&](double x){return v[(size_t)std::ceil(x*double(v.size()-1))];};return {v.front(),p(.5),p(.95),p(.99),v.back()};}
static uint32_t token(UINT32 i,uint32_t seed){return ((i+1u)*0x9e3779b1u)^seed;}
struct Result{
    bool pass=false;uint64_t expected=0,matched=0,missing=0,bad=0,outside=0,seqgaps=0,malformed=0,lost=0,flagged=0,events=0;double initial=0,actualPeriod=0;UINT32 buffer=0;Stats block,interval,latency,jitter;double intervalMean=0,intervalSD=0;uint64_t gapOver2Periods=0;std::string reason;
};
static Result analyze(Capture& c,const std::vector<Submit>& subs,UINT32 count,uint32_t seed,uint64_t lost,const fs::path& csv,double nominalMs){
    Result r;r.expected=count;r.lost=lost;r.malformed=c.malformed;
    struct Span{Native* n;uint64_t first,last;};std::vector<Span> spans;std::vector<uint32_t> data;data.reserve(count+FS*2);
    uint64_t lastSeq=0;for(auto& kv:c.ev){auto& n=kv.second;
        if(lastSeq&&kv.first!=lastSeq+1)r.seqgaps+=kv.first-lastSeq-1;lastSeq=kv.first;
        if(n.h.flags)++r.flagged;
        uint32_t off=0;bool good=true;n.bytes.reserve(n.h.total);
        for(auto& ck:n.chunks){if(ck.first!=off){good=false;break;}n.bytes.insert(n.bytes.end(),ck.second.begin(),ck.second.end());off+=(uint32_t)ck.second.size();}
        if(!good||off!=n.h.total||off%ALIGN){++r.malformed;continue;}
        uint64_t first=data.size();for(size_t j=0;j<n.bytes.size();j+=4){uint32_t x;memcpy(&x,n.bytes.data()+j,4);data.push_back(x);}
        spans.push_back({&n,first,data.size()});
    }
    r.events=spans.size();
    // Exact start marker is a sequence of eight full stereo frames; no internal trimming.
    size_t start=data.size();for(size_t i=0;i+8<=data.size();++i){bool same=true;for(UINT32 j=0;j<8;++j)if(data[i+j]!=token(j,seed)){same=false;break;}if(same){start=i;break;}}
    size_t end=start;uint64_t available=0;
    if(start<data.size()){
        available=std::min<uint64_t>(count,data.size()-start);end=start+available;
        for(uint64_t j=0;j<available;++j){if(data[start+j]==token((UINT32)j,seed))++r.matched;else ++r.bad;}
        r.missing=count-available;
        for(size_t j=0;j<start;++j)if(data[j])++r.outside;
        for(size_t j=end;j<data.size();++j)if(data[j])++r.outside;
    }else{r.missing=count;}
    std::vector<double> blocks,intervals,latencies;LONGLONG prev=0;size_t si=0;bool first=true;uint64_t unmatchedTiming=0;
    std::ofstream f(csv);if(!f)throw std::runtime_error("cannot write event CSV");
    f<<"seq,qpc,native_frames,signal_frames,first_signal_frame,interval_ms,first_frame_submit_to_acquire_ms,flags\n"<<std::fixed<<std::setprecision(6);
    if(start<data.size())for(auto& s:spans){auto& n=*s.n;uint64_t a=std::max<uint64_t>(s.first,start),b=std::min<uint64_t>(s.last,end);if(a>=b)continue;
        UINT32 idx=(UINT32)(a-start);while(si<subs.size()&&uint64_t(subs[si].first)+subs[si].count<=idx)++si;
        double d=0,dt=0;bool valid=si<subs.size()&&subs[si].first<=idx&&n.h.qpc>=subs[si].t;
        if(valid){d=ms(n.h.qpc-subs[si].t);if(first){r.initial=d;first=false;}
            // Full matched-frame weighted T01, even if event crosses multiple submit packets.
            size_t k=si;uint64_t x=a-start,stop=b-start;
            while(x<stop&&k<subs.size()){
                auto& u=subs[k];if(x<u.first||n.h.qpc<u.t){++unmatchedTiming;break;}
                uint64_t next=std::min<uint64_t>(stop,uint64_t(u.first)+u.count);
                if(next<=x){++k;continue;}latencies.insert(latencies.end(),(size_t)(next-x),ms(n.h.qpc-u.t));x=next;++k;
            }
            if(x!=stop)++unmatchedTiming;
        }else ++unmatchedTiming;
        bool fullyInside=(a==s.first&&b==s.last);
        if(fullyInside){blocks.push_back(double(n.h.total/ALIGN));if(prev){dt=ms(n.h.qpc-prev);if(dt<=0)++unmatchedTiming;else intervals.push_back(dt);}prev=n.h.qpc;}
        f<<n.h.seq<<','<<n.h.qpc<<','<<n.h.total/ALIGN<<','<<b-a<<','<<idx<<','<<dt<<','<<d<<','<<n.h.flags<<'\n';
    }
    // Timing jitter is scheduling variation, not DAC clock jitter. Retain every interval.
    if(!intervals.empty()){
        double sum=0,ss=0;std::vector<double> absJitter;absJitter.reserve(intervals.size());
        for(double x:intervals){sum+=x;absJitter.push_back(std::abs(x-nominalMs));if(x>2*nominalMs)++r.gapOver2Periods;}
        r.intervalMean=sum/intervals.size();for(double x:intervals){double d=x-r.intervalMean;ss+=d*d;}
        r.intervalSD=std::sqrt(ss/intervals.size());r.jitter=stats(std::move(absJitter));
    }
    r.block=stats(std::move(blocks));r.interval=stats(std::move(intervals));r.latency=stats(std::move(latencies));
    r.pass=r.matched==count&&!r.bad&&!r.missing&&!r.outside&&!r.seqgaps&&!r.malformed&&!r.lost&&!r.flagged&&!unmatchedTiming&&r.block.min>0&&r.interval.min>0;
    if(!r.pass)r.reason="exactness/trace/continuity gate failed or no native event evidence";
    return r;
}
static WAVEFORMATEXTENSIBLE fmt(){WAVEFORMATEXTENSIBLE w{};w.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;w.Format.nChannels=2;w.Format.nSamplesPerSec=FS;w.Format.wBitsPerSample=16;w.Format.nBlockAlign=ALIGN;w.Format.nAvgBytesPerSec=FS*ALIGN;w.Format.cbSize=22;w.Samples.wValidBitsPerSample=16;w.dwChannelMask=3;w.SubFormat=PCM_GUID;return w;}
static ComPtr<IAudioClient> activate(IMMDevice* dev){ComPtr<IAudioClient> c;hr(dev->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient");return c;}
struct Opened{ComPtr<IAudioClient> c;UINT32 n;double period;};
static Opened open(IMMDevice* dev,REFERENCE_TIME requested){
    auto w=fmt();WAVEFORMATEX plain=w.Format;plain.wFormatTag=WAVE_FORMAT_PCM;plain.cbSize=0;
    auto c=activate(dev);WAVEFORMATEX* use=&w.Format;HRESULT h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);
    if(h!=S_OK){use=&plain;h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);if(h!=S_OK)throw std::runtime_error("48 kHz PCM16 stereo exclusive unsupported");}
    h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
    if(h==AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED){UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize alignment");requested=(REFERENCE_TIME)llround(10000000.0*n/FS);c=activate(dev);h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);}
    hr(h,"Initialize exclusive/event");UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize");if(!n||n>FS)throw std::runtime_error("unexpected buffer size");return {c,n,1000.0*n/FS};
}
// Scheduling changes are scoped to this sender thread only.
struct Scheduling {
    HANDLE mm=nullptr; DWORD_PTR oldMask=0;
    ~Scheduling(){if(mm)AvRevertMmThreadCharacteristics(mm);if(oldMask)SetThreadAffinityMask(GetCurrentThread(),oldMask);}
    void enter(bool pin){
        if(pin){
            if(GetActiveProcessorGroupCount()!=1)throw std::runtime_error("affinity test requires single processor group");
            DWORD_PTR allowed=0,system=0;
            if(!GetProcessAffinityMask(GetCurrentProcess(),&allowed,&system))throw std::runtime_error("GetProcessAffinityMask failed");
            DWORD_PTR chosen=0; int cpu=-1;
            for(int i=(int)(sizeof(DWORD_PTR)*8)-1;i>=1;--i){DWORD_PTR bit=(DWORD_PTR(1)<<i);if(allowed&bit){chosen=bit;cpu=i;break;}}
            if(!chosen)throw std::runtime_error("no permitted nonzero logical CPU");
            oldMask=SetThreadAffinityMask(GetCurrentThread(),chosen);
            if(!oldMask)throw std::runtime_error("SetThreadAffinityMask failed");
            std::cout<<"  AFFINITY_LOGICAL_CPU="<<cpu<<" (not an isolated core)"<<std::endl;
        }else std::cout<<"  AFFINITY=unchanged"<<std::endl;
        DWORD task=0;mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        if(!mm)throw std::runtime_error("MMCSS Pro Audio registration failed: "+std::to_string(GetLastError()));
        if(!AvSetMmThreadPriority(mm,AVRT_PRIORITY_CRITICAL))throw std::runtime_error("MMCSS Critical priority failed: "+std::to_string(GetLastError()));
    }
};
struct Progress {
    std::atomic<UINT32> submitted{0}; std::mutex m; std::condition_variable cv; bool done=false; std::thread worker;
    explicit Progress(UINT32 seconds){if(seconds>=60)worker=std::thread([this,seconds](){
        std::unique_lock<std::mutex> lk(m);
        while(!cv.wait_for(lk,std::chrono::seconds(10),[this]{return done;})){
            auto n=submitted.load(std::memory_order_relaxed);lk.unlock();
            std::cout<<"  PCM_SUBMITTED "<<double(n)/FS<<" / "<<seconds<<" seconds"<<std::endl;lk.lock();
        }
    });}
    ~Progress(){ {std::lock_guard<std::mutex> lk(m);done=true;}cv.notify_one();if(worker.joinable())worker.join(); }
};
static void senderStats(const std::vector<Submit>& subs,double nominal,const fs::path& path){
    std::vector<double> intervals,jit,wake,release,fill;
    // Exclude the first prefill-to-running interval from steady-state cadence.
    for(size_t i=0;i<subs.size();++i){auto& u=subs[i];
        if(i>=2){double x=ms(u.t-subs[i-1].t);intervals.push_back(x);jit.push_back(std::abs(x-nominal));}
        if(u.ready){wake.push_back(ms(u.t-u.ready));fill.push_back(ms(u.t-u.getStart));}
        release.push_back(ms(u.after-u.t));
    }
    std::ofstream f(fs::path(path.wstring()+L"_sender_stats.csv"));if(!f)throw std::runtime_error("cannot write sender stats");
    f<<"metric,count,min_ms,p50_ms,p95_ms,p99_ms,max_ms\n"<<std::fixed<<std::setprecision(6);
    auto emit=[&](const char* name,const std::vector<double>& data){auto t=stats(data);f<<name<<','<<data.size()<<','<<t.min<<','<<t.p50<<','<<t.p95<<','<<t.p99<<','<<t.max<<'\n';return t;};
    auto i=emit("submit_interval",intervals),j=emit("submit_abs_nominal_jitter",jit),w=emit("wake_to_submit",wake),r=emit("release_buffer_duration",release);emit("getbuffer_and_fill",fill);
    std::cout<<"  SENDER_TIMING interval_p50_ms="<<i.p50<<" jitter_p99_ms="<<j.p99<<" jitter_max_ms="<<j.max<<" wake_to_submit_p99_ms="<<w.p99<<" release_p99_ms="<<r.p99<<std::endl;
}

static bool dualAnalyze(const Capture& c,const std::vector<Submit>& subs,UINT32 total,uint32_t seed,uint64_t lost,const fs::path& path){
    std::ofstream f(fs::path(path.wstring()+L"_dual_packets.csv"));if(!f)throw std::runtime_error("dual CSV open failed");
    f<<"seq,qpc,kind,packet,packet_count,current_before,current_after,status,flags,snapshot_bytes,expected_signal_frames,matched_signal_frames,zero_padding_errors,timer_seq,glitch_adjust_hns,slot,submit_begin_qpc,submit_return_qpc,acq_minus_submit_begin_ms,classification\n";
    const uint32_t packetFrames=49, signalPackets=(total+48)/49;
    uint64_t submitCalls=0,timerCalls=0,rejectedSignal=0,accepted=0,rejected=0,missingSnapshot=0,changed=0,wrong=0,timerWrong=0,duplicate=0,timerDuplicate=0,seqGap=0,unlinked=0,modeMismatch=0,tailErrors=0;
    uint64_t matchedFrames=0,timerMatchedFrames=0;std::map<uint32_t,int> seen,timerSeen;std::map<uint32_t,bool> submitExact,timerExact;std::map<uint32_t,int> rejectById;std::vector<double> intervals,jit,submitLat;int64_t prev=0;uint64_t last=0;
    for(auto& kv:c.observations){auto& ob=kv.second;auto& h=ob.h;if(last&&h.seq!=last+1)seqGap+=h.seq-last-1;last=h.seq;
        bool signal=h.packet<signalPackets;uint32_t n=signal?std::min(packetFrames,total-h.packet*packetFrames):0;
        bool goodMode=h.packetCount==2;if(!goodMode)++modeMismatch;
        std::string cls;const std::vector<BYTE>* bytes=nullptr;uint32_t match=0,padBad=0;
        if(h.kind==1){
            ++submitCalls;
            if(h.status){++rejected;if(signal){++rejectedSignal;++rejectById[h.packet];}cls="rejected";}
            else if(h.before!=h.after){++changed;cls="current_changed_during_snapshot";}
            else if(!goodMode||h.flags||h.bytes!=196){++missingSnapshot;cls="snapshot_unavailable";}
            else {bytes=&ob.bytes;cls="submitted";if(signal){++accepted;if(++seen[h.packet]>1)++duplicate;if(prev&&h.packet>1){double dt=ms(h.qpc-prev);if(dt>0){intervals.push_back(dt);jit.push_back(std::abs(dt-49.0/48.0));}}prev=h.qpc;}}
        } else {
            ++timerCalls;
            auto it=c.ev.find(h.timerSeq);if(it==c.ev.end()||it->second.h.qpc!=h.qpc||it->second.bytes.size()!=196){++unlinked;cls="timer_link_missing";}
            else {bytes=&it->second.bytes;cls="timer";if(signal&&++timerSeen[h.packet]>1)++timerDuplicate;}
        }
        if(bytes){for(uint32_t j=0;j<49;++j){uint32_t v;memcpy(&v,bytes->data()+j*4,4);if(j<n){if(v==token(h.packet*49+j,seed))++match;}else if(v)++padBad;}
            if(h.kind==1){if(signal){matchedFrames+=match;wrong+=n-match;submitExact[h.packet]=(match==n&&padBad==0);if(h.packet<subs.size())submitLat.push_back(ms(h.qpc-subs[h.packet].t));}tailErrors+=padBad;}else if(signal){timerMatchedFrames+=match;timerWrong+=n-match;timerExact[h.packet]=(match==n&&padBad==0);}}
        f<<h.seq<<','<<h.qpc<<','<<h.kind<<','<<h.packet<<','<<h.packetCount<<','<<h.before<<','<<h.after<<','<<h.status<<','<<h.flags<<','<<h.bytes<<','<<n<<','<<match<<','<<padBad<<','<<h.timerSeq<<','<<h.glitchAdjust<<','<<(h.packetCount?h.packet%h.packetCount:0)<<',';
        if(h.packet<subs.size()){auto& u=subs[h.packet];f<<u.t<<','<<u.after<<','<<ms(h.qpc-u.t);}else f<<",,";f<<','<<cls<<'\n';
    }
    uint64_t timerBadSubmitExact=0,timerBadSubmitWrong=0,timerBadSubmitRejected=0,timerBadSubmitUnavailable=0;
    for(auto& x:timerExact)if(!x.second){auto y=submitExact.find(x.first);if(y!=submitExact.end()){if(y->second)++timerBadSubmitExact;else ++timerBadSubmitWrong;}else if(rejectById.count(x.first))++timerBadSubmitRejected;else ++timerBadSubmitUnavailable;}
    auto ti=stats(intervals),tj=stats(jit),tl=stats(submitLat);
    std::cout<<"DUAL observations="<<c.observations.size()<<" submit_calls="<<submitCalls<<" timer_calls="<<timerCalls<<" packet_count_mismatch="<<modeMismatch<<" trace_lost="<<lost<<" malformed="<<c.malformed<<" observation_seq_gaps="<<seqGap<<" timer_unlinked="<<unlinked<<std::endl;
    std::cout<<"SUBMIT expected_signal_packets="<<signalPackets<<" accepted_signal_packets="<<accepted<<" unique_signal_packets="<<seen.size()<<" rejected_signal="<<rejectedSignal<<" rejected_all="<<rejected<<" snapshot_unavailable="<<missingSnapshot<<" current_changed="<<changed<<" duplicate="<<duplicate<<" matched_frames="<<matchedFrames<<" wrong_observed_frames="<<wrong<<" zero_padding_errors="<<tailErrors<<" interval_p50_ms="<<ti.p50<<" interval_p99_ms="<<ti.p99<<" interval_max_ms="<<ti.max<<" jitter_p99_ms="<<tj.p99<<" submit_to_callback_min_ms="<<tl.min<<" submit_to_callback_p50_ms="<<tl.p50<<" submit_to_callback_p99_ms="<<tl.p99<<std::endl;
    std::cout<<"TIMER unique_signal_packets="<<timerSeen.size()<<" duplicate="<<timerDuplicate<<" matched_frames="<<timerMatchedFrames<<" wrong_observed_frames="<<timerWrong<<" expected_frames="<<total<<std::endl;
    std::cout<<"TIMER_BAD_CORRELATION submit_exact="<<timerBadSubmitExact<<" submit_wrong="<<timerBadSubmitWrong<<" submit_rejected="<<timerBadSubmitRejected<<" submit_unavailable="<<timerBadSubmitUnavailable<<std::endl;
    bool valid=submitCalls>0&&timerCalls>0&&timerCalls==c.ev.size()&&!lost&&!c.malformed&&!seqGap&&!unlinked&&!modeMismatch;
    std::cout<<"DUAL_STATUS="<<(valid?"OBSERVATION_COMPLETE_NOT_PRODUCT_PASS":"HOLD_INVALID_EVIDENCE")<<std::endl;
    return valid;
}

// R10: keep the old dual analysis, but independently join actual sender windows.
// Report the pre-roll separately; no ID-based latency inference for mismatched IDs.
static bool clockAnalyze(const Capture& c,const std::vector<Submit>& subs,UINT32 total,const fs::path& path){
    std::vector<const Obs*> calls,timers;
    for(const auto& kv:c.observations){const auto& h=kv.second.h;if(h.kind==1)calls.push_back(&h);else if(h.kind==2 && h.packet<(total+48)/49)timers.push_back(&h);}
    auto byQpc=[](const Obs* a,const Obs* b){return a->qpc<b->qpc;};
    std::sort(calls.begin(),calls.end(),byQpc);std::sort(timers.begin(),timers.end(),byQpc);
    std::ofstream f(fs::path(path.wstring()+L"_clock_join.csv"));if(!f)throw std::runtime_error("clock CSV open failed");
    f<<"user_packet,callback_count,callback_packet,status,callback_qpc,submit_qpc,return_qpc,id_delta\n";
    uint64_t windowBad=0,inStreamIdBad=0,rejected=0,prerollIdBad=0;
    for(const auto& u:subs){
        auto a=std::lower_bound(calls.begin(),calls.end(),u.t,[](const Obs* h,LONGLONG q){return h->qpc<q;});
        auto b=std::upper_bound(a,calls.end(),u.after,[](LONGLONG q,const Obs* h){return q<h->qpc;});
        uint32_t id=u.first/49;size_t n=(size_t)(b-a);
        f<<id<<','<<n<<',';
        if(n!=1){++windowBad;f<<",,,"<<u.t<<','<<u.after<<",\n";continue;}
        const Obs& h=**a;int64_t delta=(int64_t)h.packet-id;
        if(h.status)++rejected;
        if(delta){if(id==0)++prerollIdBad;else ++inStreamIdBad;}
        f<<h.packet<<','<<h.status<<','<<h.qpc<<','<<u.t<<','<<u.after<<','<<delta<<'\n';
    }
    const double T=49.0/48.0;std::vector<double> intervals,phase;
    uint64_t idDiscontinuity=0,shortIntervals=0,over2=0,adjustChanges=0;
    if(!timers.empty())for(size_t i=0;i<timers.size();++i){
        const auto& h=*timers[i];phase.push_back(ms(h.qpc-timers.front()->qpc)-double(i)*T);
        if(i){const auto& p=*timers[i-1];double dt=ms(h.qpc-p.qpc);intervals.push_back(dt);
            if(h.packet!=p.packet+1)++idDiscontinuity;if(dt<0.75*T)++shortIntervals;if(dt>2*T)++over2;if(h.glitchAdjust!=p.glitchAdjust)++adjustChanges;}
    }
    const double elapsed=timers.size()>1?ms(timers.back()->qpc-timers.front()->qpc):0;
    const double nominal=timers.size()>1?(timers.size()-1)*T:0;
    const double rate=elapsed>0?double(timers.size()-1)*49.0*1000.0/elapsed:0;
    const double ppm=elapsed>0?(rate/FS-1.0)*1e6:0;
    auto iv=stats(intervals),ph=stats(phase);
    std::cout<<"R10_CLOCK signal_timer_packets="<<timers.size()<<" id_discontinuity="<<idDiscontinuity<<" timer_interval_min_ms="<<iv.min<<" timer_interval_p99_ms="<<iv.p99<<" timer_interval_max_ms="<<iv.max<<" intervals_below_0.75T="<<shortIntervals<<" gaps_over_2T="<<over2<<" glitch_adjust_changes="<<adjustChanges<<" elapsed_ms="<<elapsed<<" nominal_ms="<<nominal<<" drift_ms="<<(elapsed-nominal)<<" effective_rate_hz="<<rate<<" rate_error_ppm="<<ppm<<" phase_min_ms="<<ph.min<<" phase_max_ms="<<ph.max<<std::endl;
    std::cout<<"R10_IDENTITY user_signal_packets="<<subs.size()<<" callback_window_bad="<<windowBad<<" preroll_id_offset="<<prerollIdBad<<" in_stream_id_offset="<<inStreamIdBad<<" rejected_signal="<<rejected<<std::endl;
    // An observation is not a product PASS. Pre-roll ID discrepancy remains reported separately.
    // Drift and jitter values are reported, not hidden by adjusting the clock or inserting PCM.
    return timers.size()==(total+48)/49 && !idDiscontinuity && !windowBad && !inStreamIdBad && !rejected && !shortIntervals && !over2 && !adjustChanges;
}
// R10: actual completion timing, distinct from ProcessPacket observation timing.
static bool completionAnalyze(const Capture& c,UINT32 total,const fs::path& path){
    std::ofstream f(fs::path(path.wstring()+L"_completion_clock.csv"));if(!f)throw std::runtime_error("completion clock CSV open failed");
    f<<"packet,deadline_hns,target_hns,arm_qpc,wait_hns,entry_qpc,completed_qpc,wake_excess_ms,entry_to_complete_ms,prev_complete_to_arm_ms,completion_interval_ms,completion_phase_ms\n"<<std::fixed<<std::setprecision(6);
    const uint32_t expected=(total+48)/49;const double T=49.0/48.0;
    std::vector<double> wake,processing,rearm,intervals,jitter,phase;
    const ClockRecord* prev=nullptr;uint64_t gaps=0,shorts=0,longs=0;
    double elapsed=0;
    for(uint32_t i=0;i<expected;++i){
        auto it=c.clocks.find(i);if(it==c.clocks.end()){++gaps;prev=nullptr;continue;}
        const auto& h=it->second;
        const double w=ms(h.entryQpc-h.armQpc)-double(h.waitHns)/10000.0;
        const double p=ms(h.completedQpc-h.entryQpc);
        const double ph=ms(h.completedQpc)-double(h.deadlineHns)/10000.0;
        wake.push_back(w);processing.push_back(p);phase.push_back(ph);
        f<<i<<','<<h.deadlineHns<<','<<h.targetHns<<','<<h.armQpc<<','<<h.waitHns<<','<<h.entryQpc<<','<<h.completedQpc<<','<<w<<','<<p<<',';
        if(prev){
            const double a=ms(h.armQpc-prev->completedQpc),dt=ms(h.completedQpc-prev->completedQpc);
            rearm.push_back(a);intervals.push_back(dt);jitter.push_back(std::abs(dt-T));elapsed+=dt;
            if(a<0||dt<=0)++gaps;if(dt<0.75*T)++shorts;if(dt>2*T)++longs;
            f<<a<<','<<dt;
        }else f<<',';
        f<<','<<ph<<'\n';prev=&h;
    }
    const double nominal=double(expected-1)*T,rate=elapsed>0?double(expected-1)*49.0*1000.0/elapsed:0;
    const auto w=stats(wake),p=stats(processing),a=stats(rearm),iv=stats(intervals),j=stats(jitter),ph=stats(phase);
    std::cout<<"R10_COMPLETION records="<<phase.size()<<" missing_or_order_bad="<<gaps<<" short_intervals="<<shorts<<" long_intervals="<<longs
             <<" wake_excess_p50_ms="<<w.p50<<" wake_excess_p99_ms="<<w.p99<<" wake_excess_max_ms="<<w.max
             <<" processing_p50_ms="<<p.p50<<" processing_p99_ms="<<p.p99<<" rearm_p50_ms="<<a.p50<<" rearm_p99_ms="<<a.p99
             <<" completion_interval_min_ms="<<iv.min<<" completion_interval_p99_ms="<<iv.p99<<" completion_interval_max_ms="<<iv.max<<" completion_jitter_p99_ms="<<j.p99
             <<" elapsed_ms="<<elapsed<<" nominal_ms="<<nominal<<" drift_ms="<<elapsed-nominal<<" effective_rate_hz="<<rate<<" rate_error_ppm="<<(rate/FS-1.0)*1e6
             <<" phase_min_ms="<<ph.min<<" phase_max_ms="<<ph.max<<std::endl;
    return phase.size()==expected && intervals.size()==expected-1 && !gaps && !shorts && !longs;
}
static Result run(IMMDevice* dev,const GUID& guid,REFERENCE_TIME requested,UINT32 seconds,uint32_t seed,const fs::path& path,bool pin){
    Result r;r.expected=uint64_t(FS)*seconds;try{
        auto o=open(dev,requested);r.buffer=o.n;r.actualPeriod=o.period;if(o.n!=49)throw std::runtime_error("49-frame negotiation changed");
        std::cout<<"  negotiated frames="<<o.n<<" nominal buffer ms="<<o.period<<std::endl;
        Handle e;e.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!e.h)win(GetLastError(),"CreateEvent");
        hr(o.c->SetEventHandle(e.h),"SetEventHandle");ComPtr<IAudioRenderClient> render;hr(o.c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf())),"GetService render");
        const UINT32 total=FS*seconds;
        std::vector<uint32_t> pcm(total);for(UINT32 i=0;i<total;++i)pcm[i]=token(i,seed);
        // Allocate and touch all submission storage before streaming.
        std::vector<Submit> subs((total+o.n-1)/o.n);size_t used=0;UINT32 sent=0;
        fs::path etl=path;etl+=L".etl";fs::path csv=path;csv+=L"_events.csv";
        Trace trace(guid,etl);
        auto packet=[&](bool tail,LONGLONG ready){LONGLONG begin=qpc();BYTE* p=nullptr;hr(render->GetBuffer(o.n,&p),"GetBuffer");UINT32 n=tail?0:std::min(o.n,total-sent);
            if(n)memcpy(p,pcm.data()+sent,size_t(n)*ALIGN);if(n<o.n)memset(p+size_t(n)*ALIGN,0,size_t(o.n-n)*ALIGN);
            LONGLONG t=qpc();hr(render->ReleaseBuffer(o.n,0),"ReleaseBuffer");LONGLONG after=qpc();
            if(n)subs[used++]={sent,n,t,after,ready,begin};sent+=n;
        };
        auto wait=[&](){DWORD w=WaitForSingleObject(e.h,3000);LONGLONG ready=qpc();if(w!=WAIT_OBJECT_0)throw std::runtime_error("render event timeout/failure");return ready;};
        bool started=false;
        {
            Progress progress(seconds);Scheduling scheduling;
            std::cout<<"  MMCSS=Pro Audio / Critical (required; failure aborts)"<<std::endl;
            scheduling.enter(pin);
            try{
                packet(false,0);hr(o.c->Start(),"Start");started=true;
                while(sent<total){auto ready=wait();packet(false,ready);if(seconds>=60)progress.submitted.store(sent,std::memory_order_relaxed);}
                for(int k=0;k<2;++k){auto ready=wait();packet(true,ready);}wait();hr(o.c->Stop(),"Stop");started=false;
            }catch(...){if(started)o.c->Stop();throw;}
        }
        if(seconds>=60)std::cout<<"  PCM_SUBMITTED "<<double(sent)/FS<<" / "<<seconds<<" seconds (complete)"<<std::endl;
        o.c->Reset();render.Reset();o.c.Reset();trace.stop();subs.resize(used);
        std::ofstream sf(fs::path(path.wstring()+L"_submissions.csv"));if(!sf)throw std::runtime_error("cannot write submission CSV");
        sf<<"seed,qpc_frequency,first_frame,frame_count,submit_qpc,release_return_qpc,event_wake_qpc,getbuffer_begin_qpc\n";for(const auto& sub:subs)sf<<seed<<','<<freq<<','<<sub.first<<','<<sub.count<<','<<sub.t<<','<<sub.after<<','<<sub.ready<<','<<sub.getStart<<'\n';sf.close();
        senderStats(subs,o.period,path);
        std::cout<<"  Submission finished; reading ETL and checking exact PCM..."<<std::endl;auto captured=readTrace(guid,etl);r=analyze(captured,subs,total,seed,trace.lost,csv,o.period);r.buffer=o.n;r.actualPeriod=o.period;if(!dualAnalyze(captured,subs,total,seed,trace.lost,path)){r.pass=false;r.reason="dual observation invalid";}else { const bool identityOk=clockAnalyze(captured,subs,total,path); const bool completionOk=completionAnalyze(captured,total,path); if(!identityOk||!completionOk){r.pass=false;r.reason="identity/clock/completion continuity gate failed";} }
    }catch(const std::exception& e){r.reason=e.what();}
    return r;
}
static void row(std::ofstream& f,const char* id,const char* stage,int request,UINT32 seconds,const Result& r){
    f<<id<<','<<stage<<','<<request<<','<<seconds<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<r.buffer<<','<<r.actualPeriod<<','<<r.expected<<','<<r.matched<<','<<r.missing<<','<<r.bad<<','<<r.outside<<','<<r.seqgaps<<','<<r.malformed<<','<<r.lost<<','<<r.flagged<<','<<r.events<<','<<r.initial<<','<<r.block.min<<','<<r.block.p50<<','<<r.block.max<<','<<r.interval.min<<','<<r.interval.p50<<','<<r.interval.p95<<','<<r.interval.p99<<','<<r.interval.max<<','<<r.latency.min<<','<<r.latency.p50<<','<<r.latency.p95<<','<<r.latency.p99<<','<<r.latency.max<<','<<r.intervalMean<<','<<r.intervalSD<<','<<r.jitter.p95<<','<<r.jitter.p99<<','<<r.jitter.max<<','<<r.gapOver2Periods<<",\""<<r.reason<<"\"\n";f.flush();
    std::cout<<id<<' '<<stage<<" requested_100ns="<<request<<" status="<<(r.pass?"PASS":"HOLD_OR_FAIL")<<" expected="<<r.expected<<" matched="<<r.matched<<" native_min_frames="<<r.block.min<<" initial_ms="<<r.initial<<" T01_min_ms="<<r.latency.min<<" recurring_p50_ms="<<r.interval.p50<<" max_gap_ms="<<r.interval.max<<" jitter_p99_ms="<<r.jitter.p99<<" T01_p99_ms="<<r.latency.p99<<" gaps_over_2_periods="<<r.gapOver2Periods<<" trace_lost="<<r.lost<<" reason="<<r.reason<<std::endl;
}
static std::string utf8(const std::wstring& v){if(v.empty())return {};int n=WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0,nullptr,nullptr);if(n<=0)return {};std::string s(n,0);WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),s.data(),n,nullptr,nullptr);return s;}
static std::wstring lower(std::wstring v){for(auto& c:v)c=(wchar_t)towlower(c);return v;}
int wmain(int argc,wchar_t** argv){
    if(argc!=2){std::cerr<<"usage: SdLabTest.exe output_folder\n";return 2;}
    HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(com))return 2;
    int result=0;try{
        LARGE_INTEGER q;QueryPerformanceFrequency(&q);freq=q.QuadPart;fs::path dir=argv[1];fs::create_directories(dir);
        ComPtr<IMMDeviceEnumerator> en;hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"MMDeviceEnumerator");
        ComPtr<IMMDeviceCollection> coll;hr(en->EnumAudioEndpoints(eRender,DEVICE_STATEMASK_ALL,coll.GetAddressOf()),"enumerate render endpoints");UINT n=0;hr(coll->GetCount(&n),"GetCount");
        std::vector<ComPtr<IMMDevice>> devs[2];std::ofstream endpointFile(dir/L"Endpoints.txt");
        for(UINT i=0;i<n;++i){ComPtr<IMMDevice> d;hr(coll->Item(i,d.GetAddressOf()),"endpoint item");DWORD state=0;d->GetState(&state);ComPtr<IPropertyStore> props;PROPVARIANT v;PropVariantInit(&v);std::wstring name;
            if(SUCCEEDED(d->OpenPropertyStore(STGM_READ,props.GetAddressOf()))&&SUCCEEDED(props->GetValue(PKEY_Device_FriendlyName,&v))&&v.vt==VT_LPWSTR&&v.pwszVal)name=v.pwszVal;PropVariantClear(&v);
            LPWSTR pid=nullptr;d->GetId(&pid);std::wstring eid=pid?pid:L"";CoTaskMemFree(pid);
            endpointFile<<state<<" "<<utf8(name)<<" "<<utf8(eid)<<"\n";
            auto l=lower(name);if(state==DEVICE_STATE_ACTIVE){if(l.find(L"simple audio sample")!=std::wstring::npos)devs[0].push_back(d);if(l.find(L"audiocodec")!=std::wstring::npos)devs[1].push_back(d);}
        }
        std::ofstream report(dir/L"Results.csv");if(!report)throw std::runtime_error("cannot create results CSV");
        report<<"candidate,stage,requested_period_100ns,seconds,status,allocated_frames,allocated_buffer_ms,expected_frames,matched_frames,missing_tail_frames,wrong_position_frames,nonzero_outside_frames,sequence_gaps,malformed_events,trace_loss,flagged_events,native_events,initial_acquisition_ms,native_block_min_frames,native_block_p50_frames,native_block_max_frames,recurring_min_ms,recurring_p50_ms,recurring_p95_ms,recurring_p99_ms,recurring_max_ms,T01_min_ms,T01_p50_ms,T01_p95_ms,T01_p99_ms,T01_max_ms,recurring_mean_ms,recurring_sd_ms,abs_nominal_jitter_p95_ms,abs_nominal_jitter_p99_ms,abs_nominal_jitter_max_ms,gaps_over_2_nominal_periods,reason\n"<<std::fixed<<std::setprecision(6);
        const char* id="E02";const GUID& g=G2;const int frames=49;const REFERENCE_TIME period=(REFERENCE_TIME)llround(10000000.0*frames/FS);
        if(devs[1].size()!=1)throw std::runtime_error("E02 requires exactly one active matching render endpoint");
        auto d=devs[1][0];{auto c=activate(d.Get());REFERENCE_TIME def=0,mn=0;hr(c->GetDevicePeriod(&def,&mn),"GetDevicePeriod");std::cout<<"E02 reported_min_period_100ns="<<mn<<std::endl;}
        {auto o=open(d.Get(),period);if(o.n!=frames)throw std::runtime_error("49 frame exact negotiation failed");}
        std::cout<<"E02 R10 completion-anchored clock 49 frames / 10 seconds / one trial; completion floor=0.8T"<<std::endl;
        auto r=run(d.Get(),g,period,10,0xa5a5a5a5u^(uint32_t)(10011)*0x01020305u,dir/L"E02_49_R10_r1",false);
        row(report,id,"completion_clock_probe",(int)period,10,r);
        if(r.buffer!=49||!r.events||r.lost||r.malformed||r.reason=="dual observation invalid"||!fs::exists(dir/L"E02_49_R10_r1_dual_packets.csv"))result=2;
        if(result!=2 && !r.pass)result=1;
        std::cout<<"R10_PROBE="<<(result==2?"HOLD_INVALID_EVIDENCE":(r.pass?"PCM_CONTINUITY_PASS_CLOCK_REVIEW":"FAIL"))<<"; jitter/drift require review; no 60-second or product approval"<<std::endl;
        std::cout<<"RESULT_FOLDER="<<utf8(dir.wstring())<<std::endl;
    }catch(const std::exception& e){std::cerr<<"FATAL: "<<e.what()<<std::endl;result=2;}
    CoUninitialize();return result;
}

'@
[IO.File]::WriteAllText((Join-Path $run 'SdLabTest.cpp'), $source, (New-Object Text.UTF8Encoding($false)))
$batch = @"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE SdLabTest.cpp /Fe:SdLabTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
[IO.File]::WriteAllText((Join-Path $run 'build.cmd'), $batch, [Text.Encoding]::ASCII)
Push-Location $run
try {
    Write-Host "`n=== COMMON TEST TOOL BUILD ==="
    & $env:ComSpec /d /c build.cmd
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path '.\SdLabTest.exe')) { throw 'Common test tool build failed' }

    $attempted = $false
    try {
        $attempted = $true
        Write-Host "`n=== INSTALL R10 E02 ONLY ==="
        Checked $devcon @('update',"$work\E02\AudioCodec.inf",'ROOT\AudioCodec')
        Checked $devcon @('status','ROOT\AudioCodec')
        Start-Sleep -Seconds 3
        & .\SdLabTest.exe $run | Tee-Object -FilePath (Join-Path $run 'Console.txt')
        $code = $LASTEXITCODE
        if (Test-Path '.\Results.csv') { Get-Content '.\Results.csv' }
        Write-Host "TEST_EXIT=$code"
    } finally {
        if ($attempted) {
            Write-Host "`n=== RESTORE PRIOR E02 1MS DRIVER ==="
            Checked $devcon @('update',"$previous\E02\AudioCodec.inf",'ROOT\AudioCodec')
            Checked $devcon @('status','ROOT\AudioCodec')
            Write-Host 'Prior package reinstalled; baseline pointer unchanged. 67-frame runtime retest not performed.'
        }
    }
    Write-Host "RESULT_FOLDER=$run"
    Write-Host 'No E01, boot, registry, system timer policy, or security changes. Keep ETL, completion/clock/dual CSV, build log, patch and hashes.'
} finally { Pop-Location }
