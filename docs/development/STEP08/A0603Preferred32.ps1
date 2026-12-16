# Fixed identity shared by the A06-03 candidate preparation and capture commands.
$A0603Preferred32Input = [ordered]@{
 Revision='9750747baf9c866dee7a196616f30f9f59de7eb4'
 Source='69986038c10e650b687e7f1f7deb63a7a7fddb2e'
 ManifestBlob='824aac1e4ff0cf3ffb934742e94c0660ee70d2ee'
 Dll='3D14BE801635A21D0269E57FD3DC8AD846AE20DC1BCD09F54E07E842302EE44B'
 BaselineDll='C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2'
 Collector='8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'
 Decoder='852BC5D288658BA40E5E97714CD7169464C002A556014AF1E9EEECB2FF00C950'
}

function Read-A0603Preferred32Trace([string]$support) {
 $receipt=Get-Content -Raw -LiteralPath (Join-Path $support 'TraceSession.json') | ConvertFrom-Json
 if($receipt.Name -cnotmatch '^SDA0603Preferred32-[0-9a-f]{32}$' -or
    $receipt.Dll -cne $A0603Preferred32Input.Dll){throw 'UNVERIFIED_TRACE_SESSION'}
 return $receipt
}

function Stop-A0603Preferred32Trace([string]$support,$receipt,[string]$resultDir) {
 $logman=Join-Path $env:windir 'System32\logman.exe'
 & $logman stop $receipt.Name -ets | Out-Host
 if($LASTEXITCODE){throw 'TRACE_STOP_FAILED'}
 $etl=Join-Path $support ($receipt.Name+'.etl')
 $destination=Join-Path $resultDir 'Negotiation.etl'
 Copy-Item -LiteralPath $etl -Destination $destination
 return $destination
}

function Get-A0603Preferred32Result([string]$resultDir,$capture,[long]$frames) {
 $trace=@(Import-Csv -LiteralPath (Join-Path $resultDir 'Negotiation.csv'))
 $p2=@(Import-Csv -LiteralPath (Join-Path $resultDir 'P2.csv'))
 if(!$p2.Count){throw 'NO_P2_RECORDS'}
 $h=[long]$p2[0].H
 $epoch=[long]$p2[0].epoch
 $frequency=[long]$p2[0].frequency
 if($h -lt 32 -or $frequency -le 0){throw 'INVALID_P2_PERIOD_OR_CLOCK'}
 $starts=@($trace | Where-Object {
  $_.stage -ceq 'START_RESULT' -and $_.status_u32 -ceq '0' -and $_.rate -ceq '48000' -and
  [long]$_.epoch -eq $epoch -and [long]$_.arg0 -eq $h -and [long]$_.qpc -lt [long]$p2[0].p1_qpc
 })
 if($starts.Count -ne 1){throw 'P2_START_NOT_UNIQUE'}
 $start=$starts[0]
 $negotiation=@($trace | Where-Object {
  $_.instance -ceq $start.instance -and $_.rate -ceq '48000' -and [long]$_.qpc -lt [long]$start.qpc
 } | Sort-Object {[long]$_.qpc})
 $accepted=$negotiation | Where-Object {$_.stage -ceq 'CREATE_BUFFERS_RESULT' -and $_.status_u32 -ceq '0'} | Select-Object -Last 1
 if(!$accepted -or [long]$accepted.arg0 -ne $h){throw 'P2_CREATE_BUFFERS_UNCONFIRMED'}
 $limits=$negotiation | Where-Object {
  $_.stage -ceq 'BUFFER_LIMITS' -and [long]$_.qpc -lt [long]$accepted.qpc
 } | Select-Object -Last 1
 if(!$limits -or $limits.arg0 -cne '32' -or $limits.arg2 -cne '32'){throw 'PREFERRED_32_OFFER_UNCONFIRMED'}

 [long]$sequence=[long]$p2[0].seq
 [long]$generation=[long]$p2[0].generation
 [long]$first=[long]$p2[0].first_frame
 [long]$next=$first
 [long]$prevP1=0
 [long]$prevP2=0
 [long]$maxP1Gap=0
 [long]$maxP2Gap=0
 foreach($row in $p2){
  $p1=[long]$row.p1_qpc
  $qpc=[long]$row.p2_qpc
  if([long]$row.epoch -ne $epoch -or [long]$row.seq -ne $sequence -or [long]$row.generation -ne $generation -or
     [long]$row.first_frame -ne $next -or [long]$row.rate -ne 48000 -or [long]$row.frequency -ne $frequency -or
     [long]$row.H -ne $h -or [long]$row.S -ne $h -or $p1 -le $prevP1 -or $qpc -lt $prevP2 -or $qpc -lt $p1){
   throw 'P2_CONTINUITY_OR_TIMING_VIOLATION'
  }
  if($prevP1){$maxP1Gap=[Math]::Max($maxP1Gap,$p1-$prevP1);$maxP2Gap=[Math]::Max($maxP2Gap,$qpc-$prevP2)}
  $prevP1=$p1
  $prevP2=$qpc
  $sequence++
  $generation++
  $next+=$h
 }
 if($next-$first -ne $frames -or $p2.Count -ne [long]$capture.records){throw 'P2_FRAME_COUNT_MISMATCH'}
 $status='INCOMPLETE_WINDOW'
 if($capture.result -cne 'PASS'){$status='CAPTURE_FAILED'}
 elseif($capture.reason -ceq 'COMPLETE_WINDOW' -and $frames -ge 1440000){
  if($h -ne 32){$status='HOST_SELECTED_OTHER_H'}
  elseif($frames -eq 1440000 -and $p2.Count -eq 45000){$status='PASS_32F_WINDOW'}
 }
 return [ordered]@{
  Status=$status;ProducerPid=[int]$start.pid;Rate=48000;Minimum=[int]$limits.arg0;Preferred=[int]$limits.arg2
  RequestedH=[int]$accepted.arg0;CreateResult=[int]$accepted.status_u32;Epoch=$epoch;H=$h;S=$h
  Frames=$frames;Records=$p2.Count;Continuous=$true;CaptureReason=$capture.reason
  MaxP1GapMs=1000.0*$maxP1Gap/$frequency;MaxP2GapMs=1000.0*$maxP2Gap/$frequency
  Renegotiation='NOT_REQUESTED'
 }
}
