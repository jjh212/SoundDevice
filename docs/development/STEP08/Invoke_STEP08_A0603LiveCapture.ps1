# Capture only. The active foobar2000 session is neither started nor stopped here.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$RunRoot,
 [switch]$Preferred32,
 [switch]$PlaybackFailed
)

function Read-A0603ParentMap {
 if(-not ('A0603ProcessTree' -as [type])){
  Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class A0603ProcessTree {
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 struct Entry {
  public uint Size, Usage, Pid;
  public UIntPtr DefaultHeap;
  public uint Module, Threads, ParentPid;
  public int Priority;
  public uint Flags;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=260)] public string Image;
 }
 [DllImport("kernel32.dll",SetLastError=true)]
 static extern SafeFileHandle CreateToolhelp32Snapshot(uint flags,uint pid);
 [DllImport("kernel32.dll",EntryPoint="Process32FirstW",SetLastError=true)]
 static extern bool First(SafeFileHandle snapshot,ref Entry entry);
 [DllImport("kernel32.dll",EntryPoint="Process32NextW",SetLastError=true)]
 static extern bool Next(SafeFileHandle snapshot,ref Entry entry);
 public static Dictionary<int,int> Read() {
  using(var snapshot=CreateToolhelp32Snapshot(2,0)){
   if(snapshot.IsInvalid)throw new Win32Exception(Marshal.GetLastWin32Error());
   var entry=new Entry{Size=(uint)Marshal.SizeOf(typeof(Entry))};
   if(!First(snapshot,ref entry))throw new Win32Exception(Marshal.GetLastWin32Error());
   var parents=new Dictionary<int,int>();
   do { parents.Add((int)entry.Pid,(int)entry.ParentPid); } while(Next(snapshot,ref entry));
   int end=Marshal.GetLastWin32Error();
   if(end!=18)throw new Win32Exception(end);
   return parents;
  }
 }
}
"@
 }
 return ,([A0603ProcessTree]::Read())
}
function Read-A0603CaptureProcess($process,$parents) {
 $row=[pscustomobject]@{Pid=$process.Id;ParentPid=$null;Image=$null;ImageSHA256=$null;Session=$null;
  StartUtc=$null;ModuleRead='NOT_RUN';DriverModules=@();Error=$null}
 try{
  if($parents.ContainsKey([int]$process.Id)){$row.ParentPid=$parents[[int]$process.Id]}
  $row.Session=$process.SessionId
  $row.StartUtc=$process.StartTime.ToUniversalTime()
  $row.Image=$process.Path
  $row.ImageSHA256=(Get-FileHash -LiteralPath $row.Image).Hash
  $row.DriverModules=@(Get-Process -Id $process.Id -Module -ErrorAction Stop|
    Where-Object ModuleName -IEQ 'SoundDeviceAsio.dll'|ForEach-Object FileName)
  $row.ModuleRead='OK'
 }catch{$row.Error=$_.Exception.Message;$row.ModuleRead='ERROR'}
 return $row
}
function Select-A0603CaptureProducer($player,$helpers,[int]$session,[string]$playerPath,[string]$helperPath,[string]$dll) {
 $playerHash='C9B869BF1855D0D2D996307FBA1BE307A5571A9C8522B6C212547C3B42BADB56'
 $helperHash='FF6693AA03F59914EB260F871C44E13CD0326572CA32DFDC9E96644F2A7A6793'
 if($player.Session -ne $session -or $player.Image -ine $playerPath -or $player.ImageSHA256 -cne $playerHash -or -not $player.StartUtc){
  throw 'DESIGNATED_FOOBAR2000_UNVERIFIED'
 }
 $eligible=@($player)+@($helpers|Where-Object {
  $_.Session -eq $session -and $_.ParentPid -eq $player.Pid -and $_.StartUtc -gt $player.StartUtc -and
  $_.Image -ieq $helperPath -and $_.ImageSHA256 -ceq $helperHash
 })
 if(@($eligible|Where-Object ModuleRead -CNE 'OK').Count){throw 'CAPTURE_MODULE_INSPECTION_FAILED'}
 $mapped=@($eligible|Where-Object {$_.DriverModules.Count -gt 0})
 if($mapped.Count -eq 0){throw 'CAPTURE_CAPABLE_ASIO_MODULE_NOT_LOADED'}
 if($mapped.Count -ne 1){throw 'MULTIPLE_ASIO_MODULE_OWNERS'}
 if($mapped[0].DriverModules.Count -ne 1 -or $mapped[0].DriverModules[0] -ine $dll){throw 'ASIO_MODULE_PATH_UNVERIFIED'}
 return $mapped[0]
}

