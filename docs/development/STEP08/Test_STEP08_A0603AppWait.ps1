# Executes the production app wait, window and Stop decisions with synthetic input.
[CmdletBinding()]
param([string]$OutputRoot=(Join-Path $env:TEMP ('SDA0603Wait-'+[guid]::NewGuid().ToString('N').Substring(0,8))))
$ErrorActionPreference='Stop'
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
$errors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$null,[ref]$errors)
if($errors){throw ($errors|Out-String)}
foreach($name in 'Start-A0603Confirmation','Test-A0603Confirmation','Get-A0603AppWaitDecision','Wait-A0603App',
 'Asio-Verified','Observe-Window','Gate','Stop-A0603TestPlayback','Query-D3','Atomic'){
 $fn=$tree.Find({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$true)
 . ([scriptblock]::Create($fn.Extent.Text))
}
function Assert([bool]$ok,[string]$message){if(-not $ok){throw $message}}
function Ask {}
function Assert-A0603InteractiveConsole {}
function Stage-Event($stage,$event){$script:events+="${stage}:$event"}
function Check-Abort {}
function Qpc {++$script:qpc;return $script:qpc}
function Read-A0603ConsoleKey {
 if($script:keys.Count){$key=$script:keys.Dequeue();if($key -cne 'NONE'){return $key}}
}
function Owner-Present {$script:reserved}
function Get-Process {
 param($Id,$Name)
 if($script:playerPath){[pscustomobject]@{Path=$script:playerPath;Id=313;SessionId=[Diagnostics.Process]::GetCurrentProcess().SessionId}}
}
function KV { $script:peer }
function Read-D3Snapshot {
 if($script:d3Error){throw $script:d3Error}
 $script:rawD3
}
function Sample {
 param($folder,$wdir,$adir,[switch]$OrdinaryAppWait)
 if($script:sampleError){throw $script:sampleError}
 if(-not $script:samples.Count){throw 'Fixture ran out of samples'}
 $s=$script:samples.Dequeue()
 $script:reserved=$s.Reserved
 $s
}
function Record-FrameEvidence {}
function Invoke-A0603PlayerStop {$script:stops++;$script:reserved=$false}
function Start-Sleep {
 param($Seconds,$Milliseconds)
 $script:sleeps++
 if($script:sleeps -gt 20){throw 'Fixture wait did not terminate'}
 $script:qpc+=$script:advanceOnSleep
 if($script:finishWindow){
  $script:qpc=$script:windowStart+30*$freq
  'wall_clock_complete=1'|Set-Content -LiteralPath (Join-Path $script:adir 'WindowDone.txt')
 }
}
function New-Sample([int]$online,[int]$active,[bool]$fresh,[string]$rate='48000',[string]$session='1') {
 [pscustomobject]@{D3=@{Online=$online;Devices=1;Active=$active;Generation=$active;Running=0;Revoked=0;Qpc=155};
  Route=@{Valid=$true;Endpoints=@(@{Id='candidate'});Sessions=@()};Now=200;WFresh=$false;AFresh=$fresh;
  A=@{rate=$rate;last_pcm_qpc=199;epoch='epoch';session=$session;producer_pid='313'};Reserved=($active -gt 0)}
}
function Reset-Input($keys,$samples) {
 $script:keys=[Collections.Generic.Queue[string]]::new()
 foreach($key in $keys){$script:keys.Enqueue($key)}
 $script:samples=[Collections.Generic.Queue[object]]::new()
 foreach($item in $samples){$script:samples.Enqueue($item)}
 $script:events=@()
 $script:sleeps=0
 $script:qpc=100
 $script:reserved=$false
 $script:sampleError=$null
 $script:advanceOnSleep=0
 $script:a0603TestPlayback=$null
}
function Expect-Error([scriptblock]$action,[string]$message){
 try{& $action;throw 'Expected fixture rejection'}
 catch{Assert ($_.Exception.Message -like $message) "Unexpected result: $($_.Exception.Message)"}
}
$null=New-Item -ItemType Directory -Path $OutputRoot
$script:adir=Join-Path $OutputRoot 'ASIO'
$null=New-Item -ItemType Directory -Path $script:adir
$script:aProcess=@{HasExited=$false}
$script:wProcess=$null
$script:d3Process=$null
$Case='A06-03'
$ordinaryA0603=$true
$ordinaryPlayer='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
$dll='C:\fixture\SoundDeviceAsio.dll'
$script:playerPath=$ordinaryPlayer
$script:peer=@{producer_path=$ordinaryPlayer;producer_pid='313';expected_module_seen='1';loaded_dll=$dll}
$freq=1000
$ev=$OutputRoot
$checks=[ordered]@{}
$idle=New-Sample 0 0 $false
$ready=New-Sample 1 5 $true
$gatePath=Join-Path $script:adir 'GateQpc.txt'

Reset-Input @('Enter','NONE','NONE','Enter') @($idle,$idle)
Wait-A0603App $OutputRoot $script:adir 'candidate' 'OUTPUT_WAV_READY' 'fixture' -Setup
Assert ($script:sleeps -eq 1 -and @($script:events -like '*ENTER_RECEIVED').Count -eq 1 -and
 -not(Test-Path -LiteralPath $gatePath)) 'Setup consumed a stale Enter or started the clock'
$checks.SetupWaitDiscardsBufferedEnter='PASS'
Reset-Input @('Enter','NONE','NONE','Enter') @($ready,$ready)
$baseline=Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'
Assert ($script:sleeps -eq 1 -and @($script:events -like '*:READY').Count -eq 1 -and
 -not(Test-Path -LiteralPath $gatePath)) 'PCM alone opened the window or admitted more than once'
$checks.PlaybackWaitDiscardsBufferedEnter='PASS'
$starting=New-Sample 1 5 $false
Reset-Input @('NONE','Enter') @($idle,$starting,$ready)
$late=Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'
Assert ($late -eq $ready -and $script:sleeps -eq 2 -and @($script:events -like '*ENTER_RECEIVED').Count -eq 1 -and
 @($script:events -like '*:READY').Count -eq 1 -and -not(Test-Path -LiteralPath $gatePath)) 'Late PCM needed a second Enter or admitted repeatedly'
$checks.OneEnterAdmitsLatePcmOnce='PASS'

Reset-Input @('NONE','Enter') @($idle,$starting,$starting)
$script:advanceOnSleep=5*$freq
Expect-Error {Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'} '*startup timed out after confirmation'
Assert (@($script:events -like '*:READY').Count -eq 0 -and -not(Test-Path -LiteralPath $gatePath)) 'Startup timeout reached admission'
$checks.StartupTimeoutDoesNotOpenWindow='PASS'

foreach($fixture in @(
 @{Name='OfflineConflict';Sample=(New-Sample 0 5 $true);Message='*REJECT_OFFLINE_CONFLICT'},
 @{Name='WrongFormat';Sample=(New-Sample 1 5 $true '1536000');Message='*REJECT_APP_FORMAT_OR_PCM_IDENTITY'}
)){
 Reset-Input @('NONE','Enter') @($fixture.Sample)
 Expect-Error {Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'} $fixture.Message
 Assert (-not(Test-Path -LiteralPath $gatePath)) "False gate: $($fixture.Name)"
 $checks[$fixture.Name]='REJECTED_WITHOUT_GATE'
}
$script:playerPath='C:\other\foobar2000.exe'
Reset-Input @('NONE','Enter') @($ready)
Expect-Error {Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'} '*REJECT_APP_FORMAT_OR_PCM_IDENTITY'
$script:playerPath=$ordinaryPlayer
$checks.WrongFullProcessPath='REJECTED_WITHOUT_GATE'
Reset-Input @('NONE','NONE','Q') @($idle)
Expect-Error {Wait-A0603App $OutputRoot $script:adir 'candidate' 'PLAYBACK_READY' 'fixture'} '*canceled*'
Assert ($script:sleeps -eq 1 -and -not(Test-Path -LiteralPath $gatePath)) 'Canceled wait reached admission'
$checks.CanceledWhileIdle='REJECTED_WITHOUT_GATE'

$script:rawD3=[pscustomobject]$idle.D3
$script:rawD3|Add-Member NoteProperty Generation 0 -Force
$rawPath=Join-Path $OutputRoot 'Query.json'
$null=Query-D3 -EvidencePath $rawPath -OrdinaryAppWait
Expect-Error {Query-D3 -EvidencePath $rawPath} '*sole online*'
$script:rawD3.Devices=2
Expect-Error {Query-D3 -EvidencePath $rawPath -OrdinaryAppWait} '*sole online*'
Assert ((Get-Content -Raw -LiteralPath $rawPath|ConvertFrom-Json).Snapshot.Devices -eq 2) 'Rejected device count lost raw evidence'
$script:d3Error=[InvalidOperationException]::new('fixture control error')
Expect-Error {Query-D3 -EvidencePath $rawPath -OrdinaryAppWait} '*fixture control error*'
Assert ((Get-Content -Raw -LiteralPath $rawPath|ConvertFrom-Json).ReadStatus -eq 'CALL_ERROR') 'D3 error lost raw evidence'
$checks.D3WaitOnlyRelaxation='PASS'

Reset-Input @() @((New-Sample 1 5 $true '48000' '2'))
$script:finishWindow=$false
Expect-Error {Observe-Window $OutputRoot $true $baseline} '*continuity evidence changed*'
Assert (Test-Path -LiteralPath $gatePath) 'Started window missing gate'
Expect-Error {Observe-Window $OutputRoot $true $baseline} '*gate was already opened*'
Remove-Item -LiteralPath $gatePath
$checks.SessionLossTerminatesAndGateIsSingleUse='PASS'

Reset-Input @() @()
'wall_clock_complete=1'|Set-Content -LiteralPath (Join-Path $script:adir 'WindowDone.txt')
Expect-Error {Observe-Window $OutputRoot $true $baseline} '*before the 30-second window'
Remove-Item -LiteralPath $gatePath,(Join-Path $script:adir 'WindowDone.txt')
$checks.PrematureCompletionIsIncomplete='PASS'

Reset-Input @() @($ready)
$script:windowStart=$baseline.Now
$script:finishWindow=$true
Observe-Window $OutputRoot $true $baseline
Assert ($script:qpc -ge $baseline.Now+30*$freq -and $script:sleeps -eq 1) 'Window did not end at observer completion'
$script:samples.Enqueue($ready)
$script:a0603TestPlayback=$baseline
$script:stops=0
Stop-A0603TestPlayback
Assert ($script:stops -eq 1 -and -not $script:reserved) 'Verified player was not stopped once'
$checks.CompletedWindowAutomaticStop='PASS'
$script:reserved=$true
$script:samples.Enqueue((New-Sample 1 5 $true '48000' '2'))
Expect-Error {Stop-A0603TestPlayback} '*no longer matches*'
Assert ($script:stops -eq 1) 'A different capture session received Stop'
$checks.ChangedSessionReceivesNoStop='PASS'

$source=Get-Content -Raw -LiteralPath $runner
$finally=$source.Substring([regex]::Match($source,'(?m)^\}finally\{\r?\n if\(\$ordinaryA0603').Index)
$stop=$finally.IndexOf('try{Stop-A0603TestPlayback}')
$restore=$finally.IndexOf('try{Restore-Field}')
$archive=$finally.IndexOf('Archive-Field')
Assert ($stop -ge 0 -and $stop -lt $restore -and $restore -lt $archive) 'Stop, rollback and archive order changed'
$launcher=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'Invoke_STEP08_AdaptiveStage4Preflight.ps1')
$fieldCall=$launcher.IndexOf('try { & $fieldPath @options }')
$publishCall=$launcher.IndexOf('Publish-FieldReceipt $publishedRun')
Assert ($fieldCall -ge 0 -and $fieldCall -lt $publishCall) 'Field evidence publication must follow the field runner'
$checks.AutomaticStopRestoreArchivePublisherOrder='PASS_SOURCE_ORDER'

$result=[ordered]@{Checks=$checks;RunnerSHA256=(Get-FileHash -LiteralPath $runner).Hash;LiveInstall='NOT_RUN';LivePlayback='NOT_RUN'}
$result|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $OutputRoot 'AppWaitOfflineResult.json') -Encoding UTF8
$result|ConvertTo-Json -Depth 4
