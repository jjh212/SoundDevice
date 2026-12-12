# Stage2 only; autonomous implementation authority, independent verification pending.
[CmdletBinding()]
param([ValidateSet(2)][int]$Stage=2,
 [Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [string]$UsageNote,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate)
$ErrorActionPreference='Stop'
$authority='c2e5962867d50041afd9e66cdfeb541cd6888e55'
$refinementDirective='6e195201c796042595d4826bf9db7bd580f0ef5d'
if($Stage -ne 2 -or $ExpectedRunnerSHA256 -notmatch '^[0-9a-fA-F]{64}$' -or
 (Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'HOLD: Stage2 and pinned runner required'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$designApproval='d321c47b0b81643f7a15942d1646e2a005b77305'
$inspectionHash='D27F01D7CDEB24CBA362F0DB48FEA5BB334CE90DCDDD1F51CC5149681980F425'
$inspectionRoot=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$matchesFound=@(Get-ChildItem -LiteralPath $inspectionRoot -Directory -Filter 'MappedArmRecoveryInspect_*'|ForEach-Object {
 $f=Join-Path $_.FullName 'RecoveryInspection.json'
 if((Test-Path -LiteralPath $f -PathType Leaf) -and (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -ieq $inspectionHash){$f}
})
if($matchesFound.Count -ne 1){throw 'HOLD: exact mapped-arm recovery inspection required'}
$RecoveryInspectionFile=$matchesFound[0]
$report=Get-Content -LiteralPath $RecoveryInspectionFile -Raw|ConvertFrom-Json
if(@($report.Errors).Count -ne 0 -or $report.DeviceOrTrustChanged -ne $false -or
 $report.Candidate -cne 'e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7' -or
 $report.LiveDevice.Instance -ine 'ROOT\MEDIA\0002' -or $report.LiveDevice.PublishedInf -ine 'oem104.inf' -or
 $report.LiveDevice.Service -ne 'Running' -or $report.LiveDevice.PriorRollbackFilePair -ne $true -or
 $report.RollbackPackage.ExactAndSignatureVerified -ne $true -or $report.CandidatePackage.ExactAndSignatureVerified -ne $true -or
 $report.LiveDevice.EndpointId -ine '{0.0.0.00000000}.{372faa0a-b579-472d-9701-c0b90083d497}'){throw 'HOLD: recovery inspection identity mismatch'}
$inspection=[pscustomobject]@{Adapter=$report.LiveDevice.Instance;PublishedInf=$report.LiveDevice.PublishedInf;InstalledSysSHA256=$report.LiveDevice.SysSHA256;InstalledInfSHA256=$report.LiveDevice.InfSHA256;EndpointId=$report.LiveDevice.EndpointId}

$loadDescription='Designer-provided YouTube and web browsing low load; external physical DAC; unrelated to PCM capture'
if(-not $UsageNote){$UsageNote=$loadDescription}
$collectionState='NOT_STARTED_HOLD'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7'
$frozenDriver='1cc792f2c234e2e0985143571127f1b17b3d6677'
$r5Source='7b933bdb447f37055ef82d9d49b01ed0c0976ecb'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$baselineDiagnosticSys='70718AE1DF6C889358077D4617E437E3D427C79AC356F9222467302404FAF1CC'
$r5InfHash='D1BD8CD079346BAC22DE963C7523F636639D110AA35D3DA5D99F211BB036E401'
$r5CatHash='D69ACB7E3EB205343BDBFE90CD27C0DF80160D4942C4E22E4D9BC5FF62D7BE4A'
$unsignedPrior='F5DE669989B851F8BD090AFA54F1784DB68C9FF34709A92CD7510E9945554552'
$newSys=$null;$newInfHash=$null;$newCatHash=$null;$compiled=$false;$signed=$false;$userReused=$false;$provenance=$null;$unsignedSys=$null;$driverBuildAttempted=$false;$driverSignAttempted=$false;$driverReused=$false
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf=$null;$restoreCat=$null;$stagedInf=$null;$stagedDir=$null;$recoveryEvidenceHash=$null;$executionRecordHash=$null
$beforeSys=$inspection.InstalledSysSHA256
$beforeInf=$inspection.InstalledInfSHA256
$recoveryExpected='FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_U01_R2_Stability_S'+$Stage+'_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(52,72,480,4800);$durationPlan=@(180);$priorityPlan=@('NORMAL');$loadPlan=@(0)
$stageState='HOLD';$controlCount=0;$suppClock=$null;$testerHash=$null;$loadState='HOLD';$matrix=$null
$sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
$supplement=New-Object 'System.Collections.Generic.List[object]'
$lowest=0;$passedSeconds=0
$stopReason='NOT_STARTED';$frozenTrials=@{}
 $matrixText=@'
test_id,rate_hz,container_bits,valid_bits,encoding,mode,target_frames,payload_bytes,seconds
B01,44100,16,16,1,Ultra,48,192,3
B02,44100,24,24,1,LowLatency,66,396,3
B03,44100,32,24,1,Media,441,3528,3
B04,44100,32,32,1,HighQuality,4410,35280,3
B05,44100,32,32,3,Ultra,48,384,3
B06,48000,24,24,1,Ultra,52,312,3
B07,48000,32,24,1,LowLatency,72,576,3
B08,48000,32,32,1,Media,480,3840,3
B09,48000,32,32,3,HighQuality,4800,38400,3
B10,88200,16,16,1,Media,882,3528,3
B11,88200,24,24,1,HighQuality,8820,52920,3
B12,88200,32,24,1,Ultra,96,768,3
B13,88200,32,32,1,LowLatency,132,1056,3
B14,88200,32,32,3,Media,882,7056,3
B15,96000,16,16,1,HighQuality,9600,38400,3
B16,96000,24,24,1,Ultra,104,624,3
B17,96000,32,24,1,LowLatency,144,1152,3
B18,96000,32,32,1,Media,960,7680,3
B19,96000,32,32,3,HighQuality,9600,76800,3
B20,176400,16,16,1,Ultra,191,764,3
B21,176400,24,24,1,LowLatency,265,1590,3
B22,176400,32,24,1,Media,1764,14112,3
B23,176400,32,32,1,HighQuality,17640,141120,3
B24,176400,32,32,3,Ultra,191,1528,3
B25,192000,16,16,1,LowLatency,288,1152,3
B26,192000,24,24,1,Media,1920,11520,3
B27,192000,32,24,1,HighQuality,19200,153600,3
B28,192000,32,32,1,Ultra,208,1664,3
B29,192000,32,32,3,LowLatency,288,2304,3
B30,352800,16,16,1,Media,3528,14112,3
B31,352800,24,24,1,HighQuality,35280,211680,3
B32,352800,32,24,1,Ultra,382,3056,3
B33,352800,32,32,1,LowLatency,529,4232,3
B34,352800,32,32,3,Media,3528,28224,3
B35,384000,16,16,1,Ultra,416,1664,3
B36,384000,24,24,1,LowLatency,576,3456,3
B37,384000,32,24,1,Media,3840,30720,3
B38,384000,32,32,1,HighQuality,38400,307200,3
B39,384000,32,32,3,HighQuality,38400,307200,3
'@
 $matrix=@($matrixText|ConvertFrom-Csv)
 if($matrix.Count -ne 39 -or @($matrix.test_id|Sort-Object -Unique).Count -ne 39){throw 'B matrix identity invalid'}
 $matrixText|Set-Content -LiteralPath (Join-Path $work 'NativeMatrix.csv') -Encoding UTF8
 $controls=@(
  @{ID='C05_C06_IDLE_C07';Arg='--confirm-isolated-control';File='ControlResult.txt';Gate='IDLE_PUBLIC_CONTROL_GATE=PASS'},
  @{ID='C06_NO_CREDIT';Arg='--confirm-isolated-no-credit';File='NoCreditResult.txt';Gate='NO_CREDIT_EXACT_PREFIX_GATE=PASS'},
  @{ID='C06_ACTIVE_CANCEL';Arg='--confirm-isolated-active-cancel';File='NoCreditResult.txt';Gate='ACTIVE_QUEUED_CANCEL_EXACT_PREFIX_GATE=PASS'}
 )
$planIds=@($framePlan|ForEach-Object {"A_$_"})+@($matrix.test_id)+@('C01_RESTART_1','C01_RESTART_2')+@($controls.ID)+@('C02_FULL_EOS','C03_PARTIAL_EOS','C04_ZERO_EOS','C06_INFLIGHT_CANCEL_RACE','C08_POWER_RELEASE','C09_PRIOR_DEFECTS')
$planIds|ForEach-Object {[pscustomobject]@{ID=$_;State='PLANNED'}}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'PlannedCases.csv')
$caseResults=@{}
$remainingSignal=123 # B39*3s + two C01 3s repeats; not a wall-clock estimate.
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

try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_U01_R2_Stability_Long.ps1')
 $tokens=$null;$parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$parseErrors)
 @{UTC=[DateTime]::UtcNow.ToString('o');PSVersion=$PSVersionTable.PSVersion.ToString();ParserErrorCount=@($parseErrors).Count;RunnerSHA256=(Hash $PSCommandPath);ImplementationAuthority=$authority;IndependentVerificationPending=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ParserPreflight.json') -Encoding UTF8
 if(@($parseErrors).Count -ne 0){throw 'PowerShell parser errors; no build/install/run'}
 $collectionState='IN_PROGRESS'
 $loadState='DESIGNER_LOW_LOAD_DECLARED_REVIEW_PENDING'
 Copy-Item -LiteralPath $RecoveryInspectionFile -Destination (Join-Path $work 'OriginalRecoveryInspection.json')
 if((Hash (Join-Path $work 'OriginalRecoveryInspection.json')) -ine $inspectionHash){throw 'Recovery inspection changed during copy'}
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
 $priorRun=Join-Path $root 'STEP07_U01_R2_Stability_S2_20261212-030647_8211bdaa'
 if((Hash (Join-Path $priorRun 'FileHashes.csv')) -cne 'E58E4EBE9C54FF9DE8DDECCA57147323FB0173B98FB16D9027C3948B5204394A' -or
    (Hash (Join-Path $priorRun 'RunStatus.json')) -cne 'D1602A79A621DB854F50D99D0883884507E098AA134E4AE4D6730D673D411179'){throw 'Prior failed run identity mismatch'}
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
 $testerHash='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
 $exe=Join-Path $work 'PcmStep04Test.exe'
 Copy-Item -LiteralPath (Join-Path $priorRun 'PcmStep04Test.exe') -Destination $exe
 Copy-Item -LiteralPath (Join-Path $priorRun 'TesterSourceBlobs.csv') -Destination $work
 if((Hash $exe) -cne $testerHash -or (Hash (Join-Path $work 'TesterSourceBlobs.csv')) -cne '75F8D91E92227537F6188AF97FD00390F58D1BB780774BEB8C0431B9D5A18EDC'){throw 'Frozen tester or source map mismatch'}
 $userReused=$true
 # The actual rollback is the re-signed STEP04 synthetic image, not the R2 diagnostic image.
 # The R2 tester hard-requires the 307200-byte ABI cap, so recover with the exact STEP04 successful tester.
 $recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
 $recoveryRun=Join-Path $root 'STEP04_20261210-221703_1bb195da'
 $recoveryExe=Join-Path $work 'RecoveryStep04Test.exe'
 $legacy=Join-Path $recoveryRun 'UserTools\PcmStep04Test.exe'
 if(Test-Path -LiteralPath $legacy -PathType Leaf){
  if((Hash $legacy) -cne $recoveryTesterHash){throw 'STEP04 recovery tester hash mismatch'}
  Copy-Item -LiteralPath $legacy -Destination $recoveryExe
 }else{
  $archives=@(($recoveryRun+'.zip'),(Join-Path $env:USERPROFILE 'Downloads\STEP04_20261210-221703_1bb195da.zip'))|Where-Object {Test-Path -LiteralPath $_ -PathType Leaf}
  $archive=@($archives|Where-Object {(Hash $_) -ieq '0C18252BF05F23C8353C7082B6BB5CDAF5F22E4BBD6493B1DDCCDBC576A22868'}|Select-Object -First 1)
  if($archive.Count -ne 1){throw 'HOLD: exact existing STEP04 recovery tester or archive unavailable; no installation'}
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $az=[IO.Compression.ZipFile]::OpenRead($archive[0])
  try{
   $entry=@($az.Entries|Where-Object {($_.FullName -replace '\\','/') -ieq 'UserTools/PcmStep04Test.exe'})
   if($entry.Count -ne 1){throw 'STEP04 recovery tester archive member missing'}
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entry[0],$recoveryExe,$false)
  }finally{$az.Dispose()}
 }
 if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'STEP04 recovery tester bytes mismatch'}
 $zip=Join-Path $env:USERPROFILE 'Downloads\SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip'
 $zipHash='8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31'
 if((Hash $zip) -cne $zipHash -or (Get-Item -LiteralPath $zip).Length -ne 40363){throw 'Verified signed candidate ZIP identity mismatch'}
 $newSys='24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8'
 $newInfHash='0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018'
 $newCatHash='64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E'
 $unsignedSys='6CC8050EF33140736E285003FBA0F862FBA7A0E8D53F210CCECFC9027F6C4834'
 $null=New-Item -ItemType Directory -Path $package
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $a=[IO.Compression.ZipFile]::OpenRead($zip)
 try{
  if($a.Entries.Count -ne 13){throw 'Candidate ZIP inventory mismatch'}
  foreach($ext in @('sys','inf','cat')){
   $entries=@($a.Entries|Where-Object {($_.FullName -replace '\\','/') -ieq ('LabPackage/AudioCodec.'+$ext)})
   if($entries.Count -ne 1){throw "Missing or duplicate candidate $ext"}
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entries[0],(Join-Path $package ('AudioCodec.'+$ext)),$false)
  }
  foreach($name in @('BuildIdentity.json','SourceBlobs.csv','SigningIdentity.json')){
   $entries=@($a.Entries|Where-Object {($_.FullName -replace '\\','/') -ieq $name})
   if($entries.Count -ne 1){throw "Missing or duplicate candidate receipt $name"}
   $target=if($name -eq 'BuildIdentity.json'){'CandidatePriorBuildIdentity.json'}else{$name}
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entries[0],(Join-Path $work $target),$false)
  }
 }finally{$a.Dispose()}
 if((Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or
    (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or
    (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash -or
    (Hash (Join-Path $work 'CandidatePriorBuildIdentity.json')) -cne '4BBFD53357C030B68FBF26A73E97C16A094052FAA37A5C24B76B84DA7FC41845' -or
    (Hash (Join-Path $work 'SourceBlobs.csv')) -cne 'D366FE168B5C860AC0449791B3B63648A88198EA3E99F8003EDDE4F430BA6E81' -or
    @(Import-Csv -LiteralPath (Join-Path $work 'SourceBlobs.csv')).Count -ne 44){throw 'Candidate package/build/source map mismatch'}
 $si=Get-Content -LiteralPath (Join-Path $work 'SigningIdentity.json') -Raw|ConvertFrom-Json
 if($si.CandidateDriver -cne $sourceSha -or $si.SignedSysSHA256 -cne $newSys -or $si.InfSHA256 -cne $newInfHash -or
    $si.CatSHA256 -cne $newCatHash -or $si.SignerThumbprint -cne $thumb -or $si.SignedImageEquivalent -ne $true -or
    $si.AuthenticodePolicyVerified -ne $true -or $si.CatalogMembershipVerified -ne $true){throw 'Candidate signing receipt mismatch'}
 foreach($pkg in @($package,$rollbackCopy)){
  $label=if($pkg -eq $package){'Diagnostic'}else{'Rollback'}
  PackageVerify $pkg $label
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
   if($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ine $thumb -or (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Signature or margin failure: $label $ext"}
  }
 }
 $driverReused=$true
 $provenance=[ordered]@{Candidate=$sourceSha;SignedZipSHA256=$zipHash;OriginalFailedRun=$priorRun;OriginalRollbackEvidenceSHA256=$recoveryEvidenceHash;TesterSource=$testerSource;TesterSHA256=$testerHash;RecoveryTesterSource='f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5';RecoveryTesterSHA256=$recoveryTesterHash;DesignApproval=$designApproval;ImplementationAuthority=$authority;IndependentVerificationPending=$true;ReusedDriver=$true;ReusedTester=$true}
 $provenance|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'LongReuseProvenance.json') -Encoding UTF8
 $buildRoot=$null;$buildLogHash=$null;$buildBinLogHash=$null
 $approvalMarker=Join-Path $root ('U01_R2_Stability_'+$sourceSha+'_S'+$Stage+'.used')
 if(Test-Path -LiteralPath $approvalMarker){throw 'Stage execution already consumed'}
 function Consume-Stage {
  $marker=[IO.File]::Open($approvalMarker,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
  try{$bytes=[Text.Encoding]::UTF8.GetBytes((@{Authority=$authority;DesignApproval=$designApproval;Stage=$Stage;UTC=[DateTime]::UtcNow.ToString('o');ResultFolder=$work;RunnerSHA256=(Hash $PSCommandPath)}|ConvertTo-Json));$marker.Write($bytes,0,$bytes.Length)}finally{$marker.Dispose()}
  Copy-Item -LiteralPath $approvalMarker -Destination (Join-Path $work 'SingleExecutionAuthority.json')
 }
 Initialize-RoleQuery

 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 @{Stage=$Stage;DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$false;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$true;DriverBinaryReused=$driverReused;DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;SourceMapSHA256=(Hash (Join-Path $work 'SourceBlobs.csv'));BuildRoot=$buildRoot;BuildLogSHA256=$buildLogHash;BuildBinLogSHA256=$buildBinLogHash;Signer=$thumb;SignerNotAfter=$cert.NotAfter;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;OriginalArtifactProvenance=$provenance;ImplementationAuthority=$authority;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);SyntheticTrace=$true}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8

 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 if($beforeEndpoint.EndpointId -ine $inspection.EndpointId){throw 'Original endpoint changed'}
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
 $execution=[ordered]@{ImplementationAuthority=$authority;DesignApproval=$designApproval;BeforeFunctionalSettingsSHA256=$beforeSettingsHash;Stage=2;Stage1Disposition='SKIPPED_BY_DESIGNER';Stage3Authorized=$false;Candidate=$sourceSha;RunnerSHA256=(Hash $PSCommandPath);OriginalInspectionSHA256=$inspectionHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;StagingEvidenceSHA256=(Hash (Join-Path $work 'RollbackStagingEvidence.json'));RollbackPublishedInf=$stagedInf;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;Signer=$thumb;CandidateSys=$newSys;CandidateInf=$newInfHash;CandidateCat=$newCatHash;TesterSHA256=$testerHash;BeforeSys=$beforeSys;BeforeInf=$beforeInf;SelfChecked=$true;IndependentVerificationPending=$true}
 $execution|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Stage2ExecutionIdentity.json') -Encoding UTF8
 $executionRecordHash=Hash (Join-Path $work 'Stage2ExecutionIdentity.json')
 $rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Stage=$Stage;FramePlan=$framePlan;Mode='exclusive/event';SecondsPerStage=$durationPlan;SupplementMaxSeconds=180;PlannedNormal=45;PlannedSignalSeconds=843;MinimumDeclaredHns=10000;PayloadCapBytes=307200;RetainedOutputCapBytes=2458368;ReceiverCredits=7;ReceiverMMCSS='Pro Audio';ReceiverPriority='NORMAL';LoadThreads=0;SyntheticDiagnostic=$true;Load=$loadDescription;FieldApproval=$true;FieldScope='STABILITY_U01_R2_LONG_EVIDENCE_ONLY';RefinementDirective=$refinementDirective;ImplementationAuthority=$authority;IndependentVerificationPending=$true;OriginalArtifactProvenance=$provenance}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 # Identical collection in each stage; separate approved scope checked above.
 $phase='UPDATE'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before update; no update'}
 foreach($pkg in @($package,$rollbackCopy)){
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ("AudioCodec."+$ext))
   if(-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ine $thumb -or
      (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Package $ext signer identity/validity mismatch before update"}
  }
 }
 if((Hash $exe) -cne $testerHash -or -not $userReused -or $compiled -or $signed -or -not $driverReused){throw 'Candidate binary identity lost before update'}
 if((Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Reused driver package changed before update'}
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'PreUpdateFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required before long collection'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing signer/trust gate failed immediately before update'}
 AssertIdentity $beforeSys $beforeInf 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;BeforeSys=$beforeSys;BeforeInf=$beforeInf;OriginalSys=$priorSys;OriginalInf=$oldInfHash;OriginalCat=$oldCatHash;RestoreSys=$restoreSys;RestoreInf=$restoreInf;RestoreCat=$restoreCat;RollbackPublishedInf=$stagedInf;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 if((Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -cne $beforeSettingsHash -or (Hash $recoveryExe) -cne $recoveryTesterHash){throw 'Functional baseline or recovery tester changed'}
 Consume-Stage
 if(-not (Test-Path -LiteralPath (Join-Path $work 'SingleExecutionAuthority.json'))){throw 'Stage marker missing'}
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $restoreCat){throw 'Recovery package changed before update'}
 AssertStagedRollback
 if((Hash (Join-Path $work 'Stage2ExecutionIdentity.json')) -ine $executionRecordHash -or
    (Hash (Join-Path $work 'RollbackEquivalenceEvidence.json')) -ine $recoveryEvidenceHash -or
    (Hash (Join-Path $work 'RollbackStagingEvidence.json')) -ine $execution.StagingEvidenceSHA256){throw 'Pinned execution evidence changed'}
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Pre-update binding changed'}
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $diagnosticEndpoint=Probe 'DiagnosticEndpoint'
 Save-UsageContext 'CandidateExternalLoad'
 # Existing HQ04 trial body, format and gate connections only.
 function Invoke-NormalTrial([string]$label,[int]$rate,[int]$bits,[int]$valid,[int]$encoding,[int]$seconds,[int]$frames){
   $priority='NORMAL';$loadThreads=0;$i=1
   $script:phase=$label;++$script:attempted
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result='STARTED_HOLD';Reason='Completion evidence not yet recorded';CleanupConfirmed=$false;PreArmReject=$false}
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $label
   Write-Host "FRAMES=$frames TRIAL=$i/$($durationPlan.Count) PRIORITY=$priority LOAD_THREADS=$loadThreads SECONDS=$seconds STAGE=$Stage EXTERNAL_LOAD_EVIDENCE=$loadState"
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
    $contextOk=($ctx -ccontains "sample_rate=$rate" -and $ctx -ccontains "container_bits=$bits" -and $ctx -ccontains "valid_bits=$valid" -and $ctx -ccontains "encoding=$encoding" -and $ctx -ccontains 'channels=2' -and $ctx -ccontains 'max_payload=307200' -and $ctx -ccontains 'max_requests=8' -and $ctx -ccontains 'max_retained_output_bytes=2458368')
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
    $pass=($integrity -and $continuity -and $rc -eq 0)
    $caseResult=if($preArmReject){'FAIL_NEGOTIATION'}elseif(-not $pass){'FAIL_OR_HOLD_INTEGRITY_CONTINUITY'}elseif($seconds -lt 60){'SHORT_SCREEN_OK_LONG_RUN_NOT_APPROVED'}elseif($perf -eq 'PROPOSAL_EXCEEDED'){'PERFORMANCE_PROPOSAL_EXCEEDED'}elseif($perf -eq 'PROPOSAL_WITHIN'){'PERFORMANCE_PROPOSAL_WITHIN_REVIEW_PENDING'}else{'HOLD_PERFORMANCE_EVIDENCE'}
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
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result=$caseResult;Reason=$perf;CleanupConfirmed=$clean;PreArmReject=$preArmReject}
   $trials.Add([pscustomobject]@{TestId=$label;StartUtc=$startUtc;EndUtc=$endUtc;SessionId=$sessionId;Rate=$rate;ContainerBits=$bits;ValidBits=$valid;Encoding=$encoding;SessionUnique=$sessionOk;ContextMatch=$contextOk;RawEvidence=$rawOk;PerformanceProposal=$perf;UltraR62Goal=$ultraGoal;UltraR62Exceeded=$ultraGoalExceeded;UltraR2Observation=$ultraR2;UltraR2Exceeded=$ultraR2Exceeded;RegressionProposal=$regression;RegressionDetails=$regressionDetails;CaseResult=$caseResult;IntegrityGate=$integrity;ContinuityGate=$continuity;TimingEvidence=$timingEvidence;CleanupConfirmed=$clean;PreArmReject=$preArmReject;PhasePPMs=$clock.phase_pp_ms;RateErrorPpm=$clock.rate_error_ppm;Intervals=$clock.intervals;T01P50=$d.T01.p50_ms;T01P99=$d.T01.p99_ms;T01Max=$d.T01.max_ms;T12P50=$d.T12.p50_ms;T12P99=$d.T12.p99_ms;T12Max=$d.T12.max_ms;T02P50=$d.T02.p50_ms;T02P99=$d.T02.p99_ms;T02Max=$d.T02.max_ms;DeclaredHns=10000;ReportedMinimumHns=$minHns;ReportedDefaultHns=$defaultHns;DevicePeriodValid=$periodValid;RequestedHns=$requestedHns;PeriodAdmissible=$periodOk;Frames=$frames;Trial=$i;ReceiverPriority=$priority;LoadThreads=$loadThreads;InternalWorkerResourceEvidence=$loadOk;ExternalLoadEvidence=$loadState;SecondsTarget=$seconds;NegotiatedFrames=$negotiated;TestExit=$rc;PcmGate=$pcmPass;ClockMeasured=$clockMeasured;MeasurementStatus=$clock.measurement_status;EffectiveHz=$clock.effective_rate_hz;DriftMs=$clock.drift_ms;SpanFrames=$clock.span_frames;ClockElapsedMs=$clock.elapsed_ms;ClockNominalMs=$clock.nominal_ms;JitterP50Ms=$clock.jitter_p50_ms;JitterP95Ms=$clock.jitter_p95_ms;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;GapsOver2T=$clock.gaps_over_2T;Branch11=$late;Branch13=$faults;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;LastSampledLeadMs=$leadLastMs;Branch58=$guardRows.Count;ConsumerSchedulingConfirmed=$schedulingOk;DiagnosticEventsPresent=$diagnosticSeen;SlotObservationsPresent=$slotSeen;NormalScreenPass=$pass;RawDirectory=$label;ResourcesEvidence=(Join-Path $label 'Resources.csv');DelayEvidence=(Join-Path $label 'DelayMetrics.csv');ClockEvidence=(Join-Path $label 'Clock.csv')})
   $trials|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'Trials.csv')
   # Identity checked at group boundaries.
   Write-Host "FRAMES=$frames TRIAL=$i PCM=$pcmPass CLOCK_MEASURED=$clockMeasured BRANCH53=$recoveries BRANCH54=$spacing BRANCH55=$($repayments.Count) REPAID_MS=$repayMs BRANCH56=$($rebaseRows.Count) ADDED56_MS=$rebaseMs BRANCH57=$($leadRows.Count) LEAD_MS=$leadLastMs BRANCH58=$($guardRows.Count) PASS=$pass"
    if(-not ($clean -or $preArmReject)){throw "Unsafe or unknown cleanup at $label; no next trial"}
    if(-not $pass){
     AssertIdentity $newSys $newInfHash ("AfterFailed_"+$label)
     $null=Probe ("AfterFailed_"+$label+"_Endpoint")
    }
    if($pass){++$script:completed;$script:passedSeconds+=$seconds}

 }
 AssertIdentity $newSys $newInfHash 'BeforeA'
 Save-UsageContext 'BeforeA'
 foreach($frames in $framePlan){Invoke-NormalTrial ('A_'+$frames) 48000 16 16 1 $durationPlan[0] $frames}
 AssertIdentity $newSys $newInfHash 'AfterA'
 Save-UsageContext 'AfterA'

 $suppClock=[Diagnostics.Stopwatch]::StartNew()
 function AssertSupplementBudget([int]$reserve){
  if($suppClock.Elapsed.TotalSeconds+$reserve -gt 180){throw 'HOLD: supplemental deadline; no new scenario; safe recovery'}
 }
 foreach($case in $matrix){
   AssertSupplementBudget ([int]$case.seconds)
   if($suppClock.Elapsed.TotalSeconds+$remainingSignal -gt 180){throw 'HOLD: remaining mandatory signal alone exceeds supplemental budget'}
  $sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL'
  try{
   Invoke-NormalTrial $case.test_id ([int]$case.rate_hz) ([int]$case.container_bits) ([int]$case.valid_bits) ([int]$case.encoding) ([int]$case.seconds) ([int]$case.target_frames)
   if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome=$caseResults[$case.test_id].Result
    $remainingSignal-=[int]$case.seconds
  }finally{$supplement.Add([pscustomobject]@{ID=$case.test_id;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome})}
 }
  # Same condition repeated using existing tester, new session and zero sequence checks.
  foreach($id in @('C01_RESTART_1','C01_RESTART_2')){
   AssertSupplementBudget 3
   if($suppClock.Elapsed.TotalSeconds+$remainingSignal -gt 180){throw 'HOLD: remaining mandatory signal exceeds supplemental budget'}
   $sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL'
   try{
    Invoke-NormalTrial $id 48000 16 16 1 3 72
    if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome=$caseResults[$id].Result;$remainingSignal-=3
   }finally{$supplement.Add([pscustomobject]@{ID=$id;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome})}
  }

 foreach($control in $controls){
  AssertSupplementBudget 1
  $phase=$control.ID;$sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL';$controlStartUtc=[DateTime]::UtcNow.ToString('o')
   $caseResults[$phase]=[pscustomobject]@{ID=$phase;Result='STARTED_HOLD';Reason='Completion evidence not yet recorded';CleanupConfirmed=$false;PreArmReject=$false}
  try{
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $phase
   $rc=Logged $exe @($dir,$control.Arg,$instance) (Join-Path $work ($phase+'_Console.log'))
   if($rc -ne 0 -or -not ((Get-Content -LiteralPath (Join-Path $dir $control.File)) -ccontains $control.Gate)){throw 'Control evidence missing or failed'}
   if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome='CONTROL_SCREEN_OK';++$controlCount
    $caseResults[$phase]=[pscustomobject]@{ID=$phase;Result=$outcome;Reason='Existing direct control gate; independent review pending';CleanupConfirmed=$true;PreArmReject=$false}
  }finally{$supplement.Add([pscustomobject]@{ID=$phase;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome});[pscustomobject]@{ID=$phase;StartUtc=$controlStartUtc;EndUtc=[DateTime]::UtcNow.ToString('o')}|Export-Csv -Append -NoTypeInformation -LiteralPath (Join-Path $work 'ControlIntervals.csv')}
 }
 AssertIdentity $newSys $newInfHash 'AfterSupplement'
 Save-UsageContext 'AfterSupplement'
 $suppClock.Stop()
 if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: supplemental deadline exceeded including final evidence checks'}
 if($attempted -ne 45 -or $controlCount -ne 3){throw 'HOLD: approved collection incomplete'}
 $phase='COLLECTION_COMPLETE_STAGE_HOLD'
 $stopReason='OUTSIDE_APPROVED_COLLECTION: actual EOS/in-flight race/power/release/prior defect closure and historical raw review remain HOLD'
 $collectionState='COLLECTED_REVIEW_PENDING'
 $code=0 # Collection finished, not STEP PASS, not adoption.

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
    Write-Host 'Recovery PCM check finished. You may resume YouTube.'
    $afterSettings=Read-Settings 'RestoredFunctionalSettings' $restoredEndpoint
    if((Hash (Join-Path $work 'BeforeFunctionalSettings.json')) -cne $beforeSettingsHash){throw 'Functional baseline changed'}
    Assert-FunctionalSettings $beforeSettings $afterSettings
    AssertIdentity $restoreSys $restoreInf 'AfterFunctionalPCM'
    AssertStagedRollback
    $finalEndpoint=Probe 'AfterFunctionalPCMEndpoint'
    if($finalEndpoint.EndpointId -ine $restoredEndpoint.EndpointId){throw 'Endpoint changed during recovery PCM verification'}
    $finalRoles=Read-Roles $finalEndpoint.EndpointId
    for($i=0;$i -lt 3;$i++){if($finalRoles.Normalized[$i] -ine $beforeSettings.DefaultRoles.Normalized[$i]){throw 'Default role changed during recovery PCM check'}}
    @{DesignApproval=$designApproval;HistoricalEndpoint=$report.PriorEvidence.OriginalEndpoint;Before=$beforeEndpoint.EndpointId;Candidate=$(if($diagnosticEndpoint){$diagnosticEndpoint.EndpointId}else{$null});Restored=$restoredEndpoint.EndpointId;Final=$finalEndpoint.EndpointId;OriginalHistoricalRecoveryProven=$false;BeforeSettingsSHA256=$beforeSettingsHash;AfterSettingsSHA256=(Hash (Join-Path $work 'RestoredFunctionalSettings.json'));RecoveryTesterSHA256=$recoveryTesterHash;PCMExactAndClean=$true;DefaultRolesMatch=$true;AppRouteIndependentlyVerified=$false;ExclusivePriorityVerified=$false;ExclusiveOperationVerified=$true;IndependentVerificationPending=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'FunctionalRecoveryEvidence.json') -Encoding UTF8
    $recovery=$recoveryExpected
  }catch{
   if($recovery -ne 'DRIVER_FILE_RESTORED_ENDPOINT_HOLD'){$recovery='HOLD'}
   $code=2;$collectionState='RECOVERY_HOLD'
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
  @{Stage=$Stage;Phase=$phase;StageState=$stageState;CollectionState=$collectionState;ImplementationAuthority=$authority;DesignApproval=$designApproval;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);LoadState=$loadState;ExitCode=$code;ArchiveState=$archiveState;PlannedNormal=45;LongSeconds=180;SupplementMaxSeconds=180;PlannedSignalSeconds=843;AttemptedNormal=$attempted;PassedNormal=$completed;PassedSignalSeconds=$passedSeconds;ControlsPassed=$controlCount;SupplementSeconds=$(if($suppClock){$suppClock.Elapsed.TotalSeconds}else{0});DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$built;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$userReused;DriverBinaryReused=$driverReused;BinaryReused=($userReused -and $driverReused);DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;UnsignedSysSHA256=$unsignedSys;OriginalArtifactProvenance=$provenance;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;FieldApproval=$true;FieldScope='STABILITY_U01_R2_LONG_EVIDENCE_ONLY';RefinementDirective=$refinementDirective;Stage1Disposition='SKIPPED_BY_DESIGNER';Stage2Authorized=$true;Stage3Authorized=$false;Stage2And3Authorized=$false;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;RollbackPublishedInf=$stagedInf;ExecutionRecordSHA256=$executionRecordHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;Signer=$thumb}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
 }catch{
  $code=2;$stageState='HOLD';$collectionState='ARCHIVE_HOLD';$archiveError=$_.Exception.Message
  # Raw record must agree with final exit, and manifest must cover revised status.
  # A partial/failed archive must never be advertised as valid.
  $archiveError|Set-Content -LiteralPath (Join-Path $work 'ArchiveFailure.txt') -Encoding UTF8
  Write-FinalEvidence 'ZIP_FAILED_RAW_ONLY'
  Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $archiveError"
 }
 Write-Host "STEP07_INTEGRATED_EXIT=$code STAGE=$Stage NORMAL=$completed/45 CONTROLS=$controlCount STATE=$stageState COLLECTION=$collectionState RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code

