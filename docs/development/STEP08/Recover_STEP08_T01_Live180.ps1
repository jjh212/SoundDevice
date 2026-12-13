# STEP08 T01 recovery-only: verify existing rollback after DevCon exit 1; never rebuild, reinstall candidate, recapture or reboot.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [string]$UsageNote)
$ExperimentRoot='D:\SoundDeviceLab\STEP08_T01_Live180'
$ErrorActionPreference='Stop'
if((Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'Runner hash mismatch'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$authority='669f423b6705c346ca7dc79ce0836a738811eb6b'
$Stage=8
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$runLock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
# Independent final root; never migrate, merge or modify prior experiment evidence.
try{
 $experiment=[IO.Path]::GetFullPath($ExperimentRoot).TrimEnd('\')
 $archiveParent=Split-Path -Parent $experiment
 foreach($oldRoot in @((Join-Path $root 'P02_PeriodExplore15'),'D:\SoundDeviceLab\P02_PeriodExplore15','D:\SoundDeviceLab\P02_PeriodCompare60','D:\SoundDeviceLab\P01_PeriodSelect30','D:\SoundDeviceLab\P01_Final68f180','D:\SoundDeviceLab\STEP08_T01','D:\SoundDeviceLab\STEP08_T01_R02')){
  if(Test-Path -LiteralPath (Join-Path $oldRoot 'ActiveRecovery.json')){throw 'Previous experiment has active recovery journal; recover with its original runner first'}
 }
}catch{$runLock.Dispose();throw}
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $experiment ('Runs\'+$stamp)
$journal=Join-Path $experiment 'ActiveRecovery.json'
$contractFile=Join-Path $experiment 'ExperimentContract.json'
$testerReceipt=Join-Path $experiment 'TesterContract.json'
$hardware='ROOT\AudioCodec'
$sourceSha='1b54d5327a48c39e5bd0917b99e281bb69a4e7d0'
$testerSource='ced3ed981454858709c72c882553478f482d381a'
$testerBlob='5d489f34e916714ceb38e6afe68e9232eb3ff3ac'
$frozenTesterSource='fe6860492e00ef737db92b62dddaf9e7464a5ac3'
$frozenTesterHash='C27A3D7C2482EF9862DFCFA0AB88A6CD5C0844FEFFF00D421413D868A47110D8'
$newSys=$null;$newInfHash=$null;$newCatHash=$null
$built=$false;$signed=$false
$localCandidate=Join-Path $experiment 'SignedCandidate'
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
$verifiedCollection=$false;$collection=$null
$done=@{}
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
 if($before.DeviceFormatBase64 -cne $after.DeviceFormatBase64){Write-Warning 'T01 intentional format change: shared format differs; recorded, no automatic setting change'}
 # T01 intentionally changes default routing; preserve observations without claiming restoration.
 for($i=0;$i -lt 2;$i++){
  if($before.DefaultRoles.Normalized[$i] -ine $after.DefaultRoles.Normalized[$i]){Write-Warning "T01 intentional routing: default output role $i differs; recorded, no automatic setting change"}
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
function Assert-NoLiveTester {
 if(@(Get-Process -Name PcmAppObserve180Test,PcmAppObserveTest,PcmFinal68f180Test,PcmPeriodSelect30Test,PcmPeriodCompare60Test,PcmPeriodExploreTest,PcmPSeriesTest,RecoveryStep04Test -ErrorAction SilentlyContinue).Count){throw 'A previous test process is still running; no driver update'}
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
 # The previous run reported successful installation with exit 1 (reboot requested).
 # Do not rerun update or reboot; first check real binding and service.
 $previousLog=Join-Path $experiment 'Runs\20261213-180130_150ca65d\Recovery_90431b24_Restore.log'
 if(-not(Test-Path -LiteralPath $previousLog -PathType Leaf)){throw 'Prior restoration log missing'}
 Atomic-Json (Join-Path $work ($tag+'_PriorUpdate.json')) @{ReportedExit=1;ReportedBy='Operator console';Log=(Rel $experiment $previousLog);LogSHA256=(Hash $previousLog);RebootRequested=$true;AutomaticReboot=$false}
 $null=Logged $devcon @('status',('@'+$instance)) (Join-Path $work ($tag+'_DeviceStatusBefore.log'))
 $already=$false
 try{Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_AlreadyRestored');$already=$true}catch{Atomic-Text (Join-Path $work ($tag+'_InitialBindingFailure.txt')) $_.Exception.Message}
 if(-not $already){
  # One targeted device restart is the only additional recovery action allowed.
  # Never restart unrelated devices or invoke system reboot; do not reinstall.
  $published=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
  if($published -ine $stagedInf){throw 'Rollback INF not bound; no automatic restart or reinstall'}
  $restartRC=Logged $devcon @('restart',('@'+$instance)) (Join-Path $work ($tag+'_DeviceRestart.log'))
  Atomic-Json (Join-Path $work ($tag+'_DeviceRestart.json')) @{Adapter=$instance;ExitCode=$restartRC;SystemRebootRequested=($restartRC -eq 1);SystemRebootPerformed=$false}
  if($restartRC -notin @(0,1)){throw "Targeted device restart exit=$restartRC"}
  WaitIdentity $restoreSys $restoreInf ($tag+'_Restored')
 }
 $null=Logged $devcon @('status',('@'+$instance)) (Join-Path $work ($tag+'_DeviceStatusAfter.log'))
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
 Atomic-Json (Join-Path $work ($tag+'_PASS.json')) @{Journal=$j;PCMExactAndClean=$true;DefaultRolesMatch=($communicationsMatch -and $consoleMultimediaMatch);ConsoleMultimediaMatch=$consoleMultimediaMatch;CommunicationsRoleMatch=$communicationsMatch;CommunicationsRoleAdvisoryOnly=$true;DeviceFormatMatch=($before.DeviceFormatBase64 -ceq $afterSettings.DeviceFormatBase64);ActualAppRouteVerified=$false;ExclusivePriorityVerified=$false;LoadedMemoryAttestation=$false;PriorDevConRebootRequest=$true;SystemRebootPerformed=$false;RebootRequirementResolvedByFunctionalTestOnly=$true}
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_Journal.json'))
 Remove-Item -LiteralPath $journal
 $script:recovery=if($communicationsMatch -and $consoleMultimediaMatch){'FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'}else{'FUNCTIONAL_CORE_PASS_ROUTING_DIFFERENCE_RECORDED'}
 $script:recoveryInProgress=$false
 Write-Host 'SELF_RECOVERY=PASS'
}

try{
 New-Item -ItemType Directory -Path $work -Force|Out-Null
 Write-Host "RESULT_ROOT=$experiment"
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Recover_STEP08_T01_Live180.ps1')
 foreach($required in @($collectionFile,$contractFile,$testerReceipt,(Join-Path $localCandidate 'SigningIdentity.json'))){if(-not(Test-Path -LiteralPath $required -PathType Leaf)){throw "Recovery-only prerequisite missing: $required"}}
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
 }else{throw 'Recovery-only: observer receipt unavailable'}

 # Existing package only; no build or signing.
 $si=Read-Json (Join-Path $localCandidate 'SigningIdentity.json')
 if($si.CandidateDriver -cne $sourceSha -or $si.BaseDriver -cne '1cc792f2c234e2e0985143571127f1b17b3d6677' -or $si.SignerThumbprint -cne $thumb -or -not $si.SignedImageEquivalent){throw 'Candidate signing receipt mismatch'}
 if((Hash (Join-Path $localCandidate 'BuildEvidence\SourceBlobs.csv')) -cne $si.SourceMapSHA256 -or (Hash (Join-Path $localCandidate 'BuildEvidence\BuildIdentity.json')) -cne $si.BuildIdentitySHA256){throw 'Candidate build receipt mismatch'}
 $bi=Read-Json (Join-Path $localCandidate 'BuildEvidence\BuildIdentity.json')
 if($bi.CandidateDriver -cne $sourceSha -or $bi.FrozenDriver -cne $si.BaseDriver -or $bi.UnsignedSysSHA256 -cne $si.UnsignedSysSHA256){throw 'Candidate build identity mismatch'}
 $newSys=[string]$si.SignedSysSHA256;$newInfHash=[string]$si.InfSHA256;$newCatHash=[string]$si.CatSHA256
 if((Hash (Join-Path $localCandidate 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $localCandidate 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $localCandidate 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate package hash mismatch'}
 $contract=[ordered]@{Schema='STEP08_T01_LIVE180_V1';Authority=$authority;DriverSource=$sourceSha;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;TesterSource=$testerSource;TesterBlob=$testerBlob;TesterSHA256=$testerHash;FrozenTesterSHA256=$frozenTesterHash;Scenario='T01 Chrome YouTube Windows shared, live attach, user format changes, nonprotected';Seconds=180;Receiver='NORMAL/Pro Audio/7';ReferenceFrames48k=68;DeclaredHns=10000;P0='UNAVAILABLE'}
 $contractText=$contract|ConvertTo-Json -Depth 12
 if(Test-Path -LiteralPath $contractFile){if((Get-Content -LiteralPath $contractFile -Raw) -cne $contractText){throw 'Existing T01 contract differs'}}
 else{throw 'Recovery-only: experiment contract missing'}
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
 if(-not $verifiedCollection){throw 'Recovery-only: collected evidence unavailable'}
 if(-not $collected -or (Test-Path -LiteralPath $journal)){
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

 }
 if(-not $collected){throw 'T01 collection unavailable'}
 $phase='COLLECTION_COMPLETE';$code=0
}catch{
 $err=$_.Exception.Message;Write-Warning "$phase : $err"
 if(Test-Path -LiteralPath $work){Atomic-Text (Join-Path $work 'Failure.txt') $err}
}finally{
 if($ready -and -not $recoveryInProgress -and (Test-Path -LiteralPath $journal)){
  try{Recover-Active}catch{$code=2;$recovery='HOLD';Write-Warning "RECOVERY_HOLD: $($_.Exception.Message)"}
 }elseif(Test-Path -LiteralPath $journal){$code=2;$recovery='HOLD';Write-Warning 'RECOVERY_HOLD: journal retained'}
 if(Test-Path -LiteralPath $work){
  Atomic-Json (Join-Path $work 'RunStatus.json') @{Authority=$authority;Phase=$phase;ExitCode=$code;ObserverExit=$collection.ObserverExit;Recovery=$recovery;DriverSource=$sourceSha;DriverSYS=$newSys;TesterSHA256=$testerHash;DriverBuildPerformed=$built;DriverSigningPerformed=$signed;Error=$err}
 }
 # Export verified observation even if functional recovery remains HOLD.
 if($verifiedCollection){
  try{
   $archiveBase=$experiment+'_'+$stamp
   $manifest=Join-Path $experiment 'FileHashes.csv'
   New-Manifest $experiment $manifest @($manifest)
   Add-Type -AssemblyName System.IO.Compression.FileSystem
   $zip=$archiveBase+'.zip'
   [IO.Compression.ZipFile]::CreateFromDirectory($experiment,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
   $zipHash=Hash $zip
   $reviewZip=$archiveBase+'_Review.zip'
   $review=[IO.Compression.ZipFile]::Open($reviewZip,[IO.Compression.ZipArchiveMode]::Create)
   try{
    foreach($file in Get-ChildItem -LiteralPath $experiment -Recurse -File){
     if($file.Name -in @('P1.etl','P2.bin')){continue}
     [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($review,$file.FullName,(Rel $experiment $file.FullName),[IO.Compression.CompressionLevel]::Optimal)
    }
    $entry=$review.CreateEntry('RawArchiveIdentity.txt');$writer=[IO.StreamWriter]::new($entry.Open())
    try{$writer.WriteLine("RawArchive=$([IO.Path]::GetFileName($zip))");$writer.WriteLine("SHA256=$zipHash");$writer.WriteLine("Bytes=$((Get-Item -LiteralPath $zip).Length)")}finally{$writer.Dispose()}
   }finally{$review.Dispose()}
   $parts=@()
   if((Get-Item -LiteralPath $zip).Length -gt 400MB){
    $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
    if(-not(Test-Path -LiteralPath $seven)){throw '7-Zip unavailable; raw archive retained'}
    & $seven a -t7z -mx=0 -v400m ($zip+'.7z') $zip
    if($LASTEXITCODE -ne 0){throw 'Split failed; raw archive retained'}
    $parts=@(Get-ChildItem -LiteralPath $archiveParent -File -Filter ([IO.Path]::GetFileName($zip)+'.7z.*')|Sort-Object Name)
    if($parts.Count -lt 2){throw 'Split files missing'}
    for($i=0;$i -lt $parts.Count;$i++){
     if($parts[$i].Name -cne ([IO.Path]::GetFileName($zip)+'.7z'+('.{0:D3}' -f ($i+1))) -or $parts[$i].Length -le 0 -or ($i -lt $parts.Count-1 -and $parts[$i].Length -ne 400MB)){throw 'Split part sequence/size mismatch'}
    }
   }
   Atomic-Json ($archiveBase+'_Transfer.json') @{RawArchive=$zip;RawSHA256=$zipHash;Parts=@($parts|ForEach-Object {@{Name=$_.Name;Bytes=$_.Length}});ReviewArchive=$reviewZip;ReviewSHA256=(Hash $reviewZip);RawPolicy='LOCAL ONLY; actual app PCM; do not upload or publish';Recovery=$recovery;RecoveryJournalRetained=(Test-Path -LiteralPath $journal)}
   Write-Host "LOCAL_RAW=$zip SHA256=$zipHash"
   Write-Host "SEND_REVIEW_ONLY=$reviewZip SHA256=$(Hash $reviewZip)"
  }catch{$code=2;Write-Warning "ARCHIVE_HOLD: $($_.Exception.Message); repeat command without new measurement"}
 }
 Write-Host "T01_RECOVERY_EXIT=$code OBSERVER_EXIT=$($collection.ObserverExit) P01=$($collection.P01) RECOVERY=$recovery"
 $runLock.Dispose()
}
exit $code
