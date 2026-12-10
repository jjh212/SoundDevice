# SUB03: exact SUB01 signed package reuse; short PCM screen on negotiated frames.
[CmdletBinding()]
param([switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,[switch]$ConfirmYouTubeOnSeparateOutput)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmYouTubeOnSeparateOutput)){throw 'All confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='cd823a6ab37c3ca60fba4e5f122e4b097e2a93ac'
$r52Source='7b933bdb447f37055ef82d9d49b01ed0c0976ecb'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='ee09f33690a12d34523383a774398e9b899d177d'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$newSys='F0F54916A2ADE174FB70286543C0745F61E2FE21651D1980AC1AC63ACAE89A8B'
$newInfHash='2B7E6C209B94AF37E459FD179EA47DB5089F07FB7DE2370AC4ACC99C08E5E4D5'
$newCatHash='571F4C33596409EA2147509860D3D54A97482F2092E91BBEE8B3A66B7B2D71BD'
$compiled=$false;$signed=$false
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_SUB03_PCM_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(48,44,40,36)
$durationPlan=@(10)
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
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_SUB03_PCM.ps1')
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
 $priorRun=Join-Path $root 'STEP07_SUB02_Negotiation_20261211-034032_b8951dce'
 $buildIdentity=Join-Path $priorRun 'BuildIdentity.json'
 if((Hash $buildIdentity) -ne 'EC2C5B2D43C9B1D06B1C9FBE8E59450FD475CC5ACB21D7FCDB9D30423BC6F993'){throw 'Prior build identity changed'}
 Copy-Item -LiteralPath $buildIdentity -Destination (Join-Path $work 'PriorBuildIdentity.json')
 $priorStatus=Join-Path $priorRun 'RunStatus.json'
 if((Hash $priorStatus) -ne '43F11C8EAFF81FDC0424DC641DF21F23B57F6201E93286E2B248279A78AF42D6'){throw 'Prior SUB02 result identity mismatch'}
 Copy-Item -LiteralPath $priorStatus -Destination (Join-Path $work 'PriorRunStatus.json')
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($priorSys,$oldInfHash,$oldCatHash)
 CopyExactPackage (Join-Path $priorRun 'Diagnostic') $package @($newSys,$newInfHash,$newCatHash)
 PackageVerify $rollbackCopy 'Rollback'
 PackageVerify $package 'Diagnostic'
 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 $phase='USER_BUILD'
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 unavailable'}
 $srcRoot=Join-Path $work 'Source'
 $files=@(
 @{Path='product/e02/tools/PcmStep04Test.cpp';Blob='f2eb23f716e00014c3c10e03c61bc483e973bc5c'},
 @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed'},
 @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4'}
 )
 foreach($f in $files){
  $dest=Join-Path $srcRoot $f.Path
  New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force|Out-Null
  Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$testerSource+"/"+$f.Path) -OutFile $dest
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Blob){throw "Probe source mismatch: $($f.Path)"}
 }
 $files|ForEach-Object {[pscustomobject]$_}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $probePath=Join-Path $srcRoot 'product/e02/tools/PcmStep04Test.cpp'
 $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
 $vcBin=Join-Path $vs "VC\Tools\MSVC\$vcVersion\bin\Hostx64\x64"
 $exe=Join-Path $work 'PcmStep04Test.exe'
 $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64 -vcvars_ver=$vcVersion
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "$probePath" /Fe:"$exe" /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $work 'BuildUser.cmd'),$batch,[Text.Encoding]::Default)
 Push-Location $work
 try{Checked $env:ComSpec @('/d','/c','BuildUser.cmd') (Join-Path $work 'UserBuild.log')}finally{Pop-Location}
 $built=$true;$testerHash=Hash $exe
 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 $rollbackReady=$true
 @{Format='48000/16/16/PCM/stereo';FramePlan=$framePlan;SecondsPerStage=$durationPlan;Mode='exclusive/event';ContractHns=2500;Scope='Short PCM exactness and normal terminal screen; clock measurement only';YouTubeSeparateOutputConfirmed=$true;YouTubeOutput='Acer X34 P (AMD High Definition Audio Device, DisplayPort)';Load='Interactive browser/YouTube, operator-reported routing, uncontrolled';ReceiverCredits=7;ReceiverMMCSS='Pro Audio';DSD512Concurrent=$false;SyntheticDiagnostic=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 @{DiagnosticSource=$sourceSha;PriorSource=$priorSource;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$true;DriverBuildPerformed=$false;DriverSigningPerformed=$false;VCVersion=$vcVersion;CompilerSHA256=(Hash (Join-Path $vcBin 'cl.exe'));LinkerSHA256=(Hash (Join-Path $vcBin 'link.exe'));SyntheticTrace=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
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
   $label="F"+$frames+"_T"+$i
   $phase=$label;++$attempted
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $label
   Write-Host "FRAMES=$frames TRIAL=$i/$($durationPlan.Count) SECONDS=$seconds INTERACTIVE_LOAD=True"
   $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,'48000','16','16','1',"$seconds",'0',"$frames") (Join-Path $work ($label+'_Console.log'))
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
   if(Test-Path -LiteralPath $scheduling -PathType Leaf){$sl=Get-Content -LiteralPath $scheduling;$schedulingOk=($sl -ccontains 'actual_credits=7' -and $sl -ccontains 'receiver_mmcss_registered=1')}
   $diagnosticSeen=($notifySeen -and $slotSeen -and $schedulingOk)
   $clockRows=@()
   $clockPath=Join-Path $dir 'Clock.csv'
   if(Test-Path -LiteralPath $clockPath -PathType Leaf){$clockRows=@(Import-Csv -LiteralPath $clockPath)}
   $clock=$null
   if($clockRows.Count -eq 1){$clock=$clockRows[0]}
   $clockMeasured=($null -ne $clock -and $clock.frames -eq "$frames" -and $clock.seconds -eq "$seconds" -and $clock.measurement_status -ceq 'MEASURED')
   $pass=($negotiated -eq $frames -and $pcmPass -and $diagnosticSeen -and $faults -eq 0)
   $trials.Add([pscustomobject]@{Frames=$frames;Trial=$i;SecondsTarget=$seconds;NegotiatedFrames=$negotiated;TestExit=$rc;PcmGate=$pcmPass;ClockMeasured=$clockMeasured;MeasurementStatus=$clock.measurement_status;EffectiveHz=$clock.effective_rate_hz;DriftMs=$clock.drift_ms;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;GapsOver2T=$clock.gaps_over_2T;Branch13=$faults;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;LastSampledLeadMs=$leadLastMs;Branch58=$guardRows.Count;ConsumerSchedulingConfirmed=$schedulingOk;DiagnosticEventsPresent=$diagnosticSeen;SlotObservationsPresent=$slotSeen;Pass=$pass})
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
 $phase='DESCENT_RECORDED';$code=0
 Write-Host 'ALL_PCM_STAGES_PASS (SUB03 short screen only; performance approval separate)'
}catch{
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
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
 @{Phase=$phase;ExitCode=$code;PlannedTrials=4;AttemptedTrials=$attempted;PassedTrials=$completed;FramePlan=$framePlan;SecondsPerStage=$durationPlan;LowestPcmScreenedFrames=$lowest;PassedSignalSeconds=$passedSeconds;DiagnosticSource=$sourceSha;TesterSource=$testerSource;PriorSource=$priorSource;UserBuildPerformed=$built;DriverBuildPerformed=$false;DriverSigningPerformed=$false;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;PcmTestAttempted=($attempted -gt 0)}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
 Write-Host "STEP07_SUB03_EXIT=$code PASSED=$completed/4 LOWEST_PCM_SCREENED_FRAMES=$lowest RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
