# Offline fixture. Only the D3 gate, recovery and archive functions are loaded.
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
foreach($name in 'Query-D3','Qpc','Atomic','Hash','Same-Binding','Restore-Field','Archive-Field'){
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
 if($script:fakeError){throw $script:fakeError}
 $script:fakeState
}

$root=[IO.Path]::GetFullPath($OutputRoot)
$run=Join-Path $root 'Runs/OfflineD3_20261216-192100_84fe91a2'
$ev=Join-Path $run 'Evidence'
$null=New-Item -ItemType Directory -Path $ev
$observationPath=Join-Path $ev 'PostInstallD3.json'
$script:fakeState=[pscustomobject]@{Qpc=875000;Active=0;Generation=9;Running=0;Online=1;Devices=1;Revoked=0}
$script:fakeError=$null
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
$script:fakeState.Online=0
try{& $gate;throw 'Expected offline gate rejection'}catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'Unexpected rollback fixture gate result'}

# All device, process, route and playback calls below are fixtures.
$journal=Join-Path $root 'ActiveRecovery.json'
$instance='Fixture'
$Case='Adaptive-Exclusive'
$cls=Join-Path $root 'absent-cls'
$asio=Join-Path $root 'absent-asio'
$devcon='FIXTURE_DEVCON'
$hw='FIXTURE_HW'
$recoveryTester='FIXTURE_PCM'
$rollbackHashes=@{SYS='OLD'}
$old=[pscustomobject]@{Instance=$instance;SYS='OLD';INF='OLDINF';CAT='OLDCAT'}
$script:j=[pscustomobject]@{Original=$old;KernelVariant='ExclusiveAdaptive';ActivationEnabled=$true;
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
$listed=Import-Csv -LiteralPath (Join-Path $bundle 'Full.7z.Files.csv')|Where-Object Path -CEQ 'PostInstallD3.json'
Assert ($listed.SHA256 -ceq $d3Hash -and (Hash (Join-Path $raw 'Evidence/PostInstallD3.json')) -ceq $d3Hash) 'Archived and listed D3 evidence differs'
$checks.FullLosslessArchive='PASS'
$report=[ordered]@{Checks=$checks;D3SnapshotSHA256=$d3Hash;RunnerSHA256=(Hash $runner);Field='NOT_RUN'}
$report|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $root 'OfflineResult.json') -Encoding UTF8
$report|ConvertTo-Json -Depth 4
