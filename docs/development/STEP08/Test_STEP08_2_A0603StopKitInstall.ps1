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
 if($busy){throw 'CLOSE_FOOBAR_AND_ASIO_HOST_BEFORE_INSTALL'}
 $lock=[IO.File]::Open((Join-Path $root 'Fixture.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 return [ordered]@{Lock=$lock;Reservation=[Threading.EventWaitHandle]::new($false,[Threading.EventResetMode]::ManualReset)}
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
 $busy=$true
 try{Install-StopEvidenceDll $run $candidate $A0603StopKit;throw 'Busy fixture accepted'}
 catch{if($_.Exception.Message -cne 'CLOSE_FOOBAR_AND_ASIO_HOST_BEFORE_INSTALL'){throw}}
 Confirm-MeterHash $destination $MeterInput.Dll
 if(Test-Path -LiteralPath $backup){throw 'Busy fixture created backup'}
 $busy=$false
 $count=Install-MeterFiles $support $candidate $files -CheckOnly
 if($count -ne 2 -or (Test-Path -LiteralPath $support)){throw 'Check-only modified fixture'}
 $count=Install-MeterFiles $support $candidate $files
 if($count -ne 2){throw 'Tool install did not stage both files'}
 Install-StopEvidenceDll $run $candidate $A0603StopKit
 Confirm-MeterHash $destination $A0603StopKit.Dll
 Confirm-MeterHash $backup $MeterInput.Dll
 $state=Get-StopEvidenceDllAction $run $A0603StopKit
 if($state -cne 'REUSE'){throw 'Second invocation would replace the installed DLL'}
 Install-StopEvidenceDll $run $candidate $A0603StopKit
 [pscustomobject]@{CheckOnly='PASS_NO_WRITES';Busy='REJECTED_BASELINE_PRESERVED';Binaries='TWO_STAGED';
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
