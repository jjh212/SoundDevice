# STEP 08 A06 field staging, one condition per invocation.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)]
 [ValidateSet('Preflight','A06-03','A06-03-CaptureDll','A06-04','A06-05','A06-06-ASIO-first','A06-06-WASAPI-first','Shared-App','Shared-Windows','Adaptive-Exclusive','Adaptive-D0-Diagnostic','Recover','RecoveryAudit')]
 [string]$Case,
 [string]$OutputRoot='D:\SoundDeviceLab\STEP08_A06_Field',
 [string]$RecoveryReceipt,
 [switch]$OrdinaryShared,
 [string]$AdaptiveStage4Tree,
 [string]$OrdinaryA0603Tree,
 [switch]$A0603PlaybackInstall,
 [switch]$AdaptiveFixedControl,
 [switch]$AdaptiveCheckOnly,
 [switch]$OrdinaryA0603RecoveryPeriod,
 [string]$AdaptiveReceiptPointer,
 [string]$AdaptiveFixture,
 [string]$A0603AutoControl,
 [string]$A0603CaptureSupportTree,
 [switch]$A0603Preferred32
)
$ErrorActionPreference='Stop'
$preferred32Helper=Join-Path $PSScriptRoot 'A0603Preferred32.ps1'
if($A0603Preferred32 -or ($Case -ceq 'Recover' -and (Test-Path -LiteralPath $preferred32Helper))){
 . $preferred32Helper
}
Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class SdD3Query {
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern SafeFileHandle CreateFile(string n,uint access,uint share,IntPtr sa,uint disposition,uint flags,IntPtr tpl);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool DeviceIoControl(SafeFileHandle h,uint code,IntPtr input,uint inBytes,[Out] byte[] output,uint outBytes,out uint returned,IntPtr overlapped);
 public sealed class State { public ulong Active,Generation,Qpc; public uint Running,Online,Devices,Revoked; }
 static Exception AtOperation(Exception error,string operation) { error.Data["D3Operation"]=operation; return error; }
 public static State Read(){using(var h=CreateFile(@"\\.\DSDPCM-SoundDevice-D3-v1",0x80000000,3,IntPtr.Zero,3,128,IntPtr.Zero)){
  if(h.IsInvalid)throw AtOperation(new Win32Exception(Marshal.GetLastWin32Error()),"OPEN_CONTROL");byte[] b=new byte[48];uint n;
  if(!DeviceIoControl(h,0x80016004,IntPtr.Zero,0,b,48,out n,IntPtr.Zero))throw AtOperation(new Win32Exception(Marshal.GetLastWin32Error()),"DEVICE_IO_CONTROL");
  if(n!=48||BitConverter.ToUInt32(b,0)!=1||BitConverter.ToUInt32(b,4)!=48)throw AtOperation(new InvalidOperationException("D3 snapshot layout"),"RESPONSE_LAYOUT");
  return new State{Active=BitConverter.ToUInt64(b,8),Generation=BitConverter.ToUInt64(b,16),Qpc=BitConverter.ToUInt64(b,24),Running=BitConverter.ToUInt32(b,32),Online=BitConverter.ToUInt32(b,36),Devices=BitConverter.ToUInt32(b,40),Revoked=BitConverter.ToUInt32(b,44)};
 }}
}
'@
function Qpc { [Diagnostics.Stopwatch]::GetTimestamp() }
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Check-Hash([string]$p,[string]$expected){if((Hash $p) -ine $expected){throw "SHA256 mismatch: $p"}}
function KV([string]$path){$m=@{};if(Test-Path -LiteralPath $path){try{foreach($l in Get-Content -LiteralPath $path -ErrorAction Stop){if($l -match '^([^=]+)=(.*)$'){$m[$Matches[1]]=$Matches[2]}}}catch{}};return $m}
function Atomic([string]$path,[string]$value){$tmp=$path+'.'+[guid]::NewGuid().ToString('N')+'.tmp';[IO.File]::WriteAllText($tmp,$value,[Text.UTF8Encoding]::new($false));if(Test-Path -LiteralPath $path){$bak=$path+'.'+[guid]::NewGuid().ToString('N')+'.bak';[IO.File]::Replace($tmp,$path,$bak);Remove-Item -LiteralPath $bak -Force}else{[IO.File]::Move($tmp,$path)}}
function Owner-Present{try{$h=[Threading.EventWaitHandle]::OpenExisting('Local\DSDPCM-ASIO-A02-81482BB3');$h.Dispose();return $true}catch [Threading.WaitHandleCannotBeOpenedException]{return $false}}
function Check-Key {try{if([Console]::KeyAvailable){$k=[Console]::ReadKey($true).Key;if($k -eq [ConsoleKey]::X){return 'X'};if($k -eq [ConsoleKey]::Q){return 'Q'}}}catch{};return ''}
function Quote([string]$x){if($x.Contains('"') -or $x.EndsWith('\')){throw 'Unsupported command argument'};return '"'+$x+'"'}
function Run([string]$exe,[string[]]$argsList,[string]$log,[switch]$AllowFailure){
 $old=$ErrorActionPreference;try{$ErrorActionPreference='Continue';& $exe @argsList 2>&1|Tee-Object -FilePath $log|Out-Host;$rc=$LASTEXITCODE}finally{$ErrorActionPreference=$old}
 if(-not $AllowFailure -and $rc -ne 0){throw "Command failed $rc : $exe; $log"};return [int]$rc
}
function Launch([string]$exe,[string]$argsLine,[string]$dir,[string]$tag){
 New-Item -ItemType Directory -Path $dir -Force|Out-Null
 $p=Start-Process -FilePath $exe -ArgumentList $argsLine -WorkingDirectory $dir -NoNewWindow -PassThru -RedirectStandardOutput (Join-Path $dir "$tag.stdout.txt") -RedirectStandardError (Join-Path $dir "$tag.stderr.txt");$null=$p.Handle;return $p
}
function Adapter{
 $d=@(Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction Stop|Where-Object{@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data) -icontains $hw})
 if($d.Count -ne 1){throw "Unique existing AudioCodec required: $($d.Count)"};return $d[0].InstanceId
}
function Binding([string]$id){
 if((Adapter) -ine $id){throw 'Adapter instance changed'}
 $d=Get-PnpDevice -PresentOnly -InstanceId $id
 $p=[string](Get-PnpDeviceProperty -InstanceId $id -KeyName DEVPKEY_Device_DriverInfPath).Data
 $service=[string](Get-PnpDeviceProperty -InstanceId $id -KeyName DEVPKEY_Device_Service).Data
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 if($d.Status -ne 'OK' -or $service -ine 'AudioCodec' -or $p -notmatch '^oem\d+\.inf$' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running'){throw 'Existing adapter/service not ready'}
 $path=([string]$svc[0].PathName).Trim('"');if($path.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$path=Join-Path $env:windir $path.Substring(12)}elseif($path.StartsWith('\??\')){$path=$path.Substring(4)}elseif($path.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$path=Join-Path $env:windir $path}
 $store=@(Get-WindowsDriver -Online -All|Where-Object {$_.Driver -ieq $p});if($store.Count -ne 1 -or -not $store[0].OriginalFileName){throw 'DriverStore binding unresolved'}
 $dir=Split-Path -Parent $store[0].OriginalFileName;$sys=Hash $path;$inf=Hash (Join-Path "$env:windir\INF" $p);$cat=Hash (Join-Path $dir 'AudioCodec.cat')
 if((Hash (Join-Path $dir 'AudioCodec.sys')) -ine $sys -or (Hash (Join-Path $dir 'AudioCodec.inf')) -ine $inf){throw 'DriverStore and installed file differ'}
 return [pscustomobject]@{Instance=$id;PublishedInf=$p;Store=$dir;SYS=$sys;INF=$inf;CAT=$cat;ServicePath=$path;Evidence='installed file identity, not loaded-memory attestation'}
}
function Same-Binding($a,$b){return $a.Instance -ieq $b.Instance -and $a.SYS -ieq $b.SYS -and $a.INF -ieq $b.INF -and $a.CAT -ieq $b.CAT}
function Assert-CandidateInstallReady([string]$Label,$Original,$Before,$Endpoint,[string]$Instance) {
 $ready=Read-Settings $Label $Endpoint
 if(-not(Same-Binding $Original (Binding $Instance)) -or $ready.ActiveTarget.Count -or
    $ready.Format -cne $Before.Format -or (Owner-Present) -or
    (Test-Path -LiteralPath $cls) -or (Test-Path -LiteralPath $asio)){
  throw 'Host changed after preflight; candidate was not installed'
 }
 foreach($role in $Before.Defaults){
  if(@($ready.Defaults|Where-Object {$_.Role -eq $role.Role -and $_.Id -ieq $role.Id}).Count -ne 1){
   throw 'Default route changed after preflight; candidate was not installed'
  }
 }
}
function Wait-Binding($want,[string]$label,[switch]$ObserveD0){$last='';for($i=0;$i -lt 20;$i++){if($ObserveD0){Assert-D0Budget};try{$got=Binding $want.Instance;if(Same-Binding $got $want){$got|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $ev "$label.json") -Encoding UTF8;return $got}}catch{$last=$_.Exception.Message};Start-Sleep -Seconds 1};throw "Binding not confirmed: $label $last"}
function Verify-Package([string]$dir,$want,[string]$label){foreach($k in @('SYS','INF','CAT')){Check-Hash (Join-Path $dir ('AudioCodec.'+$k.ToLowerInvariant())) $want.$k};foreach($ext in @('sys','cat')){$p=Join-Path $dir ('AudioCodec.'+$ext);$s=Get-AuthenticodeSignature -LiteralPath $p;if($s.Status -ne 'Valid' -or $s.SignerCertificate.Thumbprint -ine $signer){throw "Signer mismatch: $label $ext"};$null=Run $signtool @('verify','/pa','/v',$p) (Join-Path $ev "$label-$ext.verify.log")};foreach($ext in @('sys','inf')){$null=Run $signtool @('verify','/pa','/v','/c',(Join-Path $dir 'AudioCodec.cat'),(Join-Path $dir ('AudioCodec.'+$ext))) (Join-Path $ev "$label-$ext.catalog.log")}}
function Read-D3Snapshot { [SdD3Query]::Read() }
function Query-D3([string]$EvidencePath,[string]$Stage='POST_INSTALL_PRE_ACTIVATION',[Alias('OrdinaryAppWait')][switch]$AllowOfflineSnapshot) {
 if($EvidencePath){
  $observation=[ordered]@{Stage=$Stage;StartedUtc=[DateTime]::UtcNow.ToString('o');
   StartQpc=(Qpc);QpcFrequency=[Diagnostics.Stopwatch]::Frequency}
 }
 try{$s=Read-D3Snapshot}catch{
  if($EvidencePath){
   $caught=$_.Exception
   while($caught.InnerException -and -not $caught.Data.Contains('D3Operation')){$caught=$caught.InnerException}
   $observation['EndQpc']=Qpc
   $observation['CompletedUtc']=[DateTime]::UtcNow.ToString('o')
   $observation['ReadStatus']='CALL_ERROR'
   $observation['Error']=[ordered]@{Operation=$caught.Data['D3Operation'];Type=$caught.GetType().FullName;
    NativeCode=if($caught -is [ComponentModel.Win32Exception]){$caught.NativeErrorCode}else{$null};Message=$caught.Message}
   Atomic $EvidencePath ($observation|ConvertTo-Json -Depth 4)
  }
  throw
 }
 if($EvidencePath){
  $observation['EndQpc']=Qpc
  $observation['CompletedUtc']=[DateTime]::UtcNow.ToString('o')
  $observation['ReadStatus']='SNAPSHOT'
  $observation['Snapshot']=[ordered]@{DriverQpc=$s.Qpc;Devices=$s.Devices;Online=$s.Online;Running=$s.Running;
   Active=$s.Active;LastGeneration=$s.Generation;Revoked=$s.Revoked}
  Atomic $EvidencePath ($observation|ConvertTo-Json -Depth 4)
 }
 if($s.Devices -ne 1 -or ($s.Online -ne 1 -and (-not $AllowOfflineSnapshot -or $s.Online -ne 0))){
  throw 'D3 sole online device unavailable'
 }
 return $s
}
function Read-A0603DevicePeriod([string]$EndpointId) {
 [SdpcmDefaultRoles]::ReadPeriod($EndpointId)
}
function Save-A0603EndpointPeriod([string]$EndpointId,[string]$EvidencePath,[string]$Stage='POST_INSTALL_BEFORE_D3') {
 $observation=[ordered]@{Stage=$Stage;EndpointId=$EndpointId;
  StartedUtc=[DateTime]::UtcNow.ToString('o');StartQpc=(Qpc);QpcFrequency=[Diagnostics.Stopwatch]::Frequency}
 try{
  $period=Read-A0603DevicePeriod $EndpointId
  $observation['Status']='READ'
  $observation['DefaultHns']=$period[0]
  $observation['MinimumHns']=$period[1]
 }catch{
  $caught=$_.Exception.GetBaseException()
  $observation['Status']='CALL_ERROR'
  $observation['Error']=[ordered]@{Type=$caught.GetType().FullName;HResult=$caught.HResult;Message=$caught.Message}
 }
 $observation['EndQpc']=Qpc
 $observation['CompletedUtc']=[DateTime]::UtcNow.ToString('o')
 Atomic $EvidencePath ($observation|ConvertTo-Json -Depth 4)
 return ($observation.Status -ceq 'READ')
}
function Get-A0603DllHash {
 if($A0603PlaybackInstall -or ($script:j -and $script:j.A0603Recovery.PlaybackOnly)){
  if($Case -ceq 'Recover' -and $script:j.Run -ieq (Join-Path $fixedCaptureRoot "Runs\$fixedCaptureRunId") -and
     (Hash $journal) -ceq $fixedCaptureJournalHash -and $dll -ieq (Join-Path $script:j.Run 'SoundDeviceAsio.dll')){
   $registeredHash=Hash $dll
   if($registeredHash -ceq $fixedCaptureDllHash -or
      ($A0603Preferred32Input -and $registeredHash -ceq $A0603Preferred32Input.Dll)){return $registeredHash}
  }
  return $playbackOnlyDllHash
 }
 return '43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD'
}
function Assert-A0603CaptureUpgradeIdle($recovery,[string]$registration,[string]$support) {
 $players=@('foobar2000','ASIOhost64','ASIOhost32')
 $observers=@('AppObserver','PcmA06Natural30Test','D3Watch','PcmA06ExclusiveMatrixTest')
 if(Get-Process -Name ($players+$observers) -ErrorAction SilentlyContinue){
  throw 'Close the player and observers before the DLL update'
 }
 $r=Routes $support
 $endpoint=$recovery.CandidateEndpoint.Id
 if(-not $r.Valid -or @($r.Endpoints|Where-Object Id -IEQ $endpoint).Count -ne 1 -or
    @(Active-At $r '.*' $endpoint).Count -or -not(Same-Binding $recovery.A0603Recovery.Candidate (Binding $recovery.Original.Instance))){
  throw 'Candidate binding or endpoint idle state is unverified'
 }
 Check-Hash $journal $fixedCaptureJournalHash
 if((Owner-Present) -or (Get-ItemProperty -LiteralPath $asio).CLSID -ine $clsid -or
    (Get-Item -LiteralPath "$cls\InprocServer32").GetValue('') -ine $registration){
  throw 'ASIO registration or reservation changed'
 }
 $state=Query-D3 -EvidencePath (Join-Path $support 'UpgradeD3.json') -Stage 'CAPTURE_DLL_ONLY_BEFORE_REPLACE' -AllowOfflineSnapshot
 if($state.Active -or $state.Running -or $state.Revoked -or (Owner-Present) -or (Get-Process -Name $players -ErrorAction SilentlyContinue)){
  throw 'Ownership changed before the DLL update'
 }
}
function Install-A0603CaptureSupport([string]$entrySource) {
 Check-Hash $journal $fixedCaptureJournalHash
 $recovery=Get-Content -LiteralPath $journal -Raw|ConvertFrom-Json
 $registration=Join-Path $run 'SoundDeviceAsio.dll'
 if($recovery.Run -ine $run -or -not $recovery.A0603Recovery.PlaybackOnly -or -not $recovery.ActivationEnabled -or
    -not $recovery.madeAsio -or -not $recovery.madeCls -or $recovery.A0603Recovery.RegisteredDll -ine $registration){
  throw 'Capture DLL update does not match the approved playback installation'
 }
 $support=Join-Path $run 'CaptureSupport'
 $candidateHash=$fixedCaptureDllHash
 $priorHash=$playbackOnlyDllHash
 $backup=Join-Path $run 'SoundDeviceAsio.PlaybackOnly.dll'
 if($A0603Preferred32){
  $support=Join-Path $run 'Preferred32Support'
  $candidateHash=$A0603Preferred32Input.Dll
  $priorHash=$A0603Preferred32Input.BaselineDll
  Check-Hash $backup $playbackOnlyDllHash
  $backup=Join-Path $run 'SoundDeviceAsio.Capture128.dll'
 }
 $receiver=Join-Path $support 'A0603Capture.exe'
 $entry=Join-Path $support 'Invoke_STEP08_A0603LiveCapture.ps1'
 $receipt=Join-Path $support 'CaptureSupportReceipt.json'
 $paths=@($OutputRoot,$runs,$run,$journal,$registration,$support,$backup,$receiver,$entry,$receipt,(Join-Path $support 'UpgradeD3.json'))
 if($A0603Preferred32){
  $decoder=Join-Path $support 'Read_A0603StartupTrace.exe'
  $helper=Join-Path $support 'A0603Preferred32.ps1'
  $paths+=@($decoder,$helper)
 }
 foreach($path in $paths){
  if((Test-Path -LiteralPath $path) -and ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)){
   throw "Unexpected reparse point: $path"
  }
 }
 $previous=Hash $registration
 if($previous -ceq $candidateHash){Check-Hash $backup $priorHash}
 elseif($previous -cne $priorHash -or (Test-Path -LiteralPath $backup)){throw 'Unexpected current DLL or existing backup'}
 Assert-A0603CaptureUpgradeIdle $recovery $registration $support
 $null=New-Item -ItemType Directory -Path $support -Force
 $pending=Join-Path $run ("CaptureDll."+[guid]::NewGuid().ToString('N')+'.tmp')
 try{
  Copy-Item -LiteralPath (Join-Path $A0603CaptureSupportTree 'SoundDeviceAsio.dll') -Destination $pending
  Check-Hash $pending $candidateHash
  Copy-Item -LiteralPath (Join-Path $A0603CaptureSupportTree 'A0603Capture.exe') -Destination $receiver -Force
  Check-Hash $receiver $fixedCaptureExeHash
  Copy-Item -LiteralPath $entrySource -Destination $entry -Force
  Check-Hash $entry (Hash $entrySource)
  if($A0603Preferred32){
   Copy-Item -LiteralPath (Join-Path $A0603CaptureSupportTree 'Read_A0603StartupTrace.exe') -Destination $decoder -Force
   Check-Hash $decoder $A0603Preferred32Input.Decoder
   Copy-Item -LiteralPath $preferred32Helper -Destination $helper -Force
   Check-Hash $helper (Hash $preferred32Helper)
  }
  Assert-A0603CaptureUpgradeIdle $recovery $registration $support
  Check-Hash $registration $previous
  if($previous -ceq $priorHash){[IO.File]::Replace($pending,$registration,$backup)}
  Check-Hash $registration $candidateHash
  Check-Hash $backup $priorHash
  Check-Hash $journal $fixedCaptureJournalHash
  Atomic $receipt (([ordered]@{RunId=$fixedCaptureRunId;JournalSHA256=$fixedCaptureJournalHash;
    InstalledDllSHA256=$candidateHash;PreviousDllSHA256=$priorHash;CollectorSHA256=$fixedCaptureExeHash;
    LauncherSHA256=(Hash $entry);Utc=[DateTime]::UtcNow.ToString('o')})|ConvertTo-Json)
  Write-Host "CAPTURE_SUPPORT=READY RECEIPT=$receipt"
 }finally{if(Test-Path -LiteralPath $pending){Remove-Item -LiteralPath $pending -Force}}
}
function Assert-A0603RecoveryIdle($endpoint,[switch]$NewRun) {
 $processes=@('AppObserver','PcmA06Natural30Test','D3Watch','PcmA06ExclusiveMatrixTest')
 if(-not $NewRun){$processes+='foobar2000'}
 if(Get-Process -Name $processes -ErrorAction SilentlyContinue){
  throw 'Recovery hold: close foobar2000 and previous observers normally'
 }
 $registered=(Test-Path -LiteralPath $asio) -or (Test-Path -LiteralPath $cls)
 if((Owner-Present) -or (($registered -or -not $NewRun) -and
    (-not $script:madeAsio -or -not $script:madeCls -or
     -not(Test-Path -LiteralPath $asio) -or -not(Test-Path -LiteralPath "$cls\InprocServer32")))){
  throw 'Recovery hold: ASIO reservation or registration is unverified'
 }
 if($registered -and ((Get-ItemProperty -LiteralPath $asio).CLSID -ine $clsid -or
    (Get-Item -LiteralPath "$cls\InprocServer32").GetValue('') -ine $dll -or
    (Hash $dll) -cne (Get-A0603DllHash))){
  throw 'Recovery hold: original staged ASIO registration identity changed'
 }
 $periodRead=Save-A0603EndpointPeriod $endpoint.Id (Join-Path $ev 'RecoveryEndpointPeriod.json') 'RECOVERY_BEFORE_D3'
 $state=Query-D3 -EvidencePath (Join-Path $ev 'RecoveryD3.json') -Stage 'RECOVERY_BEFORE_DRIVER_UPDATE'
 if(-not $periodRead -or $state.Active -or $state.Running -or $state.Revoked -or (Owner-Present)){
  throw 'Recovery hold: endpoint period or D3 idle ownership unverified'
 }
}
function Probe([string]$label){
 $out=Join-Path $ev $label;$null=Run $wasObserver @($out,'--identify-only',$instance) (Join-Path $ev "$label.log")
 $rows=@(Get-Content -LiteralPath (Join-Path $out 'EndpointIdentity.txt') -Encoding UTF8|Where-Object{$a=$_ -split '\|',6;$a.Count -eq 6 -and $a[4] -ceq '1' -and $a[2] -ieq $instance -and $a[3] -ceq '0'})
 if($rows.Count -ne 1){throw 'Unique topology-matched endpoint not established'};$a=$rows[0] -split '\|',6;return [pscustomobject]@{Id=$a[0];Name=$a[5]}
}
function Routes([string]$folder){
 New-Item -ItemType Directory -Path $folder -Force|Out-Null
 $stamp=Qpc;$out=Join-Path $folder ("Routes_$stamp.txt");$err=Join-Path $folder ("Routes_$stamp.stderr.txt")
 $p=Start-Process -FilePath $asObserver -ArgumentList '--routes' -WorkingDirectory $run -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError $err;$null=$p.Handle
 if(-not $p.WaitForExit(10000)){if(-not $p.HasExited){$p.Kill();$null=$p.WaitForExit(5000)};throw 'Read-only route helper timeout'}
 if($p.ExitCode -ne 0){throw 'Read-only route query failed'}
 $defaults=@();$endpoints=@();$sessions=@();$endpoint='';$endpointName='';$routeValid=$true;$uncertain=@()
 foreach($l in Get-Content -LiteralPath $out -Encoding UTF8){$v=$l -split "`t";switch($v[0]){
  'default'{if($v.Count -ge 5 -and $v[2] -eq '0'){$defaults+= [pscustomobject]@{Role=[int]$v[1];Id=$v[3];Name=$v[4]}}else{$routeValid=$false}}
  'endpoint'{if($v.Count -ge 3){$endpoint=$v[1];$endpointName=$v[2];$endpoints+=[pscustomobject]@{Id=$endpoint;Name=$endpointName}}else{$routeValid=$false;$endpoint=''}}
  'session'{if($v.Count -eq 3 -and $endpoint){$pidValue=[int]$v[1];$proc=Get-Process -Id $pidValue -ErrorAction SilentlyContinue;$path='';$pn='';if($proc){$pn=$proc.ProcessName;try{$path=$proc.Path}catch{}};$sessions+=[pscustomobject]@{Qpc=$stamp;Endpoint=$endpoint;EndpointName=$endpointName;Pid=$pidValue;State=[int]$v[2];Name=$pn;Path=$path}}}
  'session_enum_unavailable'{$routeValid=$false;$uncertain+=@($endpoint)}
  'session_unavailable'{$routeValid=$false;$uncertain+=@($endpoint)}
 }}
 if($sessions.Count){$sessions|Export-Csv -LiteralPath (Join-Path $folder ("Sessions_$stamp.csv")) -NoTypeInformation -Encoding UTF8}
 return [pscustomobject]@{Qpc=$stamp;Defaults=$defaults;Endpoints=$endpoints;Sessions=$sessions;Valid=$routeValid;UncertainEndpoints=$uncertain}
}
function Active-At($r,[string]$pattern,[string]$endpointId){return @($r.Sessions|Where-Object {$_.State -eq 1 -and $_.Endpoint -ieq $endpointId -and $_.Name -match $pattern})}
function Fresh($kv,[long]$now){if(-not $kv.ContainsKey('last_pcm_qpc') -or -not $kv.ContainsKey('frequency') -or -not $kv.ContainsKey('frames')){return $false};$q=[long]$kv.last_pcm_qpc;return [long]$kv.frequency -eq $freq -and [long]$kv.frames -gt 0 -and $q -gt 0 -and $q -le $now -and ($now-$q) -le 2*$freq}
function Ask([string]$message){Write-Host $message -ForegroundColor Cyan;"$(Qpc) $message"|Add-Content -LiteralPath (Join-Path $ev 'OperatorGuidance.txt') -Encoding UTF8}
function Stage-Event([string]$stage,[string]$event,[string]$detail=''){[pscustomobject]@{qpc=(Qpc);stage=$stage;event=$event;detail=$detail}|Export-Csv -LiteralPath (Join-Path $ev 'StageEvents.csv') -Append -NoTypeInformation -Encoding UTF8;Write-Host "$stage : $event $detail"}
function Check-Abort([bool]$AllowSkip){$key=Check-Key;if($key -eq 'X'){throw [OperationCanceledException]::new('전체 시험 중단 요청')};if($key -eq 'Q' -and $AllowSkip){throw [InvalidOperationException]::new('STAGE_OPEN_OPERATOR_SKIP')}}
function Read-A0603ConsoleKey {
 if([Console]::KeyAvailable){return [Console]::ReadKey($true).Key}
}
function Assert-A0603InteractiveConsole {
 if([Console]::IsInputRedirected){throw 'Ordinary A06-03 requires an interactive console'}
}
function New-A0603AutoRequest([string]$step,[string]$guide) {
 $script:autoRequest=[ordered]@{
  RunId=(Split-Path -Leaf $run);Step=$step;Nonce=[guid]::NewGuid().ToString('N')
  Player=$ordinaryPlayer;PlayerSHA256=$ordinaryPlayerHash
  Wav=$AdaptiveFixture;WavSHA256=$ordinaryWavHash;Output='ASIO+DSD : DSDPCM (Sound-Device)'
  Pid=$script:autoPlayerId;Guide=$guide;IssuedUtc=[DateTime]::UtcNow.ToString('o')
 }
 $script:autoStepDeadline=(Qpc)+120*$freq
 $json=$script:autoRequest|ConvertTo-Json
 Atomic (Join-Path $ev "$step-AutoRequest.json") $json
 Atomic (Join-Path $A0603AutoControl 'Request.json') $json
 Stage-Event $step 'WAIT_AUTO_CONTROLLER'
}
function Read-A0603AutoConfirmation([string]$step) {
 $request=$script:autoRequest
 if(-not $request -or $request.Step -cne $step){throw 'Ordinary A06-03 controller stage mismatch'}
 if((Qpc) -ge $script:autoStepDeadline){throw "Ordinary A06-03 controller timed out at $step"}
 $responsePath=Join-Path $A0603AutoControl ($request.Nonce+'.json')
 if(-not(Test-Path -LiteralPath $responsePath -PathType Leaf)){return $false}
 $json=Get-Content -Raw -LiteralPath $responsePath
 Atomic (Join-Path $ev "$step-AutoResponse.json") $json
 $response=$json|ConvertFrom-Json
 if($response.RunId -cne $request.RunId -or $response.Step -cne $step -or $response.Nonce -cne $request.Nonce){
  throw 'Ordinary A06-03 controller response did not match the current request'
 }
 if($response.Status -ceq 'ABORT'){throw "Ordinary A06-03 controller canceled $step"}
 if($response.Status -cne 'CONFIRMED' -or $response.Pid -notmatch '^[1-9]\d*$' -or
    $response.Player -ine $ordinaryPlayer -or $response.Wav -ine $AdaptiveFixture -or
    ($step -ne 'CONTROLLER_READY' -and $response.Output -cne $request.Output) -or
    ($step -eq 'PLAYBACK_READY' -and $response.Playback -cne 'PLAYING_ONCE') -or
    ($step -ne 'PLAYBACK_READY' -and $response.Playback -cne 'STOPPED')){
  throw 'Ordinary A06-03 controller confirmation identity mismatch'
 }
 $processes=@(Get-Process -Name foobar2000 -ErrorAction SilentlyContinue)
 if($processes.Count -ne 1 -or $processes[0].Id -ne [int]$response.Pid -or
    $processes[0].Path -ine $ordinaryPlayer -or $processes[0].SessionId -ne [Diagnostics.Process]::GetCurrentProcess().SessionId -or
    ($script:autoPlayerId -and $processes[0].Id -ne $script:autoPlayerId)){
  throw 'Ordinary A06-03 controller cannot identify one designated player in this session'
 }
 $script:autoPlayerId=$processes[0].Id
 Stage-Event $step 'AUTO_CONTROLLER_CONFIRMED' "PID=$script:autoPlayerId"
 return $true
}
function Start-A0603Confirmation([string]$step,[string]$guide) {
 if($A0603AutoControl){New-A0603AutoRequest $step $guide;return}
 Assert-A0603InteractiveConsole
 while($null -ne (Read-A0603ConsoleKey)){}
 Ask "[$step] $guide 관리자 PowerShell 콘솔로 돌아와 이 안내에 대한 Enter를 한 번 누르십시오. Q=건너뛰기, X=중단."
 Stage-Event $step 'WAIT_ENTER'
}
function Test-A0603Confirmation([string]$step) {
 if($A0603AutoControl){return (Read-A0603AutoConfirmation $step)}
 $key=Read-A0603ConsoleKey
 if($key -in 'Q','X'){throw [OperationCanceledException]::new("Ordinary A06-03 canceled at $step")}
 if($key -ne 'Enter'){return $false}
 Stage-Event $step 'ENTER_RECEIVED'
 return $true
}
function Sample([string]$folder,[string]$wdir,[string]$adir,[switch]$OrdinaryAppWait){
 $s=$null
 if($OrdinaryAppWait){
  $s=Query-D3 -EvidencePath (Join-Path $folder ("AppWaitD3-$(Qpc).json")) -Stage 'ORDINARY_ASIO_APP_WAIT' -OrdinaryAppWait
 }
 $r=Routes $folder
 if(-not($adaptiveShared -or $OrdinaryAppWait)){$s=Query-D3}
 $now=Qpc;$w=@{};$a=@{};if($wdir){$w=KV (Join-Path $wdir 'LiveReady.txt')};if($adir){$a=KV (Join-Path $adir 'LiveReady.txt')}
 if($s){
  [pscustomobject]@{qpc=$s.Qpc;frequency=$freq;active=$s.Active;generation=$s.Generation;running=$s.Running;online=$s.Online;devices=$s.Devices;revoked=$s.Revoked;wasapi_last=$w.last_pcm_qpc;wasapi_session=$w.session;asio_last=$a.last_pcm_qpc;asio_session=$a.session;asio_epoch=$a.epoch;asio_pid=$a.producer_pid}|Export-Csv -LiteralPath (Join-Path $folder 'D3Snapshots.csv') -Append -NoTypeInformation -Encoding UTF8
  if(-not $OrdinaryAppWait -and $s.Active -gt 0 -and $s.Running -gt 0){'D3 simultaneous active state observed'|Add-Content -LiteralPath (Join-Path $folder 'OwnershipViolation.txt');throw 'D3 ownership invariant violation; stop both apps normally; no next trial'}
 }
 return [pscustomobject]@{Route=$r;D3=$s;W=$w;A=$a;Now=$now;WFresh=(Fresh $w $now);AFresh=(Fresh $a $now)}
}
function Asio-Verified($s,[string]$adir){
 if(-not $s.AFresh -or $s.D3.Active -eq 0 -or $s.D3.Running -ne 0 -or $s.D3.Revoked -ne 0){return $false}
 $session=[int]$s.A.session
 if($session -le 0){return $false}
 $peer=KV (Join-Path $adir "Session_$session\Peer.txt")
 if($ordinaryA0603){
  if($s.A.rate -cne '48000' -or -not $s.A.epoch -or $s.D3.Online -ne 1 -or -not $s.Route.Valid -or
     $peer.producer_path -ine $ordinaryPlayer -or $s.A.producer_pid -notmatch '^[1-9]\d*$'){return $false}
  $process=Get-Process -Id ([int]$s.A.producer_pid) -ErrorAction SilentlyContinue
  if(-not $process -or $process.Path -ine $ordinaryPlayer){return $false}
  if($A0603AutoControl -and $process.Id -ne $script:autoPlayerId){return $false}
 }
 return $peer.expected_module_seen -eq '1' -and [int]$peer.producer_pid -eq [int]$s.A.producer_pid -and $peer.loaded_dll -ieq $dll
}
function Get-A0603AppWaitDecision($sample,[string]$adir,[string]$endpointId,[long]$waitStart,[uint64]$generation) {
 $d=$sample.D3
 if(-not $sample.Route.Valid -or @($sample.Route.Endpoints|Where-Object Id -IEQ $endpointId).Count -ne 1){
  return 'REJECT_ROUTE'
 }
 $targetActive=@($sample.Route.Sessions|Where-Object {$_.Endpoint -ieq $endpointId -and $_.State -eq 1}).Count -gt 0
 $reserved=Owner-Present
 $fresh=$sample.AFresh -and [long]$sample.A.last_pcm_qpc -ge $waitStart
 if($d.Revoked -or $d.Running -or $targetActive){return 'REJECT_OWNERSHIP'}
 if(($generation -and $d.Active -ne $generation) -or ($d.Active -and $d.Generation -ne $d.Active)){
  return 'REJECT_GENERATION'
 }
 if($d.Online -eq 0){
  if($d.Active -or $reserved -or $fresh){return 'REJECT_OFFLINE_CONFLICT'}
  return 'WAIT_IDLE_OFFLINE'
 }
 if($fresh){
  if(-not $d.Active -or -not $reserved){return 'REJECT_PCM_WITHOUT_OWNER'}
  if(-not(Asio-Verified $sample $adir)){return 'REJECT_APP_FORMAT_OR_PCM_IDENTITY'}
  return 'READY'
 }
 if($d.Active -or $reserved){return 'WAIT_ASIO_START'}
 return 'WAIT_IDLE_ONLINE'
}
function Wait-Sample([string]$stage,[string]$folder,[string]$wdir,[string]$adir,[scriptblock]$predicate){
 $last=0;while($true){Check-Abort $true;foreach($o in @($script:wProcess,$script:aProcess,$script:d3Process)){if($null -ne $o -and $o.HasExited){throw "Observation helper exited: PID=$($o.Id) exit=$($o.ExitCode)"}};$s=Sample $folder $wdir $adir;if(& $predicate $s){Stage-Event $stage 'READY' "QPC=$($s.Now)";return $s};if((Qpc)-$last -ge 5*$freq){Write-Host "$stage 실제 경로/점유 확인 대기. 준비 시간 제한 없음. Q=미지원/관측불가, X=전체 중단.";$last=Qpc};Start-Sleep -Seconds 1}
}
function Gate([string]$dir,$s){Atomic (Join-Path $dir 'GateQpc.txt') ([string]$s.Now);$s|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $dir 'GateEvidence.json') -Encoding UTF8}
function Wait-A0603App([string]$folder,[string]$adir,[string]$endpointId,[string]$step,[string]$guide,[switch]$Setup) {
 Start-A0603Confirmation $step $guide
 $waitStart=Qpc
 $generation=0
 $last=''
 $confirmed=$false
 $startupDeadline=0
 while($true){
  if(-not $confirmed){
   $confirmed=Test-A0603Confirmation $step
   if($confirmed -and -not $Setup){$startupDeadline=(Qpc)+10*$freq}
  }else{Check-Abort $true}
  if($script:aProcess.HasExited){throw 'ASIO observer exited before admission'}
  $s=Sample $folder '' $adir -OrdinaryAppWait
  $decision=Get-A0603AppWaitDecision $s $adir $endpointId $waitStart $generation
  [pscustomobject]@{Step=$step;Confirmed=$confirmed;Utc=[DateTime]::UtcNow.ToString('o');Qpc=$s.Now;DriverQpc=$s.D3.Qpc;Decision=$decision;
   PcmQpc=$s.A.last_pcm_qpc;Session=$s.A.session;Epoch=$s.A.epoch;Pid=$s.A.producer_pid;Rate=$s.A.rate}|
   Export-Csv -LiteralPath (Join-Path $folder 'AppWaitDecisions.csv') -Append -NoTypeInformation -Encoding UTF8
  if($decision.StartsWith('REJECT_')){throw "Ordinary A06-03 app wait: $decision"}
  if($Setup -and $decision -eq 'READY'){throw 'Ordinary A06-03 playback started during stopped setup'}
  if($Setup -and $confirmed -and $decision -in 'WAIT_IDLE_ONLINE','WAIT_IDLE_OFFLINE'){return}
  if($startupDeadline -and (Qpc) -ge $startupDeadline){throw 'Ordinary A06-03 playback startup timed out after confirmation'}
  if(-not $Setup -and $confirmed -and $decision -eq 'READY'){
   $script:a0603TestPlayback=$s
   Stage-Event $Case 'READY' "QPC=$($s.Now)"
   return $s
  }
  if($Setup -and $confirmed){throw "Ordinary A06-03 technical check failed after Enter at $step ($decision)"}
  if($s.D3.Active){$generation=$s.D3.Active}
  if($decision -cne $last){Write-Host "[$step] $decision. Q=skip, X=abort.";$last=$decision}
  Start-Sleep -Seconds 1
 }
}
function Invoke-A0603PlayerStop {
 Start-Process -FilePath $ordinaryPlayer -ArgumentList '/stop' -WindowStyle Hidden
}
function Stop-A0603TestPlayback {
 if(-not(Owner-Present)){return}
 $test=$script:a0603TestPlayback
 if(-not $test -or -not $script:adir){throw 'Recovery hold: active ASIO playback is not attributable to this test'}
 $players=@(Get-Process -Name foobar2000 -ErrorAction SilentlyContinue)
 if($players.Count -ne 1 -or $players[0].Id -ne [int]$test.A.producer_pid -or
    $players[0].Path -ine $ordinaryPlayer -or $players[0].SessionId -ne [Diagnostics.Process]::GetCurrentProcess().SessionId){
  throw 'Recovery hold: cannot target the one confirmed test player'
 }
 $s=Sample (Join-Path $ev 'BeforeAutomaticStop') '' $script:adir
 if(-not(Asio-Verified $s $script:adir) -or $s.D3.Active -ne $test.D3.Active -or
    $s.A.session -cne $test.A.session -or $s.A.epoch -cne $test.A.epoch -or $s.A.producer_pid -cne $test.A.producer_pid){
  throw 'Recovery hold: current playback no longer matches the test session'
 }
 Invoke-A0603PlayerStop
 Stage-Event $Case 'TEST_PLAYER_STOP_REQUESTED' "PID=$($players[0].Id); session=$($s.A.session); generation=$($s.D3.Active)"
 $deadline=(Qpc)+5*$freq
 while(Owner-Present){
  if((Qpc) -ge $deadline){throw 'Recovery hold: test ASIO reservation did not release after Stop'}
  Start-Sleep -Milliseconds 100
 }
 Stage-Event $Case 'TEST_PLAYER_RESERVATION_RELEASED'
}
function Start-Observers([string]$folder,[bool]$w,[bool]$a){
 $script:wProcess=$null;$script:aProcess=$null;$script:wdir='';$script:adir=''
 if($w){$script:wdir=Join-Path $folder 'WASAPI';$script:wProcess=Launch $wasObserver ((Quote $script:wdir)+' --observe-natural30-gated '+(Quote $instance)) $folder 'WASAPI';while(-not(Test-Path -LiteralPath (Join-Path $script:wdir 'LiveReady.txt'))){Check-Abort $true;if($script:wProcess.HasExited){throw 'WASAPI observer failed before readiness'};Start-Sleep -Milliseconds 250}}
 if($a){$script:adir=Join-Path $folder 'ASIO';$script:aProcess=Launch $asObserver ('--capture-gated '+(Quote $dll)) $script:adir 'ASIO';while(-not(Test-Path -LiteralPath (Join-Path $script:adir 'Ready.txt'))){Check-Abort $true;if($script:aProcess.HasExited){throw 'ASIO observer failed before readiness'};Start-Sleep -Milliseconds 250}}
}
function Stop-Observers([string]$stage){
 if($script:wProcess -and -not $script:wProcess.HasExited){Atomic (Join-Path $script:wdir 'Stop.txt') 'stop'}
 if($script:aProcess -and -not $script:aProcess.HasExited){Atomic (Join-Path $script:adir 'Done.txt') 'stop'}
 foreach($p in @($script:wProcess,$script:aProcess)){if($null -ne $p){if(-not $p.WaitForExit(180000)){throw 'Owned observer cleanup not confirmed; do not remove driver'};Stage-Event $stage 'OBSERVER_EXIT' ("PID=$($p.Id); exit=$($p.ExitCode)");if($p.ExitCode -ne 0){Write-Warning "$stage observer nonzero exit; review raw evidence"}}}
 $script:wProcess=$null;$script:aProcess=$null
}
function Wait-Idle([string]$folder,[bool]$CloseAsio=$false){
 $shown=$false;while($true){$s=Query-D3;if($s.Active -eq 0 -and $s.Running -eq 0 -and (-not $CloseAsio -or -not(Owner-Present))){return};if(-not $shown){Ask '해당 시험의 Sound Device 재생을 정상 정지하십시오. ASIO는 필요한 경우 앱을 정상 종료합니다. 강제 종료 없음.';$shown=$true};$key=Check-Key;if($key -in @('Q','X')){throw 'RECOVERY_HOLD: actual owner remains active'};Start-Sleep -Seconds 1}
}
function Events-After([long]$after){$path=Join-Path $traceDir 'D3Events.csv';if(-not(Test-Path -LiteralPath $path)){return @()};try{return @(Import-Csv -LiteralPath $path|Where-Object {$_.qpc -match '^\d+$' -and [long]$_.qpc -ge $after})}catch{return @()}}
function Refusal-A($events){foreach($k in @($events|Where-Object {$_.provider -eq 'kernel' -and $_.action -eq '3' -and $_.status_u32 -eq '2147483665' -and [int]$_.wasapi_running -gt 0})){foreach($a in @($events|Where-Object {$_.provider -eq 'asio' -and $_.action -eq '1' -and $_.status_u32 -ne '0' -and $_.pid -eq $k.pid -and [long]$_.qpc -ge [long]$k.qpc})){return [pscustomobject]@{Kernel=$k;Asio=$a}}};return $null}
function Refusal-W($events,[uint64]$token){return @($events|Where-Object {$_.provider -eq 'kernel' -and $_.action -eq '1' -and $_.status_u32 -eq '2147483665' -and $_.active_generation -eq [string]$token})}
function Register-Candidate {
 if((Test-Path -LiteralPath $cls) -or (Test-Path -LiteralPath $asio) -or (Owner-Present)){throw 'ASIO registry/instance collision; existing registry unchanged'}
 if(-not(Test-Path -LiteralPath 'HKLM:\SOFTWARE\ASIO')){New-Item -Path 'HKLM:\SOFTWARE\ASIO'|Out-Null;$script:madeParent=$true;Save-Journal}
 New-Item -Path $cls|Out-Null;$script:madeCls=$true;Save-Journal
 New-Item -Path "$cls\InprocServer32"|Out-Null;Set-Item -LiteralPath "$cls\InprocServer32" -Value $dll;New-ItemProperty -LiteralPath "$cls\InprocServer32" -Name ThreadingModel -Value Both -PropertyType String|Out-Null
 New-Item -Path $asio|Out-Null;$script:madeAsio=$true;Save-Journal
 New-ItemProperty -LiteralPath $asio -Name CLSID -Value $clsid -PropertyType String|Out-Null;New-ItemProperty -LiteralPath $asio -Name Description -Value $name -PropertyType String|Out-Null
}
function Remove-OwnRegistration {
 if(Owner-Present){throw 'RECOVERY_HOLD: ASIO reservation still present'}
 if($script:madeAsio -and (Test-Path -LiteralPath $asio)){$v=Get-ItemProperty -LiteralPath $asio;if($v.CLSID -and $v.CLSID -ine $clsid){throw 'Registry ownership changed'};Remove-Item -LiteralPath $asio -Recurse -Force}
 if($script:madeCls -and (Test-Path -LiteralPath $cls)){if(Test-Path -LiteralPath "$cls\InprocServer32"){$v=(Get-Item -LiteralPath "$cls\InprocServer32").GetValue('');if($v -and $v -ine $dll){throw 'Registry DLL ownership changed'}};Remove-Item -LiteralPath $cls -Recurse -Force}
 if($script:madeParent -and (Test-Path -LiteralPath 'HKLM:\SOFTWARE\ASIO') -and @(Get-ChildItem -LiteralPath 'HKLM:\SOFTWARE\ASIO').Count -eq 0 -and @((Get-Item -LiteralPath 'HKLM:\SOFTWARE\ASIO').GetValueNames()).Count -eq 0){Remove-Item -LiteralPath 'HKLM:\SOFTWARE\ASIO'}
 $script:madeAsio=$false;$script:madeCls=$false;$script:madeParent=$false;Save-Journal
}
function Save-Journal {
 if(-not $script:j){return}
 $script:j.madeAsio=$script:madeAsio;$script:j.madeCls=$script:madeCls;$script:j.madeParent=$script:madeParent
 Atomic $journal ($script:j|ConvertTo-Json -Depth 9)
}
function Restore-Defaults($initial,$targetBefore,$targetAfter){
 $folder=Join-Path $ev 'RestorationRoutes';$shown=$false
 while($true){$r=Routes $folder;$ok=$true;foreach($d in @($initial|Where-Object {$_.Role -in @(0,1,2)})){$want=if($d.Id -eq $targetBefore.Id){$targetAfter.Id}else{$d.Id};$actual=@($r.Defaults|Where-Object {$_.Role -eq $d.Role});if($actual.Count -ne 1 -or $actual[0].Id -ne $want){$ok=$false}}
  if($ok){return};if(-not $shown){Ask 'Windows 기본 출력/통신 출력 원복 필요: Win+R → mmsys.cpl → 재생 탭 → 아래 기존 장치에 기본값/기본 통신 장치 설정. 기존 장치명이 변경된 경우 해당 실제 장치를 선택하십시오.';$initial|Format-Table -AutoSize|Out-Host;$r.Endpoints|Format-Table -AutoSize|Out-Host;$shown=$true};if((Check-Key) -in @('Q','X')){throw 'RECOVERY_HOLD: default route restoration not confirmed'};Start-Sleep -Seconds 2}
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
 [ComImport, Guid("1CB9AD4C-DBFA-4C32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface AudioClient {
  [PreserveSig] int Initialize(int share,uint flags,long duration,long periodicity,IntPtr format,IntPtr session);
  [PreserveSig] int GetBufferSize(out uint frames);
  [PreserveSig] int GetStreamLatency(out long latency);
  [PreserveSig] int GetCurrentPadding(out uint frames);
  [PreserveSig] int IsFormatSupported(int share,IntPtr format,IntPtr closest);
  [PreserveSig] int GetMixFormat(out IntPtr format);
  [PreserveSig] int GetDevicePeriod(out long def,out long min);
 }
 public static long[] ReadPeriod(string id) {
  var en=(Enumerator)new EnumeratorCom(); Device d=null; AudioClient c=null; IntPtr raw=IntPtr.Zero;
  try {
   Marshal.ThrowExceptionForHR(en.GetDevice(id,out d)); var iid=typeof(AudioClient).GUID;
   Marshal.ThrowExceptionForHR(d.Activate(ref iid,23,IntPtr.Zero,out raw));
   c=(AudioClient)Marshal.GetObjectForIUnknown(raw); long def,min;
   Marshal.ThrowExceptionForHR(c.GetDevicePeriod(out def,out min)); return new long[]{def,min};
  } finally {if(c!=null)Marshal.ReleaseComObject(c);if(raw!=IntPtr.Zero)Marshal.Release(raw);if(d!=null)Marshal.ReleaseComObject(d);Marshal.ReleaseComObject(en);}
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

function Check-Inputs {
 Check-Hash $wasObserver '9DB25A530EB3001F6022A70BAC0C2342A482BE1F830BB445A1FC1BC9C18ACD99'
 Check-Hash $asObserver '79B078DB3CBCAF0A64CAD9884FDB812844305018173F9F8378386BE6DAC6A85A'
 Check-Hash $recoveryTester '0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
 if($ordinaryA0603){
  if($Case -ceq 'Recover'){return}
  if($Case -ceq 'A06-03-CaptureDll'){
   $candidate=if($A0603Preferred32){$A0603Preferred32Input.Dll}else{$fixedCaptureDllHash}
   Check-Hash (Join-Path $A0603CaptureSupportTree 'SoundDeviceAsio.dll') $candidate
   Check-Hash (Join-Path $A0603CaptureSupportTree 'A0603Capture.exe') $fixedCaptureExeHash
   if($A0603Preferred32){Check-Hash (Join-Path $A0603CaptureSupportTree 'Read_A0603StartupTrace.exe') $A0603Preferred32Input.Decoder}
   if(-not(Test-Path -LiteralPath (Join-Path $PSScriptRoot 'Invoke_STEP08_A0603LiveCapture.ps1') -PathType Leaf)){throw 'Missing capture launcher'}
   return
  }
  Check-Hash $dll (Get-A0603DllHash)
  foreach($k in $ordinaryHashes.Keys){Check-Hash (Join-Path $ordinary ('AudioCodec.'+$k.ToLowerInvariant())) $ordinaryHashes[$k]}
  return
 }
 if($adaptive){
  Check-Hash $sharedProbe '6ED92A4C9817A4B49ABC2D67A8942634421C88E399C343F89B8DDBA82363D8E1'
  Check-Hash $exclusiveObserver '7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B'
  Check-Hash $asioMeasureHost 'FA68315C9C722D13E651CC178355C19D48C4786AA63839C5BFEFBB4879DE12A5'
  Check-Hash $asioMeasureConsumer 'A3EE73C56E4B9157BF036883969F5CA851DDBBEBC40078CE3669D5645B200EFC'
  if($Case -ceq 'Recover'){return}
  Check-Hash $dll $adaptiveDllHash
  foreach($k in $ordinaryHashes.Keys){Check-Hash (Join-Path $ordinary ('AudioCodec.'+$k.ToLowerInvariant())) $ordinaryHashes[$k]}
  return
 }
 if($Case -in 'Recover','RecoveryAudit'){return}
 Check-Hash $dll '43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD'
 Check-Hash $watch 'D5BE2F44CC42E562C2C8DEF0D46850E8F9A51B02930BCBFE56F28C9B310137D8'
 Check-Hash $sharedProbe '6ED92A4C9817A4B49ABC2D67A8942634421C88E399C343F89B8DDBA82363D8E1'
 foreach($k in $ordinaryHashes.Keys){Check-Hash (Join-Path $ordinary ('AudioCodec.'+$k.ToLowerInvariant())) $ordinaryHashes[$k]}
 foreach($k in $traceHashes.Keys){Check-Hash (Join-Path $traced ('AudioCodec.'+$k.ToLowerInvariant())) $traceHashes[$k]}
}
function Read-Settings([string]$label,$target){
 $r=Routes (Join-Path $ev $label)
 if(-not $r.Valid -or @($r.Defaults | Where-Object {$_.Role -in 0,1,2}).Count -ne 3){throw 'Incomplete endpoint/default role evidence'}
 $s=[pscustomobject]@{Endpoint=$target;Defaults=$r.Defaults;Format=[SdpcmDefaultRoles]::ReadDeviceFormat($target.Id);ActiveTarget=@(Active-At $r '.*' $target.Id)}
 $s|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $ev "$label.json") -Encoding UTF8
 return $s
}
function Cert-Ready {
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$signer"
 if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date) -ge $cert.NotAfter -or
    -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$signer") -or
    -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$signer")){throw 'Existing lab signer/trust unavailable'}
}
function Confirm-SignedImage([string]$before,[string]$after){
 $u=[IO.File]::ReadAllBytes($before);$v=[IO.File]::ReadAllBytes($after)
 $opt=[int][BitConverter]::ToUInt32($u,60)+24
 if($opt -ne ([int][BitConverter]::ToUInt32($v,60)+24) -or [BitConverter]::ToUInt64($u,$opt+144) -ne 0){throw 'Unexpected unsigned PE layout'}
 $offset=[long][BitConverter]::ToUInt32($v,$opt+144);$length=[long][BitConverter]::ToUInt32($v,$opt+148)
 if($offset -lt $u.Length -or $offset -gt $u.Length+7 -or $offset%8 -or $length -lt 8 -or $offset+$length -ne $v.Length){throw 'Signed PE layout mismatch'}
 for($i=$u.Length;$i -lt $offset;$i++){if($v[$i]){throw 'Unexpected signature padding'}}
 foreach($image in @($u,$v)){[Array]::Clear($image,$opt+64,4);[Array]::Clear($image,$opt+144,8)}
 $sha=[Security.Cryptography.SHA256]::Create()
 try{
  if([BitConverter]::ToString($sha.ComputeHash($u)) -cne [BitConverter]::ToString($sha.ComputeHash($v,0,$u.Length))){throw 'Signed image changed outside its signature fields'}
 }finally{$sha.Dispose()}
}
function New-OrdinaryPackage {
 $cache=Join-Path $OutputRoot 'SignedOrdinary'
 if($adaptive -or $A0603PlaybackInstall){$cache=Join-Path $OutputRoot ('Signed-'+$ordinaryHashes.SYS)}
 $unsigned=Join-Path $ordinary 'AudioCodec.sys'
 if(Test-Path -LiteralPath $cache){
  $receipt=Get-Content -LiteralPath (Join-Path $cache 'PackageIdentity.json') -Raw|ConvertFrom-Json
  if($receipt.UnsignedSYS -cne $ordinaryHashes.SYS -or $receipt.INF -cne $ordinaryHashes.INF){
   throw 'Retained signed package is for different source artifacts'
  }
  Confirm-SignedImage $unsigned (Join-Path $cache 'AudioCodec.sys')
  return [pscustomobject]@{Path=$cache;SYS=$receipt.SignedSYS;INF=$receipt.INF;CAT=$receipt.CAT}
 }
 Cert-Ready
 $inf2cat=Get-ChildItem -LiteralPath (Split-Path -Parent (Split-Path -Parent $signtool)) -Recurse -File -Filter Inf2Cat.exe|Select-Object -First 1 -ExpandProperty FullName
 if(-not $inf2cat){throw 'Inf2Cat unavailable'}
 $dir=Join-Path $run 'SignedOrdinary'
 $null=New-Item -ItemType Directory -Path $dir
 $sys=Join-Path $dir 'AudioCodec.sys';$inf=Join-Path $dir 'AudioCodec.inf';$cat=Join-Path $dir 'AudioCodec.cat'
 Copy-Item -LiteralPath $unsigned,(Join-Path $ordinary 'AudioCodec.inf') -Destination $dir
 $null=Run $signtool @('sign','/fd','SHA256','/sha1',$signer,$sys) (Join-Path $ev 'OrdinarySignSys.log')
 Confirm-SignedImage $unsigned $sys
 $null=Run $inf2cat @("/driver:$dir",'/os:10_25H2_X64','/uselocaltime') (Join-Path $ev 'OrdinaryInf2Cat.log')
 Check-Hash $inf $ordinaryHashes.INF
 $null=Run $signtool @('sign','/fd','SHA256','/sha1',$signer,$cat) (Join-Path $ev 'OrdinarySignCat.log')
 $receipt=[pscustomobject]@{UnsignedSYS=$ordinaryHashes.SYS;SignedSYS=(Hash $sys);INF=(Hash $inf);CAT=(Hash $cat)}
 $receipt|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $dir 'PackageIdentity.json') -Encoding UTF8
 Verify-Package $dir ([pscustomobject]@{SYS=$receipt.SignedSYS;INF=$receipt.INF;CAT=$receipt.CAT}) 'OrdinaryBeforeRetention'
 [IO.Directory]::Move($dir,$cache)
 return [pscustomobject]@{Path=$cache;SYS=$receipt.SignedSYS;INF=$receipt.INF;CAT=$receipt.CAT}
}
function Watch-Ready {
 $script:d3Process=Launch $watch (Quote $traceDir) $traceDir 'D3Watch'
 while(-not(Test-Path -LiteralPath (Join-Path $traceDir 'Ready.txt'))){
  Check-Abort $true
  if($script:d3Process.HasExited){throw 'D3 trace collector failed before readiness'}
  Start-Sleep -Milliseconds 250
 }
}
function Stop-Trace {
 if(-not $script:d3Process){return}
 if(-not $script:d3Process.HasExited){
  Atomic (Join-Path $traceDir 'Done.txt') 'stop'
  if(-not $script:d3Process.WaitForExit(15000)){throw 'D3 trace collector did not close'}
 }
 if($script:d3Process.ExitCode -ne 0){throw 'D3 trace collector reported malformed or incomplete evidence'}
}
function Test-WasapiRoute($sample){
 if(-not $sample.Route.Valid){return $false}
 $defaults=@($sample.Route.Defaults|Where-Object {$_.Role -in 0,1})
 switch($Case){
  'Shared-App' {
   return $defaults.Count -eq 2 -and @($defaults|Where-Object {$_.Id -ieq $endpoint.Id}).Count -eq 0 -and
    @(Active-At $sample.Route '^foobar2000$' $endpoint.Id).Count -gt 0
  }
  'Shared-Windows' {
   return $defaults.Count -eq 2 -and @($defaults|Where-Object {$_.Id -ieq $endpoint.Id}).Count -eq 2 -and
    @(Active-At $sample.Route '^chrome$' $endpoint.Id).Count -gt 0
  }
  default {return @(Active-At $sample.Route '^tidal' $endpoint.Id).Count -gt 0}
 }
}
function Record-FrameEvidence([bool]$asioOwner,$baseline){
 $live=if($asioOwner){$baseline.A}else{$baseline.W}
 $rate=[int]$live.rate
 if($rate -le 0){throw 'Observer did not provide the negotiated sample rate'}
 $evidence=[ordered]@{
  Rate=$rate;ReferenceFramesAt48000=32
  MappedReferenceFrames=[int][Math]::Floor((32.0*$rate+24000)/48000)
  ReportedHostFrames=$null;ReportedP2PacketFrames=$null;Session=$live.session;QPC=$baseline.Now
 }
 if($asioOwner){$evidence.ReportedHostFrames=[int]$live.H}
 else{$evidence.ReportedP2PacketFrames=[int]$live.packet}
 if($adaptive -or $ordinaryA0603){
  $evidence.DeliveredFrames=if(-not $asioOwner){$evidence.ReportedP2PacketFrames}elseif($live.S -match '^[1-9]\d*$'){[int]$live.S}
  $evidence.RequestedFrames=if($live.requested_frames -match '^\d+$'){[int]$live.requested_frames}
  $evidence.RequestSource=if($null -eq $evidence.RequestedFrames){'HOST_REQUEST_NOT_OBSERVED'}else{'OBSERVER'}
 }
 $evidence|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $ev 'FrameEvidence.json') -Encoding UTF8
}
function Observe-Window([string]$folder,[bool]$asioOwner,$baseline){
 $ownerDir=if($asioOwner){$script:adir}else{$script:wdir}
 $shared=$Case -in 'Shared-App','Shared-Windows'
 if($shared){
  Stage-Event $Case 'SHARED_ENGINE_QUERY_BEGIN'
  $null=Run $sharedProbe @((Join-Path $ev 'SharedEngineBefore'),'--sh-capability',$instance,[string]$baseline.W.rate,'32') (Join-Path $ev 'SharedEngineBefore.log') -AllowFailure
  Stage-Event $Case 'SHARED_ENGINE_QUERY_END'
  $observed=Sample $folder $script:wdir $script:adir
  if(-not $observed.WFresh -or $observed.W.session -cne $baseline.W.session -or -not(Test-WasapiRoute $observed)){
   throw 'Shared app session or route changed around the engine query'
  }
  $baseline=$observed
 }
 Record-FrameEvidence $asioOwner $baseline
 if($ordinaryA0603 -and (Test-Path -LiteralPath (Join-Path $ownerDir 'GateQpc.txt'))){throw 'Ordinary A06-03 gate was already opened'}
 Gate $ownerDir $baseline
 $done=Join-Path $ownerDir 'WindowDone.txt'
 while(-not(Test-Path -LiteralPath $done)){
  Check-Abort $true
  foreach($p in @($script:wProcess,$script:aProcess,$script:d3Process)){
   if($p -and $p.HasExited){throw 'Observer exited before the 30-second result'}
  }
  $s=Sample $folder $script:wdir $script:adir
  $same=if($asioOwner){
   (Asio-Verified $s $script:adir) -and $s.D3.Active -eq $baseline.D3.Active -and $s.A.epoch -ceq $baseline.A.epoch -and
    $s.A.session -ceq $baseline.A.session -and $s.A.producer_pid -ceq $baseline.A.producer_pid -and -not $s.WFresh
  }elseif($adaptiveShared){
   $s.WFresh -and $s.W.session -ceq $baseline.W.session -and -not $s.AFresh -and
    (Test-WasapiRoute $s) -and $s.W.rate -ceq $baseline.W.rate -and $s.W.packet -ceq $baseline.W.packet
  }else{
   $s.WFresh -and $s.W.session -ceq $baseline.W.session -and $s.D3.Running -gt 0 -and $s.D3.Active -eq 0 -and
    $s.D3.Generation -eq $baseline.D3.Generation -and -not $s.AFresh -and (Test-WasapiRoute $s) -and
    $s.W.rate -ceq $baseline.W.rate -and $s.W.packet -ceq $baseline.W.packet
  }
  if(-not $same){throw 'Owner, route, generation or PCM continuity evidence changed'}
  Start-Sleep -Milliseconds 500
 }
 if((Get-Content -LiteralPath $done -Raw) -notmatch '(?m)^(wall_clock_complete=1|complete=1)'){throw 'Observer did not report a completed window'}
 if($ordinaryA0603 -and (Qpc)-$baseline.Now -lt 30*$freq){throw 'Ordinary A06-03 observer ended before the 30-second window'}
 if($shared){
  Stage-Event $Case 'SHARED_ENGINE_QUERY_BEGIN'
  $null=Run $sharedProbe @((Join-Path $ev 'SharedEngineAfter'),'--sh-capability',$instance,[string]$baseline.W.rate,'32') (Join-Path $ev 'SharedEngineAfter.log') -AllowFailure
  Stage-Event $Case 'SHARED_ENGINE_QUERY_END'
 }
 Stage-Event $Case 'WINDOW_OBSERVED_REVIEW_REQUIRED'
}
function Capture-Trial {
 $folder=Join-Path $ev 'Trial'
 $null=New-Item -ItemType Directory -Path $folder
 if($Case -ceq 'Adaptive-Exclusive'){
  $capture=Join-Path $folder 'Exclusive'
  $null=Run $exclusiveObserver @($capture,'--confirm-isolated-synthetic',$instance,'48000','32','32','1','30','0','32') (Join-Path $folder 'Exclusive.log')
  return
 }
 if($adaptive -and $Case -ceq 'A06-03'){
  $capture=Join-Path $folder 'ASIO'
  $null=New-Item -ItemType Directory -Path $capture
  Push-Location $capture
  try{$null=Run $asioMeasureHost @($dll,$asioMeasureConsumer,'48000','32','30') (Join-Path $folder 'ASIO.log')}
  finally{Pop-Location}
  return
 }
 $script:traceDir=Join-Path $ev 'Lifecycle'
 if(-not $useOrdinary){Watch-Ready}
 $shared=$Case -in 'Shared-App','Shared-Windows'
 Start-Observers $folder ($Case -ne 'A06-03') (-not $shared)
 $asioFirst=$Case -in 'A06-03','A06-05','A06-06-ASIO-first'
 $aReady={param($s) (Asio-Verified $s $script:adir) -and -not $s.WFresh}
 $wReady={param($s) $s.WFresh -and ($adaptiveShared -or ($s.D3.Active -eq 0 -and $s.D3.Running -gt 0)) -and -not $s.AFresh -and (Test-WasapiRoute $s)}
 if($shared){
  if($Case -ceq 'Shared-App'){
   if($adaptive){Ask 'Keep Windows default on a separate device. Select Sound Device explicitly in foobar2000 using shared output.'}
   else{Ask 'Keep Windows default on the original separate device. Select Sound Device explicitly in foobar2000 using shared output and play supported unprotected PCM.'}
  }else{
   if($adaptive){Ask 'Set Sound Device as Windows default playback. Keep Chrome on the Windows default route.'}
   else{Ask 'Set Sound Device as the Windows default playback device. Keep Chrome on the Windows default path and play supported unprotected PCM.'}
  }
  if($adaptive){Ask "Play the lab PCM fixture on repeat: $AdaptiveFixture. Request the 32-frame reference only if the host exposes that control. Keep the actual period."}
  $first=Wait-Sample $Case $folder $script:wdir $script:adir $wReady
  Observe-Window $folder $false $first
  return
 }
 $asioGuide='foobar2000: select ASIO+DSD : DSDPCM (Sound-Device) and start supported unprotected playback.'
 if($ordinaryA0603){
  Wait-A0603App $folder $script:adir $endpoint.Id 'OUTPUT_WAV_READY' ("1/2. 재생을 정지한 상태로 지정 앱 $ordinaryPlayer 의 Preferences → Playback → Output에서 ASIO+DSD : DSDPCM (Sound-Device)를 선택하고 적용하십시오.") -Setup
  $first=Wait-A0603App $folder $script:adir $endpoint.Id 'PLAYBACK_READY' '2/2. 푸바 재생목록에서 Downloads의 준비한 60초 WAV를 맨 처음부터 한 번만 재생하십시오. 관측·시험 재생 정지·안전 확인·원복·게시는 실행기가 처리합니다.'
  $script:a0603WindowStarted=$true
  Observe-Window $folder $true $first
  $script:a0603WindowComplete=$true
  return
 }
 $wasGuide='TIDAL: select Sound Device directly, enable Exclusive Mode and request supported unprotected playback.'
 if($asioFirst){Ask $asioGuide}else{Ask $wasGuide}
 $first=Wait-Sample $Case $folder $script:wdir $script:adir $(if($asioFirst){$aReady}else{$wReady})
 if($Case -eq 'A06-03'){Observe-Window $folder $true $first;return}
 if($Case -in 'A06-04','A06-05'){
  $requestAfter=Qpc
  if($asioFirst){Ask "Keep ASIO playing. $wasGuide Attempt the late request once."}
  else{Ask "Keep TIDAL playing. $asioGuide Attempt the late request once."}
  $state=Wait-Sample $Case $folder $script:wdir $script:adir {
   param($s)
   $events=@(Events-After $requestAfter)
   if($asioFirst){return (& $aReady $s) -and $s.D3.Active -eq $first.D3.Active -and $s.A.epoch -ceq $first.A.epoch -and
    $s.A.session -ceq $first.A.session -and @(Refusal-W $events $first.D3.Active).Count -gt 0}
   return (& $wReady $s) -and $s.W.session -ceq $first.W.session -and
    $s.D3.Generation -eq $first.D3.Generation -and $null -ne (Refusal-A $events)
  }
  $refusal=if($asioFirst){@(Refusal-W @(Events-After $requestAfter) $first.D3.Active)}else{Refusal-A @(Events-After $requestAfter)}
  $refusal|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $ev 'RefusalEvidence.json') -Encoding UTF8
  Observe-Window $folder $asioFirst $state
  return
 }
 Ask 'Stop the incumbent normally. Wait for the release confirmation before starting the other API.'
 Wait-Idle $folder
 $released=Query-D3
 $releaseEvents=@()
 while(-not $releaseEvents.Count){
  Check-Abort $true
  if($script:d3Process.HasExited){throw 'D3 observer exited before release receipt'}
  $after=@(Events-After $first.D3.Qpc)
  $releaseEvents=if($asioFirst){
   @($after|Where-Object {$_.provider -eq 'kernel' -and $_.action -eq '4' -and $_.status_u32 -eq '0' -and $_.generation -eq [string]$first.D3.Active})
  }else{
   @($after|Where-Object {$_.provider -eq 'kernel' -and $_.action -eq '2' -and $_.wasapi_running -eq '0'})
  }
  if(-not $releaseEvents.Count){Start-Sleep -Milliseconds 500}
 }
 @{Snapshot=$released;Events=$releaseEvents}|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $ev 'Released.json') -Encoding UTF8
 $nextAfter=Qpc
 if($asioFirst){Ask $wasGuide}else{Ask $asioGuide}
 $next=Wait-Sample $Case $folder $script:wdir $script:adir {
  param($s)
  if($asioFirst){
   return (& $wReady $s) -and [long]$s.W.last_pcm_qpc -ge $nextAfter -and
    @((Events-After $nextAfter)|Where-Object {$_.provider -eq 'kernel' -and $_.action -eq '1' -and $_.status_u32 -eq '0'}).Count -gt 0
  }
  return (& $aReady $s) -and $s.D3.Active -gt $released.Generation -and [long]$s.A.last_pcm_qpc -ge $nextAfter
 }
 Observe-Window $folder (-not $asioFirst) $next
}
function Restore-Field {
 $original=$script:j.Original
 Verify-Package $script:j.Rollback $original 'RecoveryPackage'
 $current=$null
 try{$current=Binding $instance}catch{Write-Warning $_.Exception.Message}
 $ordinaryRecovery=$ordinaryA0603 -and $script:j.ActivationEnabled -and $script:j.A0603Recovery
 if($OrdinaryA0603RecoveryPeriod){
  $candidate=[pscustomobject]@{Instance='ROOT\MEDIA\0002';SYS='8A98390095820415D6158C33691E04C8459417F9AB3CE2C344B3787D98BC0706';
   INF='BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA';
   CAT='4F51DEAB9FAD643C7A15D17326534CE5ADA29BC0AB8FCDE170AD1EA3DC386228'}
  if(-not $current -or -not(Same-Binding $candidate $current)){
   throw 'Recovery hold: installed candidate differs from the fixed recovery run'
  }
 }
 if($null -eq $current -or -not(Same-Binding $original $current)){
  $state=$null
  if($OrdinaryA0603RecoveryPeriod -or $ordinaryRecovery){
   if($ordinaryRecovery -and (-not $current -or -not(Same-Binding $script:j.A0603Recovery.Candidate $current))){
    throw 'Recovery hold: current binding differs from this journal candidate'
   }
   $endpoint=Probe 'RecoveryCandidateEndpoint'
   if($endpoint.Id -ine $script:j.CandidateEndpoint.Id){throw 'Recovery hold: journal candidate endpoint changed'}
  }elseif($script:j.KernelVariant -ceq 'AdaptiveShared'){
   Ask 'Stop the shared playback normally and restore the saved default and app routing before driver rollback.'
   do{
    $r=Routes (Join-Path $ev 'IdleShared')
    $targetIds=@($script:j.Before.Endpoint.Id,$script:j.CandidateEndpoint.Id)
    $sharedIdle=$r.Valid -and -not (Owner-Present) -and @($r.Sessions|Where-Object {$_.State -eq 1 -and $_.Endpoint -in $targetIds}).Count -eq 0
    if(-not $sharedIdle){if((Check-Key) -in 'X','Q'){throw 'RECOVERY_HOLD: shared endpoint remains active or unverified'};Start-Sleep -Seconds 1}
   }while(-not $sharedIdle)
  }else{
   try{$state=Query-D3}catch{
    if($script:j.ActivationEnabled -or (Owner-Present)){throw 'Recovery hold: candidate ownership is unavailable after activation'}
   }
  }
  if($state){Wait-Idle $ev $true}
  Stop-Observers $Case
  $r=Routes (Join-Path $ev 'BeforeRollbackRoutes')
  $possible=@($script:j.Before.Endpoint.Id,$script:j.CandidateEndpoint.Id)
  if(-not $state -and -not($OrdinaryA0603RecoveryPeriod -or $ordinaryRecovery)){$possible+=(Probe 'PartialInstallEndpoint').Id}
  if(-not $r.Valid -or @($r.Sessions|Where-Object {$_.State -eq 1 -and $_.Endpoint -in $possible}).Count){throw 'Recovery hold: Sound Device sessions active or unverified'}
  if($OrdinaryA0603RecoveryPeriod -or $ordinaryRecovery){Assert-A0603RecoveryIdle $endpoint -NewRun:$ordinaryRecovery}
  Remove-OwnRegistration
  $null=Run $devcon @('update',(Join-Path $script:j.Rollback 'AudioCodec.inf'),$hw) (Join-Path $ev 'RollbackUpdate.log')
  $null=Wait-Binding $original 'RestoredBinding'
 }else{
  Stop-Observers $Case
  Remove-OwnRegistration
 }
 if((Test-Path -LiteralPath $cls) -or (Test-Path -LiteralPath $asio)){
  throw 'Recovery hold: ASIO registration remains and is not journal-owned'
 }
 $restored=Probe 'RestoredEndpoint'
 Restore-Defaults $script:j.Before.Defaults $script:j.Before.Endpoint $restored
 $settings=Read-Settings 'RestoredSettings' $restored
 if($settings.Format -cne $script:j.Before.Format -or $settings.ActiveTarget.Count){throw 'Recovery hold: original format or endpoint idle status unconfirmed'}
 $recovery='CONTROL_ONLY_PCM_OPEN'
 if($original.SYS -ceq $rollbackHashes.SYS){
  if(@($settings.Defaults|Where-Object {$_.Role -in 0,1 -and $_.Id -ieq $restored.Id}).Count){
   throw 'Recovery hold: existing isolated PCM checker requires the original physical default route'
  }
  $capture=Join-Path $ev 'RecoveryPCM'
  $null=Run $recoveryTester @($capture,'--confirm-isolated-synthetic',$instance) (Join-Path $ev 'RecoveryPCM.log')
  if((Get-Content -LiteralPath (Join-Path $capture 'Results.txt')) -cnotcontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'){throw 'Recovery hold: existing rollback PCM check did not pass'}
  $recovery='EXACT_PCM'
 }else{
  $null=Run $wasObserver @((Join-Path $ev 'RecoveryControl'),'--confirm-isolated-control',$instance) (Join-Path $ev 'RecoveryControl.log')
 }
 $null=Wait-Binding $original 'FinalBinding'
 if(-not $ordinaryRecovery){
  Ask 'Restore app output or exclusive settings changed for this test. Actual routes and priority are audited separately.'
 }
 @{Original=$original;Restored=$restored;Format=$settings.Format;Defaults=$settings.Defaults;ExerciseCase=$script:j.ExerciseCase;
   KernelVariant=$script:j.KernelVariant;
   CoreRecovery=$recovery;ActualAppRoutes='PENDING';ExclusivePriority='PENDING'}|
  ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $ev 'RecoveryReceipt.json') -Encoding UTF8
 Copy-Item -LiteralPath $journal -Destination (Join-Path $ev 'RecoveryJournalFinal.json')
 Remove-Item -LiteralPath $journal
 $script:j=$null
}
function Archive-Field {
 $manifest=Join-Path $ev 'FileHashes.csv'
 Get-ChildItem -LiteralPath $ev -File -Recurse | Where-Object {$_.FullName -ne $manifest} | Sort-Object FullName | ForEach-Object {
  [pscustomobject]@{Path=$_.FullName.Substring($ev.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 }|Export-Csv -LiteralPath $manifest -NoTypeInformation
 $kinds=if($AdaptiveReceiptPointer){'Full'}else{@('Full','Review')}
 foreach($kind in $kinds){
  if($AdaptiveReceiptPointer){
   $bundleDirectory='Full-'+[guid]::NewGuid().ToString('N').Substring(0,8)
   $bundlePath=Join-Path $run $bundleDirectory
   $null=New-Item -ItemType Directory -Path $bundlePath
   $archive=Join-Path $bundlePath 'Full.7z'
  }else{$archive=$run+'_'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+$kind+'.7z'}
  $args7=@('a','-t7z','-mx=1','-v400m')
  if($AdaptiveReceiptPointer){$args7[-1]='-v48m'}
  if($kind -ceq 'Review'){$args7+=@('-xr!*.etl','-xr!*.bin','-xr!*.wav','-xr!*.raw')}
  $null=Run $seven ($args7+@($archive,$ev)) ($archive+'.create.log')
  $null=Run $seven @('t',($archive+'.001')) ($archive+'.test.log')
  $volumes=@(Get-ChildItem -LiteralPath (Split-Path -Parent $archive) -File -Filter ((Split-Path -Leaf $archive)+'.*')|
    Where-Object {$_.Name -match '\.7z\.\d{3,}$'}|Sort-Object {[int]$_.Extension.TrimStart('.')})
  if(-not $volumes.Count){throw 'Expected native 7z volumes'}
  $volumes|ForEach-Object {"$(Hash $_.FullName)  $($_.Name)"}|Set-Content -LiteralPath ($archive+'.SHA256.txt') -Encoding ASCII
  if($AdaptiveReceiptPointer){
   $fileList=$archive+'.Files.csv'
   $status=$archive+'.RunStatus.json'
   Copy-Item -LiteralPath $manifest -Destination $fileList
   Copy-Item -LiteralPath (Join-Path $ev 'RunStatus.json') -Destination $status
   $members=@($volumes.FullName)+@(($archive+'.SHA256.txt'),$fileList,$status)
   $files=@(foreach($member in $members){
    [ordered]@{Name=(Split-Path -Leaf $member);Bytes=(Get-Item -LiteralPath $member).Length;SHA256=(Hash $member)}
   })
   $runId=Split-Path -Leaf $run
   $publication=[ordered]@{Schema=1;RunId=$runId;BundleDirectory=$bundleDirectory;Archive='Full.7z';
    RecoveryPending=(Test-Path -LiteralPath $journal);Files=$files}
   Atomic (Join-Path $run 'PublishReady.json') ($publication|ConvertTo-Json -Depth 4)
   Atomic $AdaptiveReceiptPointer (([ordered]@{RunId=$runId})|ConvertTo-Json)
   Write-Host "PUBLISH_RUN=$runId"
  }
  Write-Host "EVIDENCE=$archive SHA256=$archive.SHA256.txt"
 }
}

$root='D:\SoundDeviceLab\STEP08_D3_IntegrationPrepare_20261216-165324'
$helpers=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\ASIO_A06_INTEGRATED30_20261215-170134_600bcf25'
$dll=Join-Path $root 'private-build\Release\SoundDeviceAsio.dll'
$ordinary=Join-Path $root 'public-source\product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
$traced='D:\SoundDeviceLab\A06_02_R3_H32_Recovery30\CandidateSignedRecovery'
$wasObserver=Join-Path $helpers 'PublicBuild\PcmA06Natural30Test.exe'
$asObserver=Join-Path $helpers 'private-observer-build\Release\AppObserver.exe'
$watch=Join-Path $helpers 'PublicBuild\D3Watch.exe'
$sharedProbe='D:\SoundDeviceLab\SH03_DIAGNOSTIC_48000_32_30\Runs\20261216-163802_4952f34d\PcmSH02H32Test.exe'
$baselineLab=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$recoveryTester=Join-Path $baselineLab 'STEP07_R64_BoundedCause_20261212-180656_51504125\RecoveryStep04Test.exe'
$ordinaryHashes=@{SYS='3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542';INF='BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA'}
$traceHashes=@{SYS='43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10';INF='A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190';CAT='F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616'}
$rollbackHashes=@{SYS='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB';INF='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED';CAT='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'}
$protectedShared=@{SYS='5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC';INF='63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082';CAT='BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F'}
$signer='0E68E3B06A37FF62454387597B7BB463242015CB'
$hw='ROOT\AudioCodec';$clsid='{81482BB3-3A83-46DF-92E9-39D0526A6FA1}';$name='DSDPCM (Sound-Device)'
$ordinaryPlayer='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
$ordinaryPlayerHash='C9B869BF1855D0D2D996307FBA1BE307A5571A9C8522B6C212547C3B42BADB56'
$ordinaryWavHash='EF00C741E5F70F6C59422CADDD885BECEB588D8892B6C1CF359BBAE5A2789CAA'
$fixedCaptureRoot='D:\SoundDeviceLab\STEP08_A06_Field'
$fixedCaptureRunId='A06-03_20261216-212517_dc0bd594'
$fixedCaptureJournalHash='DD0D19E51E0B68427B75F38516F118D4CA63D8FDA0E44BF93A28DDDC144F0A15'
$playbackOnlyDllHash='BE9E4C79EF35BE33B32BA37EB7736F44F93C02B64D00254291BF68C1719EC8CA'
$fixedCaptureDllHash='C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2'
$fixedCaptureExeHash='8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'
$cls="HKLM:\SOFTWARE\Classes\CLSID\$clsid";$asio="HKLM:\SOFTWARE\ASIO\$name"
$freq=[Diagnostics.Stopwatch]::Frequency
$adaptive=[bool]$AdaptiveStage4Tree
$ordinaryA0603=[bool]$OrdinaryA0603Tree
if($A0603Preferred32 -and $Case -cne 'A06-03-CaptureDll'){throw 'Preferred32 is only available for the existing capture DLL binding'}
if($Case -ceq 'A06-03-CaptureDll'){
 if(-not $ordinaryA0603 -or -not $A0603CaptureSupportTree -or [IO.Path]::GetFullPath($OutputRoot) -ine $fixedCaptureRoot){
  throw 'The capture DLL update requires the pinned ordinary playback installation'
 }
}elseif($A0603CaptureSupportTree){throw 'Capture support inputs require A06-03-CaptureDll'}
if($A0603PlaybackInstall -and (-not $ordinaryA0603 -or $Case -cne 'A06-03' -or $A0603AutoControl)){
 throw 'Playback installation is restricted to a new ordinary A06-03'
}
if($A0603AutoControl -and (-not $ordinaryA0603 -or $Case -cne 'A06-03' -or $OrdinaryA0603RecoveryPeriod)){
 throw 'Automatic controller is restricted to a new ordinary A06-03 run'
}
if($OrdinaryA0603RecoveryPeriod -and (-not $ordinaryA0603 -or $Case -cne 'Recover')){
 throw 'The endpoint-period recovery switch is restricted to ordinary Recover'
}
$d0Diagnostic=$Case -ceq 'Adaptive-D0-Diagnostic'
$adaptiveShared=$adaptive -and $Case -in 'Shared-App','Shared-Windows'
if(($Case -ceq 'Adaptive-Exclusive' -or $d0Diagnostic -or $AdaptiveFixedControl) -and -not $adaptive){throw 'Stage 4 inputs required'}
if($AdaptiveCheckOnly -and -not($adaptive -or $ordinaryA0603)){throw 'Pinned inputs required for the case preflight'}
if($ordinaryA0603){
 if($adaptive -or $OrdinaryShared -or $Case -notin 'A06-03','Recover','A06-03-CaptureDll'){throw 'Ordinary A06-03 inputs require an ordinary case'}
 if($Case -cne 'A06-03-CaptureDll' -and -not $AdaptiveCheckOnly -and -not $AdaptiveReceiptPointer){throw 'Full publication pointer required for ordinary A06-03'}
 $ordinary=$OrdinaryA0603Tree
 $dll=Join-Path $ordinary 'SoundDeviceAsio.dll'
 $wasObserver=Join-Path $ordinary 'PcmA06Natural30Test.exe'
 $asObserver=Join-Path $ordinary 'AppObserver.exe'
 $recoveryTester=Join-Path $ordinary 'RecoveryStep04Test.exe'
 if($A0603PlaybackInstall){
  $ordinaryHashes=@{SYS='4A766596493F84611DB9478E5455458C4C508D3ED0B1D9C804F85D648EC76075';INF='6FDE0D52EC0B9A53EADC63673CD8B8C0E8F820330E1CF84D8040F90D2DB0584A'}
 }
}
if($adaptive){
 if($OrdinaryShared -or $Case -notin 'A06-03','Adaptive-Exclusive','Adaptive-D0-Diagnostic','Shared-App','Shared-Windows','Recover'){throw 'Unsupported Stage 4 case'}
 if($AdaptiveFixedControl -and $Case -notin 'Adaptive-Exclusive','A06-03'){throw 'Stage 4 fixed control unavailable for this case'}
 $helpers=Join-Path $AdaptiveStage4Tree 'helpers'
 $inputs=Join-Path $AdaptiveStage4Tree 'inputs'
 $inputManifest=Join-Path $inputs 'Manifest.json'
 $inputBlob=& git.exe hash-object --no-filters -- $inputManifest
 if($LASTEXITCODE -or $inputBlob -cne '012b9d8c65a933a6bca181a8b81476c4ae5c5ca9'){throw 'Stage 4 input manifest blob mismatch'}
 $artifacts=Get-Content -LiteralPath $inputManifest -Raw|ConvertFrom-Json
 $kernel=if($adaptiveShared){'SharedAdaptive'}elseif($d0Diagnostic -or ($Case -ceq 'Adaptive-Exclusive' -and -not $AdaptiveFixedControl)){'ExclusiveAdaptive'}else{'ExclusiveFixed'}
 $asioVariant=if($AdaptiveFixedControl){'ASIO-OFF'}else{'ASIO-ON'}
 $ordinary=Join-Path $inputs $kernel
 $ordinaryHashes=@{}
 foreach($ext in 'SYS','INF'){$ordinaryHashes[$ext]=($artifacts|Where-Object Path -CEQ "$kernel/AudioCodec.$($ext.ToLowerInvariant())").SHA256}
 $dll=Join-Path $inputs "$asioVariant/SoundDeviceAsio.dll"
 $adaptiveDllHash=($artifacts|Where-Object Path -CEQ "$asioVariant/SoundDeviceAsio.dll").SHA256
 $wasObserver=Join-Path $helpers 'PcmA06Natural30Test.exe'
 $asObserver=Join-Path $helpers 'AppObserver.exe'
 $sharedProbe=Join-Path $helpers 'PcmSH02H32Test.exe'
 $exclusiveObserver=Join-Path $helpers 'PcmA06ExclusiveMatrixTest.exe'
  $asioMeasureHost=Join-Path $helpers 'MeasureHost.exe'
  $asioMeasureConsumer=Join-Path $helpers 'MeasureConsumer.exe'
 $recoveryTester=Join-Path $helpers 'RecoveryStep04Test.exe'
}
if($OrdinaryShared -and $Case -notin 'Shared-App','Shared-Windows'){throw '-OrdinaryShared applies only to the two shared cases'}
$useOrdinary=$adaptive -or $Case -ceq 'A06-03' -or $OrdinaryShared
Check-Inputs
if($d0Diagnostic){
 if(-not $AdaptiveCheckOnly -and -not $AdaptiveReceiptPointer){throw 'Stage 4 Full publication pointer required for Power observation'}
 . (Join-Path $PSScriptRoot 'Stage4PowerObservation.ps1')
 $wpr=Join-Path $env:windir 'System32\wpr.exe'
 $logman=Join-Path $env:windir 'System32\logman.exe'
 $xperf=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\Windows Performance Toolkit\xperf.exe'
 foreach($tool in @($wpr,$logman,$xperf)){if(-not(Test-Path -LiteralPath $tool -PathType Leaf)){throw "Missing Power observation tool: $tool"}}
}
if($AdaptiveCheckOnly){
 if($ordinaryA0603){Write-Host "PASS: fixed ordinary $Case runtime inputs pinned"}
 else{Write-Host "PASS: Stage 4 $Case runtime inputs pinned"}
 return
}
if($Case -ceq 'Preflight'){Write-Host 'PASS: pinned ordinary SYS/INF, signed trace SYS/INF/CAT, ASIO DLL, three observers, and rollback tester.';return}
if(-not [Environment]::Is64BitProcess){throw '64-bit PowerShell required'}
$principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
if($Case -cne 'A06-03-CaptureDll'){Initialize-RoleQuery}
$kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$signtool=Join-Path $kits 'bin\10.0.28000.0\x64\signtool.exe';$devcon=Join-Path $kits 'Tools\10.0.28000.0\x64\devcon.exe'
$seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
if($Case -cne 'A06-03-CaptureDll'){
 foreach($tool in @($signtool,$devcon,$seven)){if(-not(Test-Path -LiteralPath $tool -PathType Leaf)){throw "Missing existing tool: $tool"}}
}
$OutputRoot=[IO.Path]::GetFullPath($OutputRoot)
$runs=Join-Path $OutputRoot 'Runs'
$null=New-Item -ItemType Directory -Path $runs -Force
$journal=Join-Path $OutputRoot 'ActiveRecovery.json'
if($adaptive -or $ordinaryA0603){$null=New-Item -ItemType Directory -Path $baselineLab -Force}
$lock=[IO.File]::Open((Join-Path $baselineLab 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
if($Case -ceq 'A06-03-CaptureDll'){
 try{
  $run=Join-Path $runs $fixedCaptureRunId
  Install-A0603CaptureSupport (Join-Path $PSScriptRoot 'Invoke_STEP08_A0603LiveCapture.ps1')
 }finally{$lock.Dispose()}
 return
}
$script:j=$null;$script:madeAsio=$false;$script:madeCls=$false;$script:madeParent=$false
$script:wProcess=$null;$script:aProcess=$null;$script:d3Process=$null;$traceDir=''
$run=$null;$ev=$null;$failure=$null;$finish='NOT_STARTED'
$script:d0Trace=$null
$script:a0603WindowStarted=$false
$script:a0603WindowComplete=$false
$script:a0603TestPlayback=$null
$script:autoPlayerId=0
try{
 $instance=Adapter
 if($Case -ceq 'Recover'){
  $recovery=Get-Content -LiteralPath $journal -Raw|ConvertFrom-Json
  $run=[IO.Path]::GetFullPath([string]$recovery.Run)
  if(-not $run.StartsWith($runs.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -or
     $recovery.Rollback -ine (Join-Path $run 'Rollback') -or $recovery.Original.Instance -ine $instance){throw 'Recovery journal has an unexpected run path or adapter'}
  if($OrdinaryA0603RecoveryPeriod -and
     ((Split-Path -Leaf $run) -cne 'A06-03_20261216-195417_650f8656' -or
      $recovery.ExerciseCase -cne 'A06-03' -or $recovery.KernelVariant -cne 'Ordinary' -or -not $recovery.ActivationEnabled -or
      (Hash $journal) -cne '0C4F0703F90BA982ED1B0D9907AD3FD465722C30C087DD3084C84DDFA773128B')){
   throw 'Recovery hold: journal differs from the fixed recovery run'
  }
  $ev=Join-Path $run 'Evidence'
  $script:j=$recovery
  $script:madeAsio=[bool]$recovery.madeAsio;$script:madeCls=[bool]$recovery.madeCls;$script:madeParent=[bool]$recovery.madeParent
  if($ordinaryA0603 -and $recovery.A0603Recovery){
   if($recovery.ExerciseCase -cne 'A06-03' -or $recovery.KernelVariant -cne 'Ordinary' -or
      $recovery.A0603Recovery.Candidate.Instance -ine $instance -or
      [IO.Path]::GetFileName($recovery.A0603Recovery.RegisteredDll) -ine 'SoundDeviceAsio.dll'){
    throw 'Recovery journal has an unexpected ordinary A06-03 identity'
   }
   $dll=[string]$recovery.A0603Recovery.RegisteredDll
   if($script:madeCls -or $script:madeAsio){Check-Hash $dll (Get-A0603DllHash)}
  }
  if(Get-Process -Name AppObserver,PcmA06Natural30Test,D3Watch,PcmA06ExclusiveMatrixTest -ErrorAction SilentlyContinue){throw 'Recovery hold: close the previous run observers through their stop files before retrying'}
  Restore-Field
  $finish='RECOVERED'
 }else{
  foreach($directory in @($baselineLab,'D:\SoundDeviceLab',$OutputRoot)){
   $open=@(Get-ChildItem -LiteralPath $directory -Filter '*ActiveRecovery.json' -File -ErrorAction SilentlyContinue)
   $open+=@(Get-ChildItem -LiteralPath $directory -Directory -ErrorAction SilentlyContinue|ForEach-Object {
    Get-ChildItem -LiteralPath $_.FullName -Filter '*ActiveRecovery.json' -File -ErrorAction SilentlyContinue
   })
   if($open.Count){throw "Unresolved recovery journal: $($open[0].FullName)"}
  }
  $stamp=(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
  $run=Join-Path $runs ($Case+'_'+$stamp)
  $ev=Join-Path $run 'Evidence'
  $null=New-Item -ItemType Directory -Path $ev
  if($ordinaryA0603 -and -not $A0603PlaybackInstall){
   if(-not(Test-Path -LiteralPath $ordinaryPlayer -PathType Leaf)){throw 'The designated foobar2000-DarkOne executable is unavailable'}
   if($A0603AutoControl){
    Check-Hash $ordinaryPlayer $ordinaryPlayerHash
    Check-Hash $AdaptiveFixture $ordinaryWavHash
    $control=Get-Item -LiteralPath $A0603AutoControl
    if(-not $control.PSIsContainer -or ($control.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
       @(Get-ChildItem -LiteralPath $A0603AutoControl -Force).Count){
     throw 'Automatic controller directory must be newly created, empty and local'
    }
    New-A0603AutoRequest 'CONTROLLER_READY' 'Identify the designated stopped player and prepared WAV before any driver change.'
    while(-not(Read-A0603AutoConfirmation 'CONTROLLER_READY')){Start-Sleep -Milliseconds 250}
   }else{Assert-A0603InteractiveConsole}
  }
  $original=Binding $instance
  $endpoint=Probe 'OriginalEndpoint'
  $before=Read-Settings 'OriginalSettings' $endpoint
  if($Case -ceq 'RecoveryAudit'){
   if(-not $RecoveryReceipt){throw 'RecoveryAudit requires the RecoveryReceipt.json of a completed A06 recovery'}
   $receiptPath=(Resolve-Path -LiteralPath $RecoveryReceipt).Path
   if(-not $receiptPath.StartsWith($runs.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -or
      (Split-Path -Leaf $receiptPath) -cne 'RecoveryReceipt.json'){throw 'Receipt is outside the A06 run tree'}
   $restoration=Get-Content -LiteralPath $receiptPath -Raw|ConvertFrom-Json
   if($restoration.KernelVariant -cne 'Ordinary' -or -not(Same-Binding $original $restoration.Original) -or
      $before.Format -cne $restoration.Format){
    throw 'Recovery audit requires the matching ordinary restoration receipt and format'
   }
   foreach($role in $restoration.Defaults){
    if(@($before.Defaults|Where-Object {$_.Role -eq $role.Role -and $_.Id -ieq $role.Id}).Count -ne 1){
     throw 'Current role does not match the recovery receipt'
    }
   }
   Ask 'Start the restored ordinary app route with its original settings.'
   $note=Read-Host 'Enter after playback is active and note the app if helpful'
   $route=Read-Settings 'ActualAppRoute' $endpoint
   Ask 'Keep the approved incumbent active and request the competing playback route once. Record the actual API result if available.'
   $priority=Read-Host 'Enter after the second request and note the app/API outcome'
   $after=Read-Settings 'ExclusivePrioritySnapshots' $endpoint
   if(-not(Same-Binding $original (Binding $instance))){throw 'Recovery audit driver identity changed'}
   @{RecoveryReceiptSHA256=(Hash $receiptPath);Binding=$original;Route=$route;Priority=$after;Notes=@($note,$priority);
     Disposition='REVIEW_REQUIRED_ACTUAL_API_RESULT_SEPARATE'}|
    ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $ev 'RecoveryRuntimeAudit.json') -Encoding UTF8
   $finish='RECOVERY_RUNTIME_EVIDENCE_COLLECTED'
  }else{
   $expected=if($original.SYS -ceq $rollbackHashes.SYS){$rollbackHashes}elseif($original.SYS -ceq $protectedShared.SYS){$protectedShared}else{throw 'Installed baseline is outside the approved recovery set'}
   if($original.INF -cne $expected.INF -or $original.CAT -cne $expected.CAT -or $before.ActiveTarget.Count -or
     (Owner-Present) -or (Test-Path -LiteralPath $cls) -or (Test-Path -LiteralPath $asio)){throw 'Installed binding, endpoint idle or ASIO namespace prerequisite failed'}
   $boot=& bcdedit.exe /enum '{current}'
   if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing lab test-signing state not confirmed'}
   $rollback=Join-Path $run 'Rollback'
   $null=New-Item -ItemType Directory -Path $rollback
   foreach($ext in 'sys','inf','cat'){Copy-Item -LiteralPath (Join-Path $original.Store "AudioCodec.$ext") -Destination $rollback}
   Verify-Package $rollback $original 'OriginalRollback'
   if($adaptive){
    @{Case=$Case;Kernel=$kernel;KernelInputs=@($artifacts|Where-Object Path -CLike "$kernel/*");
      AsioInputs=if($Case -eq 'A06-03'){@($artifacts|Where-Object Path -CLike "$asioVariant/*")};
      QpcFrequency=$freq;OSBuild=(Get-CimInstance Win32_OperatingSystem).BuildNumber;
      ReferenceAt48000=32;WindowsRoute=$Case -eq 'Shared-Windows'}|
     ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $ev 'AdaptiveInputIdentity.json') -Encoding UTF8
   }elseif($ordinaryA0603){
    $kernelSource=if($A0603PlaybackInstall){'a26e9b6316d9adaa42a2628d2e94cf67ffe2aa43'}else{'40c1af2506a141348081195d11a6f4a7741f7967'}
    @{Case=$Case;KernelSource=$kernelSource;UnsignedSYS=$ordinaryHashes.SYS;
      INF=$ordinaryHashes.INF;AsioDLL=(Hash $dll);InputManifestSHA256=(Hash (Join-Path $ordinary 'Manifest.json'));
      QpcFrequency=$freq;ReferenceAt48000=32}|
     ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $ev 'OrdinaryA0603InputIdentity.json') -Encoding UTF8
   }
   $variant=if($adaptiveShared){'AdaptiveShared'}elseif($adaptive){$kernel}else{if($useOrdinary){'Ordinary'}else{'Trace'}}
   $candidate=if($useOrdinary){New-OrdinaryPackage}else{[pscustomobject]@{Path=$traced;SYS=$traceHashes.SYS;INF=$traceHashes.INF;CAT=$traceHashes.CAT}}
   Verify-Package $candidate.Path $candidate 'Candidate'
   $candidate|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $ev 'CandidatePackage.json') -Encoding UTF8
   Assert-CandidateInstallReady 'BeforeCandidateUpdate' $original $before $endpoint $instance
   if($adaptiveShared -or ($ordinaryA0603 -and -not $A0603PlaybackInstall)){
    if(-not $AdaptiveFixture -or -not(Test-Path -LiteralPath $AdaptiveFixture -PathType Leaf)){throw 'Generated Stage 4 PCM fixture required'}
    Copy-Item -LiteralPath $AdaptiveFixture -Destination (Join-Path $ev 'Stage4-48k-stereo.wav')
    @{SHA256=(Hash $AdaptiveFixture);Rate=48000;Channels=2;Encoding='PCM16'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $ev 'PlaybackFixture.json') -Encoding UTF8
   }
   if($d0Diagnostic){
    Start-D0Observation
    Assert-D0Budget
    $script:d0Trace.InstallRecheck='REJECTED_OR_UNVERIFIED'
    Write-D0Phase 'InstallRecheckStarted' $endpoint.Id
    Assert-CandidateInstallReady 'AfterTraceBeforeCandidateUpdate' $original $before $endpoint $instance
    $script:d0Trace.InstallRecheck='PASS'
    Write-D0Phase 'InstallRecheckPassed' $endpoint.Id
    Assert-D0Budget
   }
   $script:j=[pscustomobject]@{Run=$run;Original=$original;Before=$before;Rollback=$rollback;CandidateEndpoint=$endpoint;ExerciseCase=$Case;A0603Recovery=$null;
    KernelVariant=$variant;ActivationEnabled=$false;
    madeAsio=$false;madeCls=$false;madeParent=$false}
   Save-Journal
   if($d0Diagnostic){Write-D0Phase 'InstallRequest';$script:d0Trace.InstallAttempted=$true}
   $null=Run $devcon @('update',(Join-Path $candidate.Path 'AudioCodec.inf'),$hw) (Join-Path $ev 'CandidateUpdate.log')
   if($d0Diagnostic){Write-D0Phase 'InstallReturned';Assert-D0Budget}
   $want=[pscustomobject]@{Instance=$instance;SYS=$candidate.SYS;INF=$candidate.INF;CAT=$candidate.CAT}
   if($d0Diagnostic){$script:d0Trace.Target='BINDING_UNVERIFIED'}
   $null=Wait-Binding $want 'InstalledCandidate' -ObserveD0:$d0Diagnostic
   if($d0Diagnostic){Write-D0Phase 'BindingVerified';Assert-D0Budget;$script:d0Trace.Target='ENDPOINT_UNVERIFIED'}
   $endpoint=Probe 'CandidateEndpoint'
   if($d0Diagnostic){
    $script:d0Trace.Target='MATCHED'
    $script:d0Trace.Adapter=$instance
    $script:d0Trace.Endpoint=$endpoint
    Write-D0Phase 'EndpointVerified' $endpoint.Id
    Assert-D0Budget
   }
   $script:j.CandidateEndpoint=$endpoint
   if($A0603PlaybackInstall){
    $packageDll=Join-Path $run 'SoundDeviceAsio.dll'
    Copy-Item -LiteralPath $dll -Destination $packageDll
    Check-Hash $packageDll (Get-A0603DllHash)
    $dll=$packageDll
   }
   if($ordinaryA0603){$script:j.A0603Recovery=[pscustomobject]@{Candidate=$want;RegisteredDll=$dll;PlaybackOnly=[bool]$A0603PlaybackInstall}}
   Save-Journal
   if($adaptiveShared){
    if((Read-Settings 'SharedCandidateBeforePlayback' $endpoint).ActiveTarget.Count -or (Owner-Present)){throw 'Shared candidate endpoint is active'}
   }else{
    if($d0Diagnostic){Write-D0Phase 'D3Query' $endpoint.Id}
    try{
     $periodRead=$true
     if($ordinaryA0603 -and $Case -ceq 'A06-03'){
      $periodRead=Save-A0603EndpointPeriod $endpoint.Id (Join-Path $ev 'PostInstallEndpointPeriod.json')
     }
     $state=Query-D3 -EvidencePath (Join-Path $ev 'PostInstallD3.json') -AllowOfflineSnapshot:$A0603PlaybackInstall
     if($state.Active -or $state.Running -or $state.Revoked){throw 'Candidate not idle before ASIO registration'}
     if(-not $periodRead){throw 'Candidate endpoint period query failed before ASIO registration'}
     if($d0Diagnostic){$script:d0Trace.Gate='PASS'}
    }catch{
     if($d0Diagnostic){$script:d0Trace.Gate='REJECTED_OR_QUERY_ERROR'}
     throw
    }finally{
     if($d0Diagnostic){Write-D0Phase 'D3Decision' $endpoint.Id}
    }
   }
   if($d0Diagnostic){
    Assert-D0Budget
    $finish='POWER_OBSERVATION_ONLY'
   }else{
    if($Case -notin 'Shared-App','Shared-Windows','Adaptive-Exclusive'){Register-Candidate}
    $script:j.ActivationEnabled=$true
    Save-Journal
    if($A0603PlaybackInstall){
     if((Get-ItemProperty -LiteralPath $asio).CLSID -ine $clsid -or
        (Get-Item -LiteralPath "$cls\InprocServer32").GetValue('') -ine $dll){
      throw 'Installed ASIO registration identity differs'
     }
     [ordered]@{RunId=(Split-Path -Leaf $run);Binding=$want;AsioOutput="ASIO+DSD : $name";DllSHA256=(Hash $dll);
      Playback='NOT_RUN';Capture='NOT_RUN'}|ConvertTo-Json -Depth 5|
      Set-Content -LiteralPath (Join-Path $ev 'PlaybackInstallReceipt.json') -Encoding UTF8
     $finish='INSTALLED_FOR_PLAYBACK'
    }else{
     Capture-Trial
     $finish='WINDOW_OBSERVED_REVIEW_REQUIRED'
    }
   }
  }
 }
}catch{
 $failure=$_.Exception.Message
 if($script:a0603WindowStarted -and -not $script:a0603WindowComplete){$finish='WINDOW_INCOMPLETE'}
 Write-Warning $failure
}finally{
 if($ordinaryA0603 -and -not $A0603PlaybackInstall -and $Case -ceq 'A06-03' -and $script:j -and $script:j.ActivationEnabled){
  try{Stop-A0603TestPlayback}catch{$failure=(@($failure,$_.Exception.Message)|Where-Object {$_}) -join ' / ';Write-Warning $failure}
 }
 if($script:d0Trace){
  try{Stop-D0Observation}catch{$failure=(@($failure,$_.Exception.Message)|Where-Object {$_}) -join ' / ';Write-Warning $failure}
 }
 if($script:j -and $Case -cne 'Recover' -and $finish -cne 'INSTALLED_FOR_PLAYBACK'){
  if($script:d0Trace){try{Write-D0Phase 'RollbackBegin'}catch{$script:d0Trace.Issues+='ROLLBACK_BEGIN_MARK_FAILED'}}
  try{Restore-Field}catch{$failure=(@($failure,$_.Exception.Message)|Where-Object {$_}) -join ' / ';Write-Warning $failure}
  if($script:d0Trace){try{Write-D0Phase 'RollbackAttemptFinished'}catch{$script:d0Trace.Issues+='ROLLBACK_END_MARK_FAILED'}}
 }
 if($script:d0Trace){
  try{Complete-D0Observation}catch{$failure=(@($failure,$_.Exception.Message)|Where-Object {$_}) -join ' / ';Write-Warning $failure}
 }
 try{Stop-Observers $Case;Stop-Trace}catch{$failure=(@($failure,$_.Exception.Message)|Where-Object {$_}) -join ' / ';Write-Warning $failure}
 try{
  if($ev){
   @{Case=$Case;Disposition=$finish;Error=$failure;ActiveRecoveryJournal=(Test-Path -LiteralPath $journal)}|
    ConvertTo-Json|Set-Content -LiteralPath (Join-Path $ev 'RunStatus.json') -Encoding UTF8
   if(-not $A0603PlaybackInstall){Archive-Field}
  }
 }finally{$lock.Dispose()}
}
if($failure){throw ('{0} incomplete: {1}' -f $Case,$failure)}
if($A0603PlaybackInstall -and $finish -ceq 'INSTALLED_FOR_PLAYBACK'){
 Write-Host "INSTALL=PASS RUN_ID=$(Split-Path -Leaf $run) OUTPUT=ASIO+DSD : $name"
 Write-Host "INSTALL_RECEIPT=$(Join-Path $ev 'PlaybackInstallReceipt.json')"
}
