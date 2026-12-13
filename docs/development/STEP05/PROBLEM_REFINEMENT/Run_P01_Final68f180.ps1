# STEP05-07 final common 68f: 8 x 180s; P01-only qualification, all P metrics.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [string]$UsageNote)
$ExperimentRoot='D:\SoundDeviceLab\P01_Final68f180'
$ErrorActionPreference='Stop'
if((Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'Runner hash mismatch'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$authority='0f3709b3bd790b0b7b81bf4b4140a11cd76f3169'
$Stage=2
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$runLock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
# Independent final root; never migrate, merge or modify prior experiment evidence.
try{
 $experiment=[IO.Path]::GetFullPath($ExperimentRoot).TrimEnd('\')
 $archiveParent=Split-Path -Parent $experiment
 foreach($oldRoot in @((Join-Path $root 'P02_PeriodExplore15'),'D:\SoundDeviceLab\P02_PeriodExplore15','D:\SoundDeviceLab\P02_PeriodCompare60','D:\SoundDeviceLab\P01_PeriodSelect30')){
  if(Test-Path -LiteralPath (Join-Path $oldRoot 'ActiveRecovery.json')){throw 'Previous experiment has active recovery journal; recover with its original runner first'}
 }
}catch{$runLock.Dispose();throw}
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $experiment ('Runs\'+$stamp)
$journal=Join-Path $experiment 'ActiveRecovery.json'
$contractFile=Join-Path $experiment 'ExperimentContract.json'
$testerReceipt=Join-Path $experiment 'TesterContract.json'
$hardware='ROOT\AudioCodec'
$sourceSha='1cc792f2c234e2e0985143571127f1b17b3d6677'
$testerSource='fe6860492e00ef737db92b62dddaf9e7464a5ac3'
$testerBlob='6e619f0c698257fa8d2c01fe15661a55d71399da'
$frozenTesterSource='637af9e72fbe23c1374cc9c8f3d969055d920351'
$frozenTesterHash='43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1'
$newSys='8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450'
$newInfHash='0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B'
$newCatHash='30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
$priorRun=Join-Path $root 'STEP07_R64_BoundedCause_20261212-180656_51504125'
$p01Run=Join-Path $root 'STEP07_P01_Turn01_20261212-220440_5b0671f5'
$latest=Join-Path $root 'STEP07_P02_C02_20261213-013103_1c2745dd'
$packageOrigin=Join-Path $root 'STEP07_P01_Turn01_20261212-215209_a0ea0d36'
$rates=@(44100,48000,88200,96000,176400,192000,352800,384000)
$refs=@(68)
$matrix=@(foreach($f in $refs){foreach($r in $rates){
 [pscustomobject]@{ID=('F{0:D3}_{1}' -f $f,$r);RefFrames=$f;Rate=$r;Frames=[int][math]::Floor(($f*1.0*$r+24000)/48000);Seconds=180}
}})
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
     if(i!=2) throw;
     ids[i]="COMMUNICATIONS_UNAVAILABLE:"+ex.HResult.ToString("X8");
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
 if($before.DeviceFormatBase64 -cne $after.DeviceFormatBase64){throw 'HOLD: Sound Device shared default format differs'}
 # Explicitly selected exclusive render endpoint is independent of the communications role.
 # Keep console/multimedia and device-format checks; report communications differences only.
 for($i=0;$i -lt 2;$i++){
  if($before.DefaultRoles.Normalized[$i] -ine $after.DefaultRoles.Normalized[$i]){throw "HOLD: default output role $i differs"}
 }
 if(-not (Communications-Match $before $after)){
  Write-Warning "COMMUNICATIONS_ROLE_DIFFERENCE: recorded only; no Windows setting change"
 }
}
function Communications-Match($before,$after){
 $a=[string]$before.DefaultRoles.Normalized[2];$b=[string]$after.DefaultRoles.Normalized[2]
 return [bool]($a -and $b -and $a -notlike 'COMMUNICATIONS_UNAVAILABLE:*' -and $b -notlike 'COMMUNICATIONS_UNAVAILABLE:*' -and $a -ieq $b)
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
function Case-Parent($case){Join-Path $experiment ('F{0:D3}\{1}' -f $case.RefFrames,$case.Rate)}
function Load-Completed {
 foreach($case in $matrix){
  $cp=Case-Parent $case
  if(-not(Test-Path -LiteralPath $cp)){continue}
  foreach($attemptDir in @(Get-ChildItem -LiteralPath $cp -Directory -Filter 'attempt_*'|Sort-Object Name)){
   $marker=Join-Path $attemptDir.FullName 'Complete.json'
   if(-not(Test-Path -LiteralPath $marker -PathType Leaf)){continue}
   try{
    $m=Read-Json $marker
    if($m.ContractSHA256 -cne $contractHash -or $m.ID -cne $case.ID -or $m.RefFrames -ne $case.RefFrames -or $m.Rate -ne $case.Rate -or $m.Frames -ne $case.Frames -or $m.Seconds -ne 180 -or $m.TesterSHA256 -cne $testerHash -or $m.DriverSYS -cne $newSys -or $m.DriverINF -cne $newInfHash -or $m.DriverCAT -cne $newCatHash){throw 'Attempt contract mismatch'}
    $manifest=Join-Path $attemptDir.FullName 'FileHashes.csv'
    if((Hash $manifest) -cne $m.ManifestSHA256){throw 'Attempt manifest hash mismatch'}
    Check-Manifest $attemptDir.FullName $manifest
    $resultPath=Join-Path $attemptDir.FullName 'Result.json'
    if((Hash $resultPath) -cne $m.ResultSHA256){throw 'Attempt result hash mismatch'}
    $record=Read-Json $resultPath
    if($record.ID -cne $case.ID -or $record.Seconds -ne 180 -or $record.Frames -ne $case.Frames -or $record.Status -notin @('MEASURED','NEGOTIATION_REJECTED','P01_FAILURE_RECORDED')){throw 'Attempt result not complete'}
    $done[$case.ID]=$record
    break
   }catch{Write-Warning ("Preserved invalid/incompatible attempt {0}: {1}" -f $attemptDir.FullName,$_.Exception.Message)}
  }
 }
}
function Max-Value($records,[string]$field){
 $v=@($records|ForEach-Object {if($null -ne $_.$field -and "$($_.$field)" -ne ''){[double]$_.$field}})
 if($v.Count){return ($v|Measure-Object -Maximum).Maximum}
 return $null
}
function Save-Progress {
 $all=@(foreach($case in $matrix){if($done.ContainsKey($case.ID)){$done[$case.ID]}else{
  [pscustomobject]@{ID=$case.ID;RefFrames=$case.RefFrames;Rate=$case.Rate;Frames=$case.Frames;Seconds=180;Status='PENDING';Attempt=$null}
 }})
 $progress=@($all|Select-Object ID,RefFrames,Rate,Frames,Seconds,Status,Attempt)
 Atomic-Csv (Join-Path $experiment 'Progress.csv') $progress
 $records=@($matrix|Where-Object {$done.ContainsKey($_.ID)}|ForEach-Object {$done[$_.ID]})
 if($records.Count){Atomic-Csv (Join-Path $experiment 'Trials.csv') $records}
 $summary=@(foreach($f in $refs){
  $a=@($records|Where-Object {$_.RefFrames -eq $f})
  $measured=@($a|Where-Object {$_.Status -eq 'MEASURED'})
  $p123=@($a|Where-Object {$_.P01 -eq $true -and $_.P02 -eq $true -and $_.P03 -eq $true})
  $p4u=@($a|Where-Object {$_.P04U -eq $true});$p4l=@($a|Where-Object {$_.P04L -eq $true})
  $p5u=@($a|Where-Object {$_.P05U -eq $true});$p5l=@($a|Where-Object {$_.P05L -eq $true})
  [pscustomobject]@{RefFrames=$f;Nominal48kMs=$f/48.0;Finalized=$a.Count;Measured=$measured.Count;P01=@($a|Where-Object {$_.P01 -eq $true}).Count;Eligible=($a.Count -eq 8 -and @($a|Where-Object {$_.P01 -eq $true}).Count -eq 8);P01FailedRates=(@($a|Where-Object {$_.P01 -ne $true}|ForEach-Object {$_.Rate}) -join ';');P02=@($a|Where-Object {$_.P02 -eq $true}).Count;P03=@($a|Where-Object {$_.P03 -eq $true}).Count;P01_P03=$p123.Count;P04U=$p4u.Count;P04L=$p4l.Count;P05U=$p5u.Count;P05L=$p5l.Count;P01_P04U=@($p123|Where-Object {$_.P04U -eq $true}).Count;P01_P04L=@($p123|Where-Object {$_.P04L -eq $true}).Count;P01_P05U=@($p123|Where-Object {$_.P04U -eq $true -and $_.P05U -eq $true}).Count;P01_P05L=@($p123|Where-Object {$_.P04L -eq $true -and $_.P05L -eq $true}).Count;P123FailedRates=(@($a|Where-Object {-not ($_.P01 -eq $true -and $_.P02 -eq $true -and $_.P03 -eq $true)}|ForEach-Object {$_.Rate}) -join ';');P04UFailedRates=(@($a|Where-Object {$_.P04U -eq $false}|ForEach-Object {$_.Rate}) -join ';');P04LFailedRates=(@($a|Where-Object {$_.P04L -eq $false}|ForEach-Object {$_.Rate}) -join ';');P05UFailedRates=(@($a|Where-Object {$_.P05U -eq $false}|ForEach-Object {$_.Rate}) -join ';');P05LFailedRates=(@($a|Where-Object {$_.P05L -eq $false}|ForEach-Object {$_.Rate}) -join ';');PendingRates=(@($matrix|Where-Object {$_.RefFrames -eq $f -and -not $done.ContainsKey($_.ID)}|ForEach-Object {$_.Rate}) -join ';');WorstAbsPPM=(Max-Value $measured 'AbsPPM');WorstPhasePPMs=(Max-Value $measured 'PhasePPMs');WorstJitterP99=(Max-Value $measured 'JitterP99');WorstJitterMax=(Max-Value $measured 'JitterMax');WorstT01P50=(Max-Value $measured 'T01P50');WorstT01P99=(Max-Value $measured 'T01P99');WorstT01Max=(Max-Value $measured 'T01Max');WorstT12P50=(Max-Value $measured 'T12P50');WorstT12P99=(Max-Value $measured 'T12P99');WorstT12Max=(Max-Value $measured 'T12Max');WorstT02P50=(Max-Value $measured 'T02P50');WorstT02P99=(Max-Value $measured 'T02P99');WorstT02Max=(Max-Value $measured 'T02Max');WorstCpuMs=(Max-Value $measured 'ProcessCpuMs');WorstCpuOneCorePct=(Max-Value $measured 'ProcessCpuOneCorePct');WorstWorkingSetBytes=(Max-Value $measured 'PeakWorkingSetBytes');WorstPrivateBytes=(Max-Value $measured 'PeakPrivateBytes');T01Over10ms=(@($measured|Where-Object {$_.T01Max -gt 10}).Count -gt 0)}
 })
 Atomic-Csv (Join-Path $experiment 'CandidateSummary.csv') $summary
 Atomic-Json (Join-Path $experiment 'Progress.json') ([ordered]@{ContractSHA256=$contractHash;Finalized=$done.Count;Planned=8;Pending=(8-$done.Count);P01PassCount=@($records|Where-Object {$_.P01 -eq $true}).Count;Measured=@($records|Where-Object {$_.Status -eq 'MEASURED'}).Count;UTC=[DateTime]::UtcNow.ToString('o');LatestRun=$stamp})
 Write-Host "PROGRESS=$($done.Count)/8 ROOT=$experiment"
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
 if(@(Get-Process -Name PcmFinal68f180Test,PcmPeriodSelect30Test,PcmPeriodCompare60Test,PcmPeriodExploreTest,PcmPSeriesTest,RecoveryStep04Test -ErrorAction SilentlyContinue).Count){throw 'A previous test process is still running; no driver update'}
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
  Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Restore.log'))
  WaitIdentity $restoreSys $restoreInf ($tag+'_Restored')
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
 Atomic-Json (Join-Path $work ($tag+'_PASS.json')) @{Journal=$j;PCMExactAndClean=$true;DefaultRolesMatch=$communicationsMatch;ConsoleMultimediaMatch=$true;CommunicationsRoleMatch=$communicationsMatch;CommunicationsRoleAdvisoryOnly=$true;DeviceFormatMatch=$true;ActualAppRouteVerified=$false;ExclusivePriorityVerified=$false;LoadedMemoryAttestation=$false}
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_Journal.json'))
 Remove-Item -LiteralPath $journal
 $script:recovery=if($communicationsMatch){'FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'}else{'FUNCTIONAL_CORE_PASS_COMMUNICATIONS_DIFFERENCE_RECORDED'}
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
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Existing signer validity margin exhausted'}
 if((Hash $exe) -cne $testerHash -or (Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate/tester identity lost'}
 $record=[ordered]@{ContractSHA256=$contractHash;Adapter=$instance;Run=$stamp;Epoch=$script:epoch;CandidateSYS=$newSys;CandidateINF=$newInfHash;CandidateCAT=$newCatHash;RollbackSYS=$restoreSys;RollbackINF=$restoreInf;RollbackCAT=$restoreCat;BeforeSettingsPath=(Rel $experiment $bp);BeforeSettingsSHA256=(Hash $bp);UTC=[DateTime]::UtcNow.ToString('o')}
 Atomic-Json $journal $record
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_RecoveryPlan.json'))
 $script:recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Update.log'))
 WaitIdentity $newSys $newInfHash ($tag+'_Installed')
 Assert-Binding $newSys $newInfHash $newCatHash ($tag+'_Candidate')
 $null=Probe ($tag+'_CandidateEndpoint')
 $script:sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
 Save-UsageContext $tag
}
function Dbl($x){[double]::Parse([string]$x,[Globalization.CultureInfo]::InvariantCulture)}
function Within($values,$limits){
 if($values.Count -ne $limits.Count){return $false}
 for($i=0;$i -lt $values.Count;$i++){if($null -eq $values[$i] -or [double]$values[$i] -lt 0 -or [double]$values[$i] -gt $limits[$i]){return $false}}
 return $true
}
# Supplementary P03 analysis: original exact-matched P1 QPC from DelayObservations.csv.
# Original Clock.csv, measurements and P01 qualification are unchanged.
function Get-GapDetail([string]$dir,[int]$rate,[int]$frames,[int]$seconds,$clock,[string]$attempt){
 $context=@(Get-Content -LiteralPath (Join-Path $dir 'Context.txt')|Where-Object {$_ -match '^qpc_frequency=\d+$'})
 if($context.Count -ne 1){throw 'QPC frequency unavailable'}
 $frequency=[long]($context[0].Split('=')[1])
 if($frequency -le 0){throw 'Invalid QPC frequency'}
 $total=[long]$rate*$seconds
 $nominal=1000.0*$frames/$rate
 $events=New-Object 'System.Collections.Generic.List[object]'
 $pending=New-Object 'System.Collections.Generic.List[object]'
 $firstQ=[long]0;$lastQ=[long]0;$firstFrame=[long]0;$lastFrame=[long]0;$lastPhase=0.0;$intervals=0;$excess=0.0;$worstExcess=0.0
 foreach($row in (Import-Csv -LiteralPath (Join-Path $dir 'DelayObservations.csv'))){
  $frame=[long]$row.first_frame
  if($frame -ge $total -or $frame+$frames -gt $total){continue}
  if([long]$row.signal_weight -ne $frames){throw 'Full-packet weight mismatch'}
  $q=[long]$row.p1_qpc
  if($firstQ -eq 0){$firstQ=$q;$firstFrame=$frame}
  else{
   if($q -le $lastQ -or $frame -ne $lastFrame+$frames){throw 'Nonconsecutive P1 observation'}
   $gap=1000.0*($q-$lastQ)/$frequency
   $phase=1000.0*($q-$firstQ)/$frequency-1000.0*($frame-$firstFrame)/$rate
   for($i=$pending.Count-1;$i -ge 0;$i--){
    $event=$pending[$i]
    if($phase -le $event.PreGapPhaseMs){
     $event.Recovered=$true;$event.RecoveryIntervals=[long](($frame-$event.Frame)/$frames)
     $event.RecoveryMs=1000.0*($q-$event.Qpc)/$frequency
     $pending.RemoveAt($i)
    }
   }
   if($gap -gt 2*$nominal){
    $over=$gap-2*$nominal;$excess+=$over;$worstExcess=[math]::Max($worstExcess,$over)
    $event=[pscustomobject][ordered]@{Frame=$frame;Qpc=$q;GapMs=$gap;ExcessOver2TMs=$over;PreGapPhaseMs=$lastPhase;PostGapPhaseMs=$phase;Recovered=$false;RecoveryIntervals=$null;RecoveryMs=$null}
    $events.Add($event);$pending.Add($event)
   }
   $lastPhase=$phase;$intervals++
  }
  $lastQ=$q;$lastFrame=$frame
 }
 if($intervals -ne [long]$clock.intervals -or $events.Count -ne [long]$clock.gaps_over_2T){throw 'Supplementary gap count differs from original Clock.csv'}
 if($events.Count){Atomic-Csv (Join-Path $attempt 'GapEvents.csv') ($events.ToArray())}
 return [pscustomobject]@{Status='MEASURED';Intervals=$intervals;GapCount=$events.Count;MinGapMs=(Dbl $clock.min_gap_ms);MaxGapMs=(Dbl $clock.max_gap_ms);MeanGapMs=(Dbl $clock.mean_gap_ms);TotalExcessOver2TMs=$excess;MaxExcessOver2TMs=$worstExcess;RecoveredCount=($events.Count-$pending.Count);UnrecoveredAtEnd=$pending.Count;FinalPhaseMs=$lastPhase;RecoveryDefinition='First subsequent full packet phase at or below pre-gap phase; descriptive, not a gate'}
}
function Invoke-ExploreCase($case){
 $label=$case.ID;$rate=[int]$case.Rate;$frames=[int]$case.Frames;$seconds=180;$bits=16;$valid=16;$encoding=1;$priority='NORMAL';$loadThreads=0
 $script:phase=$label
 $cp=Case-Parent $case
 New-Item -ItemType Directory -Path $cp -Force|Out-Null
 $next=1
 foreach($existing in @(Get-ChildItem -LiteralPath $cp -Directory -Filter 'attempt_*')){if($existing.Name -match '^attempt_(\d+)$'){$next=[math]::Max($next,([int]$Matches[1]+1))}}
 $attempt=Join-Path $cp ('attempt_{0:D3}' -f $next)
 New-Item -ItemType Directory -Path $attempt|Out-Null
 $dir=Join-Path $attempt 'Raw'
 $startUtc=[DateTime]::UtcNow.ToString('o')
 Atomic-Json (Join-Path $attempt 'Start.json') @{Case=$case;StartUtc=$startUtc;Run=$stamp;Epoch=$script:epoch;ContractSHA256=$contractHash;TesterSHA256=$testerHash;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;RunnerSHA256=$ExpectedRunnerSHA256}
 if((Hash $exe) -cne $testerHash){throw 'Tester identity changed'}
 Write-Host "CASE=$label FRAMES=$frames RATE=$rate SECONDS=180 FINALIZED=$($done.Count)/8"
 $savedPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
 try{
  [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$priority,'Process')
  $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,"$rate","$bits","$valid","$encoding","$seconds","$loadThreads","$frames") (Join-Path $attempt 'Console.log')
 }finally{$endUtc=[DateTime]::UtcNow.ToString('o');[Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$savedPriority,'Process')}
   $negotiation=Join-Path $dir 'Negotiation.txt'
   $negotiated=0
   if(Test-Path -LiteralPath $negotiation -PathType Leaf){
    $match=@(Get-Content -LiteralPath $negotiation | Where-Object {$_ -match '^negotiated_frames=\d+$'})
    if($match.Count -eq 1){$negotiated=[int]($match[0].Split('=')[1])}
   }
   $result=Join-Path $dir 'Results.txt'
   $pcmPass=$false
   if(Test-Path -LiteralPath $result -PathType Leaf){
    $lines=Get-Content -LiteralPath $result
    $pcmPass=($lines -ccontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS')
   }
   $boundary=Join-Path $dir 'Boundary.csv'
   $rows=@()
   if(Test-Path -LiteralPath $boundary -PathType Leaf){$rows=@(Import-Csv -LiteralPath $boundary)}
   $faults=@($rows|Where-Object {$_.branch -eq '13'}).Count
   $late=@($rows|Where-Object {$_.branch -eq '11'}).Count
   $b31=@($rows|Where-Object {$_.branch -eq '31'}).Count
   if($b31 -gt 0){$rows | Where-Object {$_.branch -eq '31'} | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $dir 'P01FaultBoundary.csv')}
   $recoveries=@($rows|Where-Object {$_.branch -eq '53'}).Count
   $spacing=@($rows|Where-Object {$_.branch -eq '54'}).Count
   $repayments=@($rows|Where-Object {$_.branch -eq '55'})
   $repayHns=[long]0
   foreach($r in $repayments){$repayHns+=([long]$r.eos_bytes*4294967296+[long]$r.flags)}
   $repayMs=$repayHns/10000.0
   $rebaseRows=@($rows|Where-Object {$_.branch -eq '56'})
   $rebaseHns=[long]0
   foreach($r in $rebaseRows){$rebaseHns+=([long]$r.eos_bytes*4294967296+[long]$r.flags)}
   $rebaseMs=$rebaseHns/10000.0
   $leadRows=@($rows|Where-Object {$_.branch -eq '57'})
   $guardRows=@($rows|Where-Object {$_.branch -eq '58'})
   $leadLastMs=$null
   if($leadRows.Count -gt 0){$lastLead=$leadRows[-1];$leadLastMs=([long]$lastLead.eos_bytes*4294967296+[long]$lastLead.flags)/10000.0}
   $notifySeen=(@($rows|Where-Object {$_.branch -eq '50'}).Count -gt 0)
   $slotSeen=(@($rows|Where-Object {$_.branch -eq '40' -or $_.branch -eq '41'}).Count -gt 0)
   $scheduling=Join-Path $dir 'ConsumerScheduling.txt'
   $schedulingOk=$false
   if(Test-Path -LiteralPath $scheduling -PathType Leaf){$sl=Get-Content -LiteralPath $scheduling;$schedulingOk=($sl -ccontains 'actual_credits=7' -and $sl -ccontains 'receiver_mmcss_registered=1' -and $sl -ccontains ('receiver_relative_priority='+$priority) -and $sl -ccontains 'receiver_priority_applied=1')}
   $loadOk=$false
   $trialContext=Join-Path $dir 'Context.txt'
   if(Test-Path -LiteralPath $trialContext -PathType Leaf){$ctx=Get-Content -LiteralPath $trialContext;$loadOk=($ctx -ccontains ('load_threads='+$loadThreads) -and $ctx -ccontains 'resource_counters_valid=1')}
    # B40/41 applicability is the frozen P01 ObserveSyntheticSlots whitelist.
    $slotRequired=($rate -eq 48000 -and $bits -eq 16 -and $valid -eq 16 -and $encoding -eq 1 -and $frames -in @(72,68,64,60,56,52,49,48,144,384,768,1536,3072,4800,480,1200,2400,3600))
    $diagnosticSeen=($notifySeen -and (-not $slotRequired -or $slotSeen) -and $schedulingOk -and $loadOk)
   $clockRows=@()
   $clockPath=Join-Path $dir 'Clock.csv'
   if(Test-Path -LiteralPath $clockPath -PathType Leaf){$clockRows=@(Import-Csv -LiteralPath $clockPath)}
   $clock=$null
   if($clockRows.Count -eq 1){$clock=$clockRows[0]}
   $clockMeasured=($null -ne $clock -and $clock.frames -eq "$frames" -and $clock.seconds -eq "$seconds" -and $clock.measurement_status -ceq 'MEASURED')
   $minHns=$null;$defaultHns=$null;$periodOk=$false;$periodValid=$false;$requestedHns=[long][math]::Round(10000000.0*$frames/$rate,0,[MidpointRounding]::AwayFromZero)
   $periodFile=Join-Path $dir 'DevicePeriod.txt'
   if(Test-Path -LiteralPath $periodFile -PathType Leaf){
    $pr=Get-Content -LiteralPath $periodFile
    $mn=@($pr|Where-Object {$_ -match '^minimum_hns=\d+$'})
    $df=@($pr|Where-Object {$_ -match '^default_hns=\d+$'})
    if($mn.Count -eq 1 -and $df.Count -eq 1){
     $minHns=[long]($mn[0].Split('=')[1]);$defaultHns=[long]($df[0].Split('=')[1])
     $periodValid=($pr -ccontains 'get_device_period_hr=0x0' -and $minHns -gt 0 -and $defaultHns -gt 0 -and $defaultHns -ge $minHns)
      $periodOk=($periodValid -and $minHns -le $requestedHns)
    }
   }
   $contextOk=$false;$sessionOk=$false;$sessionId=[uint64]0
   if(Test-Path -LiteralPath $trialContext){
    $ctx=Get-Content -LiteralPath $trialContext
    $contextOk=($ctx -ccontains "sample_rate=$rate" -and $ctx -ccontains "container_bits=$bits" -and $ctx -ccontains "valid_bits=$valid" -and $ctx -ccontains "encoding=$encoding" -and $ctx -ccontains "seconds=$seconds" -and $ctx -ccontains 'channels=2' -and $ctx -ccontains 'max_payload=307200' -and $ctx -ccontains 'max_requests=8' -and $ctx -ccontains 'max_retained_output_bytes=2458368')
    $ss=@($ctx|Where-Object {$_ -match '^session_id=[0-9]+$'})
    if($ss.Count -eq 1){$sessionId=[uint64]($ss[0].Split('=')[1]);$sessionOk=($sessionId -gt 0 -and $sessions.Add($sessionId))}
   }
   $rawOk=$true
   foreach($name in @('P1.etl','P2.bin','P2_observations.csv','Submissions.csv','TerminalStatus.bin','Caps.bin','Resources.csv','BoundaryStatus.txt','DelayMetrics.csv','DelayObservations.csv')){
    $p=Join-Path $dir $name
    if(-not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -le 0){$rawOk=$false}
   }
    $perf='SHORT_FORMAT_NOT_LONG_RUN_APPROVAL'
    $delay=@();$d=@{};$timingEvidence=$false
    if($rawOk -and $clockMeasured){
     $delay=@(Import-Csv -LiteralPath (Join-Path $dir 'DelayMetrics.csv'))
     foreach($z in $delay){if($d.ContainsKey($z.metric)){throw 'Duplicate delay metric'};$d[$z.metric]=$z}
     $timingEvidence=($delay.Count -eq 3 -and $d.ContainsKey('T01') -and $d.ContainsKey('T12') -and $d.ContainsKey('T02') -and @($delay|Where-Object {$_.measurement_status -cne 'MEASURED'}).Count -eq 0)
     foreach($v0 in @($clock.effective_rate_hz,$clock.drift_ms,$clock.rate_error_ppm,$clock.phase_pp_ms,$clock.intervals,$clock.jitter_p99_ms,$clock.jitter_max_ms,$d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms)){
      $v=0.0
      if(-not [double]::TryParse([string]$v0,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or [double]::IsNaN($v) -or [double]::IsInfinity($v)){$timingEvidence=$false}
     }
     if($timingEvidence -and ([double]$clock.effective_rate_hz -le 0 -or [long]$clock.intervals -le 0)){$timingEvidence=$false}
    }
    # Actual v1 terminal evidence, not the performance proposal, controls continuation.
    $clean=$false;$preArmReject=$false
    $terminalFile=Join-Path $dir 'TerminalStatus.bin'
    if(Test-Path -LiteralPath $terminalFile -PathType Leaf){
     $tb=[IO.File]::ReadAllBytes($terminalFile)
     if($tb.Length -eq 104 -and [BitConverter]::ToUInt32($tb,0) -eq 1 -and [BitConverter]::ToUInt32($tb,4) -eq 104){
      $state=[BitConverter]::ToUInt32($tb,16);$reason=[BitConverter]::ToUInt32($tb,20)
      $clean=($state -eq 5 -and $reason -in @(2,3) -and $sessionId -gt 0 -and [BitConverter]::ToUInt64($tb,8) -eq $sessionId -and [BitConverter]::ToUInt64($tb,24) -eq [BitConverter]::ToUInt64($tb,40) -and [BitConverter]::ToUInt64($tb,32) -eq [BitConverter]::ToUInt64($tb,48) -and [BitConverter]::ToUInt64($tb,56) -eq [uint64]::MaxValue -and [BitConverter]::ToUInt64($tb,64) -eq 0 -and [BitConverter]::ToUInt32($tb,72) -eq 0 -and [BitConverter]::ToUInt32($tb,76) -eq 0 -and [BitConverter]::ToUInt64($tb,80) -gt 0 -and [BitConverter]::ToUInt32($tb,96) -eq 0 -and [BitConverter]::ToUInt32($tb,100) -eq 0)
     }
    }
    # Known pre-ARM rejection only; no terminal, caps or trace may exist.
    $failureFile=Join-Path $dir 'Failure.txt'
    if($rc -eq 2 -and -not (Test-Path -LiteralPath $terminalFile) -and -not (Test-Path -LiteralPath (Join-Path $dir 'Caps.bin')) -and -not (Test-Path -LiteralPath (Join-Path $dir 'P1.etl')) -and (Test-Path -LiteralPath $failureFile)){
     $f=Get-Content -LiteralPath $failureFile -Raw
     $requestConfirmed=$false
      if(Test-Path -LiteralPath $negotiation -PathType Leaf){
       $requestRows=Get-Content -LiteralPath $negotiation
       $requestConfirmed=(@($requestRows|Where-Object {$_ -ceq "requested_frames=$frames"}).Count -eq 1 -and @($requestRows|Where-Object {$_ -ceq "requested_100ns=$requestedHns"}).Count -eq 1)
      }
      # Only identified pre-ARM rejection; invalid period/identity stays HOLD.
      $periodRejected=($periodValid -and $requestedHns -lt $minHns -and $f -match '^HOLD_OR_FAIL: requested period below live minimum or invalid device period\s*$')
      $formatRejected=($periodOk -and $f -match '(?i)^HOLD_OR_FAIL: (exact (extensible|PCM) format unsupported|Initialize exclusive/event) HRESULT=0x88890008\s*$')
      $frameRejected=($periodOk -and $negotiated -gt 0 -and $negotiated -ne $frames -and $f -match '^HOLD_OR_FAIL: exact requested frames not negotiated\s*$')
      $preArmReject=($requestConfirmed -and ($periodRejected -or $formatRejected -or $frameRejected))
      if($preArmReject){$null=GetMatchedEndpoint $dir}
    }
    $integrity=($contextOk -and $sessionOk -and $rawOk -and $negotiated -eq $frames -and $pcmPass -and $diagnosticSeen -and $faults -eq 0 -and $late -eq 0 -and $periodOk -and $clean)
    $continuity=($timingEvidence -and $clock.gaps_over_2T -eq '0' -and $clock.clock_gate -ceq 'PASS')
    # Preserve the original composite screen separately from cumulative P01.
    $normalScreen=($integrity -and $continuity -and $rc -eq 0)
    $execOK=$false;$pcmProof=$false;$boundaryOK=$false
    $errorsFile=Join-Path $dir 'ExecutionErrors.txt'
    if(Test-Path -LiteralPath $errorsFile -PathType Leaf){
     $er=@(Get-Content -LiteralPath $errorsFile)
     $execOK=($er.Count -eq 4 -and $er -ccontains 'producer=NONE' -and $er -ccontains 'receiver=NONE' -and $er -ccontains 'stop_and_drain=NONE' -and $er -ccontains 'terminal_status_valid=1' -and -not(Test-Path -LiteralPath $failureFile))
    }
    if(Test-Path -LiteralPath $result -PathType Leaf){
     $rl=@(Get-Content -LiteralPath $result)
     $required=@('modified_frames=0','missing_frames=0','extra_frames=0','metadata_mismatches=0','sequence_errors=0','duplicate_records=0','out_of_order_records=0','sequence_gap_records=0','execution_ok=1','P0_signal_or_tail_errors=0','ETW_lost=0','malformed_events=0','terminal_status_valid=1','P1_P2_AND_SYNTHETIC_SIGNAL=PASS')
     $pcmProof=(@($required|Where-Object {$rl -cnotcontains $_}).Count -eq 0)
    }
    $bsFile=Join-Path $dir 'BoundaryStatus.txt'
    if(Test-Path -LiteralPath $bsFile -PathType Leaf){
     $bs=@(Get-Content -LiteralPath $bsFile)
     $boundaryOK=($rows.Count -gt 0 -and $bs -ccontains ('events='+$rows.Count) -and $bs -ccontains 'malformed=0' -and $bs -ccontains 'trace_lost=0')
    }
    $clockValid=($clockMeasured -and $timingEvidence -and $clock.bad -ceq '0' -and $clock.pcm_gate -ceq 'PASS' -and [string]$clock.gaps_over_2T -match '^\d+$')
    $exitReason='UNEXPLAINED_OR_FAILED'
    if($clockValid -and $rc -eq 0 -and $clock.gaps_over_2T -ceq '0' -and $clock.clock_gate -ceq 'PASS'){$exitReason='NORMAL_EXIT'}
    elseif($clockValid -and $rc -eq 1 -and [long]$clock.gaps_over_2T -gt 0 -and $clock.clock_gate -ceq 'HOLD_OR_FAIL'){$exitReason='CLOCK_GATE_ONLY_CANDIDATE'}
    $pass=($integrity -and $b31 -eq 0 -and $execOK -and $pcmProof -and $boundaryOK -and $exitReason -ne 'UNEXPLAINED_OR_FAILED')
    if($pass -and $exitReason -eq 'CLOCK_GATE_ONLY_CANDIDATE'){$exitReason='CLOCK_GATE_ONLY_CONFIRMED'}
    $p01Pass=$pass

 $status='INCOMPLETE';$finalized=$false;$needsRecovery=$true
 $resourcesValid=$false;$cpuMs=$null;$cpuPct=$null;$peakWs=$null;$peakPrivate=$null;$systemBusy=$null
 $resourceFile=Join-Path $dir 'Resources.csv'
 if($loadOk -and (Test-Path -LiteralPath $resourceFile)){
  $rs=@(Import-Csv -LiteralPath $resourceFile)
  $qf=@($ctx|Where-Object {$_ -match '^qpc_frequency=\d+$'})
  if($rs.Count -ge 2 -and $qf.Count -eq 1){
   $freq=[double]($qf[0].Split('=')[1]);$a=$rs[0];$b=$rs[-1]
   $span=([double]$b.qpc-[double]$a.qpc)/$freq
   $delta=[double]$b.process_cpu_100ns-[double]$a.process_cpu_100ns
   $sysTotal=([double]$b.system_kernel_100ns-[double]$a.system_kernel_100ns)+([double]$b.system_user_100ns-[double]$a.system_user_100ns)
   $idle=[double]$b.system_idle_100ns-[double]$a.system_idle_100ns
   if($span -gt 0 -and $delta -ge 0 -and $sysTotal -gt 0 -and $idle -ge 0 -and $idle -le $sysTotal){
    $cpuMs=$delta/10000.0;$cpuPct=100*$cpuMs/($span*1000)
    $peakWs=($rs|ForEach-Object {[long]$_.peak_working_set_bytes}|Measure-Object -Maximum).Maximum
    $peakPrivate=($rs|ForEach-Object {[long]$_.private_bytes}|Measure-Object -Maximum).Maximum
    $systemBusy=100*($sysTotal-$idle)/$sysTotal
    $resourcesValid=$true
   }
  }
 }
 $p02=$null;$p03=$null;$p4u=$null;$p4l=$null;$p5u=$null;$p5l=$null
 $ppm=$null;$phasePP=$null;$j99=$null;$jmax=$null;$gaps=$null
 $t01a=$null;$t01b=$null;$t01c=$null;$t12a=$null;$t12b=$null;$t12c=$null;$t02a=$null;$t02b=$null;$t02c=$null
 $period=1000.0*$frames/$rate
 # P01 original: mapped 52f can use legacy/R52; other mappings use R3.
 $lowFrame=($rate -eq 48000 -and $frames -in @(52,49,48))
 $mapped52=[int][math]::Floor((52.0*$rate+24000)/48000)
 if($rate -ne 48000 -and $frames -eq $mapped52){$lowFrame=$true}
 $floorHns=[math]::Ceiling(([double]$frames*10000000)/(2*$rate))
 if($period -ge 1 -and $floorHns -lt 6500){$floorHns=6500}
 if($lowFrame -and $floorHns -lt 7500){$floorHns=7500}
 if($p01Pass -and $clockValid -and $timingEvidence -and $resourcesValid){
  $ppm=Dbl $clock.rate_error_ppm;$phasePP=Dbl $clock.phase_pp_ms;$gaps=[long]$clock.gaps_over_2T
  $j99=Dbl $clock.jitter_p99_ms;$jmax=Dbl $clock.jitter_max_ms
  $t01a=Dbl $d.T01.p50_ms;$t01b=Dbl $d.T01.p99_ms;$t01c=Dbl $d.T01.max_ms
  $t12a=Dbl $d.T12.p50_ms;$t12b=Dbl $d.T12.p99_ms;$t12c=Dbl $d.T12.max_ms
  $t02a=Dbl $d.T02.p50_ms;$t02b=Dbl $d.T02.p99_ms;$t02c=Dbl $d.T02.max_ms
  $p02=([math]::Abs($ppm) -le 20 -and $phasePP -ge 0 -and $phasePP -le 2)
  $p03=($gaps -eq 0)
  $p4u=Within @($j99,$jmax) @(.486,.953)
  $p4l=Within @($j99,$jmax) @(.6,1.0)
  $p5u=Within @($t01a,$t01b,$t01c,$t12a,$t12b,$t12c,$t02a,$t02b,$t02c) @(2.04,2.66,3.48,.036,.451,.758,2.09,2.78,3.51)
  $p5l=Within @($t01a,$t01b,$t01c,$t12a,$t12b,$t12c,$t02a,$t02b,$t02c) @(3.1,3.5,4.1,.10,.50,1.0,3.2,4.0,5.1)
  $status='MEASURED';$finalized=$true;$needsRecovery=$false
 }elseif($preArmReject){
  $status='NEGOTIATION_REJECTED';$finalized=$true;$needsRecovery=$false
 }elseif($contextOk -and $negotiated -eq $frames -and ($b31 -gt 0 -or $faults -gt 0 -or $late -gt 0 -or ((Test-Path -LiteralPath $result) -and -not $pcmPass))){
  # Affirmative safety/integrity failure evidence, never turn it into a PASS.
  # Subsequent phases may be unmeasured. Recover before any further case.
  $status='P01_FAILURE_RECORDED';$finalized=$true
 }
 $failedChecks=@()
 if($status -eq 'INCOMPLETE'){
  $checks=[ordered]@{Context=$contextOk;Session=$sessionOk;Raw=$rawOk;Negotiation=($negotiated -eq $frames);PCM=$pcmPass;Notify=$notifySeen;RequiredSlot=(-not $slotRequired -or $slotSeen);Scheduling=$schedulingOk;ResourceContext=$loadOk;LivePeriod=$periodOk;CleanTerminal=$clean;NoBranch11=($late -eq 0);NoBranch13=($faults -eq 0);NoBranch31=($b31 -eq 0);Execution=$execOK;PCMProof=$pcmProof;Boundary=$boundaryOK;Clock=$clockValid;Timing=$timingEvidence;Resources=$resourcesValid;Exit=($exitReason -ne 'UNEXPLAINED_OR_FAILED')}
  $failedChecks=@($checks.Keys|Where-Object {-not $checks[$_]})
 }
 $reason=if($status -eq 'MEASURED'){$exitReason}elseif($status -eq 'NEGOTIATION_REJECTED'){Get-Content -LiteralPath $failureFile -Raw}elseif($failedChecks.Count){$exitReason+'; CHECKS='+($failedChecks -join ',')}else{$exitReason}
 $record=[pscustomobject][ordered]@{ID=$label;RefFrames=$case.RefFrames;Rate=$rate;Frames=$frames;Seconds=180;Status=$status;Attempt=(Rel $experiment $attempt);Run=$stamp;Epoch=$script:epoch;StartUtc=$startUtc;EndUtc=$endUtc;SessionId=$sessionId;NegotiatedFrames=$negotiated;PCM16StereoContext=$contextOk;RequestedHns=$requestedHns;DeclaredHns=10000;ReportedMinimumHns=$minHns;ReportedDefaultHns=$defaultHns;PeriodMs=$period;ExpectedPath=$(if($lowFrame){'LEGACY_OR_R52'}else{'R3_ONE_SHOT'});ExpectedProtectionHns=$floorHns;R52Observed=($rebaseRows.Count -gt 0 -or $leadRows.Count -gt 0 -or $guardRows.Count -gt 0);P01=$(if($preArmReject){$null}else{$p01Pass});P02=$p02;P03=$p03;P04U=$p4u;P04L=$p4l;P05U=$p5u;P05L=$p5l;P06Measured=$resourcesValid;P01_P03=($p01Pass -and $p02 -and $p03);P01_P05U=($p01Pass -and $p02 -and $p03 -and $p4u -and $p5u);P01_P05L=($p01Pass -and $p02 -and $p03 -and $p4l -and $p5l);RateErrorPpm=$ppm;AbsPPM=$(if($null -ne $ppm){[math]::Abs($ppm)}else{$null});DriftMs=$clock.drift_ms;PhasePPMs=$phasePP;GapsOver2T=$gaps;JitterP99=$j99;JitterMax=$jmax;T01P50=$t01a;T01P99=$t01b;T01Max=$t01c;T12P50=$t12a;T12P99=$t12b;T12Max=$t12c;T02P50=$t02a;T02P99=$t02b;T02Max=$t02c;T01Minus2TP50=$(if($null -ne $t01a){$t01a-2*$period});T01Minus2TP99=$(if($null -ne $t01b){$t01b-2*$period});T01Minus2TMax=$(if($null -ne $t01c){$t01c-2*$period});T02Minus2TP50=$(if($null -ne $t02a){$t02a-2*$period});T02Minus2TP99=$(if($null -ne $t02b){$t02b-2*$period});T02Minus2TMax=$(if($null -ne $t02c){$t02c-2*$period});ProcessCpuMs=$cpuMs;ProcessCpuOneCorePct=$cpuPct;SystemBusyPct=$systemBusy;PeakWorkingSetBytes=$peakWs;PeakPrivateBytes=$peakPrivate;Branch11=$late;Branch13=$faults;Branch31=$b31;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;Branch58=$guardRows.Count;PCMProof=$pcmProof;CleanTerminal=$clean;ExecutionEvidence=$execOK;BoundaryEvidence=$boundaryOK;RawEvidence=$rawOk;TimingEvidence=$timingEvidence;NormalScreen=$normalScreen;TestExit=$rc;Reason=$reason;RecoveryRequired=$needsRecovery;SlotObservationRequired=$slotRequired;SlotObservationPresent=$slotSeen;NotifyObservationPresent=$notifySeen}
 # Keep measured signal coverage explicit; original PCM gate already checks full signal.
 $matchedFrames=$null
 if(Test-Path -LiteralPath $result -PathType Leaf){
  $matchedRows=@(Get-Content -LiteralPath $result|Where-Object {$_ -match '^matched_frames=\d+$'})
  if($matchedRows.Count -eq 1){$matchedFrames=[long]($matchedRows[0].Split('=')[1])}
 }
 $record|Add-Member -NotePropertyName ExpectedSignalFrames -NotePropertyValue ([long]$rate*$seconds)
 $record|Add-Member -NotePropertyName MatchedFramesIncludingTail -NotePropertyValue $matchedFrames
 # R52 observations are descriptive, not a qualification gate.
 # Preserve source measurements; missing supplementary evidence is not a P01 gate.
 $gapDetail=[pscustomobject]@{Status='NOT_MEASURED';Reason='Exact matched full-packet timing unavailable'}
 if($clockValid -and $pcmProof){
  try{$gapDetail=Get-GapDetail $dir $rate $frames $seconds $clock $attempt}catch{
   $gapDetail=[pscustomobject]@{Status='UNVERIFIED';Reason=$_.Exception.Message}
   Write-Warning "Supplementary P03 analysis unavailable: $($_.Exception.Message)"
  }
 }
 Atomic-Json (Join-Path $attempt 'GapDetail.json') $gapDetail
 foreach($field in @('Status','MinGapMs','MaxGapMs','MeanGapMs','TotalExcessOver2TMs','MaxExcessOver2TMs','RecoveredCount','UnrecoveredAtEnd','FinalPhaseMs')){
  $record|Add-Member -NotePropertyName ('GapDetail'+$field) -NotePropertyValue $gapDetail.$field
 }
 if($record.Status -in @('MEASURED','NEGOTIATION_REJECTED')){
  $identityLabel=($label+'_Attempt'+$next+'_After')
  AssertIdentity $newSys $newInfHash $identityLabel
  Copy-Item -LiteralPath (Join-Path $work ($identityLabel+'_Identity.json')) -Destination (Join-Path $attempt 'InstalledIdentityAfter.json')
 }
 Atomic-Json (Join-Path $attempt 'Result.json') $record
 $manifest=Join-Path $attempt 'FileHashes.csv'
 New-Manifest $attempt $manifest @($manifest,(Join-Path $attempt 'Complete.json'))
 if($finalized){
  # Write-once after tester returned, result and all raw files closed and hashed.
  Atomic-Json (Join-Path $attempt 'Complete.json') ([ordered]@{ID=$label;RefFrames=$case.RefFrames;Rate=$rate;Frames=$frames;Seconds=180;ContractSHA256=$contractHash;TesterSHA256=$testerHash;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;ManifestSHA256=(Hash $manifest);ResultSHA256=(Hash (Join-Path $attempt 'Result.json'));Status=$record.Status})
  $done[$label]=$record
 }
 Save-Progress
 Write-Host "CASE_RESULT=$label STATUS=$($record.Status) P01=$($record.P01) P02=$($record.P02) P03=$($record.P03) U04=$($record.P04U) L04=$($record.P04L)"
 if($record.Status -eq 'INCOMPLETE'){Write-Warning "INCOMPLETE_CHECKS=$($record.Reason) SLOT_REQUIRED=$slotRequired SLOT_PRESENT=$slotSeen"}
 $drainConfirmed=$false
 if($clean -and (Test-Path -LiteralPath $errorsFile -PathType Leaf)){
  $drainRows=@(Get-Content -LiteralPath $errorsFile)
  $drainConfirmed=($drainRows -ccontains 'stop_and_drain=NONE' -and $drainRows -ccontains 'terminal_status_valid=1')
 }
 return [pscustomobject]@{Finalized=$finalized;NeedsRecovery=$needsRecovery;Status=$record.Status;DrainConfirmed=$drainConfirmed;Attempt=$record.Attempt}
}
# Never alter the completed attempt or its manifest. Health checks are run-level evidence.
# A failed case is not a failed driver installation.
function Confirm-CandidateContinuation($case,$outcome){
 $tag='Continue_'+$case.ID+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $method='TERMINAL_DRAIN_AND_BINDING'
 try{
  Assert-NoLiveTester
  Assert-Binding $newSys $newInfHash $newCatHash ($tag+'_Binding')
  $null=Probe ($tag+'_Endpoint')
  if(-not $outcome.DrainConfirmed){
   $method='SAME_INSTALLED_CANDIDATE_3S_PCM'
   Confirm-RecoveryPCM ($tag+'_PCM')
   Assert-NoLiveTester
   Assert-Binding $newSys $newInfHash $newCatHash ($tag+'_AfterPCM')
  }
  Atomic-Json (Join-Path $work ($tag+'.json')) @{ID=$case.ID;Attempt=$outcome.Attempt;CaseStatus=$outcome.Status;Method=$method;Continue=$true;DriverReinstalled=$false}
  Write-Host "CONTINUE_WITHOUT_REINSTALL=$($case.ID) METHOD=$method"
  return $true
 }catch{
  Atomic-Json (Join-Path $work ($tag+'.json')) @{ID=$case.ID;Attempt=$outcome.Attempt;CaseStatus=$outcome.Status;Method=$method;Continue=$false;Reason=$_.Exception.Message}
  Write-Warning "CANDIDATE_HEALTH_UNCONFIRMED: $($_.Exception.Message)"
  return $false
 }
}
try{
 New-Item -ItemType Directory -Path $work -Force|Out-Null
 Write-Host "RESULT_ROOT=$experiment"
 Write-Host "RUN_FOLDER=$work"
 Write-Host "ARCHIVE_PARENT=$archiveParent"
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_P01_Final68f180.ps1')
 $tokens=$null;$parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$parseErrors)
 if(@($parseErrors).Count){throw 'Runner parser error'}
 if($matrix.Count -ne 8 -or @($matrix.ID|Sort-Object -Unique).Count -ne 8){throw 'Matrix invalid'}
 Atomic-Csv (Join-Path $work 'PlannedCases.csv') $matrix
 $frozenExe=Join-Path $p01Run 'PcmPSeriesTest.exe'
 if((Hash $frozenExe) -cne $frozenTesterHash -or (Hash (Join-Path $p01Run 'RunStatus.json')) -cne '78A8A3953AE15182D6B82A5327860440D79BF6D3DED15CFBCC78FAA1C2EF347D' -or (Hash (Join-Path $p01Run 'PSeriesTesterBuildIdentity.json')) -cne '625B8BC81DCCDF38E8B2ADFD5F44BBBD8D94FAA875787DB0B380B68BE5EF7562'){throw 'Frozen P01 identity mismatch'}
 $p01=Read-Json (Join-Path $p01Run 'RunStatus.json')
 if($p01.DiagnosticSource -cne $sourceSha -or $p01.P01PassCount -ne 32 -or $p01.SignedSysSHA256 -cne $newSys -or $p01.InfSHA256 -cne $newInfHash -or $p01.CatSHA256 -cne $newCatHash){throw 'P01 approved package mismatch'}
 Assert-NoLiveTester
 $phase='EXPLORATION_TESTER'
 if(Test-Path -LiteralPath $testerReceipt){
  $receipt=Read-Json $testerReceipt
  if($receipt.Source -cne $testerSource -or $receipt.SourceBlob -cne $testerBlob -or $receipt.FrozenTesterSHA256 -cne $frozenTesterHash){throw 'Saved exploration tester contract mismatch'}
  $exe=Safe-Join $experiment $receipt.ExePath
  $testerHash=Hash $exe
  if($testerHash -cne $receipt.ExeSHA256){throw 'Saved exploration EXE hash mismatch'}
 }else{
  if((Test-Path -LiteralPath $contractFile) -or (Test-Path -LiteralPath $journal)){throw 'Existing test contract missing tester identity; no rebuild/mixing'}
  $git=(Get-Command git.exe -ErrorAction Stop).Source
  $files=@(
   @{Path='product/e02/tools/PcmFinal68f180Test.cpp';Blob=$testerBlob;Revision=$testerSource},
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
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "Source\product\e02\tools\PcmFinal68f180Test.cpp" /Fe:PcmFinal68f180Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib
exit /b %errorlevel%
"@
  [IO.File]::WriteAllText((Join-Path $work 'BuildExplore.cmd'),$batch,[Text.Encoding]::Default)
  Push-Location $work
  try{Checked $env:ComSpec @('/d','/c','BuildExplore.cmd') (Join-Path $work 'ExploreBuild.log')}finally{Pop-Location}
  $exe=Join-Path $work 'PcmFinal68f180Test.exe'
  $testerHash=Hash $exe
  $pe=[IO.File]::ReadAllBytes($exe)
  if($pe.Length -lt 64 -or [BitConverter]::ToUInt16($pe,0) -ne 0x5a4d){throw 'Tester DOS header invalid'}
  $off=[long][BitConverter]::ToUInt32($pe,60)
  if($off -lt 64 -or $off+26 -gt $pe.Length -or [BitConverter]::ToUInt32($pe,[int]$off) -ne 0x4550 -or [BitConverter]::ToUInt16($pe,[int]($off+4)) -ne 0x8664 -or [BitConverter]::ToUInt16($pe,[int]($off+24)) -ne 0x20b){throw 'Tester not AMD64 PE32+'}
  if((Hash $frozenExe) -cne $frozenTesterHash){throw 'Frozen EXE changed'}
  Atomic-Json $testerReceipt ([ordered]@{Source=$testerSource;SourceBlob=$testerBlob;ExePath=(Rel $experiment $exe);ExeSHA256=$testerHash;FrozenSource=$frozenTesterSource;FrozenTesterSHA256=$frozenTesterHash;FrozenExeUnchanged=$true;AdmissionOnly=$true;SourceMapSHA256=(Hash $map);CompilerSHA256=(Hash (Join-Path $vcBin 'cl.exe'));LinkerSHA256=(Hash (Join-Path $vcBin 'link.exe'));BuildLogSHA256=(Hash (Join-Path $work 'ExploreBuild.log'));VCVersion=$vcVersion})
 }
 $contract=[ordered]@{Schema='P01_FINAL_68F_180_V1';Authority=$authority;DriverSource=$sourceSha;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;TesterSource=$testerSource;TesterBlob=$testerBlob;TesterSHA256=$testerHash;FrozenTesterSHA256=$frozenTesterHash;Mode='exclusive/event';Format='PCM16 stereo integer';DeclaredHns=10000;Receiver='NORMAL/Pro Audio/7';LoadThreads=0;ExternalLoad='record only';Seconds=180;Qualification='P01_ONLY';ReferenceAbsPpm=20;ReferencePhasePPMs=2;ReferenceGapsOver2T=0;Matrix=$matrix}
 $contractText=$contract|ConvertTo-Json -Depth 12
 if(Test-Path -LiteralPath $contractFile){if((Get-Content -LiteralPath $contractFile -Raw) -cne $contractText){throw 'Existing experiment contract differs; no mixing or overwrite'}}
 else{Atomic-Text $contractFile $contractText}
 $contractHash=Hash $contractFile
 Load-Completed
 Save-Progress
 # All-complete archival retry does not install or re-measure. An active journal still requires recovery.
 if($done.Count -lt 8 -or (Test-Path -LiteralPath $journal)){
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
  CopyExactPackage (Join-Path $packageOrigin 'Diagnostic') $package @($newSys,$newInfHash,$newCatHash)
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
  # If interrupted or rebooted during a prior owned update, recover before continuing.
  if(Test-Path -LiteralPath $journal){Recover-Active}
  Assert-Binding $restoreSys $restoreInf $restoreCat 'InitialRollback'
  $os=Get-CimInstance Win32_OperatingSystem
  $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
  Atomic-Json (Join-Path $work 'Environment.json') @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=(& powercfg.exe /getactivescheme|Out-String).Trim();ExternalLoad='record only';MinimumDeclaredHns=10000}
  Save-UsageContext 'Preflight'
  if($done.Count -lt 8){
   $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($experiment))
   Write-Host "EVIDENCE_FREE_BYTES=$($drive.AvailableFreeSpace)"
   if($drive.AvailableFreeSpace -lt 12GB){throw 'Existing 12GiB raw evidence free-space condition not met; completed cases retained'}
   Install-ForTrials
   $pendingCases=@($matrix|Where-Object {-not $done.ContainsKey($_.ID)})
   for($caseIndex=0;$caseIndex -lt $pendingCases.Count;$caseIndex++){
    $case=$pendingCases[$caseIndex]
    $outcome=Invoke-ExploreCase $case
    if($outcome.NeedsRecovery -and $caseIndex+1 -lt $pendingCases.Count){
     if(-not (Confirm-CandidateContinuation $case $outcome)){
      Recover-Active
      Install-ForTrials
     }
     if(-not $outcome.Finalized){Write-Warning "Incomplete case $($case.ID) retained; continuing remaining cases"}
    }
   }
   Recover-Active
  }
 }
 if($done.Count -ne 8){throw 'Exploration incomplete; completed evidence retained'}
 $phase='COLLECTION_COMPLETE'
 $code=0
}catch{
 $err=$_.Exception.Message
 Write-Warning "$phase : $err"
 if(Test-Path -LiteralPath $work){Atomic-Text (Join-Path $work 'Failure.txt') $err}
}finally{
 if($ready -and -not $recoveryInProgress -and (Test-Path -LiteralPath $journal)){
  try{Recover-Active}catch{
   $code=2;$recovery='HOLD';$err=$_.Exception.Message
   Atomic-Text (Join-Path $work 'RecoveryFailure.txt') $err
   Write-Warning "RECOVERY_HOLD: $err; no forced removal/reboot/settings change"
  }
 }elseif(Test-Path -LiteralPath $journal){
  $code=2;$recovery='HOLD'
  Write-Warning 'RECOVERY_HOLD: active journal retained; no repeated recovery or new installation'
 }
 if(Test-Path -LiteralPath $work){
  Atomic-Json (Join-Path $work 'RunStatus.json') @{Authority=$authority;Phase=$phase;ExitCode=$code;Finalized=$done.Count;Planned=8;P01PassCount=@($done.Values|Where-Object {$_.P01 -eq $true}).Count;Seconds=180;TesterSHA256=$testerHash;DriverSource=$sourceSha;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;DriverBuildPerformed=$false;DriverSigningPerformed=$false;Recovery=$recovery;ActiveRecoveryJournal=(Test-Path -LiteralPath $journal);Error=$err}
  if($contractHash){Save-Progress}
 }
 # Archive finalized evidence; partial runs remain in the same persistent root.
 # On archive failure, a repeated command sees all 8 markers and skips measurement.
 if($code -eq 0 -and $done.Count -eq 8 -and -not(Test-Path -LiteralPath $journal)){
  try{
   $archiveBase=$experiment+'_'+$stamp
   $zip=$archiveBase+'.zip';$zipHash=$null;$reviewZip=$null
   $manifest=Join-Path $experiment 'FileHashes.csv'
   New-Manifest $experiment $manifest @($manifest)
   Add-Type -AssemblyName System.IO.Compression.FileSystem
   [IO.Compression.ZipFile]::CreateFromDirectory($experiment,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
   $zipHash=Hash $zip
   Write-Host "RAW_EVIDENCE_ZIP=$zip"
   Write-Host "RAW_SHA256=$zipHash"
   $reviewZip=$archiveBase+'_Review.zip'
   $review=[IO.Compression.ZipFile]::Open($reviewZip,[IO.Compression.ZipArchiveMode]::Create)
   try{
    $large=@('P1.etl','P2.bin','Submissions.csv','DelayObservations.csv','P2_observations.csv')
    foreach($file in Get-ChildItem -LiteralPath $experiment -Recurse -File){
     if($file.Name -in $large){continue}
     [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($review,$file.FullName,(Rel $experiment $file.FullName),[IO.Compression.CompressionLevel]::Optimal)
    }
    $entry=$review.CreateEntry('RawArchiveIdentity.txt');$writer=[IO.StreamWriter]::new($entry.Open())
    try{$writer.WriteLine("RawArchive=$([IO.Path]::GetFileName($zip))");$writer.WriteLine("SHA256=$zipHash");$writer.WriteLine("Bytes=$((Get-Item -LiteralPath $zip).Length)")}finally{$writer.Dispose()}
   }finally{$review.Dispose()}
   Write-Host "SEND=$reviewZip";Write-Host "SHA256=$(Hash $reviewZip)"
   $parts=@();$splitState='SKIPPED_SMALL_ARCHIVE'
   if((Get-Item -LiteralPath $zip).Length -gt 400MB){
    $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
    if(-not(Test-Path -LiteralPath $seven -PathType Leaf)){throw '7-Zip unavailable; raw archive retained'}
    $prefix=$zip+'.7z'
    if((Test-Path -LiteralPath $prefix) -or @(Get-ChildItem -LiteralPath $archiveParent -File -Filter ((Split-Path -Leaf $prefix)+'.*')).Count){throw 'Existing split output; no overwrite'}
    & $seven a -t7z -mx=0 -v400m $prefix $zip
    if($LASTEXITCODE -ne 0){throw "7-Zip exit $LASTEXITCODE"}
    $parts=@(Get-ChildItem -LiteralPath $archiveParent -File -Filter ((Split-Path -Leaf $prefix)+'.*')|Sort-Object Name)
    if($parts.Count -lt 2){throw 'Split parts unavailable'}
    for($i=0;$i -lt $parts.Count;$i++){
     if($parts[$i].Name -cne ((Split-Path -Leaf $prefix)+('.{0:D3}' -f ($i+1))) -or $parts[$i].Length -le 0 -or ($i -lt $parts.Count-1 -and $parts[$i].Length -ne 400MB)){throw 'Split part sequence/size mismatch'}
     Write-Host "SEND_SPLIT=$($parts[$i].FullName) BYTES=$($parts[$i].Length)"
    }
    $splitState='COMPLETE'
   }
   Atomic-Json ($archiveBase+'_Transfer.json') @{State=$splitState;RawArchive=$zip;RawSHA256=$zipHash;Parts=@($parts|ForEach-Object {@{Name=$_.Name;Bytes=$_.Length}});ReviewArchive=$reviewZip;ReviewSHA256=(Hash $reviewZip);Finalized=8;P01PassCount=@($done.Values|Where-Object {$_.P01 -eq $true}).Count;PerformanceExit=0}
   $archiveState=$splitState
  }catch{$archiveState='TRANSFER_HOLD';$code=2;$archiveError=$_.Exception.Message;try{Atomic-Json ($archiveBase+'_Transfer.json') @{State=$archiveState;Error=$archiveError;RawArchive=$zip;RawSHA256=$zipHash;ReviewArchive=$reviewZip;Finalized=$done.Count;PerformanceCollectionComplete=$true}}catch{};Write-Warning "ARCHIVE/TRANSFER_HOLD: $archiveError; raw cases retained, repeat same command without new measurements"}
 }
 Write-Host "FINAL68_EXIT=$code FINALIZED=$($done.Count)/8 P01_PASS=$(@($done.Values|Where-Object {$_.P01 -eq $true}).Count)/8 RECOVERY=$recovery ARCHIVE=$archiveState"
 Write-Host "RESULT_ROOT=$experiment"
 $runLock.Dispose()
}
exit $code
