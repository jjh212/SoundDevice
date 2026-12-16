# Program 2 measures the already-playing session and never controls the player.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'A0603StopEvidenceKit.ps1')
. (Join-Path $PSScriptRoot 'A0603StopEvidenceResult.ps1')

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

function Get-A0603StopContext {
 if(![Environment]::Is64BitProcess){throw '64_BIT_POWERSHELL_REQUIRED'}
 $principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
 if(!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'ADMINISTRATOR_REQUIRED_FOR_MEASUREMENT_TRACE'}
 $lab='D:\SoundDeviceLab\STEP08_A06_Field'
 $run=Join-Path $lab 'Runs\A06-03_20261216-212517_dc0bd594'
 $support=Join-Path $run 'StopEvidenceSupport'
 $dll=Join-Path $run 'SoundDeviceAsio.dll'
 $receiver=Join-Path $support 'A0603StopCapture.exe'
 $decoder=Join-Path $support 'Read_A0603StartupTrace.exe'
 $files=[ordered]@{}
 $files[(Join-Path $lab 'ActiveRecovery.json')]='DD0D19E51E0B68427B75F38516F118D4CA63D8FDA0E44BF93A28DDDC144F0A15'
 $files[$dll]=$A0603StopKit.Dll
 $files[$receiver]=$A0603StopKit.Collector
 $files[$decoder]=$A0603StopKit.Decoder
 foreach($path in $files.Keys){
  $item=Get-Item -LiteralPath $path -Force
  if($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
     (Get-FileHash -LiteralPath $path).Hash -cne $files[$path]){throw "UNVERIFIED_MEASUREMENT_FILE $path"}
 }
 $clsid='{81482BB3-3A83-46DF-92E9-39D0526A6FA1}'
 $registration=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\ASIO\DSDPCM (Sound-Device)'
 $inproc=Get-Item -LiteralPath "HKLM:\SOFTWARE\Classes\CLSID\$clsid\InprocServer32"
 if($registration.CLSID -ine $clsid -or $inproc.GetValue('') -ine $dll){throw 'ASIO_REGISTRATION_UNVERIFIED'}
 $playerPath='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
 $helperPath=Join-Path (Split-Path -Parent $playerPath) 'profile\user-components-x64\foo_out_asio+dsd\ASIOhost64.exe'
 $session=[Diagnostics.Process]::GetCurrentProcess().SessionId
 $parents=Read-A0603ParentMap
 $players=@(Get-Process -Name foobar2000 -ErrorAction SilentlyContinue|Where-Object SessionId -EQ $session|
  ForEach-Object {Read-A0603CaptureProcess $_ $parents})
 $helpers=@(Get-Process -Name ASIOhost64,ASIOhost32 -ErrorAction SilentlyContinue|Where-Object SessionId -EQ $session|
  ForEach-Object {Read-A0603CaptureProcess $_ $parents})
 if($players.Count -ne 1){throw 'DESIGNATED_FOOBAR2000_NOT_UNIQUE'}
 $player=$players[0]
 $hostProcess=Select-A0603CaptureProducer $player $helpers $session $playerPath $helperPath $dll
 if($hostProcess.ParentPid -ne $player.Pid){throw 'DESIGNATED_ASIO_CHILD_REQUIRED'}
 if((Get-Process -Id $player.Pid).StartTime.ToUniversalTime() -ne $player.StartUtc -or
    (Get-Process -Id $hostProcess.Pid).StartTime.ToUniversalTime() -ne $hostProcess.StartUtc){throw 'MEASUREMENT_PROCESS_CHANGED'}
 $modules=@(Get-Process -Id $hostProcess.Pid -Module | Where-Object ModuleName -IEQ 'SoundDeviceAsio.dll')
 if($modules.Count -ne 1 -or $modules[0].FileName -ine $dll -or
    (Get-FileHash -LiteralPath $modules[0].FileName).Hash -cne $A0603StopKit.Dll){throw 'MEASUREMENT_MODULE_CHANGED'}
 $name=(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $directory=Join-Path $env:USERPROFILE "Downloads\SoundDevice-A06-03-StopEvidence\$name"
 return [ordered]@{Receiver=$receiver;Decoder=$decoder;Directory=$directory;ProducerPid=$hostProcess.Pid
  Identity=[ordered]@{RegisteredDll=$dll;DllSHA256=$A0603StopKit.Dll;Session=$session;Player=$player;Host=$hostProcess}}
}

function Invoke-A0603StopMeasurement($context) {
 $directory=$context.Directory
 $null=New-Item -ItemType Directory -Path $directory
 $context.Identity|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $directory 'ProducerIdentity.json') -Encoding UTF8
 Write-Host "RESULT_DIR=$directory"
 $name='SDA0603Stop-'+[guid]::NewGuid().ToString('N')
 $etl=Join-Path $directory 'MeasurementTrace.etl'
 $etw=Join-Path $env:windir 'System32\logman.exe'
 $traceArgs=@('create','trace',$name,'-p','{6c29ae5c-903f-40ca-9875-46f5381419d3}','0xffffffffffffffff',
  '4','-o',$etl,'-f','bin','-ct','perf','-ets')
 & $etw @traceArgs | Out-Host
 if($LASTEXITCODE){throw 'TRACE_START_FAILED'}
 $receiverExit=1
 Push-Location $directory
 try{
  & $context.Receiver ([string]$context.ProducerPid) | Out-Host
  $receiverExit=$LASTEXITCODE
 }finally{
  Pop-Location
  & $etw stop $name -ets | Out-Host
  $traceExit=$LASTEXITCODE
 }
 if($traceExit){throw 'TRACE_STOP_FAILED'}
 $decodeArgs=@{FilePath=$context.Decoder;ArgumentList=@(('"' + $etl + '"'),[string]$context.ProducerPid);
  NoNewWindow=$true;Wait=$true;PassThru=$true;RedirectStandardOutput=(Join-Path $directory 'MeasurementTrace.csv');
  RedirectStandardError=(Join-Path $directory 'TraceDecode.log')}
 $decoded=Start-Process @decodeArgs
 if($decoded.ExitCode -ne 0){throw "TRACE_EVIDENCE_UNVERIFIED_$($decoded.ExitCode)"}
 $result=Get-A0603StopEvidence $directory $context.ProducerPid $receiverExit
 $result|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $directory 'StopEvidenceResult.json') -Encoding UTF8
 Write-Host "PROGRAM2=$($result.Status) REASONS=$($result.Reasons -join ',')"
 if($result.Status -cne 'EVIDENCE_COMPLETE'){return 1}
 return 0
}

try{exit (Invoke-A0603StopMeasurement (Get-A0603StopContext))}
catch{Write-Host "PROGRAM2=HOLD REASON=$($_.Exception.Message)";exit 1}
