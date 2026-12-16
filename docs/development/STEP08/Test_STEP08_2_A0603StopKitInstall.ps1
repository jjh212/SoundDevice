# Exercise the Program 1 artifact and replacement transaction on temp files only.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'A0603StopEvidenceKit.ps1')
$tokens=$null;$errors=$null
$path=Join-Path $PSScriptRoot 'Install_STEP08_2_A0603Meter.ps1'
$ast=[Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
if($errors){throw ($errors|Out-String)}
$identity=$ast.EndBlock.Statements | Where-Object {
 $_ -is [Management.Automation.Language.AssignmentStatementAst] -and $_.Left.Extent.Text -ceq '$MeterInput'
}
. ([scriptblock]::Create($identity.Extent.Text))
foreach($function in $ast.EndBlock.Statements|Where-Object {$_ -is [Management.Automation.Language.FunctionDefinitionAst]}){
 . ([scriptblock]::Create($function.Extent.Text))
}
$env:GIT_TERMINAL_PROMPT='0'
$env:GCM_INTERACTIVE='never'
$root=Join-Path $env:TEMP ('SDA0603StopKitTest-'+[guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $root
function Enter-StopEvidenceColdInstall {
 if($blocked){throw $blocked}
 $lock=[IO.File]::Open((Join-Path $root 'Fixture.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 $script:guard=[ordered]@{Lock=$lock;Reservation=[Threading.EventWaitHandle]::new($false,[Threading.EventResetMode]::ManualReset)}
 $script:guardHandles=@($script:guard.Lock.SafeFileHandle,$script:guard.Reservation.SafeWaitHandle)
 return $script:guard
}

function Get-FixtureLayout([string]$run) {
 foreach($item in Get-ChildItem -LiteralPath $run -Recurse -Force){
  if($item.PSIsContainer){"Directory $($item.FullName)"}
  else{"File $($item.FullName) $((Get-FileHash -LiteralPath $item.FullName).Hash)"}
 }
}

function Confirm-FixtureGuard {
 if(!$script:guardHandles -or @($script:guardHandles|Where-Object IsClosed).Count){
  throw 'Cold-install guard is not held during installation'
 }
}

$copyFiles=(Get-Item Function:\Install-MeterFiles).ScriptBlock
$replaceDll=(Get-Item Function:\Install-StopEvidenceDll).ScriptBlock
function Install-MeterFiles([string]$support,[string]$inputs,$files,[switch]$CheckOnly) {
 if($observeCold){Confirm-FixtureGuard}
 & $copyFiles $support $inputs $files -CheckOnly:$CheckOnly
}
function Install-StopEvidenceDll([string]$run,[string]$inputs,$kit) {
 Confirm-FixtureGuard
 & $replaceDll $run $inputs $kit
}

try{
 $old=Get-MeterInputs (Join-Path $root 'prior')
 $candidate=Get-MeterInputs (Join-Path $root 'candidate') $A0603StopKit
 $files=[ordered]@{'A0603StopCapture.exe'=$A0603StopKit.Collector;'Read_A0603StartupTrace.exe'=$A0603StopKit.Decoder}
 Confirm-MeterInputs $candidate $files $A0603StopKit
 $run=Join-Path $root 'FixtureRun'
 $null=New-Item -ItemType Directory -Path $run
 $destination=Join-Path $run 'SoundDeviceAsio.dll'
 $backup=Join-Path $run 'SoundDeviceAsio.PreStopEvidence.dll'
 $support=Join-Path $run 'StopEvidenceSupport'
 Copy-Item -LiteralPath (Join-Path $old 'SoundDeviceAsio.dll') -Destination $destination
 foreach($existingSupport in $false,$true){
  if($existingSupport){
   $null=New-Item -ItemType Directory -Path $support
   [IO.File]::WriteAllText((Join-Path $support 'ExistingReceipt.json'),'fixture')
  }
  foreach($blocked in 'CLOSE_FOOBAR_AND_ASIO_HOST_BEFORE_INSTALL','FIXTURE_INSTALL_LOCK_BUSY'){
   $before=@(Get-FixtureLayout $run)
   try{$null=Install-StopEvidenceKit $run $candidate $files $A0603StopKit;throw 'Cold install unexpectedly accepted'}
   catch{if($_.Exception.Message -cne $blocked){throw}}
   $after=@(Get-FixtureLayout $run)
   if(Compare-Object $before $after){throw "Guard failure changed fixture files: $blocked"}
  }
 }
 $blocked=$null
 $before=@(Get-FixtureLayout $run)
 $check=Install-StopEvidenceKit $run $candidate $files $A0603StopKit -CheckOnly
 if($check.Missing -ne 2 -or (Compare-Object $before @(Get-FixtureLayout $run))){throw 'Check-only modified fixture'}
 $observeCold=$true
 $installed=Install-StopEvidenceKit $run $candidate $files $A0603StopKit
 $observeCold=$false
 if($installed.Missing -ne 2 -or $installed.DllAction -cne 'REPLACE'){throw 'Tool install did not stage both files'}
 if(@($script:guardHandles|Where-Object {!$_.IsClosed}).Count){
  throw 'Cold-install guard remained open after installation'
 }
 $reopened=[IO.File]::Open((Join-Path $root 'Fixture.lock'),[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 $reopened.Dispose()
 Confirm-MeterHash $destination $A0603StopKit.Dll
 Confirm-MeterHash $backup $MeterInput.Dll
 $state=Get-StopEvidenceDllAction $run $A0603StopKit
 if($state -cne 'REUSE'){throw 'Second invocation would replace the installed DLL'}
 $retry=Install-StopEvidenceKit $run $candidate $files $A0603StopKit
 if($retry.Missing -ne 0 -or $retry.DllAction -cne 'REUSE'){throw 'Retry did not reuse installed kit'}
 [pscustomobject]@{CheckOnly='PASS_NO_WRITES';BusyAndLockFailure='NO_PATH_CHANGES_WITH_OR_WITHOUT_SUPPORT';
  Guard='HELD_DURING_SUPPORT_COPY_AND_DLL_REPLACEMENT_THEN_RELEASED';Binaries='TWO_STAGED';
  ColdReplacement='COMMITTED_WITH_PRIOR_DLL_BACKUP';Retry='REUSE';FieldInstallation='NOT_RUN'}
}finally{
 $resolved=[IO.Path]::GetFullPath($root)
 if([IO.Path]::GetDirectoryName($resolved) -ieq ([IO.Path]::GetFullPath($env:TEMP)).TrimEnd('\','/') -and
    [IO.Path]::GetFileName($resolved) -cmatch '^SDA0603StopKitTest-[a-f0-9]{32}$'){
  $item=Get-Item -LiteralPath $resolved -Force -ErrorAction SilentlyContinue
  if($item -and !($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){
   Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction SilentlyContinue
  }
 }
}
