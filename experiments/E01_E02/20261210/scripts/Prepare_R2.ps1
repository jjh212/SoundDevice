# E01/E02: instrument the existing acquisition points, build, sign, install.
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
if ($thumb -ne '4FBA74B65B856551C8AB7639AA7AD75AADAE7360') { throw 'Unexpected certificate' }
if (-not (Test-Path "Cert:\CurrentUser\My\$thumb") -or -not (Test-Path "Cert:\LocalMachine\TrustedPublisher\$thumb")) { throw 'Existing test certificate unavailable' }
if (-not $msbuild -or -not $inf2cat) { throw 'Missing build/sign tools' }
if ((& git -C $src rev-parse HEAD).Trim() -ne 'bc620750290b6bd463a8168ade5e54255ab9cac7') { throw 'Source revision differs' }
if (-not (bcdedit.exe /enum | Select-String 'testsigning\s+Yes')) { throw 'Test signing not enabled' }
function Checked([string]$exe,[string[]]$a) { & $exe @a; if ($LASTEXITCODE -ne 0) { throw "Failed: $exe exit=$LASTEXITCODE" } }
$work = "$root\E01_E02_Acquisition_$(Get-Date -Format yyyyMMdd-HHmmss)"
New-Item -ItemType Directory -Path $work | Out-Null
Set-Content "$root\E01_E02_Latest.txt" $work
$files = @(
 'audio/simpleaudiosample/Source/Main/adapter.cpp',
 'audio/simpleaudiosample/Source/Main/minwavertstream.cpp',
 'audio/simpleaudiosample/Source/Utilities/savedata.h',
 'audio/simpleaudiosample/Source/Utilities/savedata.cpp',
 'audio/Acx/Samples/AudioCodec/Driver/Driver.cpp',
 'audio/Acx/Samples/Common/StreamEngine.cpp',
 'audio/Acx/Samples/Common/SaveData.h',
 'audio/Acx/Samples/Common/SaveData.cpp'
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
'@
$method = @'
    void SdLabTrace(_In_reads_bytes_(count) PBYTE data, ULONG count,
                    ULONGLONG seq, LONGLONG qpc, ULONG total, ULONG offset, ULONG flags);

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
'@
try {
  Patch $files[0] 'typedef void \(\*fnPcDriverUnload\)' ($decl+"`r`n@MATCH@")
  Patch $files[0] 'gPCDriverUnloadRoutine\(DriverObject\);\s*\}' "@MATCH@`r`n    SdLabUnregister();"
  Patch $files[0] 'DriverObject->DriverUnload\s*=\s*DriverUnload;' "@MATCH@`r`n    (void)SdLabRegister();"
  Patch $files[2] '(?m)^class\s+CSaveData\s*\{' ($decl+"`r`n@MATCH@")
  Patch $files[2] '(?m)^\s*void\s+WriteData\s*\(' ("`r`n"+$method+"@MATCH@")
  Patch $files[3] '(?m)^\s*#define SAVEDATA_POOLTAG\s+' ($impl.Replace('@GUID@','0xd5014711,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x01}')+"`r`n@MATCH@")
  Patch $files[1] 'VOID CMiniportWaveRTStream::ReadBytes[\s\S]*?ULONG bufferOffset = m_ullLinearPosition % m_ulDmaBufferSize;' (@'
@MATCH@
    const ULONG sdTotal = ByteDisplacement;
    const LONGLONG sdQpc = KeQueryPerformanceCounter(NULL).QuadPart;
    const ULONGLONG sdSeq = sdTotal ? SdLabNext() : 0;
    const ULONG sdFlags = sdTotal > m_ulDmaBufferSize ? 1u : 0u;
'@)
  Patch $files[1] 'm_SaveData\.WriteData\(m_pDmaBuffer \+ bufferOffset, runWrite\);' (@'
m_SaveData.SdLabTrace(m_pDmaBuffer + bufferOffset, runWrite, sdSeq, sdQpc,
                             sdTotal, sdTotal - ByteDisplacement, sdFlags);
        @MATCH@
'@)
  Patch $files[4] '(?m)^_Use_decl_annotations_\s*\r?\nvoid AudioCodecDriverUnload' ($decl+"`r`n@MATCH@")
  Patch $files[4] 'WPP_CLEANUP\(WdfDriverWdmGetDriverObject\(Driver\)\);' "SdLabUnregister();`r`n    @MATCH@"
  Patch $files[4] 'RETURN_NTSTATUS_IF_FAILED\(AcxDriverInitialize\(driver, &acxCfg\)\);' "@MATCH@`r`n    (void)SdLabRegister();"
  Patch $files[6] '(?m)^class\s+CSaveData\s*\{' ($decl+"`r`n@MATCH@")
  # Keep the original WriteData SAL annotation immediately above WriteData.
  Patch $files[6] '(?m)^\s*__drv_maxIRQL\(DISPATCH_LEVEL\)\s*\r?\n\s*void\s*\r?\n\s*WriteData\(' ("`r`n"+$method+"@MATCH@")
  Patch $files[7] '(?m)^\s*#define SAVEDATA_POOLTAG\s+' ($impl.Replace('@GUID@','0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}')+"`r`n@MATCH@")
  Patch $files[5] 'm_SaveData\.WriteData\(packetBuffer, m_PacketSize\);' (@'
m_SaveData.SdLabTrace(packetBuffer, m_PacketSize, SdLabNext(),
                         KeQueryPerformanceCounter(NULL).QuadPart, m_PacketSize, 0, 0);
    @MATCH@
'@)
  & git -C $src diff -- @files | Out-File "$work\Acquisition.patch" -Encoding utf8
  $env:MSBUILDDISABLENODEREUSE = '1'
  $targets = @(
    @{ ID='E01'; Name='SimpleAudioSample'; Sln='audio/simpleaudiosample/SimpleAudioSample.sln'; Package='audio/simpleaudiosample/x64/Release/package' },
    @{ ID='E02'; Name='AudioCodec'; Sln='audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln'; Package='audio/Acx/Samples/AudioCodec/Driver/x64/Release/AudioCodec' }
  )
  foreach ($t in $targets) {
    $baseline = Join-Path $work ("OriginalPackage_" + $t.ID)
    New-Item -ItemType Directory $baseline | Out-Null
    $originalPack = Join-Path $src $t.Package
    foreach ($ext in @('sys','inf')) { Copy-Item "$originalPack\$($t.Name).$ext" $baseline }
    Write-Host "`n=== $($t.ID) INCREMENTAL BUILD ==="
    Checked $msbuild @((Join-Path $src $t.Sln),'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64','/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off','/p:EnableInf2cat=false','/v:minimal',"/flp:logfile=$work\$($t.ID)_build.log;verbosity=normal")
    $dst = Join-Path $work $t.ID
    New-Item -ItemType Directory $dst | Out-Null
    $name=$t.Name; $pack=Join-Path $src $t.Package
    foreach ($ext in @('sys','inf')) { Copy-Item "$pack\$name.$ext" $dst }
    Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,"$dst\$name.sys")
    Checked $inf2cat @("/driver:$dst",'/os:10_25H2_X64','/uselocaltime')
    Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,"$dst\$name.cat")
  }
} finally {
  foreach ($f in $files) { Copy-Item (Join-Path "$work\Original" $f) (Join-Path $src $f) -Force }
  Write-Host 'Original source files restored; patch, logs and any completed packages retained.'
}
Write-Host "`n=== INSTALL/UPDATE INSTRUMENTED DRIVERS ==="
Checked $devcon @('update',"$work\E01\SimpleAudioSample.inf",'ROOT\SimpleAudioSample')
$st = & $devcon status 'ROOT\AudioCodec'
if ($st -match 'ROOT\\MEDIA\\') { Checked $devcon @('update',"$work\E02\AudioCodec.inf",'ROOT\AudioCodec') }
else { Checked $devcon @('install',"$work\E02\AudioCodec.inf",'ROOT\AudioCodec') }
& $devcon status 'ROOT\SimpleAudioSample'
& $devcon status 'ROOT\AudioCodec'
Get-PnpDevice -Class AudioEndpoint -PresentOnly | Format-Table Status,FriendlyName,InstanceId -AutoSize
Write-Host "LAB_WORK=$work"
