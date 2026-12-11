# R6.4: exact R5.2 driver/R6.3 tester; bounded CPU+Power WPR observation; no build/sign.
[CmdletBinding()]
param([switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,[switch]$ConfirmYouTubeOnSeparateOutput)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmYouTubeOnSeparateOutput)){throw 'All confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='7b933bdb447f37055ef82d9d49b01ed0c0976ecb'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='517c6722aa15cd9c2731ca085bd98c90263e6b01'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$newSys='B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70'
$newInfHash='96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95'
$newCatHash='BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43'
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_R64_Trace52_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(52);$durationPlan=@(10);$priorityPlan=@('NORMAL')
$traceName='SoundDeviceR64_'+[guid]::NewGuid().ToString('N');$traceAttempted=$false;$traceState='NOT_STARTED'
$traceDir=$work+'_SystemTrace';$traceEtl=Join-Path $traceDir 'CPU_Power.etl'
$lowest=0;$passedSeconds=0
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
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_R64_Trace52.ps1')
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 if($drive.AvailableFreeSpace -lt 6GB){throw 'At least 6 GiB free required for raw trace evidence'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if((Get-Date).AddMinutes(30) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer/trust insufficient; no trust change'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 AssertIdentity $priorSys $oldInfHash 'Before'
 $priorRun=Join-Path $root 'STEP07_R63_Load52_20261211-135444_5ba3702b'
 $buildIdentity=Join-Path $priorRun 'BuildIdentity.json'
 if((Hash $buildIdentity) -ne '647412ECFD5484D7763595E72CF0916F6E780D9253404DF67D0B72951B697461'){throw 'Prior build identity changed'}
 Copy-Item -LiteralPath $buildIdentity -Destination (Join-Path $work 'PriorBuildIdentity.json')
 $priorStatus=Join-Path $priorRun 'RunStatus.json'
 if((Hash $priorStatus) -ne '583C1B30FD8C8B531C69B1481504528B3D2C4B66088A06929E6A525CCCFB99ED'){throw 'Prior R6.3 result identity mismatch'}
 Copy-Item -LiteralPath $priorStatus -Destination (Join-Path $work 'PriorRunStatus.json')
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($priorSys,$oldInfHash,$oldCatHash)
 CopyExactPackage (Join-Path $priorRun 'Diagnostic') $package @($newSys,$newInfHash,$newCatHash)
 PackageVerify $rollbackCopy 'Rollback'
 PackageVerify $package 'Diagnostic'
 $phase='USER_REUSE'
 $exe=Join-Path $work 'PcmStep04Test.exe'
 $testerHash='35E525C96967A8636B6D7E326CF155637661C8FFEC776758AB1CDEDC8870976C'
 Copy-Item -LiteralPath (Join-Path $priorRun 'PcmStep04Test.exe') -Destination $exe
 if((Hash $exe) -cne $testerHash){throw 'Frozen R6.3 tester identity mismatch'}
 $sourceEvidence=Join-Path $priorRun 'SourceBlobs.csv'
 if((Hash $sourceEvidence) -cne '9125F31D1C1CE783CBB1D3CC32889EF33C06F5B2566107001643C843ED1EBD53'){throw 'Frozen R6.3 tester source evidence mismatch'}
 Copy-Item -LiteralPath $sourceEvidence -Destination (Join-Path $work 'SourceBlobs.csv')
 Write-Host 'EXACT_DRIVER_AND_TESTER_REUSED=True DRIVER_BUILD=False USER_BUILD=False SIGN=False'
 @{DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;DriverBuildPerformed=$false;DriverSigningPerformed=$false;UserBuildPerformed=$false;UserBinaryReused=$true;SourceEvidenceSHA256=(Hash $sourceEvidence)}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 $rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Format='48000/16/16/PCM/stereo';FramePlan=$framePlan;Mode='exclusive/event';SecondsPerStage=$durationPlan;PlannedTrials=1;ReceiverPriorityPlan=$priorityPlan;ClockPolicy='10s WPR CPU+Power memory trace; exact R5.2 driver/R6.3 tester; no performance approval';DescentGate='Exact negotiation, PCM continuity and valid diagnostic evidence';OtherAudioStoppedConfirmed=$false;YouTubeSeparateOutputConfirmed=$true;YouTubeOutput='Acer X34 P (AMD High Definition Audio Device, DisplayPort)';Load='Separate output; requested continuous same video without deliberate seeking/tab switching; external load uncontrolled';SyntheticDiagnostic=$true;ReceiverCredits=7;ReceiverMMCSS='Pro Audio';DSD512Concurrent=$false}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 $phase='WPR_PREFLIGHT'
 $wprCmd=Get-Command wpr.exe -ErrorAction SilentlyContinue
 $wpr=if($wprCmd){$wprCmd.Source}else{Join-Path $kits 'Windows Performance Toolkit\wpr.exe'}
 if(-not(Test-Path -LiteralPath $wpr -PathType Leaf)){throw 'Existing WPR unavailable; no installation or driver update'}
 Checked $wpr @('-profiles') (Join-Path $work 'WprProfiles.log')
 Checked $wpr @('-profiledetails','CPU+Power') (Join-Path $work 'WprProfileDetails.log')
 New-Item -ItemType Directory -Path $traceDir|Out-Null
 $phase='UPDATE'
 AssertIdentity $priorSys $oldInfHash 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;PriorSys=$priorSys;PriorInf=$oldInfHash;PriorCat=$oldCatHash;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $null=Probe 'DiagnosticEndpoint'
 foreach($frames in $framePlan){
  for($i=1;$i -le $durationPlan.Count;$i++){
   $seconds=$durationPlan[$i-1]
   $priority=$priorityPlan[$i-1]
   $label="F"+$frames+"_T"+$i+"_"+$priority
   $phase=$label;++$attempted
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $label
   Write-Host "FRAMES=$frames TRIAL=$i/$($durationPlan.Count) PRIORITY=$priority SECONDS=$seconds INTERACTIVE_LOAD=True"
   $savedPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
   try{
    [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$priority,'Process')
    $traceAttempted=$true;$traceState='START_ATTEMPTED'
    Checked $wpr @('-start','CPU','-start','Power','-instancename',$traceName) (Join-Path $work 'WprStart.log')
    $traceState='RECORDING'
    $anchorBefore=[pscustomobject]@{Utc=[DateTime]::UtcNow.ToString('o');Qpc=[Diagnostics.Stopwatch]::GetTimestamp();Frequency=[Diagnostics.Stopwatch]::Frequency}
    $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,'48000','16','16','1',"$seconds",'0',"$frames") (Join-Path $work ($label+'_Console.log'))
    $anchorAfter=[pscustomobject]@{Utc=[DateTime]::UtcNow.ToString('o');Qpc=[Diagnostics.Stopwatch]::GetTimestamp();Frequency=[Diagnostics.Stopwatch]::Frequency}
    @{Before=$anchorBefore;After=$anchorAfter;Note='Brackets only; use ETL clock metadata for precise correlation'}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $work 'QpcBrackets.json') -Encoding UTF8
   }finally{
    [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$savedPriority,'Process')
    if($traceState -eq 'RECORDING'){
     try{
      $null=Logged $wpr @('-status','collectors','-instancename',$traceName) (Join-Path $work 'WprStatus.log')
      Checked $wpr @('-stop',$traceEtl,'R64 fixed52 observation','-skipPdbGen','-instancename',$traceName) (Join-Path $work 'WprStop.log')
      if(-not(Test-Path -LiteralPath $traceEtl -PathType Leaf)){throw 'WPR output missing'}
      $traceState='SAVED_UNVERIFIED';$traceAttempted=$false
     }catch{
      $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'WprFailure.txt') -Encoding UTF8
      $traceState='HOLD'
     }
    }
   }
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
    $pcmPass=($rc -eq 0 -and $lines -ccontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS')
   }
   $boundary=Join-Path $dir 'Boundary.csv'
   $rows=@()
   if(Test-Path -LiteralPath $boundary -PathType Leaf){$rows=@(Import-Csv -LiteralPath $boundary)}
   $faults=@($rows|Where-Object {$_.branch -eq '13'}).Count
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
   if(Test-Path -LiteralPath $trialContext -PathType Leaf){$ctx=Get-Content -LiteralPath $trialContext;$loadOk=($ctx -ccontains 'load_threads=0' -and $ctx -ccontains 'resource_counters_valid=1')}
   $diagnosticSeen=($notifySeen -and $slotSeen -and $schedulingOk -and $loadOk)
   $clockRows=@()
   $clockPath=Join-Path $dir 'Clock.csv'
   if(Test-Path -LiteralPath $clockPath -PathType Leaf){$clockRows=@(Import-Csv -LiteralPath $clockPath)}
   $clock=$null
   if($clockRows.Count -eq 1){$clock=$clockRows[0]}
   $clockMeasured=($null -ne $clock -and $clock.frames -eq "$frames" -and $clock.seconds -eq "$seconds" -and $clock.measurement_status -ceq 'MEASURED')
   $pass=($negotiated -eq $frames -and $pcmPass -and $diagnosticSeen -and $faults -eq 0 -and $clockMeasured)
   $trials.Add([pscustomobject]@{Frames=$frames;Trial=$i;ReceiverPriority=$priority;SecondsTarget=$seconds;NegotiatedFrames=$negotiated;TestExit=$rc;PcmGate=$pcmPass;ClockMeasured=$clockMeasured;MeasurementStatus=$clock.measurement_status;EffectiveHz=$clock.effective_rate_hz;DriftMs=$clock.drift_ms;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;GapsOver2T=$clock.gaps_over_2T;Branch13=$faults;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;LastSampledLeadMs=$leadLastMs;Branch58=$guardRows.Count;ConsumerSchedulingConfirmed=$schedulingOk;DiagnosticEventsPresent=$diagnosticSeen;SlotObservationsPresent=$slotSeen;Pass=$pass})
   $trials|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'Trials.csv')
   AssertIdentity $newSys $newInfHash ("After_"+$label)
   Write-Host "FRAMES=$frames TRIAL=$i PCM=$pcmPass CLOCK_MEASURED=$clockMeasured BRANCH53=$recoveries BRANCH54=$spacing BRANCH55=$($repayments.Count) REPAID_MS=$repayMs BRANCH56=$($rebaseRows.Count) ADDED56_MS=$rebaseMs BRANCH57=$($leadRows.Count) LEAD_MS=$leadLastMs BRANCH58=$($guardRows.Count) PASS=$pass"
   if(-not $pass){
    if($negotiated -ne $frames){throw "Negotiation not confirmed for $frames frames; stop descent"}
    if(-not $pcmPass){throw "PCM failure at $label; stop descent"}
    throw "Diagnostic gate not met at $label; stop descent"
   }
   ++$completed;$passedSeconds+=$seconds
  }
  $lowest=$frames
  Write-Host "STAGE_PASS=$frames LOWEST_PCM_SCREENED_FRAMES=$lowest"
 }
 $phase='TRACE_SCREEN_RECORDED';$code=0
 if($traceState -ne 'SAVED_UNVERIFIED'){$code=2;Write-Warning 'System trace capture HOLD; PCM gate remains separate'}
 Write-Host 'PCM_AND_CLOCK_EVIDENCE_RECORDED (R6.4 diagnostic trace only; performance approval separate)'
}catch{
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 if($traceAttempted){
  try{$cancelCode=Logged $wpr @('-cancel','-instancename',$traceName) (Join-Path $work 'WprCancel.log');if($cancelCode -ne 0){$traceState='CLEANUP_HOLD';$code=2}else{$traceState='CANCELLED_HOLD'}}catch{$traceState='CLEANUP_HOLD';$code=2}
 }
 if($updateAttempted){
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Recovery adapter ownership unconfirmed'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $oldCatHash){throw 'Recovery package changed'}
   $already=$false
   try{AssertIdentity $priorSys $oldInfHash 'AlreadyOriginal';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $priorSys $oldInfHash 'Restored'
   }
   AssertIdentity $priorSys $oldInfHash 'FinalOriginal'
   $recovery='DRIVER_FILE_RESTORED_ENDPOINT_HOLD'
   if((Hash $exe) -ne $testerHash){throw 'Endpoint probe binary changed'}
   $null=Probe 'RestoredEndpoint'
   $recovery='ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED'
  }catch{
   if($recovery -ne 'DRIVER_FILE_RESTORED_ENDPOINT_HOLD'){$recovery='HOLD'}
   $code=2
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced reboot/removal or registry change"
  }
 }
 if($traceState -eq 'SAVED_UNVERIFIED'){
  try{
   $xperfCmd=Get-Command xperf.exe -ErrorAction SilentlyContinue
   $xperf=if($xperfCmd){$xperfCmd.Source}else{Join-Path $kits 'Windows Performance Toolkit\xperf.exe'}
   $statsCode=$null;$switchCode=$null
   if(Test-Path -LiteralPath $xperf -PathType Leaf){
    $statsCode=Logged $xperf @('-i',$traceEtl,'-o',(Join-Path $traceDir 'TraceStats.txt'),'-a','tracestats') (Join-Path $traceDir 'TraceStats.log')
    $switchCode=Logged $xperf @('-i',$traceEtl,'-o',(Join-Path $traceDir 'ContextSwitch.txt'),'-a','cswitch','-process','-thread') (Join-Path $traceDir 'ContextSwitch.log')
   }
   @{TracePath=$traceEtl;Bytes=(Get-Item -LiteralPath $traceEtl).Length;SHA256=(Hash $traceEtl);TraceStatsExit=$statsCode;ContextSwitchExit=$switchCode;TraceValidity='HOLD pending event-loss, coverage and alignment review';Privacy='System trace and exports retained separately; review before sharing'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'SystemTraceIdentity.json') -Encoding UTF8
   Write-Host "SYSTEM_TRACE_LOCAL=$traceDir"
  }catch{$_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'TraceExportFailure.txt') -Encoding UTF8;$traceState='EXPORT_HOLD';$code=2}
 }
 @{Phase=$phase;ExitCode=$code;WprState=$traceState;WprInstance=$traceName;PlannedTrials=1;ReceiverPriorityPlan=$priorityPlan;AttemptedTrials=$attempted;PassedTrials=$completed;FramePlan=$framePlan;SecondsPerStage=$durationPlan;LowestPcmScreenedFrames=$lowest;PassedSignalSeconds=$passedSeconds;DiagnosticSource=$sourceSha;TesterSource=$testerSource;PriorSource=$priorSource;UserBuildPerformed=$built;DriverBuildPerformed=$false;DriverSigningPerformed=$false;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;YouTubeTestPerformed=($attempted -gt 0);YouTubeSeparateOutputConfirmed=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
 $manifest=Join-Path $work 'FileHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 }|Export-Csv -NoTypeInformation -LiteralPath $manifest
 try{
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip=$work+'.zip'
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $zip)"
 }catch{$code=2;Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $($_.Exception.Message)"}
 Write-Host "STEP07_R64_TRACE52_EXIT=$code PASSED=$completed/1 LOWEST_PCM_SCREENED_FRAMES=$lowest RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
