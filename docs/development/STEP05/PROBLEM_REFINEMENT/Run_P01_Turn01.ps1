# P Series dedicated tester build + P01 regular 32x30s; reuse proven baseline driver package.
[CmdletBinding()]
param([ValidateSet(2)][int]$Stage=2,
 [Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [string]$UsageNote,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate)
$ErrorActionPreference='Stop'
$authority='09f0d68f60f7b5c481aa3aef4692c805db44e097'
$refinementDirective='09f0d68f60f7b5c481aa3aef4692c805db44e097'
if($Stage -ne 2 -or $ExpectedRunnerSHA256 -notmatch '^[0-9a-fA-F]{64}$' -or
 (Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'HOLD: Stage2 and pinned runner required'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$designApproval='d321c47b0b81643f7a15942d1646e2a005b77305'
# Reuse the last completed functional recovery, not a historical endpoint GUID.
$inspectionRoot=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$priorRun=Join-Path $inspectionRoot 'STEP07_R64_BoundedCause_20261212-180656_51504125'
$RecoveryInspectionFile=Join-Path $priorRun 'AfterFunctionalPCM_Identity.json'
$inspectionHash='485657A5F316BE2605C567EB870ED822EDC8E919E736B285A200F715BC10144E'
$functionalFile=Join-Path $priorRun 'FunctionalRecoveryEvidence.json'
$functionalHash='0313A3324D1E6E2E6C77D3380248390A272395FB8C0B3527994C0EDB4F819844'
if((Get-FileHash -LiteralPath $RecoveryInspectionFile -Algorithm SHA256).Hash -cne $inspectionHash -or
 (Get-FileHash -LiteralPath $functionalFile -Algorithm SHA256).Hash -cne $functionalHash){throw 'Last functional recovery evidence mismatch'}
$report=Get-Content -LiteralPath $RecoveryInspectionFile -Raw|ConvertFrom-Json
$functional=Get-Content -LiteralPath $functionalFile -Raw|ConvertFrom-Json
if($report.ServiceState -ne 'Running' -or $functional.PCMExactAndClean -ne $true -or
 $functional.DefaultRolesMatch -ne $true -or $functional.DesignApproval -cne $designApproval){throw 'Last recovery core evidence incomplete'}
$inspection=[pscustomobject]@{Adapter=$report.AdapterInstance;PublishedInf=$report.PublishedInf;InstalledSysSHA256=$report.InstalledSysSHA256;InstalledInfSHA256=$report.InstalledInfSHA256}

$loadDescription='Operator-declared DSD512 playback to separate physical DAC and web browsing; P01 regular high-load turn, not final Stage3'
if(-not $UsageNote){$UsageNote=$loadDescription}
$collectionState='NOT_STARTED_HOLD'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='1cc792f2c234e2e0985143571127f1b17b3d6677'
$frozenDriver='1cc792f2c234e2e0985143571127f1b17b3d6677'
$r5Source='7b933bdb447f37055ef82d9d49b01ed0c0976ecb'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$frozenTesterSource='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'
$testerSource='637af9e72fbe23c1374cc9c8f3d969055d920351'
$frozenTesterHash='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$baselineDiagnosticSys='70718AE1DF6C889358077D4617E437E3D427C79AC356F9222467302404FAF1CC'
$r5InfHash='D1BD8CD079346BAC22DE963C7523F636639D110AA35D3DA5D99F211BB036E401'
$r5CatHash='D69ACB7E3EB205343BDBFE90CD27C0DF80160D4942C4E22E4D9BC5FF62D7BE4A'
$unsignedPrior='F5DE669989B851F8BD090AFA54F1784DB68C9FF34709A92CD7510E9945554552'
$candidateThumb=$null;$candidateExpiry=$null;$newSys=$null;$newInfHash=$null;$newCatHash=$null;$compiled=$false;$signed=$false;$userReused=$false;$provenance=$null;$unsignedSys=$null;$driverBuildAttempted=$false;$driverSignAttempted=$false;$driverReused=$false
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf=$null;$restoreCat=$null;$stagedInf=$null;$stagedDir=$null;$recoveryEvidenceHash=$null;$executionRecordHash=$null
$beforeSys=$inspection.InstalledSysSHA256
$beforeInf=$inspection.InstalledInfSHA256
$recoveryExpected='FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_P01_Turn01_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(48,52,96,104,191,208,382,416,66,72,132,144,265,288,529,576,441,480,882,960,1764,1920,3528,3840,4410,4800,8820,9600,17640,19200,35280,38400);$durationPlan=@(30);$priorityPlan=@('NORMAL');$loadPlan=@(0)
$stageState='HOLD';$controlCount=0;$suppClock=$null;$testerHash=$null;$loadState='HOLD';$matrix=$null
$sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
$supplement=New-Object 'System.Collections.Generic.List[object]'
$lowest=0;$passedSeconds=0
$stopReason='NOT_STARTED';$frozenTrials=@{}
$rates=@(44100,48000,88200,96000,176400,192000,352800,384000)
$modes=@('U','L','M','HQ')
$matrix=@(for($m=0;$m -lt 4;$m++){for($j=0;$j -lt 8;$j++){
 [pscustomobject]@{ID=('A_'+$modes[$m]+'_'+$rates[$j]);Mode=$modes[$m];Rate=$rates[$j];Frames=$framePlan[$m*8+$j];Seconds=30;State='PLANNED'}
}})
$planIds=@($matrix.ID)
if($matrix.Count -ne 32 -or @($planIds|Sort-Object -Unique).Count -ne 32){throw 'P01 matrix invalid'}
$matrix|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'PlannedCases.csv')
$caseResults=@{}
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
 Write-Host 'Checking restored Sound Device PCM (3 seconds).'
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

# A temporary OS file handle prevents overlapping driver updates, not retries.
# It is released automatically even if PowerShell or Windows terminates.
$runLock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_P01_Turn01.ps1')
 $tokens=$null;$parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$parseErrors)
 @{UTC=[DateTime]::UtcNow.ToString('o');PSVersion=$PSVersionTable.PSVersion.ToString();ParserErrorCount=@($parseErrors).Count;RunnerSHA256=(Hash $PSCommandPath);ImplementationAuthority=$authority;IndependentVerificationPending=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ParserPreflight.json') -Encoding UTF8
 if(@($parseErrors).Count -ne 0){throw 'PowerShell parser errors; no build/install/run'}
 $collectionState='IN_PROGRESS'
 $loadState='OPERATOR_HIGH_LOAD_DECLARED_P01'
 Copy-Item -LiteralPath $RecoveryInspectionFile -Destination (Join-Path $work 'OriginalRecoveryInspection.json')
 if((Hash (Join-Path $work 'OriginalRecoveryInspection.json')) -ine $inspectionHash){throw 'Recovery inspection changed during copy'}
 Copy-Item -LiteralPath $functionalFile -Destination (Join-Path $work 'PriorFunctionalRecoveryEvidence.json')
 Save-UsageContext 'Preflight'
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'AvailableFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required for raw trace evidence (conservative proposal, not measured bound)'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb")){throw 'Existing lab signer/trust insufficient; no trust change'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 if($instance -ine $inspection.Adapter -or (Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Reviewed adapter or published INF changed'}
 AssertIdentity $beforeSys $beforeInf 'Before'

 $phase='EXACT_SIGNED_PACKAGE_REUSE'
 if((Hash (Join-Path $priorRun 'FileHashes.csv')) -cne '364BE59CC43A42B76C7E8AA354FE36CC4658999E681318AF771738CF8816D542' -or
    (Hash (Join-Path $priorRun 'RunStatus.json')) -cne 'E558922840FB779F8EB65D8B39A479CE3F8C9C49D1D67E6FC451BA1E596818DE'){throw 'Prior failed run identity mismatch'}
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 $restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
 $restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
 if($beforeSys -cne $restoreSys -or $beforeInf -cne $restoreInf){throw 'Current installed rollback file identity mismatch'}
 CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($restoreSys,$restoreInf,$restoreCat)
 $rollbackInfFile=Join-Path $rollbackCopy 'AudioCodec.inf'
 $recoveryEvidenceHash='2913E3226B43AA162622D4B817B8E3D1153659BC22877C4BCF2666281E6BFEAA'
 $priorProof=Join-Path $priorRun 'RollbackEquivalenceEvidence.json'
 if((Hash $priorProof) -cne $recoveryEvidenceHash){throw 'Approved rollback equivalence evidence mismatch'}
 Copy-Item -LiteralPath $priorProof -Destination (Join-Path $work 'RollbackEquivalenceEvidence.json')
 if((Hash (Join-Path $work 'RollbackEquivalenceEvidence.json')) -cne $recoveryEvidenceHash){throw 'Copied rollback equivalence evidence mismatch'}
 # Preserve frozen EXE and its receipt; never build into that path.
 $frozenExe=Join-Path $priorRun 'PcmStep04Test.exe'
 if((Hash $frozenExe) -cne $frozenTesterHash -or (Hash (Join-Path $priorRun 'TesterSourceBlobs.csv')) -cne '75F8D91E92227537F6188AF97FD00390F58D1BB780774BEB8C0431B9D5A18EDC'){throw 'Frozen tester identity mismatch'}
 Copy-Item -LiteralPath (Join-Path $priorRun 'TesterSourceBlobs.csv') -Destination (Join-Path $work 'FrozenTesterSourceBlobs.csv')
 # The actual rollback is the re-signed STEP04 synthetic image, not the R2 diagnostic image.
 # The R2 tester hard-requires the 307200-byte ABI cap, so recover with the exact STEP04 successful tester.
 $recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
 $recoveryExe=Join-Path $work 'RecoveryStep04Test.exe'
 Copy-Item -LiteralPath (Join-Path $priorRun 'RecoveryStep04Test.exe') -Destination $recoveryExe
 if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'STEP04 recovery tester bytes mismatch'}
 # Reuse exact baseline; never D01 or B01.
 $originDir=Join-Path $root 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
 $originIdentity=Join-Path $originDir 'BuildIdentity.json'
 if((Hash $originIdentity) -cne '6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D' -or
    (Hash (Join-Path $originDir 'SourceBlobs.csv')) -cne '70AAF86E07484611027E19BA0C0F2EE48D470505B6880C12267803D0A601D9C2'){throw 'Original baseline identity/source map mismatch'}
 $bi=Get-Content -LiteralPath $originIdentity -Raw|ConvertFrom-Json
 $originalSys='7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E'
 $newInfHash='9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304'
 $originalCat='C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D'
 if($bi.DiagnosticSource -cne $sourceSha -or $bi.SignedSysSHA256 -cne $originalSys -or $bi.InfSHA256 -cne $newInfHash -or $bi.CatSHA256 -cne $originalCat -or $bi.TesterSHA256 -cne $frozenTesterHash){throw 'Frozen baseline receipt mismatch'}
 Copy-Item -LiteralPath $originIdentity -Destination (Join-Path $work 'CandidatePriorBuildIdentity.json')
 Copy-Item -LiteralPath (Join-Path $originDir 'SourceBlobs.csv') -Destination $work
 if(@(Import-Csv -LiteralPath (Join-Path $work 'SourceBlobs.csv')).Count -ne 44){throw 'Baseline source map count mismatch'}
 # Reuse package that actually installed and passed all store identities on the last invocation.
 $signedOrigin=Join-Path $root 'STEP07_P01_Turn01_20261212-215209_a0ea0d36'
 $signedReceipt=Join-Path $signedOrigin 'BaselineReuseIdentity.json'
 $storeReceipt=Join-Path $signedOrigin 'CandidateStoreIdentity.json'
 if((Hash $signedReceipt) -cne 'FAC2B16770FB2302D20D95710314228B0DF3A7185E37BBAED7A9E49409BF29E8' -or
    (Hash $storeReceipt) -cne '79F2317FF4F28A024207C8A00F98410F4D7057C18FB59505E538E8E85856EA7C'){throw 'Verified package receipts mismatch'}
 $newSys='8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450'
 $newInfHash='0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B'
 $newCatHash='30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E'
 CopyExactPackage (Join-Path $signedOrigin 'Diagnostic') $package @($newSys,$newInfHash,$newCatHash)
 Copy-Item -LiteralPath $signedReceipt -Destination (Join-Path $work 'BaselineReuseIdentity.json')
 Copy-Item -LiteralPath $storeReceipt -Destination (Join-Path $work 'PriorCandidateStoreIdentity.json')
 $candidateThumb=$thumb
 $sysPath=Join-Path $package 'AudioCodec.sys'
 $catPath=Join-Path $package 'AudioCodec.cat'
 foreach($pkg in @($package,$rollbackCopy)){
  $label=if($pkg -eq $package){'Baseline'}else{'Rollback'}
  $expectedThumb=if($pkg -eq $package){$candidateThumb}else{$thumb}
  PackageVerify $pkg $label
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
   if($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ine $expectedThumb -or (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Signature or margin failure: $label $ext"}
  }
 }
 $candidateExpiry=(Get-AuthenticodeSignature -LiteralPath $sysPath).SignerCertificate.NotAfter
 $driverReused=$true
 $phase='P_SERIES_TESTER_BUILD'
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $files=@(
  @{Path='product/e02/tools/PcmPSeriesTest.cpp';Blob='a8923a17a68449ced2aad3f538230d22200de9da';Revision=$testerSource},
  @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed';Revision=$frozenTesterSource},
  @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4';Revision=$frozenTesterSource}
 )
 $sources=Join-Path $work 'Source'
 foreach($f in $files){
  $dest=Join-Path $sources $f.Path
  New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force|Out-Null
  Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$f.Revision+"/"+$f.Path) -OutFile $dest
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Blob){throw "P Series tester blob mismatch: $($f.Path)"}
 }
 $files|ForEach-Object {[pscustomobject]$_}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'TesterSourceBlobs.csv')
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
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "Source\product\e02\tools\PcmPSeriesTest.cpp" /Fe:PcmPSeriesTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $work 'BuildPSeries.cmd'),$batch,[Text.Encoding]::Default)
 Push-Location $work
 try{Checked $env:ComSpec @('/d','/c','BuildPSeries.cmd') (Join-Path $work 'PSeriesBuild.log')}
 finally{Pop-Location}
 $exe=Join-Path $work 'PcmPSeriesTest.exe'
 $built=$true
 $testerHash=Hash $exe

 if((Hash $frozenExe) -cne $frozenTesterHash){throw 'Frozen original EXE changed'}
 $pe=[IO.File]::ReadAllBytes($exe)
 if($pe.Length -lt 64 -or [BitConverter]::ToUInt16($pe,0) -ne 0x5a4d){throw 'P Series EXE DOS header invalid'}
 $off=[long][BitConverter]::ToUInt32($pe,60)
 if($off -lt 64 -or $off+26 -gt $pe.Length -or [BitConverter]::ToUInt32($pe,[int]$off) -ne 0x4550 -or [BitConverter]::ToUInt16($pe,[int]($off+4)) -ne 0x8664 -or [BitConverter]::ToUInt16($pe,[int]($off+24)) -ne 0x20b){throw 'P Series EXE not AMD64 PE32+'}
 @{Source=$testerSource;SourceBlob='a8923a17a68449ced2aad3f538230d22200de9da';FrozenSource=$frozenTesterSource;FrozenSourceBlob='39020080957d44d3c49fd900e399be376ce4ba6b';FrozenExeSHA256=$frozenTesterHash;FrozenExeUnchanged=$true;Exe='PcmPSeriesTest.exe';ExeSHA256=$testerHash;Bytes=$pe.Length;Architecture='AMD64 PE32+';VCVersion=$vcVersion;CompilerSHA256=(Hash (Join-Path $vcBin 'cl.exe'));LinkerSHA256=(Hash (Join-Path $vcBin 'link.exe'));SourceMapSHA256=(Hash (Join-Path $work 'TesterSourceBlobs.csv'));BuildLogSHA256=(Hash (Join-Path $work 'PSeriesBuild.log'));DriverBuildPerformed=$false;DriverSigningPerformed=$false}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $work 'PSeriesTesterBuildIdentity.json') -Encoding UTF8
 Write-Host "P_SERIES_TESTER_SHA256=$testerHash"
 $phase='EXACT_SIGNED_PACKAGE_REUSE'
 $provenance=[ordered]@{Candidate=$sourceSha;BaselineOrigin=$originDir;OriginalBaselineSys=$originalSys;OriginalBaselineCat=$originalCat;BaselineReuseSHA256=(Hash (Join-Path $work 'BaselineReuseIdentity.json'));OriginalFailedRun=$priorRun;OriginalRollbackEvidenceSHA256=$recoveryEvidenceHash;TesterSource=$testerSource;TesterSHA256=$testerHash;RecoveryTesterSource='f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5';RecoveryTesterSHA256=$recoveryTesterHash;DesignApproval=$designApproval;ImplementationAuthority=$authority;IndependentVerificationPending=$true;ReusedDriver=$true;ReusedTester=$false;FrozenTesterSource=$frozenTesterSource;FrozenTesterSHA256=$frozenTesterHash;PSeriesTesterBuildSHA256=(Hash (Join-Path $work 'PSeriesTesterBuildIdentity.json'))}
 $provenance|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'LongReuseProvenance.json') -Encoding UTF8
 $buildRoot=$sources;$buildLogHash=Hash (Join-Path $work 'PSeriesBuild.log');$buildBinLogHash=$null
 Initialize-RoleQuery

 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 @{Stage=$Stage;DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$built;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$userReused;DriverBinaryReused=$driverReused;DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;SourceMapSHA256=(Hash (Join-Path $work 'SourceBlobs.csv'));BuildRoot=$buildRoot;BuildLogSHA256=$buildLogHash;BuildBinLogSHA256=$buildBinLogHash;Signer=$candidateThumb;RollbackSigner=$thumb;SignerNotAfter=$candidateExpiry;RollbackSignerNotAfter=$cert.NotAfter;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;OriginalArtifactProvenance=$provenance;ImplementationAuthority=$authority;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);SyntheticTrace=$true}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8

 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 # Current topology-verified endpoint is the functional baseline for this run.
 if($newInfHash -ieq $restoreInf){throw 'Candidate and rollback INF identity collision'}
 $beforeSettings=Read-Settings 'BeforeFunctionalSettings' $beforeEndpoint
 $beforeSettingsHash=Hash (Join-Path $work 'BeforeFunctionalSettings.json')
 $phase='ROLLBACK_STORE_VERIFY'
 AssertIdentity $beforeSys $beforeInf 'BeforeStaging'
 # Staging only, with no /install or device update.
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer margin exhausted before staging'}
 # The exact approved rollback is already staged: verify it without staging again.
 $staged=@(Get-WindowsDriver -Online -All | Where-Object {
  $_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and
  (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and
  (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -ieq $restoreInf
 })
 if($staged.Count -ne 1){throw 'HOLD: unique exact staged rollback INF not found'}
 $stagedInf=[string]$staged[0].Driver;$stagedDir=Split-Path -Parent $staged[0].OriginalFileName
 if($stagedInf -ine $inspection.PublishedInf){throw 'Existing staged rollback published INF differs'}
 function AssertStagedRollback {
  if($stagedInf -notmatch '^oem[0-9]+\.inf$' -or (Hash (Join-Path "$env:windir\INF" $stagedInf)) -ine $restoreInf -or
     (Hash (Join-Path $stagedDir 'AudioCodec.inf')) -ine $restoreInf -or
     (Hash (Join-Path $stagedDir 'AudioCodec.sys')) -ine $restoreSys -or
     (Hash (Join-Path $stagedDir 'AudioCodec.cat')) -ine $restoreCat){throw 'Exact staged rollback identity lost'}
 }
 AssertStagedRollback
 AssertIdentity $beforeSys $beforeInf 'AfterStaging'
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Binding changed during staging-only'}
 $afterStaging=Probe 'AfterStagingEndpoint'
 if($afterStaging.EndpointId -ine $beforeEndpoint.EndpointId){throw 'Endpoint changed during staging-only'}
 $staging=[ordered]@{Authority=$authority;PublishedInf=$stagedInf;StoreDirectory=$stagedDir;Sys=$restoreSys;Inf=$restoreInf;Cat=$restoreCat;BindingUnchanged=$true;EndpointUnchanged=$true;StagingOnly=$true;AlreadyStagedReused=$true;RecoveryRuntimeVerified=$false}
 $staging|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RollbackStagingEvidence.json') -Encoding UTF8
 $execution=[ordered]@{ImplementationAuthority=$authority;DesignApproval=$designApproval;BeforeFunctionalSettingsSHA256=$beforeSettingsHash;Stage=2;Stage1Disposition='NOT_APPLICABLE_P01_REGULAR';Stage3Authorized=$false;Candidate=$sourceSha;RunnerSHA256=(Hash $PSCommandPath);OriginalInspectionSHA256=$inspectionHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;StagingEvidenceSHA256=(Hash (Join-Path $work 'RollbackStagingEvidence.json'));RollbackPublishedInf=$stagedInf;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;Signer=$candidateThumb;RollbackSigner=$thumb;CandidateSys=$newSys;CandidateInf=$newInfHash;CandidateCat=$newCatHash;TesterSHA256=$testerHash;BeforeSys=$beforeSys;BeforeInf=$beforeInf;SelfChecked=$true;IndependentVerificationPending=$true}
 $execution|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Stage2ExecutionIdentity.json') -Encoding UTF8
 $executionRecordHash=Hash (Join-Path $work 'Stage2ExecutionIdentity.json')
 $rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Stage=$Stage;FramePlan=$framePlan;Mode='exclusive/event';SecondsPerStage=$durationPlan;SupplementMaxSeconds=0;PlannedNormal=32;PlannedSignalSeconds=960;MinimumDeclaredHns=10000;PayloadCapBytes=307200;RetainedOutputCapBytes=2458368;ReceiverCredits=7;ReceiverMMCSS='Pro Audio';ReceiverPriority='NORMAL';LoadThreads=0;SyntheticDiagnostic=$true;Load=$loadDescription;FieldApproval=$true;P01RegularUnderDirective=$true;FieldScope='P01_REGULAR_32X30S';RefinementDirective=$refinementDirective;ImplementationAuthority=$authority;IndependentVerificationPending=$true;OriginalArtifactProvenance=$provenance}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 # Identical collection in each stage; separate approved scope checked above.
 $phase='UPDATE'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before update; no update'}
 foreach($pkg in @($package,$rollbackCopy)){
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ("AudioCodec."+$ext))
   $expectedThumb=if($pkg -eq $package){$candidateThumb}else{$thumb}
   if($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ine $expectedThumb -or
      (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Package $ext signer identity/validity mismatch before update"}
  }
 }
 if((Hash $exe) -cne $testerHash -or -not $built -or $compiled -or $signed -or -not $driverReused -or (Hash $frozenExe) -cne $frozenTesterHash){throw 'Candidate binary identity lost before update'}
 if((Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Reused driver package changed before update'}
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'PreUpdateFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required before long collection'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing signer/trust gate failed immediately before update'}
 AssertIdentity $beforeSys $beforeInf 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;BeforeSys=$beforeSys;BeforeInf=$beforeInf;OriginalSys=$priorSys;OriginalInf=$oldInfHash;OriginalCat=$oldCatHash;RestoreSys=$restoreSys;RestoreInf=$restoreInf;RestoreCat=$restoreCat;RollbackPublishedInf=$stagedInf;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 if((Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -cne $beforeSettingsHash -or (Hash $recoveryExe) -cne $recoveryTesterHash){throw 'Functional baseline or recovery tester changed'}
 # Record this invocation only; historical executions never prevent a new run.
 @{Authority=$authority;DesignApproval=$designApproval;Stage=$Stage;UTC=[DateTime]::UtcNow.ToString('o');ResultFolder=$work;RunnerSHA256=(Hash $PSCommandPath);Scope='P01_REGULAR_32X30S'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ExecutionRecord.json') -Encoding UTF8
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $restoreCat){throw 'Recovery package changed before update'}
 AssertStagedRollback
 if((Hash (Join-Path $work 'Stage2ExecutionIdentity.json')) -ine $executionRecordHash -or
    (Hash (Join-Path $work 'RollbackEquivalenceEvidence.json')) -ine $recoveryEvidenceHash -or
    (Hash (Join-Path $work 'RollbackStagingEvidence.json')) -ine $execution.StagingEvidenceSHA256){throw 'Pinned execution evidence changed'}
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Pre-update binding changed'}
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $installedInf=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 $candidateStore=@(Get-WindowsDriver -Online -All | Where-Object {$_.Driver -ieq $installedInf})
 if($candidateStore.Count -ne 1 -or -not $candidateStore[0].OriginalFileName){throw 'Unique candidate store binding missing'}
 $candidateStoreDir=Split-Path -Parent $candidateStore[0].OriginalFileName
 if((Hash (Join-Path $candidateStoreDir 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $candidateStoreDir 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $candidateStoreDir 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate DriverStore file identity mismatch'}
 @{PublishedInf=$installedInf;StoreDirectory=$candidateStoreDir;SYS=$newSys;INF=$newInfHash;CAT=$newCatHash}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'CandidateStoreIdentity.json') -Encoding UTF8
 $diagnosticEndpoint=Probe 'DiagnosticEndpoint'
 Save-UsageContext 'CandidateExternalLoad'
 # Existing HQ04 trial body, format and gate connections only.
 function Invoke-NormalTrial([string]$label,[int]$rate,[int]$bits,[int]$valid,[int]$encoding,[int]$seconds,[int]$frames){
   $priority='NORMAL';$loadThreads=0;$i=$script:attempted+1
   $script:phase=$label;++$script:attempted
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result='STARTED_HOLD';Reason='Completion evidence not yet recorded';CleanupConfirmed=$false;PreArmReject=$false}
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $label
   Write-Host "FRAMES=$frames TRIAL=$i/32 RATE=$rate PRIORITY=$priority LOAD_THREADS=$loadThreads SECONDS=$seconds STAGE=$Stage EXTERNAL_LOAD_EVIDENCE=$loadState"
   $savedPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
   try{
    [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$priority,'Process')
    $startUtc=[DateTime]::UtcNow.ToString('o')
    $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,"$rate","$bits","$valid","$encoding","$seconds","$loadThreads","$frames") (Join-Path $work ($label+'_Console.log'))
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
   $diagnosticSeen=($notifySeen -and (($rate -ne 48000 -or $bits -ne 16 -or $valid -ne 16 -or $encoding -ne 1) -or $slotSeen) -and $schedulingOk -and $loadOk)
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
   if($seconds -ge 60){
    $perf='HOLD'
    # R2 comparison/investigation criteria authorized for collection, not product adoption.
    $limits=(@{52=@(3.1,3.5,4.1,3.2,4.0,5.1,20,6);72=@(3.1,3.5,4.1,3.2,4.0,5.1,20,6);480=@(20.1,20.5,21.1,20.2,21,22.1,5,2);4800=@(200.1,200.5,201.1,200.2,201,202.1,5,2)})[$frames]
     if($timingEvidence){
      if($true){

      $values=@($d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms,$clock.rate_error_ppm,$clock.phase_pp_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$clock.jitter_p99_ms,$clock.jitter_max_ms)
      $allLimits=@($limits)+@(.10,.50,1.0,.6,1.0)
      $perfOk=$true
      for($k=0;$k -lt $values.Count;$k++){
       $v=0.0
       if(-not [double]::TryParse([string]$values[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v)){$perfOk=$false;continue}
       if($k -eq 6){$v=[math]::Abs($v)}
       if([double]::IsNaN($v) -or [double]::IsInfinity($v) -or $v -lt 0 -or $v -gt $allLimits[$k]){$perfOk=$false}
      }
      $perf=if($perfOk){'PROPOSAL_WITHIN'}else{'PROPOSAL_EXCEEDED'}
     }
    }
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
    $caseResult=if($preArmReject){'FAIL_NEGOTIATION'}elseif($b31 -gt 0){'FAIL_P01_B31'}elseif($pass){'PASS_P01'}else{'FAIL_OR_HOLD_P01'}
    # Compare existing measured outputs only; do not recompute measurement or
    # change quantile definitions. The 3s B results are observations, not 60s PASS.
    $ultraGoal='NOT_APPLICABLE';$ultraGoalExceeded='';$ultraR2='NOT_APPLICABLE';$ultraR2Exceeded=''
    $ultraMapped=[long][math]::Floor((52.0*$rate+24000)/48000)
    if($frames -eq $ultraMapped){
     $ultraGoal='HOLD_EVIDENCE';$ultraR2='HOLD_EVIDENCE'
     if($timingEvidence){
      $metricNames=@('T01_P50','T01_P99','T01_MAX','T12_P50','T12_P99','T12_MAX','T02_P50','T02_P99','T02_MAX','Jitter_P99','Jitter_MAX','AbsPPM','PhasePP')
      $observed=@($d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms,$clock.jitter_p99_ms,$clock.jitter_max_ms,$clock.rate_error_ppm,$clock.phase_pp_ms)
      $goalLimits=@(2.04,2.66,3.48,.036,.451,.758,2.09,2.78,3.51,.486,.953,9.25,4.02)
      $r2Limits=@(3.1,3.5,4.1,.10,.50,1.0,3.2,4.0,5.1,.6,1.0,20,6)
      $goalExceeded=@();$r2Exceeded=@();$ultraMetricsValid=$true
      for($k=0;$k -lt $metricNames.Count;$k++){
       $v=0.0
       if(-not [double]::TryParse([string]$observed[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or [double]::IsNaN($v) -or [double]::IsInfinity($v)){$ultraMetricsValid=$false;continue}
       if($k -eq 11){$v=[math]::Abs($v)}
       if($v -lt 0){$ultraMetricsValid=$false;continue}
       if($v -gt $goalLimits[$k]){$goalExceeded+=$metricNames[$k]}
       if($v -gt $r2Limits[$k]){$r2Exceeded+=$metricNames[$k]}
      }
      if(-not $integrity){$goalExceeded+='INTEGRITY';$r2Exceeded+='INTEGRITY'}
      if(-not $continuity){$goalExceeded+='CONTINUITY';$r2Exceeded+='CONTINUITY'}
      $ultraGoalExceeded=$goalExceeded -join '|';$ultraR2Exceeded=$r2Exceeded -join '|'
      if($ultraMetricsValid){
       $prefix=if($seconds -lt 60){'SHORT_OBSERVATION_'}else{'LONG_OBSERVATION_'}
       $ultraGoal=$prefix+$(if($goalExceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
       $ultraR2=$prefix+$(if($r2Exceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
      }
     }
    }
    $regression='NOT_APPLICABLE';$regressionDetails=''
    if($false -and $label -like 'A_*'){ # Keep the legacy comparison path inactive as in Stage1/2; compare after collection.
     $regression='HOLD_BASELINE_OR_TIMING'
     if($timingEvidence -and $frozenTrials.ContainsKey($label)){
      $base=$frozenTrials[$label]
      if($base.Frames -eq "$frames" -and $base.Rate -eq "$rate" -and $base.ContainerBits -eq "$bits" -and $base.ValidBits -eq "$valid" -and $base.Encoding -eq "$encoding" -and $base.TimingEvidence -eq 'True' -and $base.SecondsTarget -eq '60'){
       $current=@($clock.jitter_p99_ms,$clock.jitter_max_ms,$d.T12.p99_ms,$clock.phase_pp_ms,$clock.rate_error_ppm)
       $previous=@($base.JitterP99Ms,$base.JitterMaxMs,$base.T12P99,$base.PhasePPMs,$base.RateErrorPpm)
       $thresholds=@(.10,.26,.10,$(if($frames -in @(52,72)){1.0}else{.25}),$(if($frames -in @(52,72)){10.0}else{2.0}))
       $names=@('JitterP99','JitterMax','T12P99','PhasePP','AbsPpm');$deltaRows=@();$validCompare=$true;$triggered=$false
       for($k=0;$k -lt $names.Count;$k++){
        $v=0.0;$b=0.0
        if(-not [double]::TryParse([string]$current[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or -not [double]::TryParse([string]$previous[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$b) -or [double]::IsNaN($v) -or [double]::IsInfinity($v) -or [double]::IsNaN($b) -or [double]::IsInfinity($b)){$validCompare=$false;continue}
        if($k -eq 4){$v=[math]::Abs($v);$b=[math]::Abs($b)}
        $delta=$v-$b;if($delta -gt $thresholds[$k]){$triggered=$true}
        $deltaRows+=("$($names[$k]):delta=$delta;proposal=$($thresholds[$k])")
       }
       $regressionDetails=$deltaRows -join '|'
       if($validCompare){$regression=if($triggered){'PROPOSED_INVESTIGATION_TRIGGER'}else{'NO_PROPOSED_TRIGGER_REVIEW_PENDING'}}
      }
     }
    }
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result=$caseResult;Reason=$exitReason;P01Pass=$pass;CleanupConfirmed=$clean;PreArmReject=$preArmReject}
   $trials.Add([pscustomobject]@{TestId=$label;StartUtc=$startUtc;EndUtc=$endUtc;SessionId=$sessionId;Rate=$rate;ContainerBits=$bits;ValidBits=$valid;Encoding=$encoding;SessionUnique=$sessionOk;ContextMatch=$contextOk;RawEvidence=$rawOk;PerformanceProposal=$perf;UltraR62Goal=$ultraGoal;UltraR62Exceeded=$ultraGoalExceeded;UltraR2Observation=$ultraR2;UltraR2Exceeded=$ultraR2Exceeded;RegressionProposal=$regression;RegressionDetails=$regressionDetails;CaseResult=$caseResult;IntegrityGate=$integrity;ContinuityGate=$continuity;TimingEvidence=$timingEvidence;CleanupConfirmed=$clean;PreArmReject=$preArmReject;PhasePPMs=$clock.phase_pp_ms;RateErrorPpm=$clock.rate_error_ppm;Intervals=$clock.intervals;T01P50=$d.T01.p50_ms;T01P99=$d.T01.p99_ms;T01Max=$d.T01.max_ms;T12P50=$d.T12.p50_ms;T12P99=$d.T12.p99_ms;T12Max=$d.T12.max_ms;T02P50=$d.T02.p50_ms;T02P99=$d.T02.p99_ms;T02Max=$d.T02.max_ms;DeclaredHns=10000;ReportedMinimumHns=$minHns;ReportedDefaultHns=$defaultHns;DevicePeriodValid=$periodValid;RequestedHns=$requestedHns;PeriodAdmissible=$periodOk;Frames=$frames;Trial=$i;ReceiverPriority=$priority;LoadThreads=$loadThreads;InternalWorkerResourceEvidence=$loadOk;ExternalLoadEvidence=$loadState;SecondsTarget=$seconds;NegotiatedFrames=$negotiated;TestExit=$rc;PcmGate=$pcmPass;ClockMeasured=$clockMeasured;MeasurementStatus=$clock.measurement_status;EffectiveHz=$clock.effective_rate_hz;DriftMs=$clock.drift_ms;SpanFrames=$clock.span_frames;ClockElapsedMs=$clock.elapsed_ms;ClockNominalMs=$clock.nominal_ms;JitterP50Ms=$clock.jitter_p50_ms;JitterP95Ms=$clock.jitter_p95_ms;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;GapsOver2T=$clock.gaps_over_2T;Branch11=$late;Branch13=$faults;Branch31=$b31;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;LastSampledLeadMs=$leadLastMs;Branch58=$guardRows.Count;ConsumerSchedulingConfirmed=$schedulingOk;DiagnosticEventsPresent=$diagnosticSeen;SlotObservationsPresent=$slotSeen;NormalScreenPass=$normalScreen;P01Pass=$pass;P01ExitReason=$exitReason;ExecutionEvidence=$execOK;PCMProof=$pcmProof;BoundaryEvidence=$boundaryOK;RawDirectory=$label;ResourcesEvidence=(Join-Path $label 'Resources.csv');DelayEvidence=(Join-Path $label 'DelayMetrics.csv');ClockEvidence=(Join-Path $label 'Clock.csv')})
   $trials|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'Trials.csv')
   # Identity checked at group boundaries.
   Write-Host "FRAMES=$frames TRIAL=$i PCM=$pcmPass CLOCK_MEASURED=$clockMeasured BRANCH53=$recoveries BRANCH54=$spacing BRANCH55=$($repayments.Count) REPAID_MS=$repayMs BRANCH56=$($rebaseRows.Count) ADDED56_MS=$rebaseMs BRANCH57=$($leadRows.Count) LEAD_MS=$leadLastMs BRANCH58=$($guardRows.Count) NORMAL_SCREEN=$normalScreen P01_PASS=$pass EXIT_REASON=$exitReason"
    if(-not ($clean -or $preArmReject)){throw "Unsafe or unknown cleanup at $label; no next trial"}
    if(-not $pass){
     AssertIdentity $newSys $newInfHash ("AfterFailed_"+$label)
     $null=Probe ("AfterFailed_"+$label+"_Endpoint")
    }
    if($pass){++$script:completed;$script:passedSeconds+=$seconds}

 }
 AssertIdentity $newSys $newInfHash 'BeforeA'
 Save-UsageContext 'BeforeA'
 foreach($case in $matrix){
  Invoke-NormalTrial $case.ID $case.Rate 16 16 1 30 $case.Frames
 }
 AssertIdentity $newSys $newInfHash 'AfterA'
 Save-UsageContext 'AfterA'
 if($attempted -ne 32 -or $trials.Count -ne 32){throw 'P01 full turn incomplete'}
 $phase='P01_REGULAR_COLLECTION_COMPLETE'
 $stageState=if($completed -eq 32){'P01_32_OF_32_REVIEW_PENDING'}else{'P01_FAIL_REVIEW_PENDING'}
 $stopReason='P01 regular turn complete; independent review required before P02'
 $collectionState='COLLECTED_REVIEW_PENDING'
 $code=0 # collection only, recovery and independent review remain required.

}catch{
  $stopReason=$_.Exception.Message
 $collectionState='INCOMPLETE_HOLD'
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 if($suppClock){$suppClock.Stop()}
 if($attempted -gt 0){try{Save-UsageContext 'FinalTrialState'}catch{Write-Warning 'Final usage snapshot unavailable'}}
 if($updateAttempted){
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Recovery adapter ownership unconfirmed'}
    AssertStagedRollback
    if((Get-Date) -ge $cert.NotAfter -or (Get-Date) -lt $cert.NotBefore -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Rollback signer expired or trust unavailable'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $restoreCat){throw 'Recovery package changed'}
   $already=$false
   try{AssertIdentity $restoreSys $restoreInf 'AlreadyReviewedRollback';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $restoreSys $restoreInf 'Restored'
   }
   AssertIdentity $restoreSys $restoreInf 'FinalPreparedRollback'
    AssertStagedRollback
    if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw 'Restored published INF differs from exact staged rollback'}
   $recovery='DRIVER_FILE_RESTORED_ENDPOINT_HOLD'
   if((Hash $exe) -ne $testerHash){throw 'Endpoint probe binary changed'}
    $restoredEndpoint=Probe 'RestoredEndpoint'
    Confirm-RecoveryPCM
    Write-Host 'Recovery PCM check finished.'
    $afterSettings=Read-Settings 'RestoredFunctionalSettings' $restoredEndpoint
    if((Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -cne $beforeSettingsHash){throw 'Functional baseline changed'}
    Assert-FunctionalSettings $beforeSettings $afterSettings
    AssertIdentity $restoreSys $restoreInf 'AfterFunctionalPCM'
    AssertStagedRollback
    $finalEndpoint=Probe 'AfterFunctionalPCMEndpoint'
    if($finalEndpoint.EndpointId -ine $restoredEndpoint.EndpointId){throw 'Endpoint changed during recovery PCM verification'}
    $finalRoles=Read-Roles $finalEndpoint.EndpointId
    for($i=0;$i -lt 3;$i++){if($finalRoles.Normalized[$i] -ine $beforeSettings.DefaultRoles.Normalized[$i]){throw 'Default role changed during recovery PCM check'}}
    @{DesignApproval=$designApproval;HistoricalEndpoint=$functional.HistoricalEndpoint;Before=$beforeEndpoint.EndpointId;Candidate=$(if($diagnosticEndpoint){$diagnosticEndpoint.EndpointId}else{$null});Restored=$restoredEndpoint.EndpointId;Final=$finalEndpoint.EndpointId;OriginalHistoricalRecoveryProven=$false;BeforeSettingsSHA256=$beforeSettingsHash;AfterSettingsSHA256=(Hash (Join-Path $work 'RestoredFunctionalSettings.json'));RecoveryTesterSHA256=$recoveryTesterHash;PCMExactAndClean=$true;DefaultRolesMatch=$true;AppRouteIndependentlyVerified=$false;ExclusivePriorityVerified=$false;ExclusiveOperationVerified=$true;IndependentVerificationPending=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'FunctionalRecoveryEvidence.json') -Encoding UTF8
    $recovery=$recoveryExpected
  }catch{
   if($recovery -ne 'DRIVER_FILE_RESTORED_ENDPOINT_HOLD'){$recovery='HOLD'}
   $code=2;$stageState='RECOVERY_HOLD';$collectionState='RECOVERY_HOLD'
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced reboot/removal or registry change"
  }
 }
 if($suppClock){$suppClock.Stop()}
  foreach($id in $planIds){
   if(-not $caseResults.ContainsKey($id)){
    $record=@($supplement|Where-Object {$_.ID -ceq $id})
    $result=if($record.Count){$record[0].Result}else{'NOT_RUN_HOLD'}
    $caseResults[$id]=[pscustomobject]@{ID=$id;Result=$result;Reason=$stopReason;CleanupConfirmed=$false;PreArmReject=$false}
   }
   if($caseResults[$id].Result -eq 'STARTED_HOLD'){$caseResults[$id].Reason=$stopReason}
   if($id -notlike 'A_*' -and -not @($supplement|Where-Object {$_.ID -ceq $id}).Count){
    $supplement.Add([pscustomobject]@{ID=$id;ElapsedSeconds=0;TotalSeconds=$null;Result=$caseResults[$id].Result})
   }
  }
  $planIds|ForEach-Object {$caseResults[$_]}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'AllCaseResults.csv')

 $supplement|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SupplementResults.csv')
 $manifest=Join-Path $work 'FileHashes.csv'
 $zip=$work+'.zip'
 function Write-FinalEvidence([string]$archiveState){
  @{Stage=$Stage;Phase=$phase;StageState=$stageState;CollectionState=$collectionState;ImplementationAuthority=$authority;DesignApproval=$designApproval;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);LoadState=$loadState;ExitCode=$code;ArchiveState=$archiveState;PlannedNormal=32;LongSeconds=30;SupplementMaxSeconds=0;PlannedSignalSeconds=960;AttemptedNormal=$attempted;PassedNormal=$completed;PassedSignalSeconds=$passedSeconds;ControlsPassed=$controlCount;SupplementSeconds=$(if($suppClock){$suppClock.Elapsed.TotalSeconds}else{0});DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$built;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$userReused;DriverBinaryReused=$driverReused;BinaryReused=($userReused -and $driverReused);DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;UnsignedSysSHA256=$unsignedSys;OriginalArtifactProvenance=$provenance;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$false;P01Only=$true;P01PassCount=$completed;IntegratedApproval=$false;FieldApproval=$true;P01RegularUnderDirective=$true;FieldScope='P01_REGULAR_32X30S';RefinementDirective=$refinementDirective;Stage1Disposition='NOT_APPLICABLE_P01_REGULAR';Stage2Authorized=$false;PartialExperimentAuthorized=$false;Stage3Authorized=$false;Stage2And3Authorized=$false;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;RollbackPublishedInf=$stagedInf;ExecutionRecordSHA256=$executionRecordHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;Signer=$candidateThumb;RollbackSigner=$thumb}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
  Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
   [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
  }|Export-Csv -NoTypeInformation -LiteralPath $manifest
 }
 try{
  Write-FinalEvidence 'ARCHIVE_EXPECTED_VERIFY_EXTERNAL_HASH'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  $zipHash=Hash $zip
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$zipHash"
  $reviewZip=$work+'_Review.zip'
   $review=[IO.Compression.ZipFile]::Open($reviewZip,[IO.Compression.ZipArchiveMode]::Create)
   try{
    $large=@('P1.etl','P2.bin','Submissions.csv','P2_observations.csv','DelayObservations.csv')
    foreach($file in Get-ChildItem -LiteralPath $work -Recurse -File){
     $rel=$file.FullName.Substring($work.Length+1)
     if($file.Name -in $large){continue}
     [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($review,$file.FullName,$rel,[IO.Compression.CompressionLevel]::Optimal)
    }
    $entry=$review.CreateEntry('RawArchiveIdentity.txt')
    $writer=[IO.StreamWriter]::new($entry.Open())
    try{$writer.WriteLine("RawArchive=$([IO.Path]::GetFileName($zip))");$writer.WriteLine("SHA256=$zipHash");$writer.WriteLine("Bytes=$((Get-Item -LiteralPath $zip).Length)");$writer.WriteLine('Large raw P1/P2 and observation files remain in full archive; FileHashes.csv covers full raw archive.')}finally{$writer.Dispose()}
   }finally{$review.Dispose()}
   Write-Host "RAW_EVIDENCE_ZIP=$zip"
   Write-Host "SEND=$reviewZip"
   Write-Host "SHA256=$(Hash $reviewZip)"
 }catch{
  $code=2;$stageState='HOLD';$collectionState='ARCHIVE_HOLD';$archiveError=$_.Exception.Message
  # Raw record must agree with final exit, and manifest must cover revised status.
  # A partial/failed archive must never be advertised as valid.
  $archiveError|Set-Content -LiteralPath (Join-Path $work 'ArchiveFailure.txt') -Encoding UTF8
  Write-FinalEvidence 'ZIP_FAILED_RAW_ONLY'
  Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $archiveError"
 }
 Write-Host "STEP07_INTEGRATED_EXIT=$code STAGE=$Stage P01=$completed/32 CONTROLS=$controlCount STATE=$stageState COLLECTION=$collectionState RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
 $runLock.Dispose()
}
exit $code

