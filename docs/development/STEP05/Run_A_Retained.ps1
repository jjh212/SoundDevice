# STEP05-07 integrated test: A baseline on the retained STEP04 installation.
# No driver build/sign/install, registry, boot, power or device changes.
[CmdletBinding()]
param([switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmOtherAudioStopped)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmOtherAudioStopped)){throw 'Confirm isolated host/recovery and stop all other audio'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required for existing ETW tester'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
if(-not(Test-Path -LiteralPath $root -PathType Container)){throw 'Existing lab root missing'}
$rev='d65c0cb52b058b5cc69f016a49481abc200d59cf'
$driverSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$sysExpected='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$infExpected='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$work=Join-Path $root ('STEP05_07_A_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$testExit=$null;$instance=$null;$built=$false
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Prop([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
function OneAdapter {
 $d=@(Get-PnpDevice -PresentOnly -Class MEDIA|Where-Object {
   @((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data) -icontains 'ROOT\AudioCodec'
 })
 if($d.Count -ne 1){throw 'Expected exactly one present AudioCodec adapter'}
 return $d[0].InstanceId
}
function ServicePath([string]$p){
 $p=$p.Trim('"')
 if($p.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p.Substring(12)}
 elseif($p.StartsWith('\??\')){$p=$p.Substring(4)}
 elseif($p.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p}
 return $p
}
function AssertIdentity([string]$label){
 if((OneAdapter) -ine $instance){throw 'Adapter changed'}
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 $inf=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 if($d.Status -ne 'OK' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or
    (Prop $instance 'DEVPKEY_Device_Service') -ine 'AudioCodec' -or $inf -notmatch '^oem[0-9]+\.inf$'){throw 'Retained adapter/service not ready'}
 $sys=Hash (ServicePath ([string]$svc[0].PathName))
 $ih=Hash (Join-Path "$env:windir\INF" $inf)
 @{AdapterInstance=$instance;InstalledSysSHA256=$sys;InstalledInfSHA256=$ih;Inf=$inf;ServiceState=$svc[0].State;SourceSha=$driverSource;Evidence='Installed file identity only'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'_Identity.json')) -Encoding UTF8
 if($sys -ne $sysExpected -or $ih -ne $infExpected){throw 'Retained STEP04 installed package mismatch; no reinstall'}
}
function Logged([string]$exe,[string[]]$argsList,[string]$log){
 $saved=$ErrorActionPreference
 try{$ErrorActionPreference='Continue';& $exe @argsList 2>&1|Tee-Object -FilePath $log|Out-Host;$rc=$LASTEXITCODE}
 finally{$ErrorActionPreference=$saved}
 return [int]$rc
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_A_Retained.ps1')
 $instance=OneAdapter
 AssertIdentity 'Before'
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{DriverSource=$driverSource;TesterSource=$rev;OSBuild=$os.BuildNumber;OSArchitecture=$os.OSArchitecture;CPU=$cpu;PowerPlan=$plan;AudioStoppedConfirmed=[bool]$ConfirmOtherAudioStopped;Format='48000/16/16/PCM/stereo';Mode='exclusive event';Seconds=60;LoadThreads=0;SyntheticTrace=$true;SystemChanges=$false}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 $phase='SOURCE'
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $files=@(
  @{Path='product/e02/tools/PcmStep04Test.cpp';Blob='3af3387283630de04107060b25e9204bee3d30e2'},
  @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed'},
  @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4'}
 )
 $sources=Join-Path $work 'Source'
 foreach($f in $files){
  $dest=Join-Path $sources $f.Path
  New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force|Out-Null
  Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$rev+"/"+$f.Path) -OutFile $dest
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Blob){throw "Pinned raw source mismatch: $($f.Path)"}
 }
 $files|ForEach-Object {[pscustomobject]$_}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $phase='USER_BUILD'
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 tools unavailable'}
 $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
 $vcBin=Join-Path $vs "VC\Tools\MSVC\$vcVersion\bin\Hostx64\x64"
 $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64 -vcvars_ver=$vcVersion
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "Source\product\e02\tools\PcmStep04Test.cpp" /Fe:PcmStep04Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $work 'BuildUser.cmd'),$batch,[Text.Encoding]::Default)
 Push-Location $work
 try{$rc=Logged $env:ComSpec @('/d','/c','BuildUser.cmd') (Join-Path $work 'UserBuild.log')}
 finally{Pop-Location}
 if($rc -ne 0){throw "User-mode compilation failed exit=$rc"}
 $exe=Join-Path $work 'PcmStep04Test.exe'
 $built=$true
 @{TesterSource=$rev;TesterSHA256=(Hash $exe);VCVersion=$vcVersion;CompilerSHA256=(Hash (Join-Path $vcBin 'cl.exe'));LinkerSHA256=(Hash (Join-Path $vcBin 'link.exe'));DriverSource=$driverSource;DriverBuildPerformed=$false}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 AssertIdentity 'PreTest'
 $phase='A_BASELINE'
 $measurement=Join-Path $work 'A_48000_PCM16_60s'
 $testExit=Logged $exe @($measurement,'--confirm-isolated-synthetic',$instance,'48000','16','16','1','60','0') (Join-Path $work 'MeasurementConsole.log')
 AssertIdentity 'After'
 if($testExit -ne 0){throw "A baseline failed exit=$testExit; first required gate stops; no retry or install"}
 $result=Join-Path $measurement 'Results.txt'
 $context=Join-Path $measurement 'Context.txt'
 if(-not ((Get-Content -LiteralPath $result) -ccontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS')){throw 'PCM comparison gate missing'}
 if(-not ((Get-Content -LiteralPath $context) -ccontains 'resource_counters_valid=1')){throw 'Resource evidence incomplete'}
 if(-not(Test-Path -LiteralPath (Join-Path $measurement 'Resources.csv') -PathType Leaf)){throw 'Resource CSV missing'}
 $phase='A_RECORDED';$code=0
 Write-Host 'A_PCM_GATE=PASS (distribution and resources require evidence analysis; not integrated approval)'
}catch{
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 @{Phase=$phase;ExitCode=$code;TestExit=$testExit;TesterSource=$rev;DriverSource=$driverSource;UserBuildPerformed=$built;DriverBuildPerformed=$false;UpdateAttempted=$false;RegistryChanged=$false;IntegratedApproval=$false}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
 $manifest=Join-Path $work 'FileHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 }|Export-Csv -NoTypeInformation -LiteralPath $manifest
 try{
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip=$work+'.zip'
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $zip)"
 }catch{Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $($_.Exception.Message)";$code=2}
 Write-Host "STEP05_07_A_EXIT=$code PHASE=$phase TEST_EXIT=$testExit"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
