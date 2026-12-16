# Stage 4 observation only. The field runner owns install and rollback.
function Invoke-D0Tool([string]$Executable,[string[]]$Arguments,[string]$LogName,[int]$Seconds=15) {
 $stdout=Join-Path $ev "$LogName.log"
 $stderr=Join-Path $ev "$LogName.stderr.log"
 $commandLine=($Arguments|ForEach-Object {Quote $_}) -join ' '
 $p=Start-Process -FilePath $Executable -ArgumentList $commandLine -NoNewWindow -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
 try{
  if(-not $p.WaitForExit($Seconds*1000)){
   if(-not $p.HasExited){$p.Kill()}
   $null=$p.WaitForExit(2000)
   throw "$LogName timed out"
  }
  $p.WaitForExit()
  [pscustomobject]@{Exit=$p.ExitCode;Output=(Get-Content -Raw -LiteralPath $stdout);Error=(Get-Content -Raw -LiteralPath $stderr)}
 }finally{$p.Dispose()}
}
function Invoke-D0Wpr([string[]]$Arguments,[string]$LogName,[int]$Seconds=15) {
 $scoped=$Arguments+@('-instancename',$script:d0Trace.Instance)
 Invoke-D0Tool $wpr $scoped $LogName $Seconds
}
function Assert-D0Budget {
 if((Qpc)-$script:d0Trace.CaptureStartQpc -ge 180*$freq){
  $script:d0Trace.Issues+='OBSERVATION_TIMEOUT'
  throw 'WPR observation exceeded 180 seconds at a stage boundary'
 }
}
function Write-D0Phase([string]$Phase,[string]$TargetEndpoint) {
 [pscustomobject][ordered]@{Stage=$Phase;UTC=[DateTime]::UtcNow.ToString('o');QPC=(Qpc);
  Frequency=$freq;Adapter=$instance;Endpoint=$TargetEndpoint} |
  Export-Csv -LiteralPath (Join-Path $ev 'PowerTimeline.csv') -Append -NoTypeInformation -Encoding UTF8
}
function Write-D0TraceAnchor([string]$Phase) {
 $q=Qpc
 $utc=[DateTime]::UtcNow.ToString('o')
 $marker="SoundDeviceD0|$Phase|QPC=$q|Frequency=$freq|UTC=$utc"
 $result=Invoke-D0Wpr @('-marker',$marker) "WprMarker-$Phase"
 if($result.Exit -ne 0){throw "WPR marker failed: $Phase ($($result.Exit))"}
 Write-D0Phase $Phase
}
function Start-D0Observation {
 $script:d0Trace=[ordered]@{Instance=('SDD0'+[guid]::NewGuid().ToString('N'));Owned=$false;InstallAttempted=$false;
  InstallRecheck='NOT_REACHED';StartMarker='NOT_ATTEMPTED';EndMarker='NOT_ATTEMPTED';CollectorStatus='NOT_ATTEMPTED';
  EtlPreserved=$false;HeaderLossCheck='NOT_ATTEMPTED';
  Target='NOT_REACHED';Gate='NOT_REACHED';StartQpc=(Qpc);Trace='PREFLIGHT_UNVERIFIED';Issues=@();Cause='INCONCLUSIVE'}
 $existing=Invoke-D0Tool $wpr @('-status','collectors','-details') 'WprExisting'
 $sessions=Invoke-D0Tool $logman @('query','-ets') 'EtwExisting'
 if($existing.Exit -ne 0 -or $sessions.Exit -ne 0){throw 'Existing ETW session state is unverified'}
 if($existing.Output -match '(?im)^WPR recording is in progress' -or
    $sessions.Output -match '(?im)^\s*(?:WPR[_ -]|NT Kernel Logger(?:\s{2,}|$))'){
  $script:d0Trace.Trace='CONFLICT'
  throw 'Existing WPR or conflicting kernel trace detected before install'
 }
 if($existing.Output -notmatch '(?im)^\s*WPR is not recording\s*$' -or
    $sessions.Output -notmatch '(?im)^\s*The command completed successfully\.\s*$'){
  $script:d0Trace.Trace='PREFLIGHT_UNVERIFIED'
  throw 'Existing ETW session output could not be verified'
 }
 $script:d0Trace.Trace='START_FAILED'
 try{
  $start=Invoke-D0Wpr @('-start','Power','-filemode') 'WprStart' 30
  if($start.Exit -ne 0){throw "WPR Power start failed ($($start.Exit))"}
  $script:d0Trace.Owned=$true
 }catch{
  # A failed client may have opened its unique instance before returning.
  try{
   $check=Invoke-D0Wpr @('-status') 'WprStartFailureStatus'
   if($check.Exit -eq 0 -and $check.Output -match '(?im)^WPR recording is in progress'){$script:d0Trace.Owned=$true}
  }catch{$script:d0Trace.Issues+='START_CLEANUP_STATUS_UNVERIFIED'}
  throw
 }
 $script:d0Trace.CaptureStartQpc=Qpc
 $script:d0Trace.Trace='RECORDING'
 try{Write-D0TraceAnchor 'TraceStart';$script:d0Trace.StartMarker='RECORDED'}
 catch{$script:d0Trace.StartMarker='FAILED';$script:d0Trace.Issues+='START_MARKER_FAILED';throw}
}
function Stop-D0Observation {
 if(-not $script:d0Trace.Owned){return}
 if($script:d0Trace.CaptureStartQpc -and (Qpc)-$script:d0Trace.CaptureStartQpc -ge 180*$freq -and
    'OBSERVATION_TIMEOUT' -notin $script:d0Trace.Issues){$script:d0Trace.Issues+='OBSERVATION_TIMEOUT'}
 $startState=$script:d0Trace.Trace
 try{
  try{Write-D0TraceAnchor 'BeforeRollback';$script:d0Trace.EndMarker='RECORDED'}
  catch{$script:d0Trace.EndMarker='FAILED';$script:d0Trace.Issues+='END_MARKER_FAILED'}
  $script:d0Trace.CollectorStatus='UNVERIFIED'
  try{
   $collectors=Invoke-D0Wpr @('-status','collectors','-details') 'WprFinalCollectors'
   $names=[regex]::Matches($collectors.Output,'(?im)^[ \t]*Collector Name[ \t]*:[ \t]*\S')
   $counts=[regex]::Matches($collectors.Output,'(?im)^[ \t]*Events Lost[ \t]*:[ \t]*[0-9][0-9,]*[ \t]*\r?$')
   if($collectors.Exit -eq 0 -and $collectors.Output -match '(?im)^WPR recording is in progress'){
    if($collectors.Output -match '(?im)^[ \t]*(?:Events Lost|Buffers Lost|Dropped event)[ \t]*:[ \t]*[0-9,]*[1-9]'){
     $script:d0Trace.CollectorStatus='EVENT_LOSS'
     $script:d0Trace.Issues+='COLLECTOR_LOSS'
    }elseif($names.Count -gt 0 -and $names.Count -eq $counts.Count){
     $script:d0Trace.CollectorStatus='VERIFIED_ZERO'
    }
   }
  }catch{Write-Warning "WPR collector status could not be confirmed: $($_.Exception.Message)"}
  if($script:d0Trace.CollectorStatus -ceq 'UNVERIFIED'){$script:d0Trace.Issues+='COLLECTOR_STATUS_UNVERIFIED'}
  $stop=Invoke-D0Wpr @('-stop',(Join-Path $ev 'Power.etl')) 'WprStop' 45
  if($stop.Exit -ne 0){throw "WPR Power stop failed ($($stop.Exit))"}
  $script:d0Trace.Owned=$false
  if($startState -ceq 'START_FAILED'){$script:d0Trace.Issues+='PARTIAL_START_CAPTURE'}
  $script:d0Trace.Trace='SAVED'
 }catch{
  $script:d0Trace.Trace='STOP_FAILED'
  try{
   $cancel=Invoke-D0Wpr @('-cancel') 'WprCancel'
   if($cancel.Exit -eq 0){$script:d0Trace.Owned=$false}
  }catch{$script:d0Trace.Issues+='CANCEL_UNVERIFIED'}
  throw
 }
}
function Complete-D0Observation {
 if(-not $script:d0Trace){return}
 try{
  $etl=Join-Path $ev 'Power.etl'
  $script:d0Trace.EtlPreserved=(Test-Path -LiteralPath $etl -PathType Leaf) -and (Get-Item -LiteralPath $etl).Length -gt 0
  if($script:d0Trace.Trace -ceq 'SAVED'){
   if(-not $script:d0Trace.EtlPreserved){
    $script:d0Trace.Trace='ETL_MISSING'
   }else{
    $stats=Invoke-D0Tool $xperf @('-i',$etl,'-a','tracestats') 'PowerTraceStats' 30
    $buffers=[regex]::Match($stats.Output,'(?im)^\s*Total # Lost Buffers\s*:\s*(\d+)\s*$')
    $events=[regex]::Match($stats.Output,'(?im)^\s*Total # Lost Events\s*:\s*(\d+)\s*$')
    if($stats.Exit -ne 0 -or -not $buffers.Success -or -not $events.Success){
     $script:d0Trace.HeaderLossCheck='UNVERIFIED'
     $script:d0Trace.Trace='LOSS_UNVERIFIED'
    }else{
     $script:d0Trace.LostBuffers=[long]$buffers.Groups[1].Value
     $script:d0Trace.LostEvents=[long]$events.Groups[1].Value
     $script:d0Trace.HeaderLossCheck=if($script:d0Trace.LostBuffers -or $script:d0Trace.LostEvents){'EVENT_LOSS'}else{'VERIFIED_ZERO'}
     $script:d0Trace.Trace=if($script:d0Trace.HeaderLossCheck -ceq 'EVENT_LOSS' -or $script:d0Trace.CollectorStatus -ceq 'EVENT_LOSS'){
      'EVENT_LOSS'
     }elseif($script:d0Trace.StartMarker -cne 'RECORDED' -or $script:d0Trace.EndMarker -cne 'RECORDED' -or
             $script:d0Trace.CollectorStatus -cne 'VERIFIED_ZERO'){
      'CAPTURED_UNVERIFIED'
     }else{'CAPTURED'}
    }
   }
  }
 }catch{
  $script:d0Trace.HeaderLossCheck='UNVERIFIED'
  $script:d0Trace.Trace='LOSS_UNVERIFIED'
  throw
 }finally{
  Atomic (Join-Path $ev 'PowerObservation.json') ($script:d0Trace|ConvertTo-Json -Depth 5)
 }
}
