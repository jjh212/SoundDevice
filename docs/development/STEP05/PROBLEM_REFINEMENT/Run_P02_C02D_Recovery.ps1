# P02-C02D recovery-only recheck. No build, sign, install, device restart or settings write.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256)
$ErrorActionPreference='Stop'
if((Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'Runner hash mismatch'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$prior=Join-Path $root 'STEP07_P02_C02D_20261213-002537_a1c843f8'
$authority='4c90eb6fb4c6871650cf898291e58990d4d77f85'
$hardware='ROOT\AudioCodec'
$instance='ROOT\MEDIA\0002'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$testerHash='43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1'
$recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
$beforeHash='7C338E4C4EBCC6E17C4A26A9ABF6BE640E34A023FA8AF561CFE33CB1ECFDD117'
$exe=Join-Path $prior 'PcmPSeriesTest.exe'
$recoveryExe=Join-Path $prior 'RecoveryStep04Test.exe'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_P02_C02D_Recovery_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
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

function Probe([string]$label){
 $dir=Join-Path $work $label
 Checked $exe @($dir,'--identify-only',$instance) (Join-Path $work ($label+'.log'))
 $ep=GetMatchedEndpoint $dir
 if($ep.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Live endpoint name mismatch'}
 $ep|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $ep
}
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
 $o=[pscustomobject]@{Label=$label;UTC=[DateTime]::UtcNow.ToString('o');EndpointId=$endpoint.EndpointId;DefaultRoles=$roles;DeviceFormatBase64=$format;ExternalLoad='No external load specified; actual routing not independently measured';AppRouteEvidence='NOT_INDEPENDENTLY_MEASURED';ExclusiveAllowEvidence='Actual exclusive stream negotiation/PCM result';ExclusivePriorityEvidence='NOT_MEASURED'}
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


$code=2;$state='RECOVERY_HOLD';$phase='PREFLIGHT';$lock=$null;$pcm=$false;$settings=$false;$err=$null;$zipHash=$null;$splitState='NOT_AVAILABLE';$archiveOk=$false
try{
 $lock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_P02_C02D_Recovery.ps1')
 $tokens=$null;$errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$errors)
 if(@($errors).Count){throw 'Runner parser error'}
 $map=@{
  'BeforeFunctionalSettings.json'=$beforeHash
  'FinalPreparedRollback_Identity.json'='835FB132F022B5CAC66C5671D558EB503A4EE02B30A3A57EC64154968DC551E8'
  'RollbackStagingEvidence.json'='35D10B2DC94D959697C49A8AFC41A5577E1E04934C94DDCEF49018436111127E'
  'RunStatus.json'='486D29DDD67CB503A5DE24FD88AAFA095BD67591130F0A09A02990B84939AB48'
 }
 foreach($n in $map.Keys){
  $p=Join-Path $prior $n
  if((Hash $p) -cne $map[$n]){throw "Prior evidence mismatch: $n"}
  Copy-Item -LiteralPath $p -Destination (Join-Path $work ('Original_'+$n))
 }
 if((Hash $exe) -cne $testerHash -or (Hash $recoveryExe) -cne $recoveryTesterHash){throw 'Frozen tester hash mismatch'}
 $before=Get-Content -LiteralPath (Join-Path $prior 'BeforeFunctionalSettings.json') -Raw|ConvertFrom-Json
 $staging=Get-Content -LiteralPath (Join-Path $prior 'RollbackStagingEvidence.json') -Raw|ConvertFrom-Json
 if($staging.PublishedInf -cne 'oem104.inf' -or $staging.Sys -cne $restoreSys -or $staging.Inf -cne $restoreInf -or $staging.Cat -cne $restoreCat){throw 'Rollback staging identity mismatch'}
 function Assert-RecoveryBinding([string]$label){
  AssertIdentity $restoreSys $restoreInf $label
  if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $staging.PublishedInf){throw 'Published INF changed'}
  foreach($n in @('sys','inf','cat')){
   $expect=switch($n){'sys'{$restoreSys};'inf'{$restoreInf};'cat'{$restoreCat}}
   if((Hash (Join-Path $staging.StoreDirectory ("AudioCodec."+$n))) -cne $expect){throw "DriverStore mismatch: $n"}
  }
 }
 Assert-RecoveryBinding 'BeforeRecoveryRecheck'
 Initialize-RoleQuery
 $endpoint=Probe 'BeforeRecoveryEndpoint'
 $current=Read-Settings 'BeforeRecoverySettings' $endpoint
 Assert-FunctionalSettings $before $current
 $phase='RECOVERY_PCM'
 Confirm-RecoveryPCM
 $pcm=$true
 $phase='FUNCTIONAL_SETTINGS'
 Assert-RecoveryBinding 'AfterFunctionalPCM'
 $final=Probe 'AfterFunctionalPCMEndpoint'
 if($final.EndpointId -ine $endpoint.EndpointId){throw 'Endpoint changed during recovery recheck'}
 $after=Read-Settings 'RestoredFunctionalSettings' $final
 Assert-FunctionalSettings $before $after
 $settings=$true
 @{DesignApproval='d321c47b0b81643f7a15942d1646e2a005b77305';ImplementationAuthority=$authority;Before=$before.EndpointId;Restored=$endpoint.EndpointId;Final=$final.EndpointId;BeforeSettingsSHA256=$beforeHash;AfterSettingsSHA256=(Hash (Join-Path $work 'RestoredFunctionalSettings.json'));RecoveryTesterSHA256=$recoveryTesterHash;PCMExactAndClean=$true;DefaultRolesMatch=$true;DeviceFormatMatch=$true;AppRouteIndependentlyVerified=$false;ExclusivePriorityVerified=$false;ExclusiveOperationVerified=$true;IndependentVerificationPending=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'FunctionalRecoveryEvidence.json') -Encoding UTF8
 $state='FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'
 $code=0
}catch{
 $err=$_.Exception.Message
 $err|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $err"
}finally{
 try{
  @{Authority=$authority;OriginalRun='STEP07_P02_C02D_20261213-002537_a1c843f8';RunnerSHA256=(Hash $PSCommandPath);RecoveryTesterSHA256=$recoveryTesterHash;EndpointTesterSHA256=$testerHash;OriginalBeforeSettingsSHA256=$beforeHash;Recovery=$state;Phase=$phase;ExitCode=$code;PCMExactAndClean=$pcm;FunctionalSettingsMatch=$settings;BuildPerformed=$false;SigningPerformed=$false;UpdateAttempted=$false;IndependentVerificationPending=$true;Error=$err}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
  $manifest=Join-Path $work 'FileHashes.csv'
  Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
   [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
  }|Export-Csv -NoTypeInformation -LiteralPath $manifest
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip=$work+'.zip'
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  $zipHash=Hash $zip;$archiveOk=$true
  Write-Host "SEND=$zip"
  Write-Host "SHA256=$zipHash"
 }catch{Write-Warning "ARCHIVE_HOLD: $($_.Exception.Message)"}
 if($archiveOk){
  try{
   if((Get-Item -LiteralPath $zip).Length -le 400MB){$splitState='SKIPPED_SMALL_ARCHIVE'}
   else{
    $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
    if(-not(Test-Path -LiteralPath $seven -PathType Leaf)){throw '7-Zip missing'}
    $prefix=$zip+'.7z'
    if((Test-Path -LiteralPath $prefix) -or @(Get-ChildItem -LiteralPath $root -File -Filter ((Split-Path -Leaf $prefix)+'.*')).Count){throw 'Existing split output; no overwrite'}
    & $seven a -t7z -mx=0 -v400m $prefix $zip
    if($LASTEXITCODE -ne 0){throw "7-Zip exit $LASTEXITCODE"}
    $parts=@(Get-ChildItem -LiteralPath $root -File -Filter ((Split-Path -Leaf $prefix)+'.*')|Sort-Object Name)
    if($parts.Count -lt 2){throw 'Expected split volumes not found'}
    for($j=0;$j -lt $parts.Count;$j++){
     if($parts[$j].Name -cne ((Split-Path -Leaf $prefix)+('.{0:D3}' -f ($j+1))) -or $parts[$j].Length -le 0 -or ($j -lt $parts.Count-1 -and $parts[$j].Length -ne 400MB)){throw 'Split volume sequence or length mismatch'}
    }
    $splitState='COMPLETE'
    $parts|ForEach-Object{Write-Host "SEND_SPLIT=$($_.FullName) BYTES=$($_.Length)"}
   }
  }catch{$splitState='TRANSFER_HOLD';Write-Warning "SPLIT_FAILED_RAW_RETAINED=$zip : $($_.Exception.Message)"}
 }
 Write-Host "SPLIT_STATE=$splitState"
 Write-Host "RECOVERY_RECHECK_EXIT=$code STATE=$state PCM=$pcm SETTINGS=$settings ARCHIVE=$archiveOk"
 Write-Host "RESULT_FOLDER=$work"
 if($lock){$lock.Dispose()}
}
exit $code
