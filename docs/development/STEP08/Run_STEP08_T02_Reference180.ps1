# STEP08 T02 application-shared period observation; reuse signed FirstRelease product; no game or security manipulation.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [string]$UsageNote)
$ExperimentRoot='D:\SoundDeviceLab\STEP08_T02_RequesterPreparation180'
$ErrorActionPreference='Stop'
if((Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'Runner hash mismatch'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$authority='b713b164290a599543ef314e0da693469529006c'
$retestAuthority=$authority
$Stage=8
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$runLock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
# Independent final root; never migrate, merge or modify prior experiment evidence.
try{
 $baseExperiment=[IO.Path]::GetFullPath($ExperimentRoot).TrimEnd('\')
 New-Item -ItemType Directory -Path $baseExperiment -Force|Out-Null
 $pointer=Join-Path $baseExperiment 'CurrentExperiment.txt'
 $experiment=$null
 if(Test-Path -LiteralPath $pointer){
  $key=(Get-Content -LiteralPath $pointer -Raw).Trim()
  if($key -notmatch '^\d{8}-\d{6}_[0-9a-f]{8}$'){throw 'Invalid adaptive experiment pointer'}
  $experiment=Join-Path $baseExperiment $key
  if(-not(Test-Path -LiteralPath $experiment -PathType Container)){throw 'Referenced experiment directory missing'}
  if((Test-Path -LiteralPath (Join-Path $baseExperiment ($key+'.complete.json'))) -and -not(Test-Path -LiteralPath (Join-Path $experiment 'ActiveRecovery.json'))){$experiment=$null}
 }
 foreach($d in @(Get-ChildItem -LiteralPath $baseExperiment -Directory)){
  if((Test-Path -LiteralPath (Join-Path $d.FullName 'ActiveRecovery.json')) -and $d.FullName -ine $experiment){throw 'Another adaptive experiment has an active recovery journal'}
 }
 if(-not $experiment){
  $key=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
  $experiment=Join-Path $baseExperiment $key
  New-Item -ItemType Directory -Path $experiment|Out-Null
  $temp=$pointer+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
  [IO.File]::WriteAllText($temp,$key,[Text.Encoding]::ASCII)
  if(Test-Path -LiteralPath $pointer){[IO.File]::Replace($temp,$pointer,$null)}else{[IO.File]::Move($temp,$pointer)}
 }
 $completion=Join-Path $baseExperiment ((Split-Path -Leaf $experiment)+'.complete.json')
 $archiveParent=$baseExperiment
 $priorAdaptiveRoot='D:\SoundDeviceLab\STEP08_T01_Adaptive68f'
 if(Test-Path -LiteralPath $priorAdaptiveRoot -PathType Container){
  foreach($d in @(Get-ChildItem -LiteralPath $priorAdaptiveRoot -Directory)){
   if(Test-Path -LiteralPath (Join-Path $d.FullName 'ActiveRecovery.json')){throw 'Prior adaptive experiment has an active recovery journal; existing recovery is required before driver update'}
  }
 }
 $prior15='D:\SoundDeviceLab\STEP08_T01_Adaptive68f15'
 if(Test-Path -LiteralPath $prior15 -PathType Container){foreach($d in @(Get-ChildItem -LiteralPath $prior15 -Directory)){if(Test-Path -LiteralPath (Join-Path $d.FullName 'ActiveRecovery.json')){throw 'Prior 15-second run requires existing recovery'}}}
 foreach($priorRoot in @('D:\SoundDeviceLab\STEP08_T01_SingleHost15','D:\SoundDeviceLab\STEP08_T01_StartupOwnership15','D:\SoundDeviceLab\STEP08_T01_FirstRelease15','D:\SoundDeviceLab\STEP08_T02_Reference180')){
  if(Test-Path -LiteralPath $priorRoot -PathType Container){foreach($d in @(Get-ChildItem -LiteralPath $priorRoot -Directory)){if(Test-Path -LiteralPath (Join-Path $d.FullName 'ActiveRecovery.json')){throw 'Previous experiment has an active recovery journal; use original recovery'}}}
 }
 foreach($oldRoot in @((Join-Path $root 'P02_PeriodExplore15'),'D:\SoundDeviceLab\P02_PeriodExplore15','D:\SoundDeviceLab\P02_PeriodCompare60','D:\SoundDeviceLab\P01_PeriodSelect30','D:\SoundDeviceLab\P01_Final68f180','D:\SoundDeviceLab\STEP08_T01','D:\SoundDeviceLab\STEP08_T01_R02','D:\SoundDeviceLab\STEP08_T01_Live180','D:\SoundDeviceLab\STEP08_T01_Stable180','D:\SoundDeviceLab\STEP08_T01_Shared68f','D:\SoundDeviceLab\STEP08_T01_Request68f','D:\SoundDeviceLab\STEP08_T01_MixerBoundary','D:\SoundDeviceLab\STEP08_T01_RequesterFirst','D:\SoundDeviceLab\STEP08_T01_RequesterFirstManual','D:\SoundDeviceLab\STEP08_T01_RequesterFirstOriginalFlow')){
  if(Test-Path -LiteralPath (Join-Path $oldRoot 'ActiveRecovery.json')){throw 'Previous experiment has active recovery journal; recover with its original runner first'}
 }
}catch{$runLock.Dispose();throw}
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $experiment ('Runs\'+$stamp)
$journal=Join-Path $experiment 'ActiveRecovery.json'
$contractFile=Join-Path $experiment 'ExperimentContract.json'
$testerReceipt=Join-Path $experiment 'TesterContract.json'
$hardware='ROOT\AudioCodec'
$sourceSha='3f0e864c160ef55df78dc6bc2cd0c86dd001ec16'
$testerSource='8259da43cdb12f37be11cc4382de7462fdfc381b'
$testerBlob='11af13e0a45137457f6f348093e4be0fda0d0bf1'
$frozenTesterSource='fe6860492e00ef737db92b62dddaf9e7464a5ac3'
$frozenTesterHash='C27A3D7C2482EF9862DFCFA0AB88A6CD5C0844FEFFF00D421413D868A47110D8'
$newSys='5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC';$newInfHash='63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082';$newCatHash='BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F'
$built=$false;$signed=$false
$localCandidate='D:\SoundDeviceLab\STEP08_T01_FirstRelease15\SignedCandidate_3f0e864c160e'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
$priorRun=Join-Path $root 'STEP07_R64_BoundedCause_20261212-180656_51504125'
$p01Run=Join-Path $root 'STEP07_P01_Turn01_20261212-220440_5b0671f5'
$latest=Join-Path $root 'STEP07_P02_C02_20261213-013103_1c2745dd'
$packageOrigin=Join-Path $root 'STEP07_P01_Turn01_20261212-215209_a0ea0d36'
$collectionFile=Join-Path $experiment 'Collection.json'
$done=@{};$collection=$null;$verifiedCollection=$false;$snapshotMade=$false;$observation=$null;$observerStarted=$false
$sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
$phase='PREFLIGHT';$code=2;$recovery='NOT_NEEDED';$ready=$false;$epoch=0;$archiveState='NOT_STARTED';$testerHash=$null;$contractHash=$null;$err=$null;$recoveryInProgress=$false
$loadState='ENVIRONMENT_RECORD_ONLY_NO_LOAD_REQUIREMENT'
if(-not $UsageNote){$UsageNote='No operator usage note supplied; see process snapshots'}
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Logged([string]$exe,[string[]]$argsList,[string]$log){
 $saved=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  & $exe @argsList 2>&1 | Tee-Object -FilePath $log | Out-Host
  $rc=$LASTEXITCODE
 }finally{$ErrorActionPreference=$saved}
 return [int]$rc
}
function Checked([string]$exe,[string[]]$argsList,[string]$log){
 $rc=Logged $exe $argsList $log
 if($rc -ne 0){throw "$exe exit=$rc; see $log"}
}
function Prop([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
function OneAdapter {
 $devices=@(Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction Stop | Where-Object {
  $ids=@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data)
  $ids -icontains $hardware
 })
 if($devices.Count -ne 1){throw "Expected exactly one existing AudioCodec hardware instance; actual=$($devices.Count). No new device installation."}
 return $devices[0].InstanceId
}
function ServicePath([string]$p){
 $p=$p.Trim('"')
 if($p.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p.Substring(12)}
 elseif($p.StartsWith('\??\')){$p=$p.Substring(4)}
 elseif($p.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p}
 return $p
}
function AssertIdentity([string]$expectedSys,[string]$expectedInf,[string]$label){
 $actual=OneAdapter
 if($actual -ine $instance){throw 'AudioCodec instance changed'}
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 $infName=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 if($d.Status -ne 'OK' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or
    (Prop $instance 'DEVPKEY_Device_Service') -ine 'AudioCodec' -or $infName -notmatch '^oem[0-9]+\.inf$'){
  throw 'AudioCodec PnP binding/service not ready'
 }
 $binary=ServicePath ([string]$svc[0].PathName)
 $sysHash=Hash $binary
 $infHash=Hash (Join-Path "$env:windir\INF" $infName)
 @{Label=$label;AdapterInstance=$instance;Hardware=$hardware;Service='AudioCodec';ServiceState=$svc[0].State;
   PublishedInf=$infName;PnpFriendlyName=[string]$d.FriendlyName;ServiceDisplayName=[string]$svc[0].DisplayName;
   InstalledSysSHA256=$sysHash;InstalledInfSHA256=$infHash;
   ExpectedSysSHA256=$expectedSys;ExpectedInfSHA256=$expectedInf;Evidence='Installed file identity, not loaded-memory attestation'} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_Identity.json')) -Encoding UTF8
 if($sysHash -ne $expectedSys -or $infHash -ne $expectedInf){throw 'Installed file identity mismatch'}
}
function GetMatchedEndpoint([string]$dir){
 $file=Join-Path $dir 'EndpointIdentity.txt'
 $rows=@(Get-Content -LiteralPath $file -Encoding UTF8 | Where-Object {
  $cols=$_ -split '\|',6
  $cols.Count -eq 6 -and $cols[4] -ceq '1' -and $cols[2] -ieq $instance -and $cols[3] -ceq '0'
 })
 if($rows.Count -ne 1){throw 'Unique topology-verified endpoint unavailable'}
 $cols=$rows[0] -split '\|',6
 if($cols[0] -notmatch '^\{0\.0\.0\.00000000\}\.(\{[0-9a-fA-F-]{36}\})$'){throw 'Unexpected render endpoint identifier'}
 [pscustomobject]@{EndpointId=$cols[0];Guid=$Matches[1];FriendlyName=$cols[5]}
}

function WaitIdentity([string]$sysHash,[string]$infHash,[string]$label){
 $last=''
 for($i=0;$i -lt 15;$i++){
  try{AssertIdentity $sysHash $infHash $label;return}catch{$last=$_.Exception.Message;Start-Sleep -Seconds 1}
 }
 throw "Identity not confirmed: $last"
}
function PackageVerify([string]$package,[string]$label){
 foreach($ext in @('sys','inf','cat')){
  if(-not (Test-Path -LiteralPath (Join-Path $package ("AudioCodec."+$ext)) -PathType Leaf)){throw "Missing $label $ext"}
 }
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.sys')) (Join-Path $work ($label+'_VerifySys.log'))
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.cat')) (Join-Path $work ($label+'_VerifyCat.log'))
 foreach($ext in @('sys','inf')){
  Checked $sign @('verify','/pa','/v','/c',(Join-Path $package 'AudioCodec.cat'),(Join-Path $package ("AudioCodec."+$ext))) (Join-Path $work ($label+"_Catalog_$ext.log"))
 }
}


function AssertSysVersion([string]$sys,[string]$label){
 if(-not(Test-Path -LiteralPath $sys -PathType Leaf)){throw "Missing SYS: $sys"}
 $rva=0;$size=0
 $stream=[IO.File]::OpenRead($sys)
 $reader=New-Object IO.BinaryReader($stream)
 try{
  if($reader.ReadUInt16() -ne 0x5a4d){throw 'Invalid DOS header'}
  $stream.Position=0x3c
  $pe=[long]$reader.ReadUInt32()
  if($pe -lt 0x40 -or $pe+160 -gt $stream.Length){throw 'Invalid PE offset'}
  $stream.Position=$pe
  if($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664){throw 'Expected AMD64 PE'}
  $stream.Position=$pe+20
  $optionalSize=$reader.ReadUInt16()
  $optional=$pe+24
  if($optionalSize -lt 136 -or $optional+$optionalSize -gt $stream.Length){throw 'Truncated PE optional header'}
  $stream.Position=$optional
  if($reader.ReadUInt16() -ne 0x20b){throw 'Expected PE32+'}
  $stream.Position=$optional+108
  if($reader.ReadUInt32() -lt 3){throw 'Missing PE resource directory entry'}
  $stream.Position=$optional+128
  $rva=$reader.ReadUInt32();$size=$reader.ReadUInt32()
 }finally{$reader.Dispose()}
 $v=[Diagnostics.FileVersionInfo]::GetVersionInfo($sys)
 $ok=$rva -ne 0 -and $size -ne 0 -and
  $v.FileDescription -ceq 'Sound-Device' -and $v.CompanyName -ceq 'DSDPCM' -and
  $v.ProductName -ceq 'DSDPCM Sound Device' -and $v.InternalName -ceq 'AudioCodec.sys' -and
  $v.OriginalFilename -ceq 'AudioCodec.sys'
 @{Label=$label;Path=$sys;SHA256=(Hash $sys);ResourceRVA=$rva;ResourceSize=$size;
   FileDescription=$v.FileDescription;CompanyName=$v.CompanyName;ProductName=$v.ProductName;
   InternalName=$v.InternalName;OriginalFilename=$v.OriginalFilename;Match=[bool]$ok} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_SysVersion.json')) -Encoding UTF8
 if(-not $ok){throw "SYS resource/version mismatch ($label); no device update"}
 Write-Host "SYS_VERSION_MATCH=$label"
}

function Probe([string]$label){
 $dir=Join-Path $work $label
 Checked $exe @($dir,'--identify-only',$instance) (Join-Path $work ($label+'.log'))
 $ep=GetMatchedEndpoint $dir
 if($ep.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Live endpoint name mismatch'}
 $ep|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $ep
}
function CopyExactPackage([string]$src,[string]$dst,[string[]]$expected){
 New-Item -ItemType Directory -Path $dst|Out-Null
 $i=0
 foreach($ext in @('sys','inf','cat')){
  $name='AudioCodec.'+$ext
  Copy-Item -LiteralPath (Join-Path $src $name) -Destination $dst
  if((Hash (Join-Path $dst $name)) -ne $expected[$i]){throw "Package identity mismatch: $name"}
  ++$i
 }
}
# Read-only environment evidence, not a proof of silence/independent approval.
function Save-UsageContext([string]$label){
 $names=@('foobar2000','oxmuseEngine','msedge','chrome','firefox','brave','opera','vivaldi','msedgewebview2','vlc','Spotify','audiodg','explorer')
 $observed=@(Get-Process -ErrorAction Stop|Where-Object {$_.ProcessName -in $names}|Select-Object ProcessName,Id,CPU,WorkingSet64,PrivateMemorySize64)
 @{UTC=[DateTime]::UtcNow.ToString('o');Stage=$Stage;OperatorUsageNote=$UsageNote;RelevantProcessSnapshot=$observed;Evidence='Process snapshot and operator note; actual external playback/routing not independently observed; no unloaded or controlled load claim; Resources.csv tester counters'}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work ($label+'_Usage.json')) -Encoding UTF8
}

# Read-only public Core Audio default endpoint query; no policy setter.
function Initialize-RoleQuery {
 Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class SdpcmDefaultRoles {
 [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
 private class EnumeratorCom {}
 [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface Enumerator {
  [PreserveSig] int EnumAudioEndpoints(int flow, uint state, out IntPtr collection);
  [PreserveSig] int GetDefaultAudioEndpoint(int flow, int role, out Device device);
  [PreserveSig] int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out Device device);
 }
 [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface Device {
  [PreserveSig] int Activate(ref Guid iid, uint ctx, IntPtr parameters, out IntPtr result);
  [PreserveSig] int OpenPropertyStore(uint access, out PropertyStore store);
  [PreserveSig] int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
  [PreserveSig] int GetState(out uint state);
 }
 [StructLayout(LayoutKind.Sequential)]
 private struct PropertyKey { public Guid fmtid; public uint pid; }
 [StructLayout(LayoutKind.Explicit, Size=24)]
 private struct PropVariant {
  [FieldOffset(0)] public ushort vt;
  [FieldOffset(8)] public uint blobSize;
  [FieldOffset(16)] public IntPtr blobData;
 }
 [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface PropertyStore {
  [PreserveSig] int GetCount(out uint count);
  [PreserveSig] int GetAt(uint index, out PropertyKey key);
  [PreserveSig] int GetValue(ref PropertyKey key, out PropVariant value);
 }
 [DllImport("ole32.dll")] private static extern int PropVariantClear(ref PropVariant value);
 public static string ReadDeviceFormat(string id) {
  if(IntPtr.Size!=8) throw new InvalidOperationException("Expected x64 host");
  var en=(Enumerator)new EnumeratorCom();
  Device d=null; PropertyStore store=null; PropVariant pv=new PropVariant();
  try {
   Marshal.ThrowExceptionForHR(en.GetDevice(id,out d));
   Marshal.ThrowExceptionForHR(d.OpenPropertyStore(0,out store));
   var key=new PropertyKey{fmtid=new Guid("F19F064D-082C-4E27-BC73-6882A1BB8E4C"),pid=0};
   Marshal.ThrowExceptionForHR(store.GetValue(ref key,out pv));
   if(pv.vt!=65 || pv.blobSize<18 || pv.blobSize>4096 || pv.blobData==IntPtr.Zero)
    throw new InvalidOperationException("DeviceFormat property unavailable");
   byte[] bytes=new byte[(int)pv.blobSize];
   Marshal.Copy(pv.blobData,bytes,0,bytes.Length);
   return Convert.ToBase64String(bytes);
  } finally {
   PropVariantClear(ref pv);
   if(store!=null) Marshal.ReleaseComObject(store);
   if(d!=null) Marshal.ReleaseComObject(d);
   Marshal.ReleaseComObject(en);
  }
 }
 public static string[] Read() {
  var en=(Enumerator)new EnumeratorCom();
  try {
   var ids=new string[3];
   for(int i=0;i<3;i++) {
    Device d=null;
    try {
     Marshal.ThrowExceptionForHR(en.GetDefaultAudioEndpoint(0,i,out d));
     Marshal.ThrowExceptionForHR(d.GetId(out ids[i]));
     uint state; Marshal.ThrowExceptionForHR(d.GetState(out state));
     if(state!=1 || String.IsNullOrEmpty(ids[i])) throw new InvalidOperationException("Inactive default endpoint");
    } catch (Exception ex) {
     // Explicit STEP08 routing selection may change defaults; record unavailable roles.
     ids[i]="ROLE_UNAVAILABLE:"+ex.HResult.ToString("X8");
    } finally { if(d!=null) Marshal.ReleaseComObject(d); }
   }
   return ids;
  } finally { Marshal.ReleaseComObject(en); }
 }
}
'@
}
function Read-Roles([string]$endpointId) {
 $ids=[SdpcmDefaultRoles]::Read()
 if($ids.Count -ne 3){throw 'Default role query incomplete'}
 $normalized=@(foreach($id in $ids){if($id -ieq $endpointId){'SOUND_DEVICE_SAME_ADAPTER'}else{$id}})
 [pscustomobject]@{Console=$ids[0];Multimedia=$ids[1];Communications=$ids[2];Normalized=$normalized}
}
# Automatic baseline only. External playback is load, not captured PCM.
function Read-Settings([string]$label,$endpoint) {
 $roles=Read-Roles $endpoint.EndpointId
 $format=[SdpcmDefaultRoles]::ReadDeviceFormat($endpoint.EndpointId)
 $o=[pscustomobject]@{Label=$label;UTC=[DateTime]::UtcNow.ToString('o');EndpointId=$endpoint.EndpointId;DefaultRoles=$roles;DeviceFormatBase64=$format;ExternalLoad='No external load specified; actual routing not independently measured';AppRouteEvidence='NOT_INDEPENDENTLY_MEASURED';ExclusiveAllowEvidence='Actual exclusive stream negotiation/PCM result';ExclusivePriorityEvidence='NOT_MEASURED'}
 $o|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $o
}
function Assert-FunctionalSettings($before,$after) {
 if($before.DeviceFormatBase64 -cne $after.DeviceFormatBase64){Write-Warning 'T02 observed format change: shared format differs; recorded, no automatic setting change'}
 # T02 observedly changes default routing; preserve observations without claiming restoration.
 for($i=0;$i -lt 2;$i++){
  if($before.DefaultRoles.Normalized[$i] -ine $after.DefaultRoles.Normalized[$i]){Write-Warning "T02 observed routing: default output role $i differs; recorded, no automatic setting change"}
 }
 if(-not (Communications-Match $before $after)){
  Write-Warning "COMMUNICATIONS_ROLE_DIFFERENCE: recorded only; no Windows setting change"
 }
}
function Communications-Match($before,$after){
 $a=[string]$before.DefaultRoles.Normalized[2];$b=[string]$after.DefaultRoles.Normalized[2]
 return [bool]($a -and $b -and $a -notlike 'ROLE_UNAVAILABLE:*' -and $b -notlike 'ROLE_UNAVAILABLE:*' -and $a -ieq $b)
}

function Confirm-RecoveryPCM([string]$label='RecoveryPCM') {
 if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'STEP04 recovery tester identity lost'}
 $d=Join-Path $work $label
 Write-Host 'Checking Sound Device PCM (3 seconds).'
 Checked $recoveryExe @($d,'--confirm-isolated-synthetic',$instance) (Join-Path $work ($label+'_Console.log'))
 $ctx=Get-Content -LiteralPath (Join-Path $d 'Context.txt')
 foreach($line in @('sample_rate=48000','pcm=16bit_stereo','requested_100ns=15000','negotiated_frames=72')){
  if($ctx -cnotcontains $line){throw 'Recovery PCM context mismatch'}
 }
 if((Get-Content -LiteralPath (Join-Path $d 'Results.txt')) -cnotcontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'){throw 'Recovery PCM equality failed'}
 foreach($name in @('P1.etl','P2.bin','P2_observations.csv','Submissions.csv','TerminalStatus.bin','Boundary.csv','Results.txt')){
  $p=Join-Path $d $name
  if(-not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -le 0){throw "Recovery PCM evidence missing: $name"}
 }
 $br=@(Import-Csv -LiteralPath (Join-Path $d 'Boundary.csv'))
 if(@($br|Where-Object {$_.branch -in @('11','13','31')}).Count){throw 'Recovery PCM supply fault'}
 $sid=@($ctx|Where-Object {$_ -match '^session_id=[0-9]+$'})
 if($sid.Count -ne 1){throw 'Recovery session identity missing'}
 $session=[uint64]($sid[0].Split('=')[1])
 $tb=[IO.File]::ReadAllBytes((Join-Path $d 'TerminalStatus.bin'))
 if($tb.Length -ne 104 -or [BitConverter]::ToUInt32($tb,0) -ne 1 -or [BitConverter]::ToUInt32($tb,4) -ne 104 -or
    [BitConverter]::ToUInt32($tb,16) -ne 5 -or [BitConverter]::ToUInt32($tb,20) -notin @(2,3) -or
    $session -eq 0 -or [BitConverter]::ToUInt64($tb,8) -ne $session -or
    [BitConverter]::ToUInt64($tb,24) -ne [BitConverter]::ToUInt64($tb,40) -or
    [BitConverter]::ToUInt64($tb,32) -ne [BitConverter]::ToUInt64($tb,48) -or
    [BitConverter]::ToUInt64($tb,56) -ne [uint64]::MaxValue -or [BitConverter]::ToUInt64($tb,64) -ne 0 -or
    [BitConverter]::ToUInt32($tb,72) -ne 0 -or [BitConverter]::ToUInt32($tb,76) -ne 0 -or
    [BitConverter]::ToUInt64($tb,80) -eq 0 -or [BitConverter]::ToUInt32($tb,96) -ne 0 -or [BitConverter]::ToUInt32($tb,100) -ne 0){throw 'Recovery PCM normal termination not proven'}
}


function Atomic-Text([string]$path,[string]$value){
 $temp=$path+'.tmp.'+[guid]::NewGuid().ToString('N')
 $stream=[IO.File]::Open($temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{
  $bytes=[Text.UTF8Encoding]::new($false).GetBytes($value)
  $stream.Write($bytes,0,$bytes.Length);$stream.Flush($true)
 }finally{$stream.Dispose()}
 if(Test-Path -LiteralPath $path){
  # Windows PowerShell can marshal a null string as an empty path.
  # Use a unique, real backup path on the same volume for atomic replacement.
  $backup=$path+'.bak.'+[guid]::NewGuid().ToString('N')
  [IO.File]::Replace($temp,$path,$backup)
  # Replacement already committed. A backup cleanup error must not invalidate it.
  try{[IO.File]::Delete($backup)}catch{Write-Warning "Retained previous snapshot: $backup"}
 }else{[IO.File]::Move($temp,$path)}
}
function Atomic-Json([string]$path,$value){Atomic-Text $path ($value|ConvertTo-Json -Depth 12)}
function Atomic-Csv([string]$path,$values){
 $lines=@($values|ConvertTo-Csv -NoTypeInformation)
 Atomic-Text $path ($lines -join [Environment]::NewLine)
}
function Read-Json([string]$path){Get-Content -LiteralPath $path -Raw|ConvertFrom-Json}
function Rel([string]$basePath,[string]$path){$path.Substring($basePath.Length+1)}
function Safe-Join([string]$basePath,[string]$relPath){
 if(-not $relPath -or [IO.Path]::IsPathRooted($relPath)){throw 'Invalid relative evidence path'}
 $p=[IO.Path]::GetFullPath((Join-Path $basePath $relPath))
 if(-not $p.StartsWith($basePath.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Evidence path escaped root'}
 return $p
}
function New-Manifest([string]$dir,[string]$manifest,[string[]]$exclude){
 $files=@(Get-ChildItem -LiteralPath $dir -File -Recurse|Where-Object {$_.FullName -notin $exclude}|Sort-Object FullName)
 $rows=@(foreach($f in $files){[pscustomobject]@{RelativePath=(Rel $dir $f.FullName);Bytes=$f.Length;SHA256=(Hash $f.FullName)}})
 Atomic-Csv $manifest $rows
}
function Check-Manifest([string]$dir,[string]$manifest){
 $rows=@(Import-Csv -LiteralPath $manifest)
 if(-not $rows.Count){throw 'Empty attempt manifest'}
 $seen=@{}
 foreach($r in $rows){
  $p=Safe-Join $dir $r.RelativePath
  if($seen.ContainsKey($p) -or -not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -ne [long]$r.Bytes -or (Hash $p) -ine $r.SHA256){throw ('Invalid attempt evidence: '+$r.RelativePath)}
  $seen[$p]=$true
 }
 $actual=@(Get-ChildItem -LiteralPath $dir -Recurse -File|Where-Object {$_.FullName -notin @($manifest,(Join-Path $dir 'Complete.json'))})
 if($actual.Count -ne $seen.Count -or @($actual|Where-Object {-not $seen.ContainsKey($_.FullName)}).Count){throw 'Unlisted attempt files'}
}
function Assert-Binding([string]$sys,[string]$inf,[string]$cat,[string]$label){
 AssertIdentity $sys $inf $label
 $published=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 $store=@(Get-WindowsDriver -Online -All|Where-Object {$_.Driver -ieq $published})
 if($store.Count -ne 1 -or -not $store[0].OriginalFileName){throw 'Unique package store binding unavailable'}
 $sd=Split-Path -Parent $store[0].OriginalFileName
 if((Hash (Join-Path $sd 'AudioCodec.sys')) -cne $sys -or (Hash (Join-Path $sd 'AudioCodec.inf')) -cne $inf -or (Hash (Join-Path $sd 'AudioCodec.cat')) -cne $cat){throw 'DriverStore mismatch'}
 Atomic-Json (Join-Path $work ($label+'_Store.json')) @{PublishedInf=$published;StoreDirectory=$sd;SYS=$sys;INF=$inf;CAT=$cat}
}
function Assert-StagedRollback {
 if((OneAdapter) -ine $instance){throw 'Adapter ownership changed'}
 if((Hash (Join-Path $stagedDir 'AudioCodec.sys')) -cne $restoreSys -or (Hash (Join-Path $stagedDir 'AudioCodec.inf')) -cne $restoreInf -or (Hash (Join-Path $stagedDir 'AudioCodec.cat')) -cne $restoreCat -or (Hash (Join-Path "$env:windir\INF" $stagedInf)) -cne $restoreInf){throw 'Exact staged rollback identity lost'}
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -cne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -cne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -cne $restoreCat){throw 'Rollback package changed'}
}
# Non-audio snapshot is created before rollback, even when later recovery
# hangs or a worker is still alive. Do not imply a final complete manifest.
# 7-Zip is the only archive backend; no .NET/Compress-Archive fallback.
function Resolve-7Zip {
 $p=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
 if(Test-Path -LiteralPath $p -PathType Leaf){return $p}
 $cmd=Get-Command 7z.exe -CommandType Application -ErrorAction SilentlyContinue|Select-Object -First 1
 if($cmd){return $cmd.Source}
 throw '7-Zip (7z.exe) not found. Existing evidence is retained.'
}
function New-7ZipArchive([string]$folder,[string]$dest,[switch]$Split) {
 if([IO.Path]::GetExtension($dest) -ine '.7z'){throw 'Only native .7z archives are permitted'}
 $seven=Resolve-7Zip
 $options=@('a','-t7z','-mx=3','-y','-bsp0')
 if($Split){$options+= '-v400m'}
 Push-Location -LiteralPath $folder
 try{
  Checked $seven ($options+@($dest,'.\*')) ($dest+'.create.log')
 }finally{Pop-Location}
 $first=if($Split){$dest+'.001'}else{$dest}
 if(-not(Test-Path -LiteralPath $first -PathType Leaf)){throw "7-Zip archive missing: $first"}
 Checked $seven @('t','-bsp0',$first) ($dest+'.test.log')
}
function Export-Review7Zip([string]$dest,[string]$state,[switch]$Strict,[string]$RawIdentity='') {
 # Stage only non-audio evidence outside the experiment tree. Preserve the
 # staging folder on failure, without modifying the collected originals.
 $stage=$dest+'.stage.'+[guid]::NewGuid().ToString('N')
 New-Item -ItemType Directory -Path $stage|Out-Null
 $skipped=New-Object 'System.Collections.Generic.List[string]'
 foreach($f in Get-ChildItem -LiteralPath $experiment -Recurse -File){
  if($f.Name -in @('P1.etl','P2.bin','MockSpool.bin')){continue}
  $rel=Rel $experiment $f.FullName
  $target=Safe-Join $stage $rel
  try{
   $beforeLength=$f.Length;$beforeWrite=$f.LastWriteTimeUtc
   $sourceStream=[IO.File]::Open($f.FullName,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
   try{
    New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force|Out-Null
    $output=[IO.File]::Open($target,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try{$sourceStream.CopyTo($output)}finally{$output.Dispose()}
    $after=Get-Item -LiteralPath $f.FullName
    if($after.Length -ne $beforeLength -or $after.LastWriteTimeUtc -ne $beforeWrite -or (Get-Item -LiteralPath $target).Length -ne $beforeLength){throw 'Source changed or copy incomplete'}
   }finally{$sourceStream.Dispose()}
  }catch{
   if(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target -Force}
   $skipped.Add("UNAVAILABLE $rel : $($_.Exception.Message)")
   if($Strict){throw}
  }
 }
 $status=@("State=$state","VerifiedCollection=$verifiedCollection",'Archive backend=7-Zip; native 7z; audio omitted.')
 if($Strict){$status+='Final recovery disposition is recorded in the evidence.'}else{$status+='Pre-recovery snapshot does not assert final recovery.'}
 Atomic-Text (Join-Path $stage 'CaptureSnapshotStatus.txt') (($status+$skipped.ToArray()) -join [Environment]::NewLine)
 if($RawIdentity){Atomic-Text (Join-Path $stage 'RawArchiveIdentity.txt') $RawIdentity}
 New-7ZipArchive $stage $dest
 Remove-Item -LiteralPath $stage -Recurse -Force
}
function Export-ObservationSnapshot([string]$state) {
 if($script:snapshotMade -or -not $observerStarted){return}
 $dest=$experiment+'_'+$stamp+'_CaptureReview.7z'
 Export-Review7Zip $dest $state
 $script:snapshotMade=$true
 Write-Host "CAPTURE_REVIEW_AVAILABLE=$dest SHA256=$(Hash $dest)"
}
function Assert-NoLiveTester {
 if(@(Get-Process -Name PcmAppShared180Test,PcmAppObserveAdaptive68f15Test,PcmAppObserveAdaptive68fTest,PcmAppObserveRequesterFirstTest,PcmAppObserveMixerBoundaryTest,PcmAppObserveRequest68fTest,PcmAppObserveShared68fTest,PcmAppObserveStable180Test,PcmAppObserve180Test,PcmAppObserveTest,PcmFinal68f180Test,PcmPeriodSelect30Test,PcmPeriodCompare60Test,PcmPeriodExploreTest,PcmPSeriesTest,RecoveryStep04Test -ErrorAction SilentlyContinue).Count){throw 'A previous test process is still running; no driver update'}
}
function Recover-Active {
 if(-not(Test-Path -LiteralPath $journal)){return}
 $script:phase='SELF_RECOVERY'
 $script:recoveryInProgress=$true
 Assert-NoLiveTester
 $j=Read-Json $journal
 if($j.ContractSHA256 -cne $contractHash -or $j.Adapter -ine $instance -or $j.RollbackSYS -cne $restoreSys -or $j.RollbackINF -cne $restoreInf -or $j.RollbackCAT -cne $restoreCat -or $j.CandidateSYS -cne $newSys -or $j.CandidateINF -cne $newInfHash -or $j.CandidateCAT -cne $newCatHash){throw 'Recovery journal identity mismatch'}
 $beforePath=Safe-Join $experiment $j.BeforeSettingsPath
 if((Hash $beforePath) -cne $j.BeforeSettingsSHA256){throw 'Original recovery settings evidence changed'}
 $before=Read-Json $beforePath
 Assert-StagedRollback
 if((Get-Date) -ge $cert.NotAfter -or (Get-Date) -lt $cert.NotBefore -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing rollback signer/trust unavailable'}
 $tag='Recovery_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $already=$false
 try{Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_AlreadyRestored');$already=$true}catch{}
 if(-not $already){
  $rc=Logged $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Restore.log'))
  Atomic-Json (Join-Path $work ($tag+'_UpdateExit.json')) @{ExitCode=$rc;RebootRequested=($rc -eq 1);AutomaticReboot=$false}
  if($rc -notin @(0,1)){throw "Rollback update exit=$rc"}
  try{WaitIdentity $restoreSys $restoreInf ($tag+'_Restored')}catch{
   if($rc -ne 1 -or (Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw}
   $restart=Logged $devcon @('restart',('@'+$instance)) (Join-Path $work ($tag+'_Restart.log'))
   if($restart -notin @(0,1)){throw "Targeted rollback restart exit=$restart"}
   WaitIdentity $restoreSys $restoreInf ($tag+'_RestoredAfterRestart')
  }
 }
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_BeforePCM')
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw 'Rollback published INF mismatch'}
 $ep=Probe ($tag+'_Endpoint')
 Assert-FunctionalSettings $before (Read-Settings ($tag+'_BeforeSettings') $ep)
 try{Confirm-RecoveryPCM ($tag+'_PCM')}catch{
  $firstError=$_.Exception.Message
  $log=Join-Path $work ($tag+'_PCM_Console.log')
  if(-not(Test-Path -LiteralPath $log -PathType Leaf) -or -not((Get-Content -LiteralPath $log -Raw) -match 'terminal state unavailable; raw evidence retained')){throw}
  Atomic-Text (Join-Path $work ($tag+'_FirstFailure.txt')) $firstError
  Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_RetryBinding')
  $retry=Probe ($tag+'_RetryEndpoint')
  if($retry.EndpointId -ine $ep.EndpointId){throw 'Recovery endpoint changed'}
  Assert-FunctionalSettings $before (Read-Settings ($tag+'_RetrySettings') $retry)
  Confirm-RecoveryPCM ($tag+'_PCM_Retry1')
 }
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_AfterPCM')
 $final=Probe ($tag+'_FinalEndpoint')
 if($final.EndpointId -ine $ep.EndpointId){throw 'Recovery endpoint changed during PCM check'}
 $afterSettings=Read-Settings ($tag+'_AfterSettings') $final
 Assert-FunctionalSettings $before $afterSettings
 $communicationsMatch=Communications-Match $before $afterSettings
 $consoleMultimediaMatch=($before.DefaultRoles.Normalized[0] -ieq $afterSettings.DefaultRoles.Normalized[0] -and $before.DefaultRoles.Normalized[1] -ieq $afterSettings.DefaultRoles.Normalized[1] -and $afterSettings.DefaultRoles.Normalized[0] -notlike 'ROLE_UNAVAILABLE:*' -and $afterSettings.DefaultRoles.Normalized[1] -notlike 'ROLE_UNAVAILABLE:*')
 Atomic-Json (Join-Path $work ($tag+'_PASS.json')) @{Journal=$j;PCMExactAndClean=$true;DefaultRolesMatch=($communicationsMatch -and $consoleMultimediaMatch);ConsoleMultimediaMatch=$consoleMultimediaMatch;CommunicationsRoleMatch=$communicationsMatch;CommunicationsRoleAdvisoryOnly=$true;DeviceFormatMatch=($before.DeviceFormatBase64 -ceq $afterSettings.DeviceFormatBase64);ActualAppRouteVerified=$false;ExclusivePriorityVerified=$false;LoadedMemoryAttestation=$false}
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_Journal.json'))
 Remove-Item -LiteralPath $journal
 $script:recovery=if($communicationsMatch -and $consoleMultimediaMatch){'FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'}else{'FUNCTIONAL_CORE_PASS_ROUTING_DIFFERENCE_RECORDED'}
 $script:recoveryInProgress=$false
 Write-Host 'SELF_RECOVERY=PASS'
}
function Install-ForTrials {
 Assert-NoLiveTester
 if(Test-Path -LiteralPath $journal){throw 'Recovery journal still active'}
 $script:phase='INSTALL_P01'
 ++$script:epoch
 $tag=('Install_{0:D3}' -f $script:epoch)
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_Before')
 Assert-StagedRollback
 $ep=Probe ($tag+'_BeforeEndpoint')
 $before=Read-Settings ($tag+'_BeforeSettings') $ep
 $bp=Join-Path $work ($tag+'_BeforeSettings.json')
 if((Get-Date).AddMinutes(10) -ge $cert.NotAfter){throw 'Existing signer validity margin exhausted'}
 if((Hash $exe) -cne $testerHash -or (Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate/tester identity lost'}
 $record=[ordered]@{ContractSHA256=$contractHash;Adapter=$instance;Run=$stamp;Epoch=$script:epoch;CandidateSYS=$newSys;CandidateINF=$newInfHash;CandidateCAT=$newCatHash;RollbackSYS=$restoreSys;RollbackINF=$restoreInf;RollbackCAT=$restoreCat;BeforeSettingsPath=(Rel $experiment $bp);BeforeSettingsSHA256=(Hash $bp);UTC=[DateTime]::UtcNow.ToString('o')}
 Atomic-Json $journal $record
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_RecoveryPlan.json'))
 $script:recovery='REQUIRED'
 $rc=Logged $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Update.log'))
 Atomic-Json (Join-Path $work ($tag+'_UpdateExit.json')) @{ExitCode=$rc;RebootRequested=($rc -eq 1);AutomaticReboot=$false}
 if($rc -notin @(0,1)){throw "Candidate update exit=$rc"}
 WaitIdentity $newSys $newInfHash ($tag+'_Installed')
 Assert-Binding $newSys $newInfHash $newCatHash ($tag+'_Candidate')
 $null=Probe ($tag+'_CandidateEndpoint')
 $script:sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
 Save-UsageContext $tag
}

try{
 New-Item -ItemType Directory -Path $work -Force|Out-Null
 Write-Host "RESULT_ROOT=$experiment"
 $seven=Resolve-7Zip
 Write-Host "ARCHIVE_BACKEND=$seven"
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_STEP08_T02_Reference180.ps1')
 $finalRoot='D:\SoundDeviceLab\P01_Final68f180'
 $finalReceipt=Read-Json (Join-Path $finalRoot 'TesterContract.json')
 $frozenExe=Safe-Join $finalRoot $finalReceipt.ExePath
 if((Hash $frozenExe) -cne $frozenTesterHash -or $finalReceipt.Source -cne $frozenTesterSource -or $finalReceipt.SourceBlob -cne '6e619f0c698257fa8d2c01fe15661a55d71399da'){throw 'Final tester identity mismatch'}
 $phase='BUILD_OBSERVER'
 Assert-NoLiveTester
 if(Test-Path -LiteralPath $testerReceipt){
  $receipt=Read-Json $testerReceipt
  if($receipt.Source -cne $testerSource -or $receipt.SourceBlob -cne $testerBlob -or $receipt.FrozenTesterSHA256 -cne $frozenTesterHash){throw 'Observer identity mismatch'}
  $exe=Safe-Join $experiment $receipt.ExePath
  $testerHash=Hash $exe
  if($testerHash -cne $receipt.ExeSHA256){throw 'Saved observer EXE mismatch'}
 }else{
  if((Test-Path -LiteralPath $contractFile) -or (Test-Path -LiteralPath $journal)){throw 'Observer identity missing for existing contract'}
  $git=(Get-Command git.exe -ErrorAction Stop).Source
  $files=@(
   @{Path='product/e02/tools/PcmAppShared180Test.cpp';Blob=$testerBlob;Revision=$testerSource},
   @{Path='product/e02/tools/PcmFinal68f180Test.cpp';Blob='6e619f0c698257fa8d2c01fe15661a55d71399da';Revision=$frozenTesterSource},
   @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed';Revision='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'},
   @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4';Revision='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'}
  )
  $sources=Join-Path $work 'Source'
  foreach($f in $files){
   $dest=Join-Path $sources $f.Path
   New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force|Out-Null
   Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$f.Revision+"/"+$f.Path) -OutFile $dest
   $actual=(& $git hash-object --no-filters $dest)
   if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Blob){throw "Exploration source blob mismatch: $($f.Path)"}
  }
  $map=Join-Path $work 'TesterSourceBlobs.csv'
  Atomic-Csv $map @($files|ForEach-Object {[pscustomobject]$_})
  $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
  $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
  if(-not $vs){throw 'Existing VS x64 unavailable'}
  $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
  $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
  $vcBin=Join-Path $vs "VC\Tools\MSVC\$vcVersion\bin\Hostx64\x64"
  $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64 -vcvars_ver=$vcVersion
if errorlevel 1 exit /b 1
cl.exe /nologo /utf-8 /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "Source\product\e02\tools\PcmAppShared180Test.cpp" /Fe:PcmAppShared180Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib cfgmgr32.lib
exit /b %errorlevel%
"@
  [IO.File]::WriteAllText((Join-Path $work 'BuildExplore.cmd'),$batch,[Text.Encoding]::Default)
  Push-Location $work
  try{Checked $env:ComSpec @('/d','/c','BuildExplore.cmd') (Join-Path $work 'ExploreBuild.log')}finally{Pop-Location}
  $exe=Join-Path $work 'PcmAppShared180Test.exe'
  $testerHash=Hash $exe
  $pe=[IO.File]::ReadAllBytes($exe)
  if($pe.Length -lt 64 -or [BitConverter]::ToUInt16($pe,0) -ne 0x5a4d){throw 'Tester DOS header invalid'}
  $off=[long][BitConverter]::ToUInt32($pe,60)
  if($off -lt 64 -or $off+26 -gt $pe.Length -or [BitConverter]::ToUInt32($pe,[int]$off) -ne 0x4550 -or [BitConverter]::ToUInt16($pe,[int]($off+4)) -ne 0x8664 -or [BitConverter]::ToUInt16($pe,[int]($off+24)) -ne 0x20b){throw 'Tester not AMD64 PE32+'}
  if((Hash $frozenExe) -cne $frozenTesterHash){throw 'Frozen EXE changed'}
  Atomic-Json $testerReceipt ([ordered]@{Source=$testerSource;SourceBlob=$testerBlob;ExePath=(Rel $experiment $exe);ExeSHA256=$testerHash;FrozenSource=$frozenTesterSource;FrozenTesterSHA256=$frozenTesterHash;FrozenExeUnchanged=$true;ExternalObserver=$true;SourceMapSHA256=(Hash $map);CompilerSHA256=(Hash (Join-Path $vcBin 'cl.exe'));LinkerSHA256=(Hash (Join-Path $vcBin 'link.exe'));BuildLogSHA256=(Hash (Join-Path $work 'ExploreBuild.log'));VCVersion=$vcVersion})

 }
 # The already verified product is reused exactly; no driver rebuild/re-sign.
 if(-not(Test-Path -LiteralPath $localCandidate -PathType Container)){throw 'Existing FirstRelease signed package missing; no replacement build or signing in T02'}
 $si=Read-Json (Join-Path $localCandidate 'SigningIdentity.json')
 if($si.CandidateDriver -cne $sourceSha -or $si.BaseDriver -cne '1cc792f2c234e2e0985143571127f1b17b3d6677' -or $si.SignerThumbprint -cne $thumb -or -not $si.SignedImageEquivalent){throw 'Candidate signing receipt mismatch'}
 if((Hash (Join-Path $localCandidate 'BuildEvidence\SourceBlobs.csv')) -cne $si.SourceMapSHA256 -or (Hash (Join-Path $localCandidate 'BuildEvidence\BuildIdentity.json')) -cne $si.BuildIdentitySHA256){throw 'Candidate build receipt mismatch'}
 $bi=Read-Json (Join-Path $localCandidate 'BuildEvidence\BuildIdentity.json')
 if($bi.CandidateDriver -cne $sourceSha -or $bi.FrozenDriver -cne $si.BaseDriver -or $bi.UnsignedSysSHA256 -cne $si.UnsignedSysSHA256){throw 'Candidate build identity mismatch'}
 if($si.SignedSysSHA256 -cne $newSys -or $si.InfSHA256 -cne $newInfHash -or $si.CatSHA256 -cne $newCatHash){throw 'FirstRelease measured package identity mismatch'}
 foreach($h in @($newSys,$newInfHash,$newCatHash)){if($h -notmatch '^[0-9A-Fa-f]{64}$'){throw 'Invalid new signed package identity'}}
 $sourceMap=@(Import-Csv -LiteralPath (Join-Path $localCandidate 'BuildEvidence\SourceBlobs.csv'))
 $renderRow=@($sourceMap|Where-Object {$_.Path -ceq 'product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp'})
 if($sourceMap.Count -ne 44 -or $renderRow.Count -ne 1 -or $renderRow[0].Candidate -cne '5e75359152752a38c2819e3388620c898ca8b1b1'){throw 'Single host source identity mismatch'}
 Copy-Item -LiteralPath (Join-Path $localCandidate 'SigningIdentity.json') -Destination (Join-Path $work 'CandidateSigningIdentity.json')
 Copy-Item -LiteralPath (Join-Path $localCandidate 'BuildEvidence\BuildIdentity.json') -Destination (Join-Path $work 'CandidateBuildIdentity.json')
 Copy-Item -LiteralPath (Join-Path $localCandidate 'BuildEvidence\SourceBlobs.csv') -Destination (Join-Path $work 'CandidateSourceBlobs.csv')
 if((Hash (Join-Path $localCandidate 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $localCandidate 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $localCandidate 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate package hash mismatch'}
 $contract=[ordered]@{Schema='STEP08_T02_APP_SHARED_REQUESTER_PREPARATION_180S_V2';Authority=$authority;DriverSource=$sourceSha;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;TesterSource=$testerSource;TesterBlob=$testerBlob;TesterSHA256=$testerHash;FrozenTesterSHA256=$frozenTesterHash;Scenario='Application shared-route observation; Acer physical endpoint identity; ordinary silent WASAPI requester; application contribution review required; no security manipulation';NegotiationProbe='Live ARM/source/current/P2 mapped-period evidence by generation; actual format and notification changes reopen test requester automatically; Enter starts 180s; release at cutoff; no timed operator action';Seconds=180;Receiver='NORMAL/Pro Audio/7';ReferenceFrames48k=68;DeclaredHns=10000;P0='UNAVAILABLE'}
 $contractText=$contract|ConvertTo-Json -Depth 12
 if(Test-Path -LiteralPath $contractFile){if((Get-Content -LiteralPath $contractFile -Raw) -cne $contractText){throw 'Existing T01 contract differs'}}
 else{Atomic-Text $contractFile $contractText}
 $contractHash=Hash $contractFile
 $collected=Test-Path -LiteralPath $collectionFile
 if($collected){
  $collection=Read-Json $collectionFile
  if($collection.ContractSHA256 -cne $contractHash){throw 'Collected T01 contract mismatch'}
  $observation=Safe-Join $experiment $collection.Observation
  $mf=Join-Path $observation 'FileHashes.csv'
  if((Hash $mf) -cne $collection.ManifestSHA256){throw 'Collected T01 manifest mismatch'}
  foreach($item in (Import-Csv -LiteralPath $mf)){
   $f=Safe-Join $observation $item.RelativePath
   if((Get-Item -LiteralPath $f).Length -ne [long]$item.Bytes -or (Hash $f) -cne $item.SHA256){throw 'Collected T01 evidence mismatch'}
  }
  $verifiedCollection=$true
 }
 if(-not $collected -or (Test-Path -LiteralPath $journal)){
  if(-not $collected -and -not(Test-Path -LiteralPath $journal)){
   $phase='OBSERVER_SELF_TEST'
   Checked $exe @((Join-Path $work 'SupervisorSelfTest'),'--self-test-supervisor','MOCK_NO_AUDIO') (Join-Path $work 'SupervisorSelfTest.log')
   if((Get-Content -LiteralPath (Join-Path $work 'SupervisorSelfTest\SelfTest.txt')) -cnotcontains 'mock_supervisor=PASS'){throw 'Observer mock failure; no driver update'}
  }
  $phase='DRIVER_PREFLIGHT'
  $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
  $sign=Join-Path $kits 'bin\10.0.28000.0\x64\signtool.exe'
  $devcon=Join-Path $kits 'Tools\10.0.28000.0\x64\devcon.exe'
  foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tool unavailable'}}
  $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
  if((Get-Date) -lt $cert.NotBefore -or (Get-Date) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer/trust unavailable'}
  $boot=& bcdedit.exe /enum '{current}'
  if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
  $instance=OneAdapter
  $previous=Read-Json (Join-Path $latest 'AfterFunctionalPCM_Identity.json')
  if((Hash (Join-Path $latest 'AfterFunctionalPCM_Identity.json')) -cne '485657A5F316BE2605C567EB870ED822EDC8E919E736B285A200F715BC10144E' -or (Hash (Join-Path $latest 'FunctionalRecoveryEvidence.json')) -cne '98E460F625D76F238EF68204DD3BC8DBCFEA6B8B69C884DF604386788E3005C2' -or $instance -ine $previous.AdapterInstance){throw 'Last recovery evidence mismatch'}
  if((Hash (Join-Path $packageOrigin 'BaselineReuseIdentity.json')) -cne 'FAC2B16770FB2302D20D95710314228B0DF3A7185E37BBAED7A9E49409BF29E8' -or (Hash (Join-Path $packageOrigin 'CandidateStoreIdentity.json')) -cne '79F2317FF4F28A024207C8A00F98410F4D7057C18FB59505E538E8E85856EA7C'){throw 'P01 package provenance mismatch'}
  $package=Join-Path $work 'P01Package'
  $rollbackCopy=Join-Path $work 'Rollback'
  CopyExactPackage $localCandidate $package @($newSys,$newInfHash,$newCatHash)
  CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($restoreSys,$restoreInf,$restoreCat)
  $recoveryExe=Join-Path $work 'RecoveryStep04Test.exe'
  Copy-Item -LiteralPath (Join-Path $priorRun 'RecoveryStep04Test.exe') -Destination $recoveryExe
  if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'Recovery tester identity mismatch'}
  foreach($pkg in @($package,$rollbackCopy)){
   $tag=if($pkg -eq $package){'P01'}else{'Rollback'}
   PackageVerify $pkg $tag
   foreach($ext in @('sys','cat')){
    $sig=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
    if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ine $thumb -or (Get-Date) -ge $sig.SignerCertificate.NotAfter){throw "Package signer mismatch: $tag/$ext"}
   }
  }
  AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'P01Signed'
  $staged=@(Get-WindowsDriver -Online -All|Where-Object {$_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -ieq $restoreInf})
  if($staged.Count -ne 1){throw 'Unique exact staged rollback not found'}
  $stagedInf=[string]$staged[0].Driver;$stagedDir=Split-Path -Parent $staged[0].OriginalFileName
  if($stagedInf -ine $previous.PublishedInf){throw 'Rollback binding changed'}
  Initialize-RoleQuery
  Assert-StagedRollback
  $ready=$true

  if(Test-Path -LiteralPath $journal){Recover-Active}
  if(-not $collected){
   Assert-Binding $restoreSys $restoreInf $restoreCat 'InitialRollback'
   $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($experiment))
   if($drive.AvailableFreeSpace -lt 6GB){throw 'Insufficient space for raw T01 evidence and archive'}
   # Read-only process context; no game execution or security changes.
   # A process name is contextual evidence, not an external rejection.
   $game=@(Get-Process -ErrorAction Stop|Where-Object {$_.ProcessName -match '(?i)djmax|xigncode|xhunter|x3watch'}|Select-Object ProcessName,Id)
   $observedUtc=[DateTime]::UtcNow.ToString('o')
   Atomic-Json (Join-Path $work 'GameProcessNameObservation.json') @{UTC=$observedUtc;Count=$game.Count;Processes=$game;Disposition='NAME_OBSERVATION_ONLY';DJMAX='SESSION_EVIDENCE_REVIEW_REQUIRED';ExternalRejection='NOT_ESTABLISHED_BY_NAME'}
   Write-Host "GAME_PROCESS_NAME_OBSERVATION UTC=$observedUtc COUNT=$($game.Count)"
   foreach($p in $game){Write-Host "OBSERVED_NAME=$($p.ProcessName) PID=$($p.Id)"}
   # Normal installation and actual external error handling remain unchanged.
   Atomic-Json (Join-Path $work 'Environment.json') @{OSBuild=(Get-CimInstance Win32_OperatingSystem).BuildNumber;PowerPlan=(& powercfg.exe /getactivescheme|Out-String).Trim();DJMAX='SESSION_EVIDENCE_REVIEW_REQUIRED';Source='Application PCM; ordinary WASAPI silent requester; Acer physical default required';P0='UNAVAILABLE';MeasurementSeconds=180}
   Install-ForTrials
   $phase='T02_REFERENCE_SETUP'
   Write-Host 'Driver loaded. Automatic shared-period preparation; no timed playback action.'
   Write-Host 'Keep Acer X34 P default. Select Sound Device in DJMAX and set the format at your own pace. Enter only after setup; 180-second observation begins then.'
   Save-UsageContext 'T02_BeforePreparation'
   $phase='T02_REFERENCE_OBSERVE'
   $observation=Join-Path $work 'T02_AppShared'
   $observerStarted=$true
   $rc=Logged $exe @($observation,'--observe-app-shared',$instance) (Join-Path $work 'T02_Console.log')
   if(-not(Test-Path -LiteralPath $observation)){throw "Observer failed before evidence directory, exit=$rc"}
   Assert-NoLiveTester
   $mf=Join-Path $observation 'FileHashes.csv'
   New-Manifest $observation $mf @($mf)
   $collection=[ordered]@{ContractSHA256=$contractHash;Observation=(Rel $experiment $observation);ManifestSHA256=(Hash $mf);ObserverExit=$rc;P01=$(if(Test-Path -LiteralPath (Join-Path $observation 'Results.txt')){(@(Get-Content -LiteralPath (Join-Path $observation 'Results.txt')|Where-Object {$_ -match '^P01='}) -join '')}else{'UNPROVEN'});UTC=[DateTime]::UtcNow.ToString('o')}
   Atomic-Json $collectionFile $collection
   $collected=$true;$verifiedCollection=$true
   try{Export-ObservationSnapshot 'COLLECTED_BEFORE_RECOVERY'}catch{Write-Warning "CAPTURE_REVIEW_SNAPSHOT_FAILED: $($_.Exception.Message)"}
   Save-UsageContext 'T02_After'
   # Observation evidence committed before recovery; no manual close/Enter.
   Recover-Active
  }
 }
 if(-not $collected){throw 'T01 collection unavailable'}
 $phase='COLLECTION_COMPLETE';$code=0
}catch{
 $err=$_.Exception.Message;Write-Warning "$phase : $err"
 if(Test-Path -LiteralPath $work){
  Atomic-Text (Join-Path $work 'Failure.txt') $err
  Atomic-Json (Join-Path $work 'FailureDetail.json') @{UTC=[DateTime]::UtcNow.ToString('o');Phase=$phase;Message=$err;ErrorId=$_.FullyQualifiedErrorId;Category=[string]$_.CategoryInfo;OriginalError=($_|Out-String);Attribution='See original command/observer logs; do not infer anti-cheat from a process name'}
 }
}finally{
 if($observerStarted -and -not $snapshotMade){try{Export-ObservationSnapshot 'PARTIAL_OR_PRE_RECOVERY'}catch{Write-Warning "CAPTURE_REVIEW_SNAPSHOT_FAILED: $($_.Exception.Message)"}}
 if($ready -and -not $recoveryInProgress -and (Test-Path -LiteralPath $journal)){
  try{Recover-Active}catch{$code=2;$recovery='HOLD';Write-Warning "RECOVERY_HOLD: $($_.Exception.Message)"}
 }elseif(Test-Path -LiteralPath $journal){$code=2;$recovery='HOLD';Write-Warning 'RECOVERY_HOLD: journal retained'}
 if(Test-Path -LiteralPath $work){
  Atomic-Json (Join-Path $work 'RunStatus.json') @{Authority=$authority;RetestAuthority=$retestAuthority;Phase=$phase;ExitCode=$code;ObserverExit=$collection.ObserverExit;Recovery=$recovery;DriverSource=$sourceSha;DriverSYS=$newSys;TesterSHA256=$testerHash;DriverBuildPerformed=$built;DriverSigningPerformed=$signed;Error=$err}
 }
 if($verifiedCollection){
  try{
   $archiveBase=$experiment+'_'+$stamp
   $manifest=Join-Path $experiment 'FileHashes.csv'
   New-Manifest $experiment $manifest @($manifest)
   # Direct 7z volume archive: no intermediate ZIP, no recompression.
   $raw=$archiveBase+'.7z'
   New-7ZipArchive $experiment $raw -Split
   # Enumerate by prefix and match exact numeric suffix separately.
   $parts=@(Get-ChildItem -LiteralPath $archiveParent -File -Filter ([IO.Path]::GetFileName($raw)+'.*')|Where-Object {$_.Name -match '\.\d{3,}$'}|Sort-Object Name)
   if(-not $parts.Count){throw '7-Zip volumes missing'}
   for($i=0;$i -lt $parts.Count;$i++){
    if($parts[$i].Name -cne ([IO.Path]::GetFileName($raw)+('.{0:D3}' -f ($i+1))) -or $parts[$i].Length -le 0 -or $parts[$i].Length -gt 400MB -or ($i -lt $parts.Count-1 -and $parts[$i].Length -ne 400MB)){throw '7-Zip volume sequence/size mismatch'}
   }
   $volumes=@($parts|ForEach-Object {@{Name=$_.Name;Bytes=$_.Length;SHA256=(Hash $_.FullName)}})
   $identity=[ordered]@{Format='7z';Compressor='7-Zip';FirstVolume=$parts[0].Name;VolumeBytes=400MB;Parts=$volumes}
   $rawIdentity=$identity|ConvertTo-Json -Depth 8
   $review7z=$archiveBase+'_Review.7z'
   Export-Review7Zip $review7z 'FINAL_WITH_RECOVERY_DISPOSITION' -Strict -RawIdentity $rawIdentity
   $reviewHash=Hash $review7z
   Write-Host "SEND_REVIEW_ONLY=$review7z SHA256=$reviewHash"
   Atomic-Json ($archiveBase+'_Transfer.json') @{Compressor='7-Zip';RawFormat='7z';RawArchive=$parts[0].FullName;RawSHA256=$volumes[0].SHA256;RawSHA256Scope='First volume only; see Parts for all SHA256';Parts=$volumes;ReviewFormat='7z';ReviewArchive=$review7z;ReviewSHA256=$reviewHash;RawPolicy='LOCAL ONLY; actual app PCM; do not upload or publish';Recovery=$recovery;RecoveryJournalRetained=(Test-Path -LiteralPath $journal)}
   Write-Host "LOCAL_RAW_FIRST_VOLUME=$($parts[0].FullName) VOLUMES=$($parts.Count)"
   if(-not(Test-Path -LiteralPath $journal)){Atomic-Json $completion @{Archive=$raw;Review=$review7z;UTC=[DateTime]::UtcNow.ToString('o');ObserverExit=$collection.ObserverExit;Recovery=$recovery}}
  }catch{$code=2;Write-Warning "ARCHIVE_HOLD: $($_.Exception.Message); repeat command without new measurement"}
 }
 if(-not $verifiedCollection -and (Test-Path -LiteralPath $work) -and $seven){
  try{
   $failureArchive=$experiment+'_'+$stamp+'_FailureReview.7z'
   Export-Review7Zip $failureArchive 'INCOMPLETE_NO_QUALIFICATION'
   Write-Host "SEND_REVIEW_ONLY=$failureArchive SHA256=$(Hash $failureArchive)"
  }catch{Write-Warning "FAILURE_REVIEW_UNAVAILABLE: $($_.Exception.Message)"}
 }
 Write-Host "T02_REFERENCE_EXIT=$code OBSERVER_EXIT=$($collection.ObserverExit) P01=$($collection.P01) RECOVERY=$recovery"
 $runLock.Dispose()
}
exit $code
