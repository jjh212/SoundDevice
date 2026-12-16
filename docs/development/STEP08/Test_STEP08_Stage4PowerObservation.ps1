# Offline fixture. The field runner's live preflight and entry point are never invoked.
[CmdletBinding()]
param([string]$OutputRoot=(Join-Path $env:TEMP ('SDD0Test-'+[guid]::NewGuid().ToString('N').Substring(0,8))))
$ErrorActionPreference='Stop'
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
. (Join-Path $PSScriptRoot 'Stage4PowerObservation.ps1')
$tokens=$null;$errors=$null
$ast=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$tokens,[ref]$errors)
if($errors){throw ($errors|Out-String)}
foreach($name in 'Atomic','Hash','Archive-Field','Same-Binding','Assert-CandidateInstallReady'){
 $node=$ast.Find({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$true)
 . ([scriptblock]::Create($node.Extent.Text))
}
$entry=$ast.Find({
 param($n) $n -is [Management.Automation.Language.IfStatementAst] -and
 $n.Clauses[0].Item1.Extent.Text -ceq '$d0Diagnostic' -and $n.Extent.Text.Contains('Start-D0Observation') -and
 $n.Extent.Text.Contains("'AfterTraceBeforeCandidateUpdate'")
},$true)
if(-not $entry){throw 'Diagnostic install block not found'}
$sequence=@($entry.Parent.Statements)
$first=[Array]::IndexOf($sequence,$entry)
if($first -lt 0){throw 'Install entry not found'}
$install=[scriptblock]::Create(($sequence[$first..($sequence.Count-1)].Extent.Text -join [Environment]::NewLine))
$control=$ast.Find({param($n) $n -is [Management.Automation.Language.TryStatementAst] -and $n.Finally -and
 $n.Finally.Extent.Text.Contains('Stop-D0Observation') -and $n.Finally.Extent.Text.Contains('Restore-Field')},$true)
$cleanup=[scriptblock]::Create(($control.Finally.Statements.Extent.Text -join [Environment]::NewLine))
$recordError=[scriptblock]::Create(($control.CatchClauses[0].Body.Statements.Extent.Text -join [Environment]::NewLine))

function Assert([bool]$Condition,[string]$Message){if(-not $Condition){throw $Message}}
function Qpc {$script:t+=1000;$script:t}
function Save-Journal { 'fixture'|Set-Content -LiteralPath $journal }
function Read-Settings($label,$target) {
 $after=$label -ceq 'AfterTraceBeforeCandidateUpdate'
 if($after -and $mode -ceq 'HostReadFailed'){throw 'Fixture post-trace read failed'}
 $settings=[pscustomobject]@{Format=if($after -and $mode -ceq 'HostFormatChanged'){'other'}else{'fixture'};
  ActiveTarget=@(if($after -and $mode -ceq 'HostActiveChanged'){'active'});
  Defaults=@([pscustomobject]@{Role=0;Id=if($after -and $mode -ceq 'HostDefaultChanged'){'changed'}else{'safe'}})}
 Atomic (Join-Path $ev "$label.json") ($settings|ConvertTo-Json -Depth 4)
 return $settings
}
function Binding {
 if($mode -ceq 'HostBindingChanged' -and 'WprMarker-TraceStart' -cin $script:calls){
  return [pscustomobject]@{Instance=$instance;SYS='NEW';INF='ORIGINAL_INF';CAT='ORIGINAL_CAT'}
 }
 return $original
}
function Owner-Present {
 $mode -ceq 'HostOwnerChanged' -and 'WprMarker-TraceStart' -cin $script:calls
}
function Run($exe,$arguments,$log) {
 if($exe -ceq $seven){
  & $exe @arguments | Set-Content -LiteralPath $log
  if($LASTEXITCODE){throw 'Fixture 7-Zip operation failed'}
  return 0
 }
 Assert ($exe -ceq 'FIXTURE_DEVCON' -and $arguments[0] -ceq 'update') 'Unexpected executable in fixture'
 $script:calls+='INSTALL'
 if($mode -ceq 'Timeout'){$script:t+=181*$freq}
 return 0
}
function Wait-Binding($want,$label,[switch]$ObserveD0){Assert ($ObserveD0 -and $label -ceq 'InstalledCandidate') 'Install did not select the guarded binding path'}
function Probe($label){
 Assert ($label -ceq 'CandidateEndpoint') 'Unexpected endpoint probe'
 if($mode -ceq 'IdentityFailure'){throw 'Fixture ambiguous endpoint'}
 [pscustomobject]@{Id='FIXTURE_ENDPOINT';Name='Sound Device fixture'}
}
function Query-D3([string]$EvidencePath){
 $on=if($mode -ceq 'GateRejected'){0}else{1}
 Atomic $EvidencePath (@{ReadStatus='SNAPSHOT';Snapshot=@{Online=$on;Devices=1}}|ConvertTo-Json)
 if($on -eq 0){throw 'Fixture offline gate'}
 [pscustomobject]@{Active=0;Running=0;Revoked=0}
}
function Register-Candidate {$script:calls+='FORBIDDEN_ASIO';throw 'Candidate ASIO must not be called'}
function Capture-Trial {$script:calls+='FORBIDDEN_TRIAL';throw 'Candidate trial must not be called'}
function Stop-Observers {}
function Stop-Trace {}
function Restore-Field {
 Assert (-not $script:j.ActivationEnabled) 'Candidate activation was recorded'
 $script:calls+='ROLLBACK'
 if($mode -ceq 'RollbackHold'){throw 'Fixture recovery hold'}
 Atomic (Join-Path $ev 'RecoveryReceipt.json') '{"Fixture":"Rollback was called before archiving"}'
 Remove-Item -LiteralPath $journal
 $script:j=$null
}
function Invoke-D0Tool([string]$Executable,[string[]]$Arguments,[string]$LogName,[int]$Seconds=15){
 $script:calls+=$LogName
 $exit=0;$output=''
 if($Executable -ceq 'FIXTURE_WPR' -and $LogName -cne 'WprExisting'){
  Assert ($Arguments[-2] -ceq '-instancename' -and $Arguments[-1] -ceq $script:d0Trace.Instance) 'WPR command not limited to this run'
 }
 switch ($LogName) {
  'WprExisting' {$output=switch($mode){
     'DefaultConflict' {'WPR recording is in progress...'}
     'UnknownStatus' {'Unrecognized status'}
     default {'WPR is not recording'}
   }}
  'EtwExisting' {$output=if($mode -ceq 'NamedConflict'){"WPR_initiated_External   Trace   Running" + [Environment]::NewLine}else{''}
                $output+='The command completed successfully.'}
  'WprStart' {if($mode -in 'StartFailure','PartialStart'){$exit=1}}
  'WprStartFailureStatus' {$output=if($mode -ceq 'PartialStart'){'WPR recording is in progress...'}else{'WPR is not recording'}}
  'WprMarker-TraceStart' {
   if($mode -ceq 'StartMarkerFailure'){$exit=1}
   if($mode -ceq 'HostAsioChanged'){'registration'|Set-Content -LiteralPath $asio}
  }
  'WprMarker-BeforeRollback' {if($mode -ceq 'EndMarkerFailure'){$exit=1}}
  'WprFinalCollectors' {
   $output=@('WPR recording is in progress...','Collector Name : fixture')
   if($mode -ceq 'CollectorFailed'){$exit=1}
   elseif($mode -ne 'CollectorMissingCount'){
    $output+=if($mode -ceq 'CollectorLoss'){'Events Lost : 7'}else{'Events Lost : 0'}
   }
   $output=$output -join [Environment]::NewLine
  }
  'WprStop' {
   if($mode -ceq 'StopFailure'){$exit=1}
   elseif($mode -cne 'NoEtl'){[IO.File]::WriteAllBytes((Join-Path $ev 'Power.etl'),[byte[]]@(1,0,2,0,3))}
  }
  'PowerTraceStats' {
   $output=if($mode -ceq 'StatsUnknown'){'Unknown header'}
      elseif($mode -ceq 'EventLoss'){"Total # Lost Buffers : 2" + [Environment]::NewLine + 'Total # Lost Events : 6'}
      else{"Total # Lost Buffers : 0" + [Environment]::NewLine + 'Total # Lost Events : 0'}
  }
 }
 [pscustomobject]@{Exit=$exit;Output=$output;Error=''}
}
$root=[IO.Path]::GetFullPath($OutputRoot)
$seven=Join-Path $env:ProgramFiles '7-Zip/7z.exe'
$instance='ROOT\FIXTURE\0001';$hw='ROOT\Fixture';$Case='Adaptive-D0-Diagnostic';$variant='ExclusiveAdaptive'
$original=@{Instance=$instance;SYS='ORIGINAL';INF='ORIGINAL_INF';CAT='ORIGINAL_CAT'}
$before=@{Format='fixture';Defaults=@([pscustomobject]@{Role=0;Id='safe'})}
$rollback=$root;$candidate=@{Path=$root;SYS='CANDIDATE';INF='INF';CAT='CAT'}
$freq=10000000;$d0Diagnostic=$true;$adaptiveShared=$false;$devcon='FIXTURE_DEVCON';$wpr='FIXTURE_WPR';$logman='FIXTURE_LOGMAN';$xperf='FIXTURE_XPERF'
$fixtures=@(
 @{Name='Good';Trace='CAPTURED';Installed=$true;Gate='PASS'}
 @{Name='GateRejected';Trace='CAPTURED';Installed=$true;Gate='REJECTED_OR_QUERY_ERROR'}
 @{Name='IdentityFailure';Trace='CAPTURED';Installed=$true;Target='ENDPOINT_UNVERIFIED'}
 @{Name='Timeout';Trace='CAPTURED';Installed=$true;Issue='OBSERVATION_TIMEOUT'}
 @{Name='EventLoss';Trace='EVENT_LOSS';Installed=$true}
 @{Name='CollectorLoss';Trace='EVENT_LOSS';Installed=$true;Issue='COLLECTOR_LOSS'}
 @{Name='EndMarkerFailure';Trace='CAPTURED_UNVERIFIED';Installed=$true;Issue='END_MARKER_FAILED';End='FAILED';Collectors='VERIFIED_ZERO';Preserved=$true}
 @{Name='CollectorFailed';Trace='CAPTURED_UNVERIFIED';Installed=$true;Issue='COLLECTOR_STATUS_UNVERIFIED';End='RECORDED';Collectors='UNVERIFIED';Preserved=$true}
 @{Name='CollectorMissingCount';Trace='CAPTURED_UNVERIFIED';Installed=$true;Issue='COLLECTOR_STATUS_UNVERIFIED';End='RECORDED';Collectors='UNVERIFIED';Preserved=$true}
 @{Name='StatsUnknown';Trace='LOSS_UNVERIFIED';Installed=$true}
 @{Name='NoEtl';Trace='ETL_MISSING';Installed=$true}
 @{Name='StopFailure';Trace='STOP_FAILED';Installed=$true;Cancel=$true}
 @{Name='RollbackHold';Trace='CAPTURED';Installed=$true;Hold=$true}
 @{Name='DefaultConflict';Trace='CONFLICT';Installed=$false;NoStart=$true}
 @{Name='NamedConflict';Trace='CONFLICT';Installed=$false;NoStart=$true}
 @{Name='UnknownStatus';Trace='PREFLIGHT_UNVERIFIED';Installed=$false;NoStart=$true}
 @{Name='StartFailure';Trace='START_FAILED';Installed=$false}
 @{Name='PartialStart';Trace='CAPTURED_UNVERIFIED';Installed=$false;Issue='PARTIAL_START_CAPTURE'}
 @{Name='StartMarkerFailure';Trace='CAPTURED_UNVERIFIED';Installed=$false;Issue='START_MARKER_FAILED'}
)+@(foreach($cause in 'BindingChanged','ActiveChanged','FormatChanged','DefaultChanged','OwnerChanged','AsioChanged','ReadFailed'){
 @{Name="Host$cause";Trace='CAPTURED';Installed=$false;RecheckBlocked=$true;Preserved=$true}
})
$results=@(foreach($test in $fixtures){
 $mode=$test.Name
 $run=Join-Path $root "$mode/Runs/OfflinePower_20261216-192100_84fe91a2"
 $ev=Join-Path $run 'Evidence'
 $null=New-Item -ItemType Directory -Path $ev
 $AdaptiveReceiptPointer=Join-Path $root "$mode/Publication.json"
 $journal=Join-Path $root "$mode/Recovery.json"
 $cls=Join-Path $root "$mode/FixtureClsid"
 $asio=Join-Path $root "$mode/FixtureAsio"
 $script:calls=@();$script:t=0;$script:d0Trace=$null;$script:j=$null
 $endpoint=@{Id='ORIGINAL_ENDPOINT'}
 $lock=[IO.MemoryStream]::new()
 $failure=$null;$finish='NOT_STARTED'
 Assert-CandidateInstallReady 'BeforeCandidateUpdate' $original $before $endpoint $instance
 try{. $install}catch{. $recordError}finally{. $cleanup}
 $state=Get-Content -Raw -LiteralPath (Join-Path $ev 'PowerObservation.json')|ConvertFrom-Json
 Assert ($state.Trace -ceq $test.Trace -and $state.Cause -ceq 'INCONCLUSIVE') "Trace outcome differs for $mode"
 Assert ($state.InstallAttempted -eq $test.Installed -and
  @($script:calls|Where-Object {$_ -ceq 'INSTALL'}).Count -eq [int]$test.Installed -and
  @($script:calls|Where-Object {$_ -ceq 'ROLLBACK'}).Count -eq [int]$test.Installed) "Install or rollback count differs for $mode"
 Assert ((Test-Path -LiteralPath $journal) -eq [bool]$test.Hold -and -not($script:calls -match '^FORBIDDEN')) "Unsafe activity for $mode"
 if($test.Gate){Assert ($state.Gate -ceq $test.Gate) "Gate outcome differs for $mode"}
 if($test.Target){Assert ($state.Target -ceq $test.Target) "Target outcome differs for $mode"}
 if($test.Issue){Assert ($test.Issue -cin $state.Issues) "Expected trace issue missing for $mode"}
 if($test.End){Assert ($state.EndMarker -ceq $test.End) "End marker differs for $mode"}
 if($test.Collectors){Assert ($state.CollectorStatus -ceq $test.Collectors) "Collector result differs for $mode"}
 if($test.Preserved){Assert ($state.EtlPreserved -and $state.HeaderLossCheck -ceq 'VERIFIED_ZERO') "ETL preservation or header check differs for $mode"}
 if($test.RecheckBlocked){
  Assert ($state.InstallRecheck -ceq 'REJECTED_OR_UNVERIFIED' -and 'WprStart' -cin $script:calls -and
   'WprStop' -cin $script:calls -and 'WprCancel' -cnotin $script:calls -and $state.Gate -ceq 'NOT_REACHED') "Recheck did not block install and clean up owned trace: $mode"
 }
 if($test.Cancel){Assert ('WprCancel' -cin $script:calls) 'Owned trace cancel not attempted'}
 if($test.NoStart){Assert ('WprStart' -cnotin $script:calls -and 'WprStop' -cnotin $script:calls -and 'WprCancel' -cnotin $script:calls) 'Foreign trace would be altered'}
 if($test.Installed){Assert ([Array]::IndexOf($script:calls,'WprStop') -lt [Array]::IndexOf($script:calls,'ROLLBACK')) 'Trace persisted into rollback'}
 $ready=Get-Content -Raw -LiteralPath (Join-Path $run 'PublishReady.json')|ConvertFrom-Json
 $bundle=Join-Path $run $ready.BundleDirectory
 $raw=Join-Path $root "$mode/Extract"
 & $seven x '-y' "-o$raw" (Join-Path $bundle 'Full.7z.001') | Out-Null
 if($LASTEXITCODE){throw 'Fixture Full extraction failed'}
 $manifest=Import-Csv -LiteralPath (Join-Path $bundle 'Full.7z.Files.csv')
 foreach($item in $manifest){
  Assert ((Hash (Join-Path (Join-Path $raw 'Evidence') $item.Path)) -ceq $item.SHA256) "Archived fixture bytes differ for $mode"
 }
 Assert ('PowerObservation.json' -cin $manifest.Path -and
  ((Test-Path (Join-Path $ev 'Power.etl')) -eq ('Power.etl' -cin $manifest.Path))) "Expected archive files missing for $mode"
 if($test.RecheckBlocked){
  $recheckLogged='AfterTraceBeforeCandidateUpdate.json' -cin $manifest.Path
  Assert ('PowerTimeline.csv' -cin $manifest.Path -and $recheckLogged -eq ($mode -cne 'HostReadFailed')) "Recheck evidence missing for $mode"
 }
 [ordered]@{Name=$mode;Trace=$state.Trace;Installation=$test.Installed;RollbackAttempted=($script:calls -contains 'ROLLBACK');
  ActiveRecoveryJournal=(Test-Path -LiteralPath $journal);InstallRecheck=$state.InstallRecheck;Gate=$state.Gate;
  EtlPreserved=$state.EtlPreserved;EndMarker=$state.EndMarker;CollectorStatus=$state.CollectorStatus;
  HeaderLossCheck=$state.HeaderLossCheck;Cause=$state.Cause;FullVerified=$manifest.Count}
})
$report=[ordered]@{Fixtures=$results;LiveWpr='NOT_RUN';DriverInstallation='NOT_RUN';CandidatePlayback='NOT_RUN'}
$report|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $root 'OfflineResult.json') -Encoding utf8
$report|ConvertTo-Json -Depth 6
