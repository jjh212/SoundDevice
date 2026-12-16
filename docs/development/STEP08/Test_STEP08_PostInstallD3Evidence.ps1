# Offline fixture. No endpoint COM calls, driver updates or playback are performed.
[CmdletBinding()]
param(
 [string]$OutputRoot=(Join-Path $env:TEMP ('SDD3-'+[guid]::NewGuid().ToString('N').Substring(0,8)))
)
$ErrorActionPreference='Stop'
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
$tokens=$null;$parseErrors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$tokens,[ref]$parseErrors)
if($parseErrors){throw ($parseErrors|Out-String)}
$interop=$tree.Find({
 param($node)
 $node -is [Management.Automation.Language.CommandAst] -and
 $node.GetCommandName() -ceq 'Add-Type' -and $node.Extent.Text.Contains('class SdD3Query')
},$true)
. ([scriptblock]::Create($interop.Extent.Text))
foreach($name in 'Query-D3','Save-A0603EndpointPeriod','Get-A0603DllHash','Assert-A0603RecoveryIdle','Initialize-RoleQuery','Qpc','Atomic','Hash','Same-Binding','Restore-Field','Archive-Field'){
 $definition=$tree.Find({param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq $name},$true)
 . ([scriptblock]::Create($definition.Extent.Text))
}
$gateNode=$tree.Find({
 param($node)
 $node -is [Management.Automation.Language.IfStatementAst] -and $node.ElseClause -and
 $node.Clauses[0].Item1.Extent.Text -ceq '$adaptiveShared' -and $node.ElseClause.Extent.Text.Contains('PostInstallD3.json')
},$true)
$gate=[scriptblock]::Create(($gateNode.ElseClause.Statements.Extent.Text -join [Environment]::NewLine))

function Assert([bool]$Condition,[string]$Message){
 if(-not $Condition){throw $Message}
}
function Read-D3Snapshot {
 if($ordinaryA0603){$script:order+='D3'}
 if($script:fakeError){throw $script:fakeError}
 $script:fakeState
}
function Read-A0603DevicePeriod([string]$EndpointId){
 Assert ($EndpointId -ceq 'fixture-candidate') 'The installed endpoint ID must be used'
 $script:order+='PERIOD'
 if($script:periodError){throw $script:periodError}
 100000,5215
}

$root=[IO.Path]::GetFullPath($OutputRoot)
$run=Join-Path $root 'Runs/OfflineD3_20261216-192100_84fe91a2'
$ev=Join-Path $run 'Evidence'
$null=New-Item -ItemType Directory -Path $ev
$observationPath=Join-Path $ev 'PostInstallD3.json'
$script:fakeState=[pscustomobject]@{Qpc=875000;Active=0;Generation=9;Running=0;Online=1;Devices=1;Revoked=0}
$script:fakeError=$null
$script:order=@()
$script:periodError=$null
$ordinaryA0603=$false
$checks=[ordered]@{}
$success=& $gate
$receipt=Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json
Assert ($receipt.ReadStatus -ceq 'SNAPSHOT' -and $receipt.Stage -ceq 'POST_INSTALL_PRE_ACTIVATION' -and
 $receipt.StartQpc -le $receipt.EndQpc -and $receipt.QpcFrequency -gt 0 -and
 $receipt.StartedUtc.EndsWith('Z') -and $receipt.CompletedUtc.EndsWith('Z') -and
 $receipt.Snapshot.DriverQpc -eq 875000 -and $receipt.Snapshot.LastGeneration -eq 9) 'Healthy snapshot evidence mismatch'
$checks.HealthyGate='PASS'

foreach($fixture in @(
 @{Name='DeviceCount';Field='Devices';Value=2;Reset=1;Error='D3 sole online device unavailable'}
 @{Name='Offline';Field='Online';Value=0;Reset=1;Error='D3 sole online device unavailable'}
 @{Name='Active';Field='Active';Value=42;Reset=0;Error='Candidate not idle before ASIO registration'}
 @{Name='Running';Field='Running';Value=1;Reset=0;Error='Candidate not idle before ASIO registration'}
 @{Name='Revoked';Field='Revoked';Value=1;Reset=0;Error='Candidate not idle before ASIO registration'}
)){
 $script:fakeState.($fixture.Field)=$fixture.Value
 try{& $gate;throw "Unexpected pass: $($fixture.Name)"}
 catch{Assert ($_.Exception.Message -ceq $fixture.Error) "Unexpected gate result for $($fixture.Name)"}
 $receipt=Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json
 Assert ($receipt.ReadStatus -ceq 'SNAPSHOT' -and $receipt.Snapshot.($fixture.Field) -eq $fixture.Value) "Missing raw value for $($fixture.Name)"
 $script:fakeState.($fixture.Field)=$fixture.Reset
 $checks[$fixture.Name]='REJECTED_WITH_SNAPSHOT'
}