$ErrorActionPreference='Stop'
[long]$frames=0
$wav='NONE'
$resultDir=$null
$traceReceipt=$null
$traceStopAttempted=$false
try{
 if(-not [Environment]::Is64BitProcess){throw '64_BIT_POWERSHELL_REQUIRED'}
 if($PlaybackFailed -and !$Preferred32){throw 'PLAYBACK_FAILURE_TRACE_REQUIRES_PREFERRED32'}
 $runId='A06-03_20261216-212517_dc0bd594'
 $lab='D:\SoundDeviceLab\STEP08_A06_Field'
 $expectedRun=Join-Path $lab "Runs\$runId"
 if([IO.Path]::GetFullPath($RunRoot) -ine $expectedRun){throw 'WRONG_INSTALLED_RUN'}
 $journal=Join-Path $lab 'ActiveRecovery.json'
 $journalHash='DD0D19E51E0B68427B75F38516F118D4CA63D8FDA0E44BF93A28DDDC144F0A15'
 if((Get-FileHash -LiteralPath $journal).Hash -cne $journalHash){throw 'INSTALL_JOURNAL_UNVERIFIED'}
 $support=Join-Path $expectedRun 'CaptureSupport'
 $dllHash='C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2'
 $exeHash='8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'
 if($Preferred32){
  $support=Join-Path $expectedRun 'Preferred32Support'
  . (Join-Path $support 'A0603Preferred32.ps1')
  $dllHash=$A0603Preferred32Input.Dll
  $decoder=Join-Path $support 'Read_A0603StartupTrace.exe'
  if((Get-FileHash -LiteralPath $decoder).Hash -cne $A0603Preferred32Input.Decoder){throw 'TRACE_DECODER_UNVERIFIED'}
 }
 $receipt=Get-Content -Raw -LiteralPath (Join-Path $support 'CaptureSupportReceipt.json')|ConvertFrom-Json
 if($receipt.RunId -cne $runId -or $receipt.JournalSHA256 -cne $journalHash -or
    $receipt.InstalledDllSHA256 -cne $dllHash -or $receipt.CollectorSHA256 -cne $exeHash){throw 'CAPTURE_SUPPORT_UNVERIFIED'}
 $dll=Join-Path $expectedRun 'SoundDeviceAsio.dll'
 $exe=Join-Path $support 'A0603Capture.exe'
 if((Get-FileHash -LiteralPath $dll).Hash -cne $dllHash -or (Get-FileHash -LiteralPath $exe).Hash -cne $exeHash){
  throw 'CAPTURE_SUPPORT_BYTES_UNVERIFIED'
 }
 $name=(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $resultDir=Join-Path $env:USERPROFILE "Downloads\SoundDevice-A06-03-Capture\$name"
 $null=New-Item -ItemType Directory -Path $resultDir
 if($Preferred32){
  $traceReceipt=Read-A0603Preferred32Trace $support
  if($PlaybackFailed){
   $traceStopAttempted=$true
   $null=Stop-A0603Preferred32Trace $support $traceReceipt $resultDir
   Write-Host 'PLAYBACK=FAIL CAPTURE=NOT_RUN'
   Write-Host "RESULT_DIR=$resultDir"
   return
  }
 }
 $playerPath='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
 $helperPath=Join-Path (Split-Path -Parent $playerPath) 'profile\user-components-x64\foo_out_asio+dsd\ASIOhost64.exe'
 $session=[Diagnostics.Process]::GetCurrentProcess().SessionId
 $observation=[ordered]@{RunId=$runId;Utc=[DateTime]::UtcNow.ToString('o');RegisteredDll=$dll;DllSHA256=$dllHash;
  Session=$session;Players=@();Helpers=@();VerifiedProducer=$null;ReceiverStarted=$false;Result='INCONCLUSIVE'}
 $identityPath=Join-Path $resultDir 'ProducerIdentity.json'
 try{
  $clsid='{81482BB3-3A83-46DF-92E9-39D0526A6FA1}'
  $registration=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\ASIO\DSDPCM (Sound-Device)'
  $inproc=Get-Item -LiteralPath "HKLM:\SOFTWARE\Classes\CLSID\$clsid\InprocServer32"
  if($registration.CLSID -ine $clsid -or $inproc.GetValue('') -ine $dll){throw 'ASIO_REGISTRATION_UNVERIFIED'}
  $parents=Read-A0603ParentMap
  $observation.Players=@(Get-Process -Name foobar2000 -ErrorAction SilentlyContinue|Where-Object SessionId -EQ $session|
    ForEach-Object {Read-A0603CaptureProcess $_ $parents})
  $observation.Helpers=@(Get-Process -Name ASIOhost64,ASIOhost32 -ErrorAction SilentlyContinue|Where-Object SessionId -EQ $session|
    ForEach-Object {Read-A0603CaptureProcess $_ $parents})
  if($observation.Players.Count -ne 1){throw 'DESIGNATED_FOOBAR2000_NOT_UNIQUE'}
  $player=$observation.Players[0]
  $producer=Select-A0603CaptureProducer $player $observation.Helpers $session $playerPath $helperPath $dll
  $currentPlayer=Get-Process -Id $player.Pid
  $currentProducer=Get-Process -Id $producer.Pid
  if($currentPlayer.StartTime.ToUniversalTime() -ne $player.StartUtc -or
     $currentProducer.StartTime.ToUniversalTime() -ne $producer.StartUtc){throw 'CAPTURE_PROCESS_CHANGED'}
  $currentModules=@(Get-Process -Id $producer.Pid -Module -ErrorAction Stop|Where-Object ModuleName -IEQ 'SoundDeviceAsio.dll')
  if($currentModules.Count -ne 1 -or $currentModules[0].FileName -ine $dll -or
     (Get-FileHash -LiteralPath $currentModules[0].FileName).Hash -cne $dllHash){throw 'ASIO_MODULE_CHANGED'}
  $observation.VerifiedProducer=$producer.Pid
  $observation.Result='MODULE_OWNER_VERIFIED'
 }catch{$observation.Result=$_.Exception.Message;throw}
 finally{$observation|ConvertTo-Json -Depth 7|Set-Content -LiteralPath $identityPath -Encoding UTF8}
 $code=$null
 Push-Location $resultDir
 try{
  $observation.ReceiverStarted=$true
  $null=& $exe ([string]$producer.Pid)
  $code=$LASTEXITCODE
 }finally{
  Pop-Location
  $observation.ReceiverExit=$code
  $observation|ConvertTo-Json -Depth 7|Set-Content -LiteralPath $identityPath -Encoding UTF8
 }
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
 if($Preferred32){
  $traceStopAttempted=$true
  $etl=Stop-A0603Preferred32Trace $support $traceReceipt $resultDir
  $traceArgs=@{FilePath=$decoder;ArgumentList=@(('"' + $etl + '"'),[string]$producer.Pid);NoNewWindow=$true;
   PassThru=$true;Wait=$true;RedirectStandardOutput=(Join-Path $resultDir 'Negotiation.csv');
   RedirectStandardError=(Join-Path $resultDir 'TraceDecode.log')}
  $traceProcess=Start-Process @traceArgs
  if($traceProcess.ExitCode -ne 0){throw "NEGOTIATION_TRACE_UNVERIFIED_$($traceProcess.ExitCode)"}
  $measurement=Get-A0603Preferred32Result $resultDir $result $frames
  $measurement|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $resultDir 'Preferred32Result.json') -Encoding UTF8
  Write-Host "PREFERRED32=$($measurement.Status) MIN=$($measurement.Minimum) PREFERRED=$($measurement.Preferred) REQUESTED_H=$($measurement.RequestedH) CREATE_RESULT=$($measurement.CreateResult)"
  Write-Host "CONNECTION=$($measurement.ConnectionStatus) CAPTURE_WINDOW=$($measurement.CaptureStatus) SUPPLY_STABILITY=$($measurement.SupplyStability) TIMING_SCREEN=$($measurement.GapScreen) STABILITY_REASON=$($measurement.StabilityReason) LARGER_H_REVIEW=$($measurement.LargerHostPeriodReview) RENEGOTIATION=$($measurement.Renegotiation)"
 }
 if($code -ne 0 -or $result.result -cne 'PASS' -or $result.producer_pid -cne [string]$producer.Pid -or
    $frames -le 0 -or $wav -eq 'NONE'){throw "RECEIVER_FAILED $($result.reason)"}
 Write-Host "CAPTURE=PASS FRAMES=$frames FILE=$wav REASON=$($result.reason) H=$($result.H) S=$($result.S) PRODUCER_PID=$($producer.Pid)"
 Write-Host "RESULT_DIR=$resultDir"
}catch{
 if($traceReceipt -and !$traceStopAttempted){
  try{$null=Stop-A0603Preferred32Trace $support $traceReceipt $resultDir}
  catch{Write-Host "NEGOTIATION_TRACE=$($_.Exception.Message)"}
 }
 Write-Host "CAPTURE=FAIL FRAMES=$frames FILE=$wav REASON=$($_.Exception.Message)"
 if($resultDir){Write-Host "RESULT_DIR=$resultDir"}
 throw
}
