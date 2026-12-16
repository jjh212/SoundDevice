# Exercise the actual upgrade functions against temporary files and mocked host queries.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$VerifiedCaptureTree,
 [switch]$Preferred32,
 [string]$BaselineCaptureDll
)
$ErrorActionPreference='Stop'
$tokens=$null
$parseErrors=$null
$runner=Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
$entry=Join-Path $PSScriptRoot 'Invoke_STEP08_A0603LiveCapture.ps1'
$ast=[Management.Automation.Language.Parser]::ParseFile($runner,[ref]$tokens,[ref]$parseErrors)
if($parseErrors.Count){throw ($parseErrors|Out-String)}
$functions=@('Hash','Check-Hash','Atomic','Same-Binding','Active-At','Get-A0603DllHash','Assert-A0603CaptureUpgradeIdle','Install-A0603CaptureSupport')
foreach($name in $functions){
 $astFunction=$ast.Find({param($a) $a -is [Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -ceq $name},$true)
 . ([scriptblock]::Create($astFunction.Extent.Text))
}
$A0603CaptureSupportTree=$VerifiedCaptureTree
$A0603Preferred32=$Preferred32
$preferred32Helper=Join-Path $PSScriptRoot 'A0603Preferred32.ps1'
if($Preferred32){. $preferred32Helper;Check-Hash $BaselineCaptureDll $A0603Preferred32Input.BaselineDll}
$fixedCaptureDllHash='C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2'
$fixedCaptureExeHash='8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'
$fixedCaptureRunId='A06-03_MOCK'
$fixedCaptureRoot=Join-Path $env:TEMP ('A0603UpgradeMock-'+[guid]::NewGuid().ToString('N'))
$cls='mock:CLSID'
$asio='mock:ASIO'
$clsid='{81482BB3-3A83-46DF-92E9-39D0526A6FA1}'
$candidate=[pscustomobject]@{Instance='mock';SYS='mock-sys';INF='mock-inf';CAT='mock-cat'}
function Get-Process { param($Name,$ErrorAction) if($script:scenario -ceq 'PLAYER_OPEN'){'foobar2000'} }
function Owner-Present { ($script:scenario -ceq 'RESERVATION_AT_RECHECK' -and $script:routeCalls -eq 2) }
function Get-ItemProperty { param($LiteralPath) [pscustomobject]@{CLSID=$clsid} }
function Get-Item {
 param($LiteralPath,[switch]$Force)
 if($LiteralPath -ceq "$cls\InprocServer32"){
  $key=[pscustomobject]@{Path=$registration}
  $key|Add-Member -MemberType ScriptMethod -Name GetValue -Value {param($name) $this.Path}
  return $key
 }
 Microsoft.PowerShell.Management\Get-Item -LiteralPath $LiteralPath -Force:$Force
}
function Routes {
 param($folder)
 $null=New-Item -ItemType Directory -Path $folder -Force
 $script:routeCalls++
 $sessions=@()
 if($script:scenario -ceq 'ROUTE_CONFLICT'){$sessions=@([pscustomobject]@{State=1;Endpoint='mock-target';Name='mock-client'})}
 [pscustomobject]@{Valid=$true;Endpoints=@([pscustomobject]@{Id='mock-target'});Sessions=$sessions}
}
function Binding { param($id) return $candidate }
function Query-D3 {
 param($EvidencePath,$Stage,[switch]$AllowOfflineSnapshot)
 [pscustomobject]@{Devices=1;Online=0;Active=[int]($script:scenario -ceq 'ACTIVE_D3');Running=0;Revoked=0}
}

foreach($scenario in 'PLAYER_OPEN','ROUTE_CONFLICT','RESERVATION_AT_RECHECK','ACTIVE_D3','BAD_JOURNAL','IDLE_INSTALL'){
 $script:scenario=$scenario
 $script:routeCalls=0
 $OutputRoot=Join-Path $fixedCaptureRoot $scenario
 $runs=Join-Path $OutputRoot 'Runs'
 $run=Join-Path $runs $fixedCaptureRunId
 $null=New-Item -ItemType Directory -Path $run -Force
 $journal=Join-Path $OutputRoot 'ActiveRecovery.json'
 $registration=Join-Path $run 'SoundDeviceAsio.dll'
 $backup=Join-Path $run 'SoundDeviceAsio.PlaybackOnly.dll'
 $receipt=Join-Path $run 'CaptureSupport/CaptureSupportReceipt.json'
 [IO.File]::WriteAllText($registration,'old playback fixture')
 $playbackOnlyDllHash=Hash $registration
 $priorHash=$playbackOnlyDllHash
 $candidateHash=$fixedCaptureDllHash
 if($Preferred32){
  Copy-Item -LiteralPath $registration -Destination $backup
  Copy-Item -LiteralPath $BaselineCaptureDll -Destination $registration -Force
  $backup=Join-Path $run 'SoundDeviceAsio.Capture128.dll'
  $receipt=Join-Path $run 'Preferred32Support/CaptureSupportReceipt.json'
  $priorHash=$A0603Preferred32Input.BaselineDll
  $candidateHash=$A0603Preferred32Input.Dll
 }
 $script:j=[pscustomobject]@{Run=$run;ActivationEnabled=$true;madeAsio=$true;madeCls=$true;Original=$candidate;
  CandidateEndpoint=@{Id='mock-target'};A0603Recovery=@{PlaybackOnly=$true;Candidate=$candidate;RegisteredDll=$registration}}
 Atomic $journal ($script:j|ConvertTo-Json -Depth 5)
 $fixedCaptureJournalHash=Hash $journal
 if($scenario -ceq 'BAD_JOURNAL'){Atomic $journal '{}'}
 $before=Hash $journal
 $errorText=$null
 try{Install-A0603CaptureSupport $entry}catch{$errorText=$_.Exception.Message}
 Check-Hash $journal $before
 if($scenario -cne 'IDLE_INSTALL'){
  $expectedError=switch($scenario){
   'PLAYER_OPEN'{'Close the player and observers'}
   'ROUTE_CONFLICT'{'endpoint idle state is unverified'}
   'RESERVATION_AT_RECHECK'{'ASIO registration or reservation changed'}
   'ACTIVE_D3'{'Ownership changed'}
   'BAD_JOURNAL'{'SHA256 mismatch'}
  }
  if($errorText -notlike "*$expectedError*" -or (Test-Path -LiteralPath $backup) -or (Test-Path -LiteralPath $receipt)){
   throw "Unexpected upgrade result for $scenario : $errorText"
  }
  Check-Hash $registration $priorHash
  [pscustomobject]@{Scenario=$scenario;Replacement='BLOCKED';Journal='UNCHANGED'}
  continue
 }
 if($errorText){throw $errorText}
 Install-A0603CaptureSupport $entry
 Check-Hash $registration $candidateHash
 Check-Hash $backup $priorHash
 if($Preferred32){Check-Hash (Join-Path $run 'SoundDeviceAsio.PlaybackOnly.dll') $playbackOnlyDllHash}
 Check-Hash $journal $before
 if(-not(Test-Path -LiteralPath $receipt)){throw 'Missing verified upgrade receipt'}
 $fixedCaptureRoot=$OutputRoot
 $Case='Recover'
 $dll=$registration
 if((Get-A0603DllHash) -cne $candidateHash){throw 'New DLL was not recognized for this exact journal'}
 [pscustomobject]@{Scenario=$scenario;Replacement='VERIFIED_AND_IDEMPOTENT';Journal='UNCHANGED';RecoveryDllIdentity='VERIFIED'}
}