foreach($fixture in @(
 @{Operation='OPEN_CONTROL';Code=2}
 @{Operation='DEVICE_IO_CONTROL';Code=5}
 @{Operation='RESPONSE_LAYOUT';Code=$null}
)){
 $inner=if($null -ne $fixture.Code){[ComponentModel.Win32Exception]::new($fixture.Code)}else{[InvalidOperationException]::new('D3 snapshot layout')}
 $inner.Data['D3Operation']=$fixture.Operation
 $script:fakeError=[Reflection.TargetInvocationException]::new($inner)
 try{& $gate;throw "Expected call error: $($fixture.Operation)"}
 catch{Assert ($_.Exception.InnerException -eq $inner) 'Lookup did not rethrow the original failure'}
 $receipt=Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json
 Assert ($receipt.ReadStatus -ceq 'CALL_ERROR' -and $receipt.Error.Operation -ceq $fixture.Operation -and
  $receipt.Error.NativeCode -eq $fixture.Code -and $receipt.Error.Message -ceq $inner.Message -and
  'Snapshot' -cnotin $receipt.PSObject.Properties.Name) 'Lookup error evidence mismatch'
 $checks[$fixture.Operation]='RECORDED_AND_RETHROWN'
}
$script:fakeError=$null

# Compile the existing endpoint helper without opening an audio endpoint.
Initialize-RoleQuery
Assert ($null -ne [SdpcmDefaultRoles].GetMethod('ReadPeriod')) 'Historical endpoint helper did not compile'
$checks.PeriodInterop='COMPILED_NO_COM_CALL'
$ordinaryA0603=$true
$Case='A06-03'
$endpoint=@{Id='fixture-candidate'}
$periodPath=Join-Path $ev 'PostInstallEndpointPeriod.json'
$null=& $gate
$periodReceipt=Get-Content -Raw -LiteralPath $periodPath|ConvertFrom-Json
$d3Receipt=Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json
Assert (($script:order -join ',') -ceq 'PERIOD,D3' -and $periodReceipt.Status -ceq 'READ' -and
 $periodReceipt.EndpointId -ceq $endpoint.Id -and $periodReceipt.DefaultHns -eq 100000 -and
 $periodReceipt.MinimumHns -eq 5215 -and $periodReceipt.StartQpc -le $periodReceipt.EndQpc -and
 $periodReceipt.EndQpc -le $d3Receipt.StartQpc) 'Period evidence or period-to-D3 order differs'
$checks.PeriodBeforeHealthyGate='PASS'

$script:periodError=[Runtime.InteropServices.COMException]::new('fixture period failure',-2147467259)
$script:order=@()
try{& $gate;throw 'Expected period rejection'}
catch{Assert ($_.Exception.Message -ceq 'Candidate endpoint period query failed before ASIO registration') 'Failed period read admitted'}
$periodReceipt=Get-Content -Raw -LiteralPath $periodPath|ConvertFrom-Json
Assert (($script:order -join ',') -ceq 'PERIOD,D3' -and $periodReceipt.Status -ceq 'CALL_ERROR' -and
 $periodReceipt.Error.HResult -eq -2147467259 -and $periodReceipt.Error.Message -ceq 'fixture period failure' -and
 (Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json).Snapshot.Online -eq 1) 'Failed period read lost independent evidence'
$checks.PeriodFailureWithHealthyD3='REJECTED_WITH_BOTH_RECORDS'
$script:periodError=$null
$script:fakeState.Online=0
$script:order=@()
try{& $gate;throw 'Expected offline gate rejection'}catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'Unexpected rollback fixture gate result'}
Assert (($script:order -join ',') -ceq 'PERIOD,D3' -and
 (Get-Content -Raw -LiteralPath $periodPath|ConvertFrom-Json).Status -ceq 'READ' -and
 (Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json).Snapshot.Online -eq 0) 'A period result must not bypass offline D3'
