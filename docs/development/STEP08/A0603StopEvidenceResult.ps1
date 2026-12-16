# Interpret closure evidence from the released reader. This function has no host side effects.
function Get-A0603StopEvidence([string]$directory,[int]$expectedPid,[int]$receiverExit) {
 $failures=[Collections.Generic.List[string]]::new()
 $meta=@{}
 foreach($line in Get-Content -LiteralPath (Join-Path $directory 'CaptureResult.txt')){
  $pair=$line -split '=',2
  if($pair.Count -eq 2){$meta[$pair[0]]=$pair[1]}
 }
 $rows=@(Import-Csv -LiteralPath (Join-Path $directory 'P2.csv'))
 $trace=@(Import-Csv -LiteralPath (Join-Path $directory 'MeasurementTrace.csv'))
 if($meta.producer_pid -cne [string]$expectedPid){$failures.Add('RECEIVER_PID_MISMATCH')}
 if($receiverExit -ne 0 -or $meta.result -cne 'TRANSPORT_COMPLETE'){$failures.Add('RECEIVER_INCOMPLETE')}
 if($meta.terminal_seen -cne '1'){$failures.Add('TERMINAL_MISSING')}
 elseif($meta.terminal_normal -cne '1' -or $meta.terminal_reason -cne '0'){$failures.Add('TERMINAL_ABNORMAL')}
 if($meta.stop_result_signal -cne '1'){$failures.Add('STOP_RESULT_SIGNAL_MISSING')}

 $epoch=$null
 $attach=$null
 $debt=$null
 $stop=$null
 $frequency=0L
 $p1Span=$null
 $p2Span=$null
 $timing=$null
 if(!$rows.Count){
  $failures.Add('NO_PCM_RECORDS')
 }else{
  $first=$rows[0]
  $epoch=[long]$first.epoch
  $frequency=[long]$first.frequency
  $initialFrame=[long]$first.first_frame
  $sequence=[long]$first.seq
  $generation=[long]$first.generation
  $frame=$initialFrame
  $p1Start=[long]$first.p1_qpc
  $p2Start=[long]$first.p2_qpc
  $prev=[long[]]@($p1Start,$p2Start)
  $start=[long[]]@($p1Start,$p2Start)
  $priorPhase=[decimal[]]@(0,0)
  $anchors=[decimal[]]@(0,0)
  $over=[int[]]@(0,0)
  $max=[long[]]@(0,0)
  $pending=[bool[]]@($false,$false)
  $lastGap=[object[]]@($null,$null)
  $lastRecovery=[object[]]@($null,$null)
  $period=32*[decimal]$frequency
  $valid=$epoch -gt 0 -and $frequency -gt 0 -and $p1Start -gt 0
  if($valid){
   for($i=0;$i -lt $rows.Count;$i++){
    $row=$rows[$i]
    $current=[long[]]@([long]$row.p1_qpc,[long]$row.p2_qpc)
    if([long]$row.epoch -ne $epoch -or [long]$row.frequency -ne $frequency -or [long]$row.rate -ne 48000 -or
       [long]$row.H -ne 32 -or [long]$row.S -ne 32 -or [long]$row.seq -ne $sequence -or
       [long]$row.generation -ne $generation -or [long]$row.first_frame -ne $frame -or
       $current[1] -lt $current[0] -or ($i -gt 0 -and ($current[0] -le $prev[0] -or $current[1] -lt $prev[1]))){
     $valid=$false;break
    }
    for($boundary=0;$boundary -lt 2;$boundary++){
     $gap=$current[$boundary]-$prev[$boundary]
     $phase=[decimal]($current[$boundary]-$start[$boundary])*48000-$i*$period
     $max[$boundary]=[Math]::Max($max[$boundary],$gap)
     if([decimal]$gap*48000 -gt 2*$period){
      $over[$boundary]++
      $anchors[$boundary]=$priorPhase[$boundary]
      $lastGap[$boundary]=$sequence
      $lastRecovery[$boundary]=$null
      $pending[$boundary]=$true
     }elseif($pending[$boundary] -and $phase -le $anchors[$boundary]){
      $lastRecovery[$boundary]=$sequence
      $pending[$boundary]=$false
     }
     $priorPhase[$boundary]=$phase
    }
    $prev=$current
    $sequence++
    $generation++
    $frame+=32
   }
  }
  if(!$valid){$failures.Add('P2_SEQUENCE_OR_CLOCK_MISMATCH')}
  else{
   $p1Span=($prev[0]-$p1Start)/[double]$frequency
   $p2Span=($prev[1]-$p2Start)/[double]$frequency
   if($prev[0]-$p1Start -lt 10*$frequency -or $prev[1]-$p2Start -lt 10*$frequency){$failures.Add('OBSERVATION_UNDER_10_SECONDS')}
   if($frame-$initialFrame -ne [long]$meta.frames -or $rows.Count -ne [long]$meta.records){
    $failures.Add('RECEIVER_COUNT_MISMATCH')
   }
   if($meta.terminal_seen -ceq '1' -and
      ([long]$meta.terminal_epoch -ne $epoch -or [long]$meta.terminal_frames -ne $frame-$initialFrame -or
       [long]$meta.terminal_records -ne $rows.Count -or [long]$meta.terminal_qpc -lt $prev[1])){
    $failures.Add('TERMINAL_STREAM_MISMATCH')
   }
   $wav=Get-Item -LiteralPath (Join-Path $directory 'Captured.wav') -ErrorAction SilentlyContinue
   if(!$wav -or $wav.Length -ne 44+8*($frame-$initialFrame)){$failures.Add('PCM_LENGTH_MISMATCH')}
   $timing=[ordered]@{}
   for($boundary=0;$boundary -lt 2;$boundary++){
    $name=@('P1','P2')[$boundary]
    if($pending[$boundary]){$failures.Add("FINAL_2T_GAP_UNRECOVERED_$name")}
    $timing[$name]=[ordered]@{
     FirstQpc=$start[$boundary];LastQpc=$prev[$boundary];MaxIntervalTicks=$max[$boundary]
     GapsOver2T=$over[$boundary];LastGapSequence=$lastGap[$boundary];LastRecoverySequence=$lastRecovery[$boundary]
     EndTimingOffsetMs=[double]$priorPhase[$boundary]*1000/(48000*$frequency)
    }
   }
  }

  $sameEpoch=@($trace | Where-Object {$_.pid -ceq [string]$expectedPid -and
     $_.epoch -ceq [string]$epoch -and $_.rate -ceq '48000'})
  $attachments=@($sameEpoch | Where-Object {$_.stage -ceq 'CAPTURE_ATTACH'})
  if($attachments.Count -ne 1 -or $attachments[0].status_u32 -cne '0' -or
     $attachments[0].arg2 -cne '32' -or $attachments[0].arg3 -cne '32' -or
     ([decimal]$attachments[0].arg0+4294967296L*[decimal]$attachments[0].arg1) -ne [decimal]$first.seq){
   $failures.Add('ACTIVE_ATTACHMENT_UNVERIFIED')
  }else{
   $attach=$attachments[0]
   $sameStream=@($sameEpoch | Where-Object {$_.instance -ceq $attach.instance -and $_.generation -ceq $attach.generation})
   $debtEvents=@($sameStream | Where-Object {$_.stage -ceq 'EXIT_DEBT'})
   $stopEvents=@($sameStream | Where-Object {$_.stage -ceq 'ACTIVE_STOP'})
   if($debtEvents.Count -ne 1){$failures.Add('TERMINAL_DEBT_UNVERIFIED')}
   else{
    $entry=$debtEvents[0]
    $debtTicks=[decimal]$entry.arg0+4294967296L*[decimal]$entry.arg1
    $debtFrequency=[decimal]$entry.arg2+4294967296L*[decimal]$entry.arg3
    $debt=[ordered]@{Ticks=$debtTicks;Frequency=$debtFrequency;Qpc=[long]$entry.qpc;Status=[long]$entry.status_u32}
    if($debtTicks -ne 0){$failures.Add('TERMINAL_DEBT_NONZERO')}
    if($debtFrequency -ne $frequency -or $debt.Status -ne 0 -or $debt.Qpc -lt $prev[0] -or
       $debt.Qpc -lt [long]$attach.qpc){$failures.Add('TERMINAL_DEBT_EVIDENCE_INVALID')}
   }
   if($stopEvents.Count -ne 1){$failures.Add('ACTIVE_STOP_UNVERIFIED')}
   else{
    $stop=$stopEvents[0]
    if($stop.status_u32 -cne '0' -or $stop.arg0 -cne '32'){$failures.Add('ACTIVE_STOP_FAILED')}
    if(!$debt -or [long]$stop.qpc -lt $debt.Qpc -or [long]$stop.qpc -gt [long]$meta.stop_signal_qpc -or
       [long]$meta.terminal_qpc -gt [long]$meta.stop_signal_qpc){$failures.Add('STOP_EVIDENCE_ORDER_INVALID')}
   }
  }
 }
 $status=if(!$failures.Count){'EVIDENCE_COMPLETE'}else{'HOLD'}
 [ordered]@{Status=$status;Reasons=@($failures.ToArray());ProducerPid=$expectedPid;Epoch=$epoch
  Frequency=$frequency;P1SpanSeconds=$p1Span;P2SpanSeconds=$p2Span;Timing=$timing;Attachment=$attach
  TerminalDebt=$debt;ActiveStop=$stop;Transport=$meta;ReceiverExit=$receiverExit}
}
