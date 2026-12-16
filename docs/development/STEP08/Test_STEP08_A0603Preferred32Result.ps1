# Synthetic CSV fixtures for the field classifier. No app or driver is invoked.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'A0603Preferred32.ps1')

$fixture=Join-Path $env:TEMP ('SDA0603Timing-'+[guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $fixture
$negotiation=Join-Path $fixture 'Negotiation.csv'
$p2=Join-Path $fixture 'P2.csv'
$frequency=9600000

function Invoke-Fixture([int]$h,[int]$records,[int]$p1Delay,[int]$p2Delay,[switch]$Recover,[switch]$Abnormal) {
 $period=$h*200
 $trace=@(
  'qpc,pid,instance,stage,status_u32,generation,epoch,rate,arg0,arg1,arg2,arg3'
  '10,24344,9,BUFFER_LIMITS,0,0,0,48000,32,4096,32,1'
  "20,24344,9,CREATE_BUFFERS_RESULT,0,0,0,48000,$h,2,0,0"
  "30,24344,9,START_RESULT,0,1,1,48000,$h,0,0,0"
 )
 [IO.File]::WriteAllLines($negotiation,$trace)
 $rows=[Text.StringBuilder]::new()
 $null=$rows.AppendLine('epoch,seq,first_frame,generation,p1_qpc,p2_qpc,frequency,rate,H,S')
 for($i=0;$i -lt $records;$i++){
  $nominal=100+$i*$period
  $p1=$nominal
  $received=$nominal+10
  if($i -ge 2){
   $recovery=if($Recover){($i-2)*[int]($period/2)}else{0}
   $p1+=[Math]::Max(0,$p1Delay-$recovery)
   $received+=[Math]::Max(0,$p2Delay-$recovery)
  }
  $null=$rows.AppendLine("1,$i,$($i*$h),$i,$p1,$received,$frequency,48000,$h,$h")
 }
 [IO.File]::WriteAllText($p2,$rows.ToString())
 $frames=$records*$h
 $capture=if($Abnormal){@{result='FAIL';reason='ABNORMAL_CAPTURE_TERMINAL';records=$records}}
 elseif($frames -ge 1440000){@{result='PASS';reason='COMPLETE_WINDOW';records=$records}}
 else{@{result='PASS';reason='COMPLETE_AT_STREAM_END';records=$records}}
 return (Get-A0603Preferred32Result $fixture $capture $frames)
}

function Assert-Fixture([string]$name,$result,[string]$connection,[string]$capture,[string]$supply,[string]$screen,[bool]$renegotiate) {
 $expected="$connection/$capture/$supply/$screen/$renegotiate"
 $actual="$($result.ConnectionStatus)/$($result.CaptureStatus)/$($result.SupplyStability)/$($result.GapScreen)/$($result.LargerHostPeriodReview)"
 if($actual -cne $expected){
  throw "$name expected $expected, observed $actual (summary $($result.Status), max P1/P2 $($result.MaxP1GapMs)/$($result.MaxP2GapMs) ms)"
 }
 $expectedPass=$connection -ceq 'CONNECTED_32F' -and $supply -ceq 'STABLE_WINDOW'
 if(($result.Status -ceq 'PASS_32F_WINDOW') -ne $expectedPass -or !$result.SequenceContinuous -or
    $result.Renegotiation -cne 'NOT_REQUESTED'){throw "$name returned an inconsistent summary"}
 [pscustomobject]([ordered]@{Case=$name}+$result)
}

try{
 $gap=Invoke-Fixture 32 45000 ($frequency*5) ($frequency*5)
 Assert-Fixture 'Five-second interruption' $gap 'CONNECTED_32F' 'COMPLETE_WINDOW' 'UNSTABLE' 'EXCEEDED' $true
 if($gap.Status -cne 'UNSTABLE_32F_WINDOW' -or $gap.Frames -ne 1440000 -or $gap.Records -ne 45000 -or
    $gap.GapsOver2T.P1 -ne 1 -or $gap.GapsOver2T.P2 -ne 1 -or $gap.EndTimingOffsetMs.P1 -ne 5000){
  throw 'Five-second interruption evidence missing'
 }
 $equal=Invoke-Fixture 32 45000 6400 6400 -Recover
 Assert-Fixture '32f exact 2T boundary' $equal 'CONNECTED_32F' 'COMPLETE_WINDOW' 'STABLE_WINDOW' 'WITHIN' $false
 Assert-Fixture '32f one tick over 2T, recovered' (Invoke-Fixture 32 45000 6401 6401 -Recover) 'CONNECTED_32F' 'COMPLETE_WINDOW' 'REVIEW_REQUIRED' 'EXCEEDED' $false
 Assert-Fixture '32f P2-only gap, recovered' (Invoke-Fixture 32 45000 0 6401 -Recover) 'CONNECTED_32F' 'COMPLETE_WINDOW' 'REVIEW_REQUIRED' 'EXCEEDED' $false
 Assert-Fixture '32f early normal end' (Invoke-Fixture 32 4 0 0) 'CONNECTED_32F' 'INCOMPLETE_WINDOW' 'NOT_ESTABLISHED' 'WITHIN' $false
 Assert-Fixture '32f abnormal terminal' (Invoke-Fixture 32 4 0 0 -Abnormal) 'CONNECTED_32F' 'CAPTURE_FAILED' 'UNSTABLE' 'WITHIN' $true
 Assert-Fixture '128f exact 2T boundary' (Invoke-Fixture 128 11250 25600 25600 -Recover) 'HOST_SELECTED_OTHER_H' 'COMPLETE_WINDOW' 'STABLE_WINDOW' 'WITHIN' $false
 Assert-Fixture '128f sustained overrun' (Invoke-Fixture 128 11250 ($frequency*5) ($frequency*5)) 'HOST_SELECTED_OTHER_H' 'COMPLETE_WINDOW' 'UNSTABLE' 'EXCEEDED' $false
}finally{
 Remove-Item -LiteralPath $negotiation,$p2 -ErrorAction SilentlyContinue
 Remove-Item -LiteralPath $fixture -ErrorAction SilentlyContinue
}