$checks.PeriodSuccessWithOfflineD3='REJECTED_WITH_BOTH_RECORDS'
$script:periodError=[InvalidOperationException]::new('fixture period failure')
$script:order=@()
try{& $gate;throw 'Expected offline gate rejection'}catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'Unexpected combined rejection'}
Assert (($script:order -join ',') -ceq 'PERIOD,D3' -and
 (Get-Content -Raw -LiteralPath $periodPath|ConvertFrom-Json).Status -ceq 'CALL_ERROR' -and
 (Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json).Snapshot.Online -eq 0) 'Combined failure lost a raw record'
$checks.PeriodFailureWithOfflineD3='REJECTED_WITH_BOTH_RECORDS'
$ordinaryA0603=$false

# All device, process, route and playback calls below are fixtures.
$journal=Join-Path $root 'ActiveRecovery.json'
$instance='Fixture'
$Case='A06-03'
$cls=Join-Path $root 'absent-cls'
$asio=Join-Path $root 'absent-asio'
$devcon='FIXTURE_DEVCON'
$hw='FIXTURE_HW'
$recoveryTester='FIXTURE_PCM'
$rollbackHashes=@{SYS='OLD'}
$old=[pscustomobject]@{Instance=$instance;SYS='OLD';INF='OLDINF';CAT='OLDCAT'}
$script:j=[pscustomobject]@{Original=$old;KernelVariant='Ordinary';ActivationEnabled=$true;
 Rollback=$root;ExerciseCase=$Case;CandidateEndpoint=@{Id='candidate'};
 Before=@{Endpoint=@{Id='original'};Defaults=@();Format='fixture'}}
'fixture' | Set-Content -LiteralPath $journal
$script:restoreActions=@()
function Verify-Package { $script:restoreActions+='VERIFY' }
function Binding { [pscustomobject]@{Instance=$instance;SYS='NEW';INF='NEWINF';CAT='NEWCAT'} }
function Owner-Present { $false }
function Wait-Idle { throw 'The idle path must not run on a rejected snapshot' }
function Stop-Observers { $script:restoreActions+='STOP' }
function Routes { @{Valid=$true;Sessions=@()} }
function Probe { @{Id='original'} }
function Remove-OwnRegistration { $script:restoreActions+='REMOVE_REGISTRATION' }
function Wait-Binding { param($want,$label) $script:restoreActions+=$label; $want }
function Restore-Defaults { $script:restoreActions+='RESTORE_ROUTES' }
function Read-Settings { @{Format='fixture';ActiveTarget=@();Defaults=@()} }
function Ask {}
function Run($exe,$argsList,$log) {
 switch ($exe) {
  'FIXTURE_DEVCON' { $script:restoreActions+='ROLLBACK_UPDATE' }
  'FIXTURE_PCM' {
   $null=New-Item -ItemType Directory -Path $argsList[0]
   'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'|Set-Content -LiteralPath (Join-Path $argsList[0] 'Results.txt')
   $script:restoreActions+='PCM'
  }
  default {throw "Unexpected fixture executable $exe"}
 }
 return 0
}
try{Restore-Field;throw 'Expected activated rollback hold'}
catch{Assert ($_.Exception.Message -ceq 'Recovery hold: candidate ownership is unavailable after activation') 'Activated rollback hold changed'}
Assert ((Test-Path -LiteralPath $journal) -and 'ROLLBACK_UPDATE' -cnotin $script:restoreActions) 'Activated rollback modified state'
$checks.ActivatedRecovery='HOLD_WITH_JOURNAL'
$script:j.ActivationEnabled=$false
Restore-Field
Assert (-not(Test-Path -LiteralPath $journal) -and 'ROLLBACK_UPDATE' -cin $script:restoreActions -and
 'PCM' -cin $script:restoreActions -and 'FinalBinding' -cin $script:restoreActions) 'Inactive rollback fixture did not finish verified recovery'
$checks.InactiveRecovery='MOCK_EXACT_PCM_AND_JOURNAL_CLEARED'
Assert ((Get-Content -Raw -LiteralPath $observationPath|ConvertFrom-Json).Snapshot.Online -eq 0) 'Recovery replaced the installation evidence'

