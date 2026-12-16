[CmdletBinding()]
param([string]$OutputRoot=(Join-Path $env:TEMP ('SDA0603InstallOnly-'+[guid]::NewGuid().ToString('N').Substring(0,8))))
$ErrorActionPreference='Stop'
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
$errors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$null,[ref]$errors)
if($errors){throw ($errors|Out-String)}
function Get-Branch([string]$needle){
 $ast=$tree.Find({param($node) $node -is [Management.Automation.Language.IfStatementAst] -and
  $node.Clauses[0].Item1.Extent.Text.Contains($needle)},$true)
 if(-not $ast){throw "Missing runner branch: $needle"}
 return $ast
}
$installBranch=$tree.Find({
 param($node) $node -is [Management.Automation.Language.IfStatementAst] -and
 $node.Clauses[0].Item1.Extent.Text -ceq '$A0603PlaybackInstall' -and
 $node.Clauses[0].Item2.Extent.Text.Contains('PlaybackInstallReceipt.json')
},$true)
if(-not $installBranch -or -not $installBranch.ElseClause.Extent.Text.Contains('Capture-Trial')){
 throw 'Missing exclusive install-versus-capture branches'
}
$finishInstall=[scriptblock]::Create($installBranch.Extent.Text)
$restoreGuard=[scriptblock]::Create((Get-Branch '$finish -cne ''INSTALLED_FOR_PLAYBACK''').Extent.Text)
foreach($name in 'Get-A0603DllHash','Query-D3','Atomic'){
 $node=$tree.Find({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$true)
 . ([scriptblock]::Create($node.Extent.Text))
}
function Assert([bool]$condition,[string]$message){if(-not $condition){throw $message}}
function Get-ItemProperty { @{CLSID=$script:registeredClsid} }
function Get-Item {
 $item=New-Object PSObject
 $item|Add-Member ScriptMethod GetValue {param($name) $script:registeredDll}
 $item
}
function Hash { Get-A0603DllHash }
function Qpc { 100 }
function Read-D3Snapshot {$script:state}
function Capture-Trial {throw 'Install-only branch called capture'}
function Restore-Field {++$script:restoreCalls}
$run=Join-Path $OutputRoot 'A06-03_20261216-000000_aaaaaaaa'
$ev=Join-Path $run 'Evidence'
$null=New-Item -ItemType Directory -Path $ev
$A0603PlaybackInstall=$true
$Case='A06-03'
$script:j=@{ActivationEnabled=$true}
$script:restoreCalls=0
$want=@{SYS='CANDIDATE';INF='INF';CAT='CAT'}
$name='DSDPCM (Sound-Device)'
$dll='fixture.dll'
$cls='fixture-cls'
$asio='fixture-asio'
$clsid='fixture-clsid'
$script:registeredClsid=$clsid
$script:registeredDll=$dll
$finish='NOT_STARTED'
. $finishInstall
. $restoreGuard
$receipt=Get-Content -Raw -LiteralPath (Join-Path $ev 'PlaybackInstallReceipt.json')|ConvertFrom-Json
Assert ($finish -ceq 'INSTALLED_FOR_PLAYBACK' -and $script:restoreCalls -eq 0 -and
 $receipt.Playback -ceq 'NOT_RUN' -and $receipt.Capture -ceq 'NOT_RUN' -and
 $receipt.AsioOutput -ceq 'ASIO+DSD : DSDPCM (Sound-Device)') 'Successful installation did not leave the target available'
$script:registeredDll='wrong.dll'
$finish='NOT_STARTED'
try{. $finishInstall;throw 'Unexpected installation success'}
catch{Assert ($_.Exception.Message -ceq 'Installed ASIO registration identity differs') 'Wrong registration was accepted'}
. $restoreGuard
Assert ($script:restoreCalls -eq 1) 'Installation failure did not enter existing rollback'
$script:state=[pscustomobject]@{Qpc=100;Devices=1;Online=0;Active=0;Running=0;Generation=0;Revoked=0}
$null=Query-D3 -AllowOfflineSnapshot
try{Query-D3;throw 'Strict D3 acquired offline'}
catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'Strict D3 online check changed'}
$script:state.Devices=2
try{Query-D3 -AllowOfflineSnapshot;throw 'Installer allowed ambiguous devices'}
catch{Assert ($_.Exception.Message -ceq 'D3 sole online device unavailable') 'Installer topology guard changed'}
$result=[ordered]@{
 InstalledBranch='PASS_MOCK_REGISTERED_WITHOUT_CAPTURE_OR_ROLLBACK'
 FailedRegistration='PASS_MOCK_EXISTING_ROLLBACK'
 OfflineInstallSnapshot='PASS_MOCK_STRICT_GATE_STILL_REJECTS_OFFLINE'
 RealInstall='NOT_RUN'
 RealPlayback='NOT_RUN'
 RunnerSHA256=(Get-FileHash -LiteralPath $runner).Hash
}
$result|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $OutputRoot 'OfflineResult.json') -Encoding UTF8
$result|ConvertTo-Json -Depth 4
