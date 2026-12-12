# One bounded R6.4 diagnostic session. No product build, signing, or Stage 2 approval.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Revision,
 [Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [switch]$ConfirmIsolatedTestHostAndRecovery,
 [switch]$ConfirmExistingLabSignerAndDriverUpdate)
$ErrorActionPreference='Stop'
if($Revision -notmatch '^[0-9a-f]{40}$' -or
 $ExpectedRunnerSHA256 -notmatch '^[0-9a-fA-F]{64}$' -or
 (Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'Pinned runner required'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing host/recovery/update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$authority='c2e5962867d50041afd9e66cdfeb541cd6888e55'
$designApproval='d321c47b0b81643f7a15942d1646e2a005b77305'
$traceApproval='cff1527b7b2dd31c3384f073bcd17c41aa2673c8'
$sourceSha='e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7'
$baseline='1cc792f2c234e2e0985143571127f1b17b3d6677'
$testerSource='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'
$testerHash='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
$recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
$newSys='24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8'
$newInfHash='0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018'
$newCatHash='64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$hardware='ROOT\AudioCodec'
$ver='10.0.28000.0'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$previousName='STEP07_U01_R2_Stability_S2_20261212-161212_75610c6a'
$priorRun=Join-Path $root $previousName
$priorZip=$priorRun+'.zip'
$priorZipHash='F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061'
$priorManifestHash='70A02EFEC51F64CE6D5FA58BB049935DB010FDC618DEECC8FA784320F0F9258F'
$recoveryEvidenceHash='2913E3226B43AA162622D4B817B8E3D1153659BC22877C4BCF2666281E6BFEAA'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_R64_BoundedCause_'+$stamp)
$traceDir=$work+'_SystemTrace'
$null=New-Item -ItemType Directory -Path $work,$traceDir
$Stage='BOUNDED_CAUSAL_DIAGNOSTIC'
$UsageNote='Designer manages external load; no operator device settings'
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$rollbackReady=$false
$recovery='NOT_NEEDED';$collection='NOT_STARTED_HOLD';$instance=$null
$priorArchive=$null;$activeTrace=$null;$diagnosticEndpoint=$null
$captures=New-Object 'System.Collections.Generic.List[object]'
$plan=@([pscustomobject]@{Frames=52;Seconds=60},[pscustomobject]@{Frames=72;Seconds=10},[pscustomobject]@{Frames=480;Seconds=10},[pscustomobject]@{Frames=4800;Seconds=10})
Write-Host "RESULT_FOLDER=$work"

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
 $o=[pscustomobject]@{Label=$label;UTC=[DateTime]::UtcNow.ToString('o');EndpointId=$endpoint.EndpointId;DefaultRoles=$roles;DeviceFormatBase64=$format;ExternalLoad='Designer-declared YouTube/web browsing on separate physical output; not capture target';AppRouteEvidence='NOT_INDEPENDENTLY_MEASURED';ExclusiveAllowEvidence='Actual exclusive stream negotiation/PCM result';ExclusivePriorityEvidence='NOT_MEASURED'}
 $o|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $o
}
function Assert-FunctionalSettings($before,$after) {
 if($before.DeviceFormatBase64 -cne $after.DeviceFormatBase64){throw 'HOLD: Sound Device shared default format differs'}
 for($i=0;$i -lt 3;$i++){
  if($before.DefaultRoles.Normalized[$i] -ine $after.DefaultRoles.Normalized[$i]){throw "HOLD: default output role $i differs"}
 }
}

function Confirm-RecoveryPCM {
 if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'STEP04 recovery tester identity lost'}
 $d=Join-Path $work 'RecoveryPCM'
 Write-Host 'Recovery only: pause YouTube/other audio briefly for the existing STEP04 3-second check.'
 $pause=Read-Host 'Press Enter after pausing, or type ABORT'
 if($pause -ne ''){throw 'HOLD: isolated recovery PCM condition not confirmed'}
 Checked $recoveryExe @($d,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'RecoveryPCM_Console.log')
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

function Assert-ExistingSignature([string]$pkg,[string]$label){
 PackageVerify $pkg $label
 foreach($ext in @('sys','cat')){
  $sig=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
  if($sig.Status -ne 'Valid' -or -not $sig.SignerCertificate -or
     $sig.SignerCertificate.Thumbprint -ine $thumb -or
     (Get-Date) -lt $sig.SignerCertificate.NotBefore -or
     (Get-Date).AddMinutes(60) -ge $sig.SignerCertificate.NotAfter){throw "HOLD: $label signer or validity margin"}
 }
}
function AssertStagedRollback{
 if($stagedInf -ne 'oem104.inf' -or
   (Hash (Join-Path "$env:windir\INF" $stagedInf)) -ine $restoreInf -or
   (Hash (Join-Path $stagedDir 'AudioCodec.inf')) -ine $restoreInf -or
   (Hash (Join-Path $stagedDir 'AudioCodec.sys')) -ine $restoreSys -or
   (Hash (Join-Path $stagedDir 'AudioCodec.cat')) -ine $restoreCat){throw 'Exact staged rollback identity lost'}
}
function Copy-Prior([string]$rel,[string]$target,[string]$expected=''){
 $rows=@($priorManifest|Where-Object {($_.RelativePath -replace '\\','/') -ceq ($rel -replace '\\','/')})
 if($rows.Count -ne 1 -or $rows[0].SHA256 -notmatch '^[0-9a-fA-F]{64}$'){throw "Missing/ambiguous prior manifest entry: $rel"}
 if($expected -and $rows[0].SHA256 -ine $expected){throw "Unexpected pinned prior hash: $rel"}
 $parent=Split-Path -Parent $target
 if(-not(Test-Path -LiteralPath $parent -PathType Container)){$null=New-Item -ItemType Directory -Path $parent -Force}
 $local=Join-Path $priorRun $rel
 if((Test-Path -LiteralPath $local -PathType Leaf) -and (Get-Item -LiteralPath $local).Length -eq [long]$rows[0].Bytes -and (Hash $local) -ieq $rows[0].SHA256){
  Copy-Item -LiteralPath $local -Destination $target
 }elseif($priorArchive){
  $members=@($priorArchive.Entries|Where-Object {($_.FullName -replace '\\','/') -ceq ($rel -replace '\\','/')})
  if($members.Count -ne 1){throw "Missing/ambiguous original archive entry: $rel"}
  [IO.Compression.ZipFileExtensions]::ExtractToFile($members[0],$target,$false)
 }else{throw "Verified prior file unavailable: $rel"}
 if((Get-Item -LiteralPath $target).Length -ne [long]$rows[0].Bytes -or (Hash $target) -ine $rows[0].SHA256){throw "Prior file mismatch: $rel"}
}
function Verify-TracePcm([string]$d,[int]$frames,[int]$seconds){
 $ctx=Get-Content -LiteralPath (Join-Path $d 'Context.txt')
 foreach($v in @('sample_rate=48000','container_bits=16','valid_bits=16','encoding=1','channels=2','max_payload=307200','max_requests=8','max_retained_output_bytes=2458368','load_threads=0')){
  if($ctx -cnotcontains $v){throw "PCM context mismatch: $v"}
 }
 if((Get-Content -LiteralPath (Join-Path $d 'Negotiation.txt')) -cnotcontains "negotiated_frames=$frames" -or
    (Get-Content -LiteralPath (Join-Path $d 'Results.txt')) -cnotcontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'){throw 'PCM exactness/negotiation failed'}
 $scheduling=Get-Content -LiteralPath (Join-Path $d 'ConsumerScheduling.txt')
 foreach($v in @('actual_credits=7','receiver_mmcss_registered=1','receiver_relative_priority=NORMAL','receiver_priority_applied=1')){
  if($scheduling -cnotcontains $v){throw "Receiver contract mismatch: $v"}
 }
 foreach($name in @('P1.etl','P2.bin','P2_observations.csv','Submissions.csv','TerminalStatus.bin','Boundary.csv','BoundaryStatus.txt','Clock.csv','DelayMetrics.csv','DelayObservations.csv','Resources.csv')){
  $f=Join-Path $d $name
  if(-not(Test-Path -LiteralPath $f -PathType Leaf) -or (Get-Item -LiteralPath $f).Length -le 0){throw "PCM evidence missing: $name"}
 }
 $clock=@(Import-Csv -LiteralPath (Join-Path $d 'Clock.csv'))
 if($clock.Count -ne 1 -or $clock[0].measurement_status -cne 'MEASURED' -or
    [int]$clock[0].frames -ne $frames -or [int]$clock[0].seconds -ne $seconds){throw 'Clock evidence missing'}
 $sid=@($ctx|Where-Object {$_ -match '^session_id=[0-9]+$'})
 if($sid.Count -ne 1){throw 'Session identity missing'}
 $session=[uint64]($sid[0].Split('=')[1])
 $tb=[IO.File]::ReadAllBytes((Join-Path $d 'TerminalStatus.bin'))
 if($tb.Length -ne 104 -or [BitConverter]::ToUInt32($tb,0) -ne 1 -or [BitConverter]::ToUInt32($tb,4) -ne 104 -or
    [BitConverter]::ToUInt32($tb,16) -ne 5 -or [BitConverter]::ToUInt32($tb,20) -notin @(2,3) -or
    $session -eq 0 -or [BitConverter]::ToUInt64($tb,8) -ne $session -or
    [BitConverter]::ToUInt64($tb,24) -ne [BitConverter]::ToUInt64($tb,40) -or
    [BitConverter]::ToUInt64($tb,32) -ne [BitConverter]::ToUInt64($tb,48) -or
    [BitConverter]::ToUInt64($tb,56) -ne [uint64]::MaxValue -or
    [BitConverter]::ToUInt64($tb,64) -ne 0 -or [BitConverter]::ToUInt32($tb,72) -ne 0 -or [BitConverter]::ToUInt32($tb,76) -ne 0 -or
    [BitConverter]::ToUInt64($tb,80) -eq 0 -or [BitConverter]::ToUInt32($tb,96) -ne 0 -or [BitConverter]::ToUInt32($tb,100) -ne 0){throw 'Normal terminal contract failed'}
 return $clock[0]
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_R2_BoundedCausalTrace.ps1')
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $manifestPath=Join-Path $work 'PriorFileHashes.csv'
 if(Test-Path -LiteralPath $priorZip -PathType Leaf){
  if((Hash $priorZip) -ine $priorZipHash){throw 'Prior original ZIP mismatch'}
  $priorArchive=[IO.Compression.ZipFile]::OpenRead($priorZip)
  $members=@($priorArchive.Entries|Where-Object {$_.FullName -ceq 'FileHashes.csv'})
  if($members.Count -ne 1){throw 'Prior archive manifest unavailable'}
  [IO.Compression.ZipFileExtensions]::ExtractToFile($members[0],$manifestPath,$false)
 }else{
  $p=Join-Path $priorRun 'FileHashes.csv'
  if((Hash $p) -ine $priorManifestHash){throw 'Prior manifest mismatch'}
  Copy-Item -LiteralPath $p -Destination $manifestPath
 }
 $priorManifest=@(Import-Csv -LiteralPath $manifestPath)
 if($priorManifest.Count -ne 1013){throw 'Prior manifest inventory mismatch'}
 $receipt=Join-Path $work 'PriorRunStatus.json'
 Copy-Prior 'RunStatus.json' $receipt
 $st=Get-Content -LiteralPath $receipt -Raw|ConvertFrom-Json
 if($st.DiagnosticSource -cne $sourceSha -or $st.SignedSysSHA256 -ine $newSys -or
    $st.InfSHA256 -ine $newInfHash -or $st.CatSHA256 -ine $newCatHash -or
    $st.TesterSHA256 -ine $testerHash -or $st.Recovery -cne 'FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'){throw 'Prior run identity/recovery mismatch'}
 $epReceipt=Join-Path $work 'PriorFunctionalRecoveryEvidence.json'
 Copy-Prior 'FunctionalRecoveryEvidence.json' $epReceipt
 $prev=Get-Content -LiteralPath $epReceipt -Raw|ConvertFrom-Json
 $idReceipt=Join-Path $work 'PriorAfterFunctionalPCM_Identity.json'
 Copy-Prior 'AfterFunctionalPCM_Identity.json' $idReceipt
 $oldId=Get-Content -LiteralPath $idReceipt -Raw|ConvertFrom-Json
 if($prev.PCMExactAndClean -ne $true -or $prev.DefaultRolesMatch -ne $true -or
    $prev.Final -notmatch '^\{0\.0\.0\.00000000\}\.\{[0-9a-fA-F-]{36}\}$' -or
    $oldId.AdapterInstance -ine 'ROOT\MEDIA\0002' -or $oldId.PublishedInf -ine 'oem104.inf' -or
    $oldId.ServiceState -ne 'Running' -or $oldId.InstalledSysSHA256 -ine $restoreSys -or
    $oldId.InstalledInfSHA256 -ine $restoreInf){throw 'Prior functional recovery core mismatch'}
 $exe=Join-Path $work 'PcmStep04Test.exe'
 $recoveryExe=Join-Path $work 'RecoveryStep04Test.exe'
 Copy-Prior 'PcmStep04Test.exe' $exe $testerHash
 Copy-Prior 'RecoveryStep04Test.exe' $recoveryExe $recoveryTesterHash
 Copy-Prior 'SourceBlobs.csv' (Join-Path $work 'SourceBlobs.csv') 'D366FE168B5C860AC0449791B3B63648A88198EA3E99F8003EDDE4F430BA6E81'
 Copy-Prior 'TesterSourceBlobs.csv' (Join-Path $work 'TesterSourceBlobs.csv') '75F8D91E92227537F6188AF97FD00390F58D1BB780774BEB8C0431B9D5A18EDC'
 Copy-Prior 'RollbackEquivalenceEvidence.json' (Join-Path $work 'RollbackEquivalenceEvidence.json') $recoveryEvidenceHash
 $package=Join-Path $work 'Diagnostic';$rollbackCopy=Join-Path $work 'Rollback'
 foreach($entry in @(@('Diagnostic','sys',$newSys),@('Diagnostic','inf',$newInfHash),@('Diagnostic','cat',$newCatHash),@('Rollback','sys',$restoreSys),@('Rollback','inf',$restoreInf),@('Rollback','cat',$restoreCat))){
  $rel=$entry[0]+'\AudioCodec.'+$entry[1]
  Copy-Prior $rel (Join-Path $work $rel) $entry[2]
 }
 if($priorArchive){$priorArchive.Dispose();$priorArchive=$null}
 $phase='SAFETY_AND_WPR_PREFLIGHT'
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 if($drive.AvailableFreeSpace -lt 12GB){throw '12 GiB free required'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 $wprCmd=Get-Command wpr.exe -ErrorAction SilentlyContinue
 $wpr=if($wprCmd){$wprCmd.Source}else{Join-Path $kits 'Windows Performance Toolkit\wpr.exe'}
 $xperfCmd=Get-Command xperf.exe -ErrorAction SilentlyContinue
 $xperf=if($xperfCmd){$xperfCmd.Source}else{Join-Path $kits 'Windows Performance Toolkit\xperf.exe'}
 foreach($p in @($sign,$devcon,$wpr,$xperf)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw "Existing tool unavailable: $p"}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter -or
    -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb") -or
    -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb")){throw 'Existing signer/trust gate failed'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 if($instance -ine $oldId.AdapterInstance -or (Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $oldId.PublishedInf){throw 'Prior adapter/binding changed'}
 AssertIdentity $restoreSys $restoreInf 'Before'
 Assert-ExistingSignature $package 'Diagnostic'
 Assert-ExistingSignature $rollbackCopy 'Rollback'
 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 $staged=@(Get-WindowsDriver -Online -All|Where-Object {
  $_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and
  (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and
  (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -ieq $restoreInf
 })
 if($staged.Count -ne 1){throw 'Unique staged rollback unavailable'}
 $stagedInf=[string]$staged[0].Driver
 $stagedDir=Split-Path -Parent $staged[0].OriginalFileName
 AssertStagedRollback
 Initialize-RoleQuery
 $beforeEndpoint=Probe 'BeforeEndpoint'
 if($beforeEndpoint.EndpointId -ine $prev.Final){throw 'Live endpoint changed since last functional recovery'}
 $beforeSettings=Read-Settings 'BeforeFunctionalSettings' $beforeEndpoint
 $beforeSettingsHash=Hash (Join-Path $work 'BeforeFunctionalSettings.json')
 Checked $wpr @('-profiles') (Join-Path $work 'WprProfiles.log')
 Checked $wpr @('-profiledetails','CPU+Power') (Join-Path $work 'WprProfileDetails.log')
 # Offline analysis executable, not a new PCM measurement tool.
 $exportSource=Join-Path $work 'Export_R64_BoundedTiming.cpp'
 Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$Revision/docs/development/STEP05/Export_R64_BoundedTiming.cpp" -OutFile $exportSource
 $blob=& git.exe hash-object --no-filters -- $exportSource
 if($LASTEXITCODE -ne 0 -or $blob -cne 'b48808b77891a3100930df8c0da09fdffca8028f'){throw 'Offline exporter source mismatch'}
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if($LASTEXITCODE -ne 0 -or -not $vs){throw 'Existing C++ compiler unavailable'}
 $dev=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $exportExe=Join-Path $work 'Export_R64_BoundedTiming.exe'
 $obj=Join-Path $work 'Export_R64_BoundedTiming.obj'
 $cmd=Join-Path $work 'CompileOfflineExporter.cmd'
 @('@echo off',('call "'+$dev+'" -arch=x64 -host_arch=x64'),'if errorlevel 1 exit /b %errorlevel%',
   ('cl.exe /nologo /std:c++17 /EHsc /O2 /W4 /Fe:"'+$exportExe+'" /Fo:"'+$obj+'" "'+$exportSource+'" /link advapi32.lib'),'exit /b %errorlevel%')|Set-Content -LiteralPath $cmd -Encoding ASCII
 Checked $env:ComSpec @('/d','/c',$cmd) (Join-Path $work 'CompileOfflineExporter.log')
 $exportHash=Hash $exportExe
 $approvalMarker=Join-Path $root ('R64_BoundedCause_'+$traceApproval+'.used')
 if(Test-Path -LiteralPath $approvalMarker){throw 'One diagnostic session already consumed'}
 $rollbackReady=$true
 @{Authority=$authority;TraceApproval=$traceApproval;DesignApproval=$designApproval;Driver=$sourceSha;ComparisonBaseline=$baseline;UltraSchedulingEquivalent=$true;NonUltraIsMappedArmCandidate=$true;TesterSHA256=$testerHash;RecoveryTesterSHA256=$recoveryTesterHash;OfflineExporterSHA256=$exportHash;RunnerSHA256=(Hash $PSCommandPath);PriorZipSHA256=$priorZipHash;PriorManifestSHA256=(Hash $manifestPath);RollbackPublishedInf=$stagedInf;BeforeFunctionalSettingsSHA256=$beforeSettingsHash;Plan=$plan;DiagnosticOnly=$true;DriverBuild=$false;DriverSigning=$false;ExactWdfCompletion='NOT_DIRECTLY_OBSERVABLE_IN_EXISTING_R64_TRACE';WprProfile='CPU+Power file mode';NoUserLoadSetting=$true}|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $work 'DiagnosticIdentity.json') -Encoding UTF8
 Save-UsageContext 'Preflight'
 $phase='UPDATE'
 AssertIdentity $restoreSys $restoreInf 'PreUpdate'
 AssertStagedRollback
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf -or (Hash $exe) -ine $testerHash -or
    (Hash $recoveryExe) -ine $recoveryTesterHash -or (Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -ine $beforeSettingsHash){throw 'Pre-update identity changed'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter -or $drive.AvailableFreeSpace -lt 12GB){throw 'Safety margin exhausted'}
 foreach($entry in @(@('Diagnostic','sys',$newSys),@('Diagnostic','inf',$newInfHash),@('Diagnostic','cat',$newCatHash),@('Rollback','sys',$restoreSys),@('Rollback','inf',$restoreInf),@('Rollback','cat',$restoreCat))){
  if((Hash (Join-Path $work ($entry[0]+'\AudioCodec.'+$entry[1]))) -ine $entry[2]){throw 'Package changed'}
 }
 $marker=[IO.File]::Open($approvalMarker,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{$bytes=[Text.Encoding]::UTF8.GetBytes((@{TraceApproval=$traceApproval;RunnerSHA256=(Hash $PSCommandPath);UTC=[DateTime]::UtcNow.ToString('o');ResultFolder=$work}|ConvertTo-Json));$marker.Write($bytes,0,$bytes.Length)}finally{$marker.Dispose()}
 Copy-Item -LiteralPath $approvalMarker -Destination (Join-Path $work 'SingleExecutionAuthority.json')
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $diagnosticEndpoint=Probe 'DiagnosticEndpoint'
 $collection='IN_PROGRESS'
 foreach($item in $plan){
  $frames=[int]$item.Frames;$seconds=[int]$item.Seconds
  $label='A_'+$frames
  $phase=$label
  if((Hash $exe) -ine $testerHash){throw 'Tester changed'}
  # File-mode avoids a 60-second circular-memory trace overwriting early events.
  $traceBudget=[long](2*784334848.0*$seconds/10+1GB)
  if($drive.AvailableFreeSpace -lt $traceBudget){throw 'Insufficient free space for next bounded trace; no repetition'}
  $d=Join-Path $work $label
  $raw=Join-Path $traceDir ($label+'_CPU_Power.etl')
  $sessionName='SdpcmR64_'+[guid]::NewGuid().ToString('N')
  $cap=[pscustomobject]@{Label=$label;Frames=$frames;Seconds=$seconds;Pid=$null;Trace=$raw;TraceState='NOT_STARTED';TestExit=$null;PCMExact=$false;ExportState='NOT_STARTED'}
  $captures.Add($cap)
  $savedPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
  Write-Host "CAUSAL_TRACE=$label SIGNAL_SECONDS=$seconds"
  try{
   [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','NORMAL','Process')
   $activeTrace=$sessionName
   Checked $wpr @('-start','CPU','-start','Power','-filemode','-instancename',$sessionName) (Join-Path $work ($label+'_WprStart.log'))
   $cap.TraceState='RECORDING'
   $before=[pscustomobject]@{UTC=[DateTime]::UtcNow.ToString('o');Qpc=[Diagnostics.Stopwatch]::GetTimestamp();Frequency=[Diagnostics.Stopwatch]::Frequency}
   $argsList=@(('"' + $d + '"'),'--confirm-isolated-synthetic',('"' + $instance + '"'),'48000','16','16','1',"$seconds",'0',"$frames")
   $proc=Start-Process -FilePath $exe -ArgumentList $argsList -NoNewWindow -PassThru -RedirectStandardOutput (Join-Path $work ($label+'_Console.log')) -RedirectStandardError (Join-Path $work ($label+'_Stderr.log'))
   $cap.Pid=$proc.Id
   $proc.WaitForExit()
   $cap.TestExit=$proc.ExitCode
   $after=[pscustomobject]@{UTC=[DateTime]::UtcNow.ToString('o');Qpc=[Diagnostics.Stopwatch]::GetTimestamp();Frequency=[Diagnostics.Stopwatch]::Frequency}
   @{Before=$before;After=$after;TesterPID=$cap.Pid;Scope='QPC brackets; validate ETL raw QPC alignment'}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $work ($label+'_QpcBrackets.json')) -Encoding UTF8
   Get-Content -LiteralPath (Join-Path $work ($label+'_Console.log'))|Out-Host
  }finally{
   [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$savedPriority,'Process')
   if($cap.TraceState -eq 'RECORDING'){
    $null=Logged $wpr @('-status','collectors','-instancename',$sessionName) (Join-Path $work ($label+'_WprStatus.log'))
    Checked $wpr @('-stop',$raw,'R64 bounded causal observation','-skipPdbGen','-instancename',$sessionName) (Join-Path $work ($label+'_WprStop.log'))
    $activeTrace=$null
    if(-not(Test-Path -LiteralPath $raw -PathType Leaf)){throw 'WPR trace missing'}
    $cap.TraceState='SAVED_UNVERIFIED'
   }
  }
  if($cap.TestExit -ne 0){throw "PCM tester failed at $label; stop and restore"}
  $clock=Verify-TracePcm $d $frames $seconds
  $cap.PCMExact=$true
  $cap|Add-Member -NotePropertyName GapsOver2T -NotePropertyValue $clock.gaps_over_2T
  # Continuity failures are the diagnostic subject, not a performance approval.
  AssertIdentity $newSys $newInfHash ('After_'+$label)
 }
 $collection='BOUNDED_CAPTURE_COMPLETE_REVIEW_PENDING';$code=0
}catch{
 $code=2;$collection='INCOMPLETE_HOLD'
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
}finally{
 if($priorArchive){$priorArchive.Dispose()}
 if($activeTrace){
  try{$cancel=Logged $wpr @('-cancel','-instancename',$activeTrace) (Join-Path $work 'WprCancel.log');if($cancel -ne 0){$code=2;$collection='TRACE_CLEANUP_HOLD'}}catch{$code=2;$collection='TRACE_CLEANUP_HOLD'}
 }
 if($updateAttempted){
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Rollback adapter ownership unconfirmed'}
   AssertStagedRollback
   if((Get-Date) -ge $cert.NotAfter -or (Get-Date) -lt $cert.NotBefore -or
      -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Rollback signer invalid'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ine $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ine $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ine $restoreCat){throw 'Rollback package changed'}
   $already=$false
   try{AssertIdentity $restoreSys $restoreInf 'AlreadyReviewedRollback';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $restoreSys $restoreInf 'Restored'
   }
   AssertIdentity $restoreSys $restoreInf 'FinalPreparedRollback'
   AssertStagedRollback
   if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw 'Restored binding differs'}
   $recovery='DRIVER_FILE_RESTORED_ENDPOINT_HOLD'
   $restoredEndpoint=Probe 'RestoredEndpoint'
   Confirm-RecoveryPCM
   Write-Host 'Recovery PCM check finished. You may resume YouTube.'
   $afterSettings=Read-Settings 'RestoredFunctionalSettings' $restoredEndpoint
   if((Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -ine $beforeSettingsHash){throw 'Functional baseline changed'}
   Assert-FunctionalSettings $beforeSettings $afterSettings
   AssertIdentity $restoreSys $restoreInf 'AfterFunctionalPCM'
   AssertStagedRollback
   $finalEndpoint=Probe 'AfterFunctionalPCMEndpoint'
   if($finalEndpoint.EndpointId -ine $restoredEndpoint.EndpointId){throw 'Endpoint changed during recovery'}
   $finalRoles=Read-Roles $finalEndpoint.EndpointId
   for($i=0;$i -lt 3;$i++){if($finalRoles.Normalized[$i] -ine $beforeSettings.DefaultRoles.Normalized[$i]){throw 'Default role changed during recovery'}}
   @{DesignApproval=$designApproval;HistoricalEndpoint=$prev.HistoricalEndpoint;Before=$beforeEndpoint.EndpointId;Candidate=$(if($diagnosticEndpoint){$diagnosticEndpoint.EndpointId}else{$null});Restored=$restoredEndpoint.EndpointId;Final=$finalEndpoint.EndpointId;PCMExactAndClean=$true;DefaultRolesMatch=$true;AppRouteIndependentlyVerified=$false;ExclusivePriorityVerified=$false;ExclusiveOperationVerified=$true;OriginalHistoricalRecoveryProven=$false;IndependentVerificationPending=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'FunctionalRecoveryEvidence.json') -Encoding UTF8
   $recovery='FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'
  }catch{
   $code=2;$collection='RECOVERY_HOLD'
   if($recovery -ne 'DRIVER_FILE_RESTORED_ENDPOINT_HOLD'){$recovery='HOLD'}
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced removal/reboot or registry write"
  }
 }
 # Offline conversion after rollback; no further measurement or device change.
 foreach($cap in $captures){
  if($cap.TraceState -ne 'SAVED_UNVERIFIED' -or -not $cap.Pid){continue}
  try{
   if((Hash $exportExe) -ine $exportHash){throw 'Offline exporter changed'}
   $raw=$cap.Trace;$label=$cap.Label
   $stats=Join-Path $work ($label+'_TraceStats.txt')
   Checked $xperf @('-i',$raw,'-o',$stats,'-a','tracestats') (Join-Path $work ($label+'_TraceStats.log'))
   $output=Join-Path $work ($label+'_TimingEvents.csv')
   $rc=Logged $exportExe @($raw,[string]$cap.Pid,$output) (Join-Path $work ($label+'_TimingExport.log'))
   @{Trace=$raw;Bytes=(Get-Item -LiteralPath $raw).Length;SHA256=(Hash $raw);ExportExit=$rc;TesterPID=$cap.Pid;Validity='Independent trace loss/coverage/QPC and event identity review required';Privacy='Original system ETL retained locally'}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $work ($label+'_TraceIdentity.json')) -Encoding UTF8
   if($rc -ne 0){throw 'Offline trace export incomplete; original retained'}
   $cap.ExportState='EXPORTED_REVIEW_PENDING'
  }catch{
   $cap.ExportState='EXPORT_HOLD';$code=2
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work ($cap.Label+'_ExportFailure.txt')) -Encoding UTF8
  }
 }
 @{TraceApproval=$traceApproval;Authority=$authority;DiagnosticOnly=$true;Stage2Approved=$false;Stage3Approved=$false;Driver=$sourceSha;Baseline=$baseline;E02NotInstalled=$true;DriverBuildPerformed=$false;DriverSigningPerformed=$false;TesterSHA256=$testerHash;Plan=$plan;Captures=@($captures.ToArray());Collection=$collection;Recovery=$recovery;ExitCode=$code;ExactWdfCompletion='NOT_MEASURED';RawSystemTraceRetained=$traceDir;IndependentVerificationPending=$true}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
 $manifest=Join-Path $work 'FileHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 }|Export-Csv -NoTypeInformation -LiteralPath $manifest
 try{
  $zip=$work+'.zip'
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $zip)"
  if((Get-Item -LiteralPath $zip).Length -gt 450000000){
   $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
   if(-not(Test-Path -LiteralPath $seven -PathType Leaf)){throw 'ZIP retained; existing 7-Zip unavailable for split'}
   $volume=$work+'.7z'
   & $seven a -t7z -mx=0 -v300m $volume $zip
   if($LASTEXITCODE -ne 0){throw 'Split failed; original retained'}
   & $seven t ($volume+'.001')
   if($LASTEXITCODE -ne 0){throw 'Split verification failed; original retained'}
   Get-ChildItem -LiteralPath $root -File -Filter ((Split-Path -Leaf $volume)+'.*')|Sort-Object Name|ForEach-Object {Write-Host "SEND=$($_.FullName) SHA256=$(Hash $_.FullName)"}
  }else{Write-Host "SEND=$zip"}
 }catch{$code=2;Write-Warning "Archive/split HOLD: $($_.Exception.Message)"}
 Write-Host "SYSTEM_TRACE_LOCAL=$traceDir"
 Write-Host "CAUSAL_DIAGNOSTIC_EXIT=$code COLLECTION=$collection RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
