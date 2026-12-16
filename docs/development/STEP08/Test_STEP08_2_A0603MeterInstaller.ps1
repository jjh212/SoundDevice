# Run Program 1 in a child process with its input left open, on temporary paths only.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$installer=Join-Path $PSScriptRoot 'Install_STEP08_2_A0603Meter.ps1'
$tokens=$null
$errors=$null
$ast=[Management.Automation.Language.Parser]::ParseFile($installer,[ref]$tokens,[ref]$errors)
if($errors){throw ($errors|Out-String)}
$functions=@($ast.EndBlock.Statements | Where-Object {$_ -is [Management.Automation.Language.FunctionDefinitionAst]})
$identity=$ast.EndBlock.Statements | Where-Object {
 $_ -is [Management.Automation.Language.AssignmentStatementAst] -and $_.Left.Extent.Text -ceq '$MeterInput'
}
. ([scriptblock]::Create($identity.Extent.Text))
$commands=@($ast.FindAll({param($node) $node -is [Management.Automation.Language.CommandAst]},$true) |
 ForEach-Object {$_.GetCommandName()} | Sort-Object -Unique)
if($commands -match 'Read-Host|Start-Process|Start-Job|Start-Sleep|logman|wpr|Invoke-Expression'){
 throw "Unexpected input, waiting, trace or measurement commands: $commands"
}
$fetch=$functions | Where-Object Name -CEQ 'Get-MeterInputs'
$git=$functions | Where-Object Name -CEQ 'Invoke-MeterGit'
. ([scriptblock]::Create($git.Extent.Text))
. ([scriptblock]::Create($fetch.Extent.Text))
$env:GIT_TERMINAL_PROMPT='0'
$env:GCM_INTERACTIVE='never'
$temp=[IO.Path]::GetFullPath($env:TEMP)
$root=Join-Path $temp ('SDA0603MeterTest-'+[guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $root
$caseScript=Join-Path $root 'Fixture.ps1'
$unit=@(
 'param([switch]$CheckOnly)'
 '$ErrorActionPreference="Stop"'
 $identity.Extent.Text
) + @($functions | Where-Object Name -CNotIn 'Get-MeterRun','Get-MeterInputs' | ForEach-Object {$_.Extent.Text}) + @(
 'function Get-MeterRun { if($env:METER_TEST_REJECT_RUN -eq "1"){throw "ASIO_REGISTRATION_MISMATCH"}; return $env:METER_TEST_RUN }'
 'function Get-MeterInputs([string]$checkout) { return $env:METER_TEST_INPUTS }'
 'exit (Invoke-MeterProgram -CheckOnly:$CheckOnly)'
)
$unit -join [Environment]::NewLine | Set-Content -LiteralPath $caseScript -Encoding UTF8
$names=@('A0603Capture.exe','Read_A0603StartupTrace.exe')
$cases=@(
 @{Name='InstallMissingTools';Existing=@();Exit=0;Expected='PROGRAM1_INSTALL=PASS'}
 @{Name='ReuseBothTools';Existing=$names;Exit=0;Expected='PROGRAM1_INSTALL=PASS'}
 @{Name='FillMissingTool';Existing=@($names[0]);Exit=0;Expected='PROGRAM1_INSTALL=PASS'}
 @{Name='RejectUnexpectedDestination';Existing=@($names[1]);CorruptDestination=$true;Exit=1;Expected='SHA256_MISMATCH'}
 @{Name='RejectCorruptPinnedFile';Existing=@();CorruptInput=$true;Exit=1;Expected='CANDIDATE_MANIFEST_FILE_MISMATCH'}
 @{Name='RejectOtherRegistration';Existing=@();RejectRun=$true;Exit=1;Expected='ASIO_REGISTRATION_MISMATCH'}
 @{Name='CheckOnly';Existing=@();CheckOnly=$true;Exit=0;Expected='PROGRAM1_CHECK=PASS MISSING=2'}
)
try{
 $package=Get-MeterInputs (Join-Path $root 'package')
 foreach($case in $cases){
  $run=Join-Path $root $case.Name
  $support=Join-Path $run 'Preferred32Support'
  $null=New-Item -ItemType Directory -Path $support -Force
  $untouched='Invoke_STEP08_A0603LiveCapture.ps1','CaptureSupportReceipt.json','TraceSession.json'
  foreach($name in $untouched){
   [IO.File]::WriteAllText((Join-Path $support $name),"Existing fixture: $name")
  }
  foreach($name in $case.Existing){
   Copy-Item -LiteralPath (Join-Path $package $name) -Destination $support
  }
  if($case.CorruptDestination){
   [IO.File]::AppendAllText((Join-Path $support $names[1]),'corrupt')
  }
  $inputs=$package
  if($case.CorruptInput){
   $inputs=Join-Path $run 'bad-input'
   Copy-Item -LiteralPath $package -Destination $inputs -Recurse
   [IO.File]::AppendAllText((Join-Path $inputs $names[1]),'corrupt')
  }
  $before=@(Get-ChildItem -LiteralPath $support -File|Get-FileHash|ForEach-Object{"$($_.Path) $($_.Hash)"})
  $child=[Diagnostics.ProcessStartInfo]::new()
  $child.FileName=Join-Path $PSHOME 'powershell.exe'
  $child.Arguments='-NoProfile -ExecutionPolicy Bypass -File "'+$caseScript+'"'
  if($case.CheckOnly){$child.Arguments+=' -CheckOnly'}
  $child.UseShellExecute=$false
  $child.CreateNoWindow=$true
  $child.RedirectStandardInput=$true
  $child.RedirectStandardOutput=$true
  $child.RedirectStandardError=$true
  $child.EnvironmentVariables['METER_TEST_RUN']=$run
  $child.EnvironmentVariables['METER_TEST_INPUTS']=$inputs
  $child.EnvironmentVariables['METER_TEST_REJECT_RUN']=[int][bool]$case.RejectRun
  $watch=[Diagnostics.Stopwatch]::StartNew()
  $proc=[Diagnostics.Process]::Start($child)
  try{
   $stdout=$proc.StandardOutput.ReadToEndAsync()
   $stderr=$proc.StandardError.ReadToEndAsync()
   if(!$proc.WaitForExit(15000)){$proc.Kill();throw "$($case.Name) did not exit with standard input open"}
   if($proc.ExitCode -ne $case.Exit -or $stdout.Result -notlike "*$($case.Expected)*" -or $stderr.Result){
    throw "$($case.Name) exit=$($proc.ExitCode) stdout=$($stdout.Result) stderr=$($stderr.Result)"
   }
   $after=@(Get-ChildItem -LiteralPath $support -File|Get-FileHash|ForEach-Object{"$($_.Path) $($_.Hash)"})
   if(@(Compare-Object $before $after | Where-Object SideIndicator -EQ '<=').Count){
    throw "$($case.Name) changed an existing file"
   }
   $expected=if($case.Exit -or $case.CheckOnly){@($untouched)+@($case.Existing)}else{@($untouched)+$names}
   $actual=@(Get-ChildItem -LiteralPath $support -Force|Select-Object -ExpandProperty Name)
   if(Compare-Object $expected $actual){throw "$($case.Name) wrote unexpected files"}
   if(!$case.Exit -and !$case.CheckOnly){
    foreach($name in $names){
     if((Get-FileHash -LiteralPath (Join-Path $support $name)).Hash -cne
        (Get-FileHash -LiteralPath (Join-Path $package $name)).Hash){throw "$($case.Name) installed unexpected bytes"}
    }
   }
   [pscustomobject]@{Case=$case.Name;Exit=$proc.ExitCode;Stdout=$stdout.Result.Trim();ElapsedMs=$watch.ElapsedMilliseconds;
    StandardInput='HELD_OPEN_UNTIL_EXIT';ExistingFilesMatch=$true;ExpectedOutputFiles=$actual}
  }finally{$proc.Dispose()}
 }
}finally{
 $resolved=[IO.Path]::GetFullPath($root)
 if([IO.Path]::GetDirectoryName($resolved) -ieq $temp.TrimEnd('\','/') -and
    [IO.Path]::GetFileName($resolved) -cmatch '^SDA0603MeterTest-[a-f0-9]{32}$' -and
    (Test-Path -LiteralPath $resolved -PathType Container)){
  $item=Get-Item -LiteralPath $resolved -Force
  if(!($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){
   Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction SilentlyContinue
  }
 }
}
