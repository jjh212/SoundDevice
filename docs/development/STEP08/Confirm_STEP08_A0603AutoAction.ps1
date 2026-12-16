# Records an actuator observation. This script never interacts with app or console UI.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$ControlRoot,
 [Parameter(Mandatory=$true)][ValidateSet('CONTROLLER_READY','OUTPUT_WAV_READY','PLAYBACK_READY')][string]$Step,
 [Parameter(Mandatory=$true)][ValidatePattern('^[a-f0-9]{32}$')][string]$Nonce,
 [ValidateSet('CONFIRMED','ABORT')][string]$Status='CONFIRMED',
 [int]$PlayerPid,
 [string]$ObservedOutput,
 [string]$ObservedWav,
 [ValidateSet('STOPPED','PLAYING_ONCE')][string]$Playback
)
$ErrorActionPreference='Stop'
$requestPath=Join-Path $ControlRoot 'Request.json'
$raw=Get-Content -Raw -LiteralPath $requestPath
$request=$raw|ConvertFrom-Json
if($request.Step -cne $Step -or $request.Nonce -cne $Nonce){throw 'The requested controller action has changed'}
if($Status -ceq 'CONFIRMED'){
 if($PlayerPid -le 0 -or ($request.Pid -and $request.Pid -ne $PlayerPid) -or
    $ObservedWav -ine $request.Wav -or ($Step -ne 'CONTROLLER_READY' -and $ObservedOutput -cne $request.Output) -or
    ($Step -ceq 'PLAYBACK_READY' -and $Playback -cne 'PLAYING_ONCE') -or
    ($Step -cne 'PLAYBACK_READY' -and $Playback -cne 'STOPPED')){
  throw 'Controller observation does not match the requested app action'
 }
}
$response=[ordered]@{RunId=$request.RunId;Step=$Step;Nonce=$Nonce;Status=$Status;Pid=$PlayerPid;
 Player=$request.Player;Output=$ObservedOutput;Wav=$ObservedWav;Playback=$Playback;ObservedUtc=[DateTime]::UtcNow.ToString('o')}
$path=Join-Path $ControlRoot ($Nonce+'.json')
$staged=$path+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
try{
 [IO.File]::WriteAllText($staged,($response|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
 if((Get-Content -Raw -LiteralPath $requestPath) -cne $raw){throw 'Controller action expired or advanced'}
 [IO.File]::Move($staged,$path)
}finally{
 if(Test-Path -LiteralPath $staged){Remove-Item -LiteralPath $staged}
}
