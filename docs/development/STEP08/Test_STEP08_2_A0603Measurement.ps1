# The fixture DLL uses the same scheduler, transport and ETW path without a kernel lease.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Build,[Parameter(Mandatory=$true)][string]$Output)
$ErrorActionPreference='Stop'
$Build=(Resolve-Path -LiteralPath $Build).Path
$Output=[IO.Path]::GetFullPath($Output)
$null=New-Item -ItemType Directory -Path $Output -Force
$entry=Join-Path $PSScriptRoot 'Invoke_STEP08_2_A0603Measurement.ps1'
$resultScript=Join-Path $PSScriptRoot 'A0603StopEvidenceResult.ps1'
. $resultScript
$errors=$null;$tokens=$null
$ast=[Management.Automation.Language.Parser]::ParseFile($entry,[ref]$tokens,[ref]$errors)
if($errors){throw ($errors|Out-String)}
$main=$ast.EndBlock.Statements|Where-Object {
 $_ -is [Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -ceq 'Invoke-A0603StopMeasurement'
}
$child=Join-Path $Output 'FixtureMeasurement.ps1'
$lines=@('param([int]$Producer,[string]$Build,[string]$Output,[string]$ResultScript)',
 '$ErrorActionPreference="Stop"','. $ResultScript',$main.Extent.Text,
 '$ctx=@{Receiver=(Join-Path $Build "A0603StopCapture.exe");Decoder=(Join-Path $Build "Read_A0603StartupTrace.exe");',
 ' Directory=$Output;ProducerPid=$Producer;Identity=@{Fixture=$true;HostPid=$Producer}}',
 'try{exit (Invoke-A0603StopMeasurement $ctx)}catch{Write-Host $_.Exception.Message;exit 1}')
$lines|Set-Content -LiteralPath $child -Encoding UTF8

function Open-FixtureProcess([string]$file,[string[]]$arguments) {
 $info=[Diagnostics.ProcessStartInfo]::new()
 $info.FileName=$file
 $info.Arguments=(@($arguments|ForEach-Object{'"'+$_+'"'}) -join ' ')
 $info.CreateNoWindow=$true
 $info.UseShellExecute=$false
 $info.RedirectStandardOutput=$true
 $info.RedirectStandardError=$true
 $info.RedirectStandardInput=$true
 return [Diagnostics.Process]::Start($info)
}

function Wait-FixtureLine($process,[string]$expected,$log) {
 $deadline=[Diagnostics.Stopwatch]::StartNew()
 while($deadline.ElapsedMilliseconds -lt 10000){
  $line=$process.StandardOutput.ReadLineAsync()
  if(!$line.Wait([Math]::Max(1,10000-[int]$deadline.ElapsedMilliseconds)) -or $null -eq $line.Result){break}
  $log.Add($line.Result)
  if($line.Result -like "$expected*"){return}
 }
 throw "Missing fixture output $expected. $($log -join ' | ')"
}

$cases=@(
 @{Name='Normal';Milliseconds=11500},
 @{Name='BeyondOldDeadline';Milliseconds=39500},
 @{Name='EarlyStop';Milliseconds=2500},
 @{Name='RealAbnormalTerminal';Milliseconds=2500;FixtureMode='fault';Expected='TERMINAL_ABNORMAL'},
 @{Name='RealDestructorCleanup';Milliseconds=2500;FixtureMode='cleanup';Expected='ACTIVE_STOP_UNVERIFIED'}
)
$runs=@(foreach($case in $cases){
 $directory=Join-Path $Output $case.Name
 $request=Join-Path $Output ($case.Name+'.stop')
  if(Test-Path -LiteralPath $request){throw "Fixture output directory already contains a Stop request: $request"}
 $hostLog=[Collections.Generic.List[string]]::new()
 $measurementLog=[Collections.Generic.List[string]]::new()
 $fixtureArgs=@((Join-Path $Build 'A0603StopFixture.dll'),$request)
 if($case.FixtureMode){$fixtureArgs+=@($case.FixtureMode)}
 $fixture=Open-FixtureProcess (Join-Path $Build 'A0603StopFixtureHost.exe') $fixtureArgs
 $meter=$null
 try{
  Wait-FixtureLine $fixture 'PLAYING pid=' $hostLog
  $meter=Open-FixtureProcess (Join-Path $PSHOME 'powershell.exe') @(
   '-NoProfile','-ExecutionPolicy','Bypass','-File',$child,'-Producer',[string]$fixture.Id,
   '-Build',$Build,'-Output',$directory,'-ResultScript',$resultScript)
  Wait-FixtureLine $meter 'MEASUREMENT_START' $measurementLog
  $meterOut=$meter.StandardOutput.ReadToEndAsync()
  $meterError=$meter.StandardError.ReadToEndAsync()
  $hostOut=$fixture.StandardOutput.ReadToEndAsync()
  $hostError=$fixture.StandardError.ReadToEndAsync()
  Start-Sleep -Milliseconds $case.Milliseconds
  if($meter.HasExited){throw "$($case.Name) exited before Stop"}
  [IO.File]::WriteAllText($request,'Stop')
  if(!$meter.WaitForExit(20000) -or !$fixture.WaitForExit(5000)){throw "$($case.Name) did not return after Stop"}
  $measurementLog.Add($meterOut.Result)
  $measurementLog.Add($meterError.Result)
  $hostLog.Add($hostOut.Result)
  $hostLog.Add($hostError.Result)
  $measurementLog|Set-Content -LiteralPath (Join-Path $directory 'Program2.log') -Encoding UTF8
  $hostLog|Set-Content -LiteralPath (Join-Path $directory 'FixtureHost.log') -Encoding UTF8
  $found=Get-Content -Raw -LiteralPath (Join-Path $directory 'StopEvidenceResult.json')|ConvertFrom-Json
  if($case.FixtureMode){
   if($meter.ExitCode -ne 1 -or $found.Reasons -cnotcontains $case.Expected -or $found.Transport.terminal_seen -cne '1'){
    throw "Unexpected fixture failure result in $($case.Name): $($found.Reasons -join ',')"
   }
  }elseif($fixture.ExitCode -ne 0 -or !$found.ActiveStop -or $found.ActiveStop.status_u32 -cne '0' -or
           $found.Transport.terminal_normal -cne '1' -or !$found.TerminalDebt){
   throw "Incomplete real terminal or Stop for $($case.Name): $($found.Reasons -join ',')"
  }elseif($case.Name -eq 'EarlyStop'){
   if($meter.ExitCode -ne 1 -or $found.Reasons -cnotcontains 'OBSERVATION_UNDER_10_SECONDS'){throw 'Early Stop was accepted'}
  }elseif($found.P1SpanSeconds -lt $case.Milliseconds/1000-1 -or $found.P2SpanSeconds -lt $case.Milliseconds/1000-1){
   throw 'Capture ended before the requested Stop'
  }
  [pscustomobject]@{Case=$case.Name;Exit=$meter.ExitCode;Status=$found.Status;Reasons=$found.Reasons;
   P1Seconds=$found.P1SpanSeconds;P2Seconds=$found.P2SpanSeconds;TerminalDebtTicks=$found.TerminalDebt.Ticks;
   ActiveStop=$found.ActiveStop.status_u32;Terminal=$found.Transport.terminal_normal;StandardInput='OPEN_UNTIL_EXIT'}
 }finally{
  if($meter){if(!$meter.HasExited){$meter.Kill()};$meter.Dispose()}
  if(!$fixture.HasExited){$fixture.Kill()}
  $fixture.Dispose()
 }
})
if(!@($runs|Where-Object {$_.Case -ne 'EarlyStop' -and $_.Status -ceq 'EVIDENCE_COMPLETE' -and $_.Exit -eq 0}).Count){
 throw 'No complete real fixture Stop with zero debt and recovered gaps'
}

$good=$runs | Where-Object {$_.Status -ceq 'EVIDENCE_COMPLETE'} | Select-Object -First 1
$source=Join-Path $Output $good.Case
$negative=@(
 @{Name='MissingDebt';Change='trace';Stage='EXIT_DEBT';Expected='TERMINAL_DEBT_UNVERIFIED'},
 @{Name='PositiveDebt';Change='trace';Stage='EXIT_DEBT';Field='arg0';Value='1';Expected='TERMINAL_DEBT_NONZERO'},
 @{Name='WrongEpoch';Change='trace';Stage='ACTIVE_STOP';Field='epoch';Value='99';Expected='ACTIVE_STOP_UNVERIFIED'},
 @{Name='FailedStop';Change='trace';Stage='ACTIVE_STOP';Field='status_u32';Value='5';Expected='ACTIVE_STOP_FAILED'},
 @{Name='MissingStop';Change='trace';Stage='ACTIVE_STOP';Expected='ACTIVE_STOP_UNVERIFIED'},
 @{Name='DestructorCleanup';Change='trace';Stage='ACTIVE_STOP';Field='stage';Value='CLEANUP_STOP';Expected='ACTIVE_STOP_UNVERIFIED'},
 @{Name='WrongHost';Change='pid';Expected='RECEIVER_PID_MISMATCH'},
 @{Name='MissingTerminal';Change='meta';Key='terminal_seen';Value='0';Expected='TERMINAL_MISSING'},
 @{Name='AbnormalTerminal';Change='meta';Key='terminal_reason';Value='5';Expected='TERMINAL_ABNORMAL'},
 @{Name='UnrecoveredFinalGap';Change='p2';Expected='FINAL_2T_GAP_UNRECOVERED_P2'}
)
$checks=@(foreach($case in $negative){
 $dir=Join-Path $Output $case.Name
 $null=New-Item -ItemType Directory -Path $dir
 foreach($name in 'P2.csv','CaptureResult.txt','Captured.wav','MeasurementTrace.csv'){
  Copy-Item -LiteralPath (Join-Path $source $name) -Destination $dir
 }
 $producer=([int](Get-Content -Raw -LiteralPath (Join-Path $source 'StopEvidenceResult.json')|ConvertFrom-Json).ProducerPid)
 switch($case.Change){
  'trace' {
   $path=Join-Path $dir 'MeasurementTrace.csv'
   $trace=@(Import-Csv -LiteralPath $path)
   if($case.Field){foreach($row in $trace){if($row.stage -ceq $case.Stage){$row.($case.Field)=$case.Value}}}
   else{$trace=@($trace|Where-Object stage -CNE $case.Stage)}
   $trace|Export-Csv -LiteralPath $path -NoTypeInformation
  }
  'pid' {$producer++}
  'meta' {
   $path=Join-Path $dir 'CaptureResult.txt'
   (Get-Content -LiteralPath $path) -replace ('^'+$case.Key+'=.*'),($case.Key+'='+$case.Value)|Set-Content -LiteralPath $path
  }
  'p2' {
   $path=Join-Path $dir 'P2.csv'
   $rows=@(Import-Csv -LiteralPath $path)
   $rows[-1].p2_qpc=[string]([long]$rows[-2].p2_qpc+[long]$rows[-1].frequency/100)
   $rows|Export-Csv -LiteralPath $path -NoTypeInformation
   $meta=Join-Path $dir 'CaptureResult.txt'
   $terminal=[long]$rows[-1].p2_qpc+1
   $signal=$terminal+[long]$rows[-1].frequency
   (Get-Content -LiteralPath $meta) -replace '^terminal_qpc=.*',"terminal_qpc=$terminal" -replace
    '^stop_signal_qpc=.*',"stop_signal_qpc=$signal"|Set-Content -LiteralPath $meta
  }
 }
 $report=Get-A0603StopEvidence $dir $producer 0
 if($report.Status -cne 'HOLD' -or $report.Reasons -cnotcontains $case.Expected){
  throw "$($case.Name) not classified: $($report.Reasons -join ',')"
 }
 [pscustomobject]@{Case=$case.Name;Status=$report.Status;Reasons=$report.Reasons}
})
$summary=[ordered]@{FixtureRuns=$runs;NegativeCases=$checks}
$summary|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $Output 'Preflight.json') -Encoding UTF8
$summary|ConvertTo-Json -Depth 7
