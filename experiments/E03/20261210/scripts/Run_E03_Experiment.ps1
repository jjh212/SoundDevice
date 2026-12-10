# E03 field experiment controller. Reuses verified package and frozen tester.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-fA-F]{40}$')][string]$Revision,
 [Parameter(Mandatory=$true)][switch]$ConfirmIsolatedTestHostAndRecovery,
 [Parameter(Mandatory=$true)][switch]$ConfirmE02EquivalentIdleAndOptimal,
 [string]$Preparation=(Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\E03_Preparation_20261210-145026'),
 [string]$SourceRoot=''
)
$ErrorActionPreference='Stop'
if(-not $ConfirmIsolatedTestHostAndRecovery -or -not $ConfirmE02EquivalentIdleAndOptimal){throw 'Isolated host/recovery and E02-equivalent idle/Optimal condition required'}
$p=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
$frozen='7747bda8dc5c2c42958f9a85456f3fd719532aed'
$originalHash='1BBC9A054D01DCE5C04172591AAFF9857F8291DFD8CCD18E97BC9E3FEEC2FD31'
$instance='ROOT\CABLELOOM\0001'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
if(-not (Test-Path -LiteralPath $root -PathType Container)){throw 'Existing lab directory missing'}
$work=Join-Path $root ('E03_Experiment_'+(Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $work | Out-Null
$work=(Resolve-Path -LiteralPath $work).Path
Write-Host "RESULT_FOLDER=$work"
$ownedSession=$null;$cleanupTool=$null;$code=2;$phase='INITIAL';$testExit=$null
$contractDecision='NOT_REACHED';$safeFrames=$null;$lastVerdict=$null;$cleanupStatus='NOT_NEEDED'
function Invoke-Child([string]$file,[string[]]$arguments,[string]$log){
 $saved=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $file @arguments 2>&1 | Tee-Object -FilePath $log | Out-Host
  return [int]$LASTEXITCODE
 }finally{$ErrorActionPreference=$saved}
}
function Check-Blob([string]$path,[string]$expected){
 $actual=& git hash-object --no-filters $path
 if($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne $expected){throw "Git blob mismatch: $path"}
}
function PnpProp([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
function Service-Path([string]$path){
 $path=$path.Trim('"')
 if($path.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$path=Join-Path $env:windir $path.Substring(12)}
 elseif($path.StartsWith('\??\')){$path=$path.Substring(4)}
 elseif($path.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$path=Join-Path $env:windir $path}
 return $path
}
function Assert-Identity([string]$session,[string]$expectedSys){
 $s=Get-Content -LiteralPath (Join-Path $session 'InstallationState.json') -Raw | ConvertFrom-Json
 $e=Get-Content -LiteralPath (Join-Path $session 'EndpointIdentity.json') -Raw | ConvertFrom-Json
 if($s.FrozenCommonSha -ne $frozen -or $s.InstanceId -ine $instance -or -not $s.AbsenceConfirmed -or -not $s.AddAttempted -or $s.Cleanup -ne 'PENDING' -or $s.Phase -ne 'QUERY_COMPLETE' -or $s.PackageSysSHA256 -ne $expectedSys -or $s.PublishedInf -notmatch '^oem[0-9]+\.inf$' -or $s.EndpointId -ine $e.Endpoint.EndpointId -or $e.InstalledFileSHA256 -ne $expectedSys){throw 'Session ownership or identity evidence mismatch'}
 $dev=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='Cableloom'")
 if($dev.Status -ne 'OK' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or @(PnpProp $instance 'DEVPKEY_Device_HardwareIds') -inotcontains 'ROOT\Cableloom' -or (PnpProp $instance 'DEVPKEY_Device_Service') -ine 'Cableloom' -or (PnpProp $instance 'DEVPKEY_Device_DriverInfPath') -ine $s.PublishedInf -or "$(PnpProp $instance 'DEVPKEY_Device_LocationInfo')" -ne '1'){throw 'Current E03 device binding mismatch'}
 $inf=Join-Path "$env:windir\INF" $s.PublishedInf
 if((Get-FileHash -LiteralPath $inf -Algorithm SHA256).Hash -ne '423FB37779B3AC5BF0689D54A82BAABBF51F117F790314D87F881F8FA621F225'){throw 'Current INF hash mismatch'}
 $binary=Service-Path ([string]$svc[0].PathName)
 if($binary -ine $e.ServiceBinaryPath -or (Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash -ne $expectedSys){throw 'Current service binary mismatch'}
 $resolver=Join-Path $session 'ResolveEndpoint.exe'
 if(-not(Test-Path -LiteralPath $resolver -PathType Leaf)){throw 'No topology identity helper in session'}
 $lines=@(& $resolver)
 if($LASTEXITCODE -ne 0){throw 'Current topology enumeration failed'}
 $lines | Set-Content -LiteralPath (Join-Path $work ('EndpointRecheck_'+[guid]::NewGuid().ToString('N')+'.txt')) -Encoding UTF8
 $rows=@($lines | ConvertFrom-Csv -Delimiter '|')
 $owned=@($rows | Where-Object {$_.State -eq '1' -and $_.HRESULT -eq '0' -and $_.AdapterInstance -ieq $instance})
 if($owned.Count -ne 1 -or $owned[0].EndpointId -ine $s.EndpointId -or $owned[0].FilterId -ine $e.Endpoint.FilterId){throw 'Current connected filter/adapter identity mismatch'}
 $q=@(Get-ChildItem -LiteralPath $session -Directory -Filter 'PCM_E03_query_*')
 if($q.Count -ne 1){throw 'Query evidence missing or ambiguous'}
 $c=@(Import-Csv -LiteralPath (Join-Path $q[0].FullName 'Contract.csv'))
 if($c.Count -ne 1 -or [long]$c[0].minimum_100ns -le 0 -or [long]$c[0].minimum_100ns -ne [long]$s.Minimum100ns -or [long]$c[0].default_100ns -ne [long]$s.Default100ns){throw 'Contract record mismatch'}
 Write-Host "DRIVER_FILE_IDENTITY=FILE_HASH_MATCH SYS=$expectedSys INF=$($s.PublishedInf) ENDPOINT=$($s.EndpointId)"
 return $s
}
try{
 $phase='TOOLS'
 $tools=Join-Path $work 'Scripts';New-Item -ItemType Directory -Path $tools | Out-Null
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $tools 'Run_E03_Experiment.ps1')
 $base="https://raw.githubusercontent.com/jjh212/SoundDevice/$Revision/experiments/E03/20261210/scripts"
 $hashes=@{'Install_E03_Experiment.ps1'='e81121161fdbbe9df9467a40aa1d59a5ed923f66';'Build_E03_1ms.ps1'='598f02bb6f4c11e3bcca888fd3c50799e8517e28'}
 foreach($name in $hashes.Keys){
  $dest=Join-Path $tools $name
  Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $dest
  Check-Blob $dest $hashes[$name]
 }
 $install=Join-Path $tools 'Install_E03_Experiment.ps1'
 $cleanupTool=$install
 $power=& powercfg.exe /getactivescheme
 if($LASTEXITCODE -ne 0 -or ($power -join ' ') -notmatch '381b4222-f694-41f0-9685-ff5bb260df2e'){throw 'Balanced not confirmed; no change'}
 $power | Set-Content -LiteralPath (Join-Path $work 'PowerCondition.txt') -Encoding UTF8
 $os=Get-CimInstance Win32_OperatingSystem
 @{Revision=$Revision;FrozenCommonSha=$frozen;OSBuild=$os.BuildNumber;OSArchitecture=$os.OSArchitecture;PowerOverlay='Optimal, designer confirmed';Idle='E02 equivalent, designer confirmed';IsolatedRecoveryConfirmed=$true;Invocation=$MyInvocation.Line;SelfBlob=(& git hash-object --no-filters $PSCommandPath)} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'ExperimentIdentity.json') -Encoding UTF8
 $phase='ORIGINAL_INSTALL_OR_RESUME'
 $current=@(Get-PnpDevice -ErrorAction Stop | Where-Object {$_.InstanceId -like 'ROOT\CABLELOOM\*'})
 if($current.Count){
  if($current.Count -ne 1 -or $current[0].InstanceId -ine $instance){throw 'Unowned/ambiguous existing Cableloom devices'}
  # Reuse the prior field query only when its exact installed identity can be proved.
  $candidates=@(foreach($d in @(Get-ChildItem -LiteralPath $root -Directory -Filter 'E03_FieldQuery_*')){
   try{ $s=Assert-Identity $d.FullName $originalHash; [pscustomobject]@{Path=$d.FullName;State=$s} }catch{Write-Host "PRIOR_SESSION_NOT_REUSABLE=$($d.Name): $($_.Exception.Message)"}
  })
  if($candidates.Count -ne 1){throw 'Existing E03 session not uniquely proved; no changes'}
  $ownedSession=$candidates[0].Path
  $state=$candidates[0].State
  $priorCopy=Join-Path $work 'OriginalField'
  Copy-Item -LiteralPath $ownedSession -Destination $priorCopy -Recurse
  Write-Host "PRIOR_QUERY_REUSED=$ownedSession"
 }else{
  $field=Join-Path $work 'OriginalField'
  $rc=Invoke-Child $install @('-ConfirmIsolatedTestHostAndRecovery','-Preparation',$Preparation,'-FieldWork',$field) (Join-Path $work 'OriginalField.log')
  if($rc -ne 0){
   $failedState=Join-Path $field 'InstallationState.json'
   if(Test-Path -LiteralPath $failedState){$fs=Get-Content -LiteralPath $failedState -Raw | ConvertFrom-Json;$cleanupStatus=$fs.Cleanup}
   throw "Original field install/query exit=$rc"
  }
  $ownedSession=$field
  $state=Assert-Identity $field $originalHash
 }
 $selectedHash=$originalHash
 $contractDecision='ORIGINAL_AT_OR_BELOW_1MS'
 if([long]$state.Minimum100ns -gt 10000){
  $phase='CONDITIONAL_1MS_BUILD'
  $contractDecision='ORIGINAL_ABOVE_1MS'
  $contractBuild=$work+'_ContractBuild'
  $args1=@('-Work',$contractBuild)
  if($SourceRoot){$args1+=@('-SourceRoot',$SourceRoot)}
  $rc=Invoke-Child (Join-Path $tools 'Build_E03_1ms.ps1') $args1 (Join-Path $work 'ContractBuild.log')
  if(Test-Path -LiteralPath $contractBuild){
   $be=Join-Path $work 'ContractBuildEvidence';New-Item -ItemType Directory -Path $be | Out-Null
   Get-ChildItem -LiteralPath $contractBuild -File | Where-Object {$_.Extension -in @('.log','.csv','.json','.txt')} | Copy-Item -Destination $be
  }
  if($rc -eq 0){
   $manifest=Join-Path $contractBuild 'FileHashes.csv'
   $sysRow=@(Import-Csv -LiteralPath $manifest | Where-Object {$_.RelativePath -ieq 'Package\cableloom.sys'})
   if($sysRow.Count -ne 1 -or $sysRow[0].SHA256 -notmatch '^[0-9A-Fa-f]{64}$'){throw '1ms SYS manifest invalid'}
   $phase='REPLACE_OWNED_ORIGINAL'
   $rc=Invoke-Child $install @('-Cleanup','-Session',$ownedSession) (Join-Path $work 'OriginalCleanup.log')
   if($rc -ne 0){throw "Original cleanup exit=$rc"}
   $ownedSession=$null
   $field=Join-Path $work 'ContractField'
   $rc=Invoke-Child $install @('-ConfirmIsolatedTestHostAndRecovery','-Preparation',$contractBuild,'-FieldWork',$field,'-ContractBuildManifest',$manifest) (Join-Path $work 'ContractField.log')
   if($rc -ne 0){
    $failedState=Join-Path $field 'InstallationState.json'
    if(Test-Path -LiteralPath $failedState){$fs=Get-Content -LiteralPath $failedState -Raw | ConvertFrom-Json;$cleanupStatus=$fs.Cleanup}
    throw "1ms field install/query exit=$rc; no unapproved retry"
   }
   $ownedSession=$field
   $selectedHash=$sysRow[0].SHA256
   $state=Assert-Identity $field $selectedHash
   $contractDecision=if([long]$state.Minimum100ns -le 10000){'1MS_CONFIRMED'}else{'1MS_DECLARED_BUT_REPORTED_ABOVE_1MS'}
  }else{
   # Original installed contract is unchanged. Attempt real 72-frame negotiation instead of stopping on the report alone.
   $contractDecision='1MS_BUILD_FAILED_ORIGINAL_RETAINED'
   $state=Assert-Identity $ownedSession $originalHash
  }
 }
 $phase='PCM_ACQUISITION'
 $state=Assert-Identity $ownedSession $selectedHash
 $common=Join-Path $ownedSession 'Common'
 Check-Blob (Join-Path $common 'Run_Common_Acquisition.ps1') '2a8e11ee75d1dfb626d7010ec2eedb8e30022603'
 Check-Blob (Join-Path $common 'SdLabTest_Common.cpp') '8b4e559cacd12172f71c41e67040060ad2e89852'
 Check-Blob (Join-Path $common 'E03.json') '0aa8eda990fa941cec515541926e834b9a8ec8eb'
 Write-Host "CONTRACT_DECISION=$contractDecision MINIMUM_100NS=$($state.Minimum100ns)"
 # The frozen runner compiles its run-local tester and records the actual 72-frame negotiation and descent.
 $testExit=Invoke-Child (Join-Path $common 'Run_Common_Acquisition.ps1') @('-CandidateConfig',(Join-Path $common 'E03.json'),'-EndpointId',$state.EndpointId,'-OutputRoot',$work,'-Mode','run','-ApproveMeasurement') (Join-Path $work 'MeasurementConsole.log')
 $runs=@(Get-ChildItem -LiteralPath $work -Directory -Filter 'PCM_E03_run_*')
 if($runs.Count -ne 1){throw "Missing/ambiguous PCM run; test exit=$testExit"}
 $v=Join-Path $runs[0].FullName 'Verdicts.csv'
 if(-not (Test-Path -LiteralPath $v)){throw "No verdict evidence; test exit=$testExit"}
 $verdicts=@(Import-Csv -LiteralPath $v)
 if($verdicts.Count -eq 0){throw 'No trials recorded'}
 $lastVerdict=$verdicts[-1].verdict
 $safeFrames=0
 foreach($g in @($verdicts | Group-Object frames)){
  if($g.Count -eq 4 -and @($g.Group | Where-Object verdict -eq 'PASS').Count -eq 4){$n=[int]$g.Name;if($safeFrames -eq 0 -or $n -lt $safeFrames){$safeFrames=$n}}
 }
 if($testExit -notin @(0,1)){throw "Frozen measurement execution error=$testExit"}
 $phase='MEASUREMENT_RECORDED'
 $code=0
 Write-Host "E03_SCREENED_FRAMES=$safeFrames LAST_VERDICT=$lastVerdict TEST_EXIT=$testExit"
}catch{
 $message=$_.Exception.Message
 Write-Warning "$phase : $message"
 $message | Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
}finally{
 if($ownedSession -and $cleanupTool){
  try{
   $rc=Invoke-Child $cleanupTool @('-Cleanup','-Session',$ownedSession) (Join-Path $work 'FinalCleanup.log')
   if($rc -ne 0){throw "Cleanup exit=$rc"}
   $cleanupStatus='REMOVED_CHECKED'
  }catch{
   $cleanupStatus='HOLD';$code=2
   Write-Warning "E03_CLEANUP_HOLD=$($_.Exception.Message)"
  }
 }
 @{Phase=$phase;ExitCode=$code;FrozenCommonSha=$frozen;Revision=$Revision;ContractDecision=$contractDecision;TestExit=$testExit;ScreenedFrames=$safeFrames;LastVerdict=$lastVerdict;Cleanup=$cleanupStatus;OwnedSession=$ownedSession;IndependentApproval=$false} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'ExperimentStatus.json') -Encoding UTF8
 $manifest=Join-Path $work 'ExperimentHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifest} | Sort-Object FullName | ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
 } | Export-Csv -NoTypeInformation -LiteralPath $manifest
 # Preserve actual measurement bytes, including failed/partial runs; local original is not a public release.
 try{
  $zip=$work+'.zip'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  Write-Host "MEASUREMENT_EVIDENCE_ZIP=$zip"
  Write-Host "MEASUREMENT_EVIDENCE_SHA256=$((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)"
 }catch{Write-Warning "ZIP_FAILED_LOCAL_RAW_RETAINED=$work : $($_.Exception.Message)";$code=2}
 Write-Host "EXPERIMENT_EXIT=$code PHASE=$phase TEST_EXIT=$testExit CLEANUP=$cleanupStatus RESULT_FOLDER=$work"
}
exit $code