# Exercise the unchanged Full archive path using real 7-Zip and fixture files only.
$AdaptiveReceiptPointer=Join-Path $root 'PublicationPointer.json'
$seven=Join-Path $env:ProgramFiles '7-Zip/7z.exe'
function Run($exe,$argsList,$log) {
 Assert ($exe -ceq $seven) 'Only 7-Zip is permitted in the archive fixture'
 & $exe @argsList | Set-Content -LiteralPath $log
 if($LASTEXITCODE){throw 'Archive fixture failed'}
 return 0
}
@{Disposition='FIXTURE';ActiveRecoveryJournal=$false}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $ev 'RunStatus.json')
Archive-Field
$publication=Get-Content -Raw -LiteralPath (Join-Path $run 'PublishReady.json')|ConvertFrom-Json
$bundle=Join-Path $run $publication.BundleDirectory
$volume=Join-Path $bundle 'Full.7z.001'
$publishedVolume=$publication.Files|Where-Object Name -CEQ 'Full.7z.001'
Assert ($publishedVolume.SHA256 -ceq (Hash $volume) -and $publishedVolume.Bytes -eq (Get-Item -LiteralPath $volume).Length) 'Publication receipt does not address the verified Full volume'
$raw=Join-Path $root 'extracted'
& $seven x '-y' "-o$raw" $volume | Out-Null
if($LASTEXITCODE){throw 'Archive extract failed'}
$d3Hash=Hash $observationPath
$periodHash=Hash $periodPath
$listed=Import-Csv -LiteralPath (Join-Path $bundle 'Full.7z.Files.csv')|Where-Object Path -CEQ 'PostInstallD3.json'
Assert ($listed.SHA256 -ceq $d3Hash -and (Hash (Join-Path $raw 'Evidence/PostInstallD3.json')) -ceq $d3Hash) 'Archived and listed D3 evidence differs'
$listed=Import-Csv -LiteralPath (Join-Path $bundle 'Full.7z.Files.csv')|Where-Object Path -CEQ 'PostInstallEndpointPeriod.json'
Assert ($listed.SHA256 -ceq $periodHash -and (Hash (Join-Path $raw 'Evidence/PostInstallEndpointPeriod.json')) -ceq $periodHash) 'Archived and listed period evidence differs'
$checks.FullLosslessArchive='PASS'
$runnerHash=Hash $runner

