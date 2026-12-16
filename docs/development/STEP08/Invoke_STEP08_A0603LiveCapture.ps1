# Capture only. The active foobar2000 session is neither started nor stopped here.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$RunRoot)

$ErrorActionPreference='Stop'
[long]$frames=0
$wav='NONE'
$resultDir=$null
try{
 $runId='A06-03_20261216-212517_dc0bd594'
 $lab='D:\SoundDeviceLab\STEP08_A06_Field'
 $expectedRun=Join-Path $lab "Runs\$runId"
 if([IO.Path]::GetFullPath($RunRoot) -ine $expectedRun){throw 'WRONG_INSTALLED_RUN'}
 $journal=Join-Path $lab 'ActiveRecovery.json'
 $journalHash='DD0D19E51E0B68427B75F38516F118D4CA63D8FDA0E44BF93A28DDDC144F0A15'
 if((Get-FileHash -LiteralPath $journal).Hash -cne $journalHash){throw 'INSTALL_JOURNAL_UNVERIFIED'}
 $receipt=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'CaptureSupportReceipt.json')|ConvertFrom-Json
 if($receipt.RunId -cne $runId -or $receipt.JournalSHA256 -cne $journalHash){throw 'CAPTURE_SUPPORT_UNVERIFIED'}
 $dll=Join-Path $expectedRun 'SoundDeviceAsio.dll'
 $exe=Join-Path $PSScriptRoot 'A0603Capture.exe'
 if((Get-FileHash -LiteralPath $dll).Hash -cne 'C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2' -or
    (Get-FileHash -LiteralPath $exe).Hash -cne '8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'){
  throw 'CAPTURE_SUPPORT_BYTES_UNVERIFIED'
 }
 $player='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
 $apps=@(Get-Process -Name foobar2000 -ErrorAction SilentlyContinue)
 if($apps.Count -ne 1 -or $apps[0].Path -ine $player -or
    $apps[0].SessionId -ne [Diagnostics.Process]::GetCurrentProcess().SessionId -or
    (Get-FileHash -LiteralPath $player).Hash -cne 'C9B869BF1855D0D2D996307FBA1BE307A5571A9C8522B6C212547C3B42BADB56'){
  throw 'DESIGNATED_FOOBAR2000_NOT_RUNNING'
 }
 $modules=@(Get-Process -Id $apps[0].Id -Module|Where-Object ModuleName -IEQ 'SoundDeviceAsio.dll')
 if($modules.Count -ne 1 -or $modules[0].FileName -ine $dll){throw 'CAPTURE_CAPABLE_ASIO_MODULE_NOT_LOADED'}

 $name=(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $resultDir=Join-Path $env:USERPROFILE "Downloads\SoundDevice-A06-03-Capture\$name"
 $null=New-Item -ItemType Directory -Path $resultDir
 Push-Location $resultDir
 try{ $null=& $exe ([string]$apps[0].Id);$code=$LASTEXITCODE }finally{Pop-Location}
 $result=@{}
 foreach($line in Get-Content -LiteralPath (Join-Path $resultDir 'CaptureResult.txt')){
  $parts=$line -split '=',2
  if($parts.Count -eq 2){$result[$parts[0]]=$parts[1]}
 }
 if(-not [long]::TryParse($result.frames,[ref]$frames) -or $frames -lt 0 -or $frames -gt 1444096){
  $frames=0
  throw 'INVALID_CAPTURE_REPORT'
 }
 if($result.file -ceq 'Captured.wav'){
  $file=Get-Item -LiteralPath (Join-Path $resultDir 'Captured.wav')
  if($file.Length -ne 44+8*$frames){throw 'WAV_LENGTH_MISMATCH'}
  $wav=$file.FullName
 }
 if($code -ne 0 -or $result.result -cne 'PASS' -or $frames -le 0 -or $wav -eq 'NONE'){throw "RECEIVER_FAILED $($result.reason)"}
 Write-Host "CAPTURE=PASS FRAMES=$frames FILE=$wav REASON=$($result.reason) H=$($result.H) S=$($result.S)"
 Write-Host "RESULT_DIR=$resultDir"
}catch{
 Write-Host "CAPTURE=FAIL FRAMES=$frames FILE=$wav REASON=$($_.Exception.Message)"
 if($resultDir){Write-Host "RESULT_DIR=$resultDir"}
 throw
}
