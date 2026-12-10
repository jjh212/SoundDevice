# Prepare a new, isolated source copy from the pinned local Cableloom checkout.
# No install, no certificate trust or security changes. Existing checkout untouched.
param([Parameter(Mandatory=$true)][string]$SourceRoot,[Parameter(Mandatory=$true)][string]$Destination,[switch]$Declare1ms)
$ErrorActionPreference='Stop'
$sha='58f72a6abc0aec3672561c4c81c6618344f64643'
if ((& git -C $SourceRoot rev-parse HEAD).Trim() -ne $sha) { throw 'Pinned Cableloom revision mismatch' }
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect source' }
if (Test-Path -LiteralPath $Destination) { throw 'Destination exists; no overwrite' }
New-Item -ItemType Directory -Path $Destination | Out-Null
$zip=Join-Path $Destination 'Original.zip'
& git -C $SourceRoot archive --format=zip --output=$zip $sha
if ($LASTEXITCODE -ne 0) { throw 'git archive failed' }
$work=Join-Path $Destination 'Source'
Expand-Archive -LiteralPath $zip -DestinationPath $work
function Patch([string]$file,[string]$from,[string]$to) {
    $p=Join-Path $work $file
    $s=[IO.File]::ReadAllText($p).Replace("`r`n","`n")
    if ([regex]::Matches($s,[regex]::Escape($from)).Count -ne 1) { throw "Missing/ambiguous anchor: $file" }
    [IO.File]::WriteAllText($p,$s.Replace($from,$to),(New-Object Text.UTF8Encoding($false)))
}
$h=@'
#include "cableloom.hpp"
#include <evntprov.h>
static const GUID SdLabGuid={0xd5014713,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x03}};
static REGHANDLE SdLabHandle=0;
static volatile LONG64 SdLabSequence=0;
static const EVENT_DESCRIPTOR SdLabData={1,0,0,4,0,0,1};
static const EVENT_DESCRIPTOR SdLabSkip={2,0,0,4,0,0,1};
void SdLabRegister(){(void)EtwRegister(&SdLabGuid,nullptr,nullptr,&SdLabHandle);}
void SdLabUnregister(){if(SdLabHandle){EtwUnregister(SdLabHandle);SdLabHandle=0;}}
static bool SdLabEnabled(){return SdLabHandle&&EtwEventEnabled(SdLabHandle,&SdLabData);}
static void SdLabTrace(const UCHAR* data,ULONG bytes,LONGLONG qpc){
    struct Head{ULONGLONG seq;LONGLONG qpc;ULONG total,offset,bytes,flags;};
    static_assert(sizeof(Head)==32,"ETW payload");
    Head h={(ULONGLONG)InterlockedIncrement64(&SdLabSequence),qpc,bytes,0,bytes,0};
    EVENT_DATA_DESCRIPTOR d[2]={};
    d[0].Ptr=(ULONGLONG)(ULONG_PTR)&h;d[0].Size=sizeof(h);
    d[1].Ptr=(ULONGLONG)(ULONG_PTR)data;d[1].Size=bytes;
    (void)EtwWrite(SdLabHandle,&SdLabData,nullptr,2,d);
}
static void SdLabSkipped(ULONGLONG elapsed){
    if(!SdLabHandle||!EtwEventEnabled(SdLabHandle,&SdLabSkip))return;
    EVENT_DATA_DESCRIPTOR d={};d.Ptr=(ULONGLONG)(ULONG_PTR)&elapsed;d.Size=sizeof(elapsed);
    (void)EtwWrite(SdLabHandle,&SdLabSkip,nullptr,1,&d);
}
'@
Patch 'driver/adapter.cpp' '#include "cableloom.hpp"' $h
Patch 'driver/adapter.cpp' '    if (elapsed > limit) {' @'
    // Observation only; no change to timer, position, queue, or acquisition decisions.
    const bool sdTrace=r&&render->bits==16&&elapsed<=limit&&SdLabEnabled();
    UCHAR sdData[480*4];
    ULONG sdBytes=0; LONGLONG sdQpc=0;
    if (elapsed > limit) {
        if(r) SdLabSkipped(elapsed);
'@
Patch 'driver/adapter.cpp' '                if (queue_.push(frame)) ++stats_.overrun_frames;' @'
                if(sdTrace){
                    if(i+1==elapsed)sdQpc=KeQueryPerformanceCounter(nullptr).QuadPart;
                    cableloom::encode(sdData+sdBytes,16,frame);
                    sdBytes+=4;
                }
                if (queue_.push(frame)) ++stats_.overrun_frames;
'@
Patch 'driver/adapter.cpp' '    if (r) render->notify(rp);' @'
    if(sdTrace&&sdBytes)SdLabTrace(sdData,sdBytes,sdQpc);
    if (r) render->notify(rp);
'@
Patch 'driver/driver.cpp' 'extern void InitializeDescriptors();' @'
extern void InitializeDescriptors();
extern void SdLabRegister();
extern void SdLabUnregister();
'@
Patch 'driver/driver.cpp' 'static VOID Unload(PDRIVER_OBJECT driver) { if (port_unload) port_unload(driver); }' 'static VOID Unload(PDRIVER_OBJECT driver) { if (port_unload) port_unload(driver); SdLabUnregister(); }'
Patch 'driver/driver.cpp' '    port_unload = driver->DriverUnload;' @'
    SdLabRegister();
    port_unload = driver->DriverUnload;
'@
if($Declare1ms){
    # Only the render KSCATEGORY_AUDIO interface, before PcRegisterSubdevice.
    Patch 'driver/driver.cpp' 'static NTSTATUS StartDevice(PDEVICE_OBJECT device, PIRP irp, PRESOURCELIST resources) {' @'
#include <devpropdef.h>
static NTSTATUS SdLabDeclare1ms(PDEVICE_OBJECT device){
    PDEVICE_OBJECT pdo=nullptr;
    NTSTATUS status=PcGetPhysicalDeviceObject(device,&pdo);
    if(!NT_SUCCESS(status))return status;
    UNICODE_STRING name,link={};RtlInitUnicodeString(&name,L"RenderWave");
    const GUID audio={0x6994ad04,0x93ef,0x11d0,{0xa3,0xcc,0x00,0xa0,0xc9,0x22,0x31,0x96}};
    status=IoRegisterDeviceInterface(pdo,&audio,&name,&link);
    if(!NT_SUCCESS(status))return status;
    const DEVPROPKEY key={{0x9404f781,0x7191,0x409b,{0x8b,0x0b,0x80,0xbf,0x6e,0xc2,0x29,0xae}},2};
    const struct {
        KSAUDIO_PACKETSIZE_CONSTRAINTS2 Base;
        KSAUDIO_PACKETSIZE_PROCESSINGMODE_CONSTRAINT Additional[1];
    } constraints={
        {10000,FILE_BYTE_ALIGNMENT,0,2,{{STATIC_AUDIO_SIGNALPROCESSINGMODE_RAW,0,10000}}},
        {{STATIC_AUDIO_SIGNALPROCESSINGMODE_DEFAULT,0,10000}}
    };
    status=IoSetDeviceInterfacePropertyData(&link,&key,0,0,DEVPROP_TYPE_BINARY,sizeof(constraints),&constraints);
    RtlFreeUnicodeString(&link);
    return status;
}
static NTSTATUS StartDevice(PDEVICE_OBJECT device, PIRP irp, PRESOURCELIST resources) {
'@
    Patch 'driver/driver.cpp' '    NTSTATUS status = adapter->start(device);' @'
    NTSTATUS status = adapter->start(device);
    if(NT_SUCCESS(status))status=SdLabDeclare1ms(device);
'@
}
@{Upstream=$sha;Contract=if($Declare1ms){'experimental-1ms'}else{'original'};SourcePath=$work} | ConvertTo-Json | Set-Content (Join-Path $Destination 'SourceIdentity.json') -Encoding UTF8
Write-Host "SOURCE_READY=$work"