# Recovery-only ownership checks use fixture processes, registration and D3 values.
$ordinaryA0603=$true
$script:madeAsio=$true
$script:madeCls=$true
$script:reservation=$false
$script:process=$false
$script:periodError=$null
$script:fakeState.Online=1
$cls=Join-Path $root 'fixture-cls'
$asio=Join-Path $root 'fixture-asio'
$null=New-Item -ItemType Directory -Path $asio,"$cls\InprocServer32"
$clsid='fixture-clsid'
$dll='fixture-dll'
$script:registrationPath=$dll
function Get-Process { if($script:process){'fixture-process'} }
function Owner-Present { $script:reservation }
function Get-ItemProperty { @{CLSID=$clsid} }
function Get-Item {
 $item=New-Object PSObject
 $item|Add-Member ScriptMethod GetValue {param([string]$name) $script:registrationPath}
 return $item
}
function Hash { '43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD' }
$script:order=@()
Assert-A0603RecoveryIdle $endpoint
Assert (($script:order -join ',') -ceq 'PERIOD,D3') 'Recovery period read must immediately precede D3'
$checks.RecoveryPeriodOnlineIdle='PASS_MOCK'
foreach($row in @(
 @{Field='Online';Value=0;Reset=1;Message='D3 sole online device unavailable'}
 @{Field='Devices';Value=2;Reset=1;Message='D3 sole online device unavailable'}
 @{Field='Active';Value=15;Reset=0;Message='Recovery hold: endpoint period or D3 idle ownership unverified'}
 @{Field='Running';Value=1;Reset=0;Message='Recovery hold: endpoint period or D3 idle ownership unverified'}
 @{Field='Revoked';Value=1;Reset=0;Message='Recovery hold: endpoint period or D3 idle ownership unverified'}
)){
 $script:fakeState.($row.Field)=$row.Value
 try{Assert-A0603RecoveryIdle $endpoint;throw 'Unexpected recovery admission'}
 catch{Assert ($_.Exception.Message -ceq $row.Message) "Recovery did not reject $($row.Field)"}
 $receipt=Get-Content -Raw -LiteralPath (Join-Path $ev 'RecoveryD3.json')|ConvertFrom-Json
 Assert ($receipt.Stage -ceq 'RECOVERY_BEFORE_DRIVER_UPDATE' -and $receipt.Snapshot.($row.Field) -eq $row.Value) 'Recovery D3 record missing'
 $script:fakeState.($row.Field)=$row.Reset
 $checks["RecoveryRejects$($row.Field)"]='PASS_MOCK'
}
$script:periodError=[InvalidOperationException]::new('fixture period failure')
try{Assert-A0603RecoveryIdle $endpoint;throw 'Unexpected recovery admission after failed period read'}
catch{Assert ($_.Exception.Message -ceq 'Recovery hold: endpoint period or D3 idle ownership unverified') 'Period error was ignored'}
$checks.RecoveryRejectsPeriodError='PASS_MOCK'
$script:periodError=$null
foreach($check in 'RecoveryRejectsProcess','RecoveryRejectsReservation','RecoveryRejectsChangedDllPath'){
 $script:process=$check -ceq 'RecoveryRejectsProcess'
 $script:reservation=$check -ceq 'RecoveryRejectsReservation'
 $script:registrationPath=if($check -ceq 'RecoveryRejectsChangedDllPath'){'other-dll'}else{$dll}
 $script:order=@()
 try{Assert-A0603RecoveryIdle $endpoint;throw 'Unexpected recovery admission before D3'}
 catch{Assert ($_.Exception.Message.StartsWith('Recovery hold:')) "Expected $check"}
 Assert ($script:order.Count -eq 0) 'The endpoint must not be opened on a rejected registration or process'
 $checks[$check]='PASS_MOCK'
}
$script:registrationPath=$dll
$script:j=[pscustomobject]@{Original=$old;KernelVariant='Ordinary';ActivationEnabled=$true;
 Rollback=$root;ExerciseCase=$Case;CandidateEndpoint=@{Id='fixture-candidate'};
 A0603Recovery=@{Candidate=@{Instance=$instance;SYS='NEW';INF='NEWINF';CAT='NEWCAT'};RegisteredDll=$dll};
 Before=@{Endpoint=@{Id='original'};Defaults=@();Format='fixture'}}
'fixture'|Set-Content -LiteralPath $journal
function Probe($label){if($label -eq 'RecoveryCandidateEndpoint'){return @{Id='fixture-candidate'}};return @{Id='original'}}
function Remove-OwnRegistration {
 Remove-Item -LiteralPath "$cls\InprocServer32",$cls,$asio
 $script:restoreActions+='REMOVE_REGISTRATION'
}
function Run($exe,$argsList,$log) {
 switch($exe){
  'FIXTURE_DEVCON' {$script:restoreActions+='ROLLBACK_UPDATE'}
  'FIXTURE_PCM' {'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'|Set-Content -LiteralPath (Join-Path $argsList[0] 'Results.txt');$script:restoreActions+='PCM'}
  default {throw "Unexpected recovery fixture executable $exe"}
 }
 return 0
}
$script:restoreActions=@()
$script:fakeState.Online=0
try{Restore-Field;throw 'Expected new ordinary recovery hold'}
catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'New ordinary recovery bypassed offline D3'}
Assert ((Test-Path -LiteralPath $journal) -and 'REMOVE_REGISTRATION' -cnotin $script:restoreActions -and
 'ROLLBACK_UPDATE' -cnotin $script:restoreActions) 'Rejected recovery changed registration or binding'
$checks.NewOrdinaryCancelRecoveryOffline='HOLD_WITH_JOURNAL'
$script:fakeState.Online=1
Restore-Field
Assert (-not(Test-Path -LiteralPath $journal) -and 'ROLLBACK_UPDATE' -cin $script:restoreActions -and
 'PCM' -cin $script:restoreActions -and 'FinalBinding' -cin $script:restoreActions) 'New ordinary recovery did not verify rollback'
$checks.NewOrdinaryCancelRecoveryOnline='MOCK_EXACT_PCM_AND_JOURNAL_CLEARED'
$report=[ordered]@{Checks=$checks;D3SnapshotSHA256=$d3Hash;EndpointPeriodSHA256=$periodHash;RunnerSHA256=$runnerHash;Field='NOT_RUN'}
$report|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $root 'OfflineResult.json') -Encoding UTF8
$report|ConvertTo-Json -Depth 4
