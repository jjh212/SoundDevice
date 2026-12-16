[CmdletBinding()]
param([string]$OutputRoot=(Join-Path $env:TEMP ('SDA0603Auto-'+[guid]::NewGuid().ToString('N').Substring(0,8))))
$ErrorActionPreference='Stop'
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
$actor=Join-Path $PSScriptRoot 'Confirm_STEP08_A0603AutoAction.ps1'
$errors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$null,[ref]$errors)
if($errors){throw ($errors|Out-String)}
foreach($name in 'New-A0603AutoRequest','Read-A0603AutoConfirmation','Start-A0603Confirmation','Test-A0603Confirmation','Atomic'){
 $fn=$tree.Find({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$true)
 . ([scriptblock]::Create($fn.Extent.Text))
}
function Assert([bool]$ok,[string]$message){if(-not $ok){throw $message}}
function Expect-Error([scriptblock]$action,[string]$message){
 try{& $action;throw 'Expected controller fixture rejection'}
 catch{Assert ($_.Exception.Message -like $message) "Unexpected result: $($_.Exception.Message)"}
}
function Qpc {$script:clock}
function Stage-Event($step,$event){$script:events+="${step}:$event"}
function Assert-A0603InteractiveConsole {throw 'Auto mode touched console'}
function Read-A0603ConsoleKey {throw 'Auto mode touched console keys'}
function Get-Process {
 param($Name)
 [pscustomobject]@{Path=$ordinaryPlayer;Id=$script:pidValue;SessionId=[Diagnostics.Process]::GetCurrentProcess().SessionId}
}
function Send-Observation([string]$step,[string]$playback,[string]$output=$script:autoRequest.Output,[string]$wave=$AdaptiveFixture){
 & $actor -ControlRoot $A0603AutoControl -Step $step -Nonce $script:autoRequest.Nonce -PlayerPid 313 -ObservedOutput $output -ObservedWav $wave -Playback $playback
}
$A0603AutoControl=Join-Path $OutputRoot 'Control'
$ev=Join-Path $OutputRoot 'Evidence'
$null=New-Item -ItemType Directory -Path $A0603AutoControl,$ev
$run=Join-Path $OutputRoot 'A06-03_fixture'
$ordinaryPlayer='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
$ordinaryPlayerHash='fixture-app-hash'
$ordinaryWavHash='fixture-wav-hash'
$AdaptiveFixture='C:\Users\fixture\Downloads\Stage4-48k-stereo.wav'
$freq=1000
$script:events=@()
$script:clock=100
$script:pidValue=313
$script:autoPlayerId=0
$checks=[ordered]@{}

New-A0603AutoRequest 'CONTROLLER_READY' 'before installation'
$oldNonce=$script:autoRequest.Nonce
Assert (-not(Read-A0603AutoConfirmation 'CONTROLLER_READY')) 'Installation was released without controller readiness'
Send-Observation 'CONTROLLER_READY' 'STOPPED'
Assert ((Read-A0603AutoConfirmation 'CONTROLLER_READY') -and $script:autoPlayerId -eq 313) 'Pre-install player was not pinned'
$checks.PreInstallRequiresLiveController='PASS_MOCK'

Start-A0603Confirmation 'OUTPUT_WAV_READY' 'select output'
Assert (-not(Test-A0603Confirmation 'OUTPUT_WAV_READY')) 'Older readiness released output stage'
Expect-Error {& $actor -ControlRoot $A0603AutoControl -Step 'CONTROLLER_READY' -Nonce $oldNonce -Status ABORT} '*changed'
Expect-Error {Send-Observation 'OUTPUT_WAV_READY' 'STOPPED' 'wrong output'} '*does not match*'
Assert (-not(Test-A0603Confirmation 'OUTPUT_WAV_READY')) 'Wrong output released setup'
Send-Observation 'OUTPUT_WAV_READY' 'STOPPED'
Assert (Test-A0603Confirmation 'OUTPUT_WAV_READY') 'Verified output did not release setup'
$checks.StaleResponseAndWrongOutputRejected='PASS_MOCK'

Start-A0603Confirmation 'PLAYBACK_READY' 'play once'
Assert (-not(Test-A0603Confirmation 'PLAYBACK_READY')) 'Setup response released playback'
Expect-Error {Send-Observation 'PLAYBACK_READY' 'STOPPED'} '*does not match*'
Expect-Error {Send-Observation 'PLAYBACK_READY' 'PLAYING_ONCE' $script:autoRequest.Output 'other.wav'} '*does not match*'
Send-Observation 'PLAYBACK_READY' 'PLAYING_ONCE'
$script:pidValue=314
Expect-Error {Test-A0603Confirmation 'PLAYBACK_READY'} '*cannot identify*'
$script:pidValue=313
Assert (Test-A0603Confirmation 'PLAYBACK_READY') 'Verified one-shot playback did not release the technical gate'
$checks.PlayOnceRequiresWavAndLivePid='PASS_MOCK'

Start-A0603Confirmation 'PLAYBACK_READY' 'play once'
& $actor -ControlRoot $A0603AutoControl -Step 'PLAYBACK_READY' -Nonce $script:autoRequest.Nonce -Status ABORT
Expect-Error {Test-A0603Confirmation 'PLAYBACK_READY'} '*controller canceled*'
New-A0603AutoRequest 'CONTROLLER_READY' 'readiness'
$script:clock=$script:autoStepDeadline
Expect-Error {Read-A0603AutoConfirmation 'CONTROLLER_READY'} '*controller timed out*'
$checks.AbortAndPreInstallTimeoutFailClosed='PASS_MOCK'
Assert (@($script:events -like '*ENTER_RECEIVED').Count -eq 0) 'Auto mode recorded a console confirmation'
$checks.NoConsoleInput='PASS_MOCK'

$result=[ordered]@{Checks=$checks;RunnerSHA256=(Get-FileHash -LiteralPath $runner).Hash;LiveInstall='NOT_RUN';LiveUi='NOT_RUN';LivePlayback='NOT_RUN'}
$result|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $OutputRoot 'AutoControlOfflineResult.json') -Encoding UTF8
$result|ConvertTo-Json -Depth 4
