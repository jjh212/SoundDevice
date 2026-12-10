# STEP04 integrated source build / signing / installation / endpoint name / PCM verification.
# Based on E02 Prepare_1ms.ps1 / R20 identity checks. No boot/trust/power changes.
[CmdletBinding()]
param(
 [ValidateSet('Build','Field')][string]$Mode='Build',
 [switch]$FreshBuild,
 [switch]$ConfirmIsolatedTestHostAndRecovery,
 [switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [switch]$ConfirmOtherAudioStopped,
 [string]$RollbackPackage=(Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\E01_E02_1ms_20261210-035959\E02')
)
$ErrorActionPreference='Stop'
$sourceSha='f766e19df9a11219de8543c4594bd9d0513e76e5'
$userBuiltSourceSha='0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b'
$previousDriverSourceSha='877e50c746d7980fbbedca76720ff0367b7b620b'
$userTestBuiltSourceSha='f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5'
$driverBuiltSourceSha=$null
$driverBuildPerformed=$false
$userBuildPerformed=$false
$previousSourceSha='519c78c05c3fd7150df8f7b303c9487e4e9e4275'
$repo='https://github.com/jjh212/SoundDevice.git'
$priorSys='E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C'
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
if($Mode -eq 'Field'){
 if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmOtherAudioStopped)){
  throw 'Field mode requires all three explicit confirmations after reviewer authorization'
 }
 $principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
 if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required for approved field mode'}
}
if(-not (Test-Path -LiteralPath $root -PathType Container)){throw 'Existing SoundDeviceLab root unavailable'}
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+([guid]::NewGuid().ToString('N').Substring(0,8))
$work=Join-Path $root ("STEP04_"+$stamp)
New-Item -ItemType Directory -Path $work | Out-Null
$cacheLock=$null;$cache=$null;$buildDecision='NOT_REACHED';$signDecision='NOT_REACHED'
$oldCatHash=$null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$testExit=$null;$updateAttempted=$false
$rollbackState='NOT_NEEDED';$instance=$null;$oldInfHash=$null;$newSys=$null;$newInfHash=$null
$devcon=$null;$rollbackReady=$false;$rollbackCopy=$null;$keepInstalled=$false
$regPath=$null;$nameBackup=$null;$nameChanged=$false
$descKey='{a45c254e-df1c-4efd-8020-67d146a850e0},2'
$friendlyKey='{a45c254e-df1c-4efd-8020-67d146a850e0},14'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Logged([string]$exe,[string[]]$argsList,[string]$log){
 $saved=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  & $exe @argsList 2>&1 | Tee-Object -FilePath $log | Out-Host
  $rc=$LASTEXITCODE
 }finally{$ErrorActionPreference=$saved}
 return [int]$rc
}
function Checked([string]$exe,[string[]]$argsList,[string]$log){
 $rc=Logged $exe $argsList $log
 if($rc -ne 0){throw "$exe exit=$rc; see $log"}
}
function Prop([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
function OneAdapter {
 $devices=@(Get-PnpDevice -Class MEDIA -ErrorAction Stop | Where-Object {
  $ids=@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data)
  $ids -icontains $hardware
 })
 if($devices.Count -ne 1){throw "Expected exactly one existing AudioCodec hardware instance; actual=$($devices.Count). No new device installation."}
 return $devices[0].InstanceId
}
function ServicePath([string]$p){
 $p=$p.Trim('"')
 if($p.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p.Substring(12)}
 elseif($p.StartsWith('\??\')){$p=$p.Substring(4)}
 elseif($p.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p}
 return $p
}
function AssertIdentity([string]$expectedSys,[string]$expectedInf,[string]$label){
 $actual=OneAdapter
 if($actual -ine $instance){throw 'AudioCodec instance changed'}
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 $infName=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 if($d.Status -ne 'OK' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or
    (Prop $instance 'DEVPKEY_Device_Service') -ine 'AudioCodec' -or $infName -notmatch '^oem[0-9]+\.inf$'){
  throw 'AudioCodec PnP binding/service not ready'
 }
 $binary=ServicePath ([string]$svc[0].PathName)
 $sysHash=Hash $binary
 $infHash=Hash (Join-Path "$env:windir\INF" $infName)
 @{Label=$label;AdapterInstance=$instance;Hardware=$hardware;Service='AudioCodec';ServiceState=$svc[0].State;
   PublishedInf=$infName;PnpFriendlyName=[string]$d.FriendlyName;ServiceDisplayName=[string]$svc[0].DisplayName;
   InstalledSysSHA256=$sysHash;InstalledInfSHA256=$infHash;
   ExpectedSysSHA256=$expectedSys;ExpectedInfSHA256=$expectedInf;Evidence='Installed file identity, not loaded-memory attestation'} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_Identity.json')) -Encoding UTF8
 if($sysHash -ne $expectedSys -or $infHash -ne $expectedInf){throw 'Installed file identity mismatch'}
}
# The same field installation checks the approved display names; no name-only
# adapter selection and no separate naming build or system-setting changes.
function AssertDisplayNames {
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop
 $desc=[string](Prop $instance 'DEVPKEY_Device_DeviceDesc')
 $mfg=[string](Prop $instance 'DEVPKEY_Device_Manufacturer')
 $provider=[string](Prop $instance 'DEVPKEY_Device_DriverProvider')
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 if($svc.Count -ne 1){throw 'Driver service identity unavailable for display verification'}
 $driverDisplay=[string]$svc[0].DisplayName
 $binary=ServicePath ([string]$svc[0].PathName)
 $versionInfo=(Get-Item -LiteralPath $binary).VersionInfo
 @{AdapterInstance=$instance;PnpFriendlyName=[string]$d.FriendlyName;DeviceDesc=$desc;
   Manufacturer=$mfg;DriverProvider=$provider;InternalService='AudioCodec';DriverDisplayName=$driverDisplay;
   FileDescription=$versionInfo.FileDescription;CompanyName=$versionInfo.CompanyName;
   ProductName=$versionInfo.ProductName;InternalName=$versionInfo.InternalName;OriginalFilename=$versionInfo.OriginalFilename} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'InstalledDisplayNames.json') -Encoding UTF8
 if($desc -cne 'Sound-Device' -or
    ([string]$d.FriendlyName -cne 'Sound-Device') -or
    $mfg -cne 'DSDPCM' -or $provider -cne 'DSDPCM' -or
    $driverDisplay -cne 'Sound-Device' -or $versionInfo.FileDescription -cne 'Sound-Device' -or
    $versionInfo.CompanyName -cne 'DSDPCM' -or $versionInfo.ProductName -cne 'DSDPCM Sound Device' -or
    $versionInfo.InternalName -cne 'AudioCodec.sys' -or $versionInfo.OriginalFilename -cne 'AudioCodec.sys'){
  throw 'Installed Sound Device display/metadata mismatch; preserve evidence and restore prior package'
 }
}
function ReadNames([string]$path){
 $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($path,$false)
 if(-not $k){throw 'Endpoint property store missing'}
 try{
  $rows=@(foreach($n in @($friendlyKey,$descKey)){
   $exists=$k.GetValueNames() -contains $n
   if($exists -and $k.GetValueKind($n) -ne [Microsoft.Win32.RegistryValueKind]::String){throw "Unexpected property type: $n"}
   [pscustomobject]@{Name=$n;Exists=$exists;Value=$k.GetValue($n,$null)}
  })
  return ,$rows
 }finally{$k.Dispose()}
}

function GetMatchedEndpoint([string]$dir){
 $file=Join-Path $dir 'EndpointIdentity.txt'
 $rows=@(Get-Content -LiteralPath $file -Encoding UTF8 | Where-Object {
  $cols=$_ -split '\|',6
  $cols.Count -eq 6 -and $cols[4] -ceq '1' -and $cols[2] -ieq $instance -and $cols[3] -ceq '0'
 })
 if($rows.Count -ne 1){throw 'Unique topology-verified endpoint unavailable'}
 $cols=$rows[0] -split '\|',6
 if($cols[0] -notmatch '^\{0\.0\.0\.00000000\}\.(\{[0-9a-fA-F-]{36}\})$'){throw 'Unexpected render endpoint identifier'}
 [pscustomobject]@{EndpointId=$cols[0];Guid=$Matches[1];FriendlyName=$cols[5]}
}

# Scoped two-property change, limited access rights first, SYSTEM fallback only.
function WriteEndpointNames([string]$path,[object[]]$rows,[string]$label){
 if($path -notmatch '^SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\MMDevices\\Audio\\Render\\\{[0-9a-fA-F-]{36}\}\\Properties$'){throw 'Invalid endpoint path'}
 $payload=@{Path=$path;Rows=$rows}|ConvertTo-Json -Depth 5 -Compress
 $data=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($payload))
 $operation=@'
$ErrorActionPreference='Stop'
$d=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__DATA__'))|ConvertFrom-Json
if($d.Path -notmatch '^SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\MMDevices\\Audio\\Render\\\{[0-9a-fA-F-]{36}\}\\Properties$'){throw 'Invalid endpoint path'}
$allowed=@('{a45c254e-df1c-4efd-8020-67d146a850e0},2','{a45c254e-df1c-4efd-8020-67d146a850e0},14')
if(@($d.Rows).Count -ne 2 -or @($d.Rows|Where-Object {$_.Name -in $allowed}).Count -ne 2 -or @($d.Rows.Name|Select-Object -Unique).Count -ne 2){throw 'Invalid property scope'}
$rights=[System.Security.AccessControl.RegistryRights]::QueryValues -bor [System.Security.AccessControl.RegistryRights]::SetValue
$k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey([string]$d.Path,[Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,$rights)
if(-not $k){throw 'Endpoint key unavailable'}
try{
 foreach($row in $d.Rows){
  if($row.Exists){$k.SetValue([string]$row.Name,[string]$row.Value,[Microsoft.Win32.RegistryValueKind]::String)}
  elseif($k.GetValueNames() -contains $row.Name){$k.DeleteValue([string]$row.Name,$false)}
 }
 $k.Flush()
}finally{$k.Dispose()}
'@
 $operation=$operation.Replace('__DATA__',$data)
 try{
  & ([scriptblock]::Create($operation))
  Write-Host "ENDPOINT_NAME_WRITE=$label CONTEXT=ADMIN_MINIMAL_RIGHTS"
 }catch{
  $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work ($label+'_AdminWrite.txt')) -Encoding UTF8
  # Inline fixed operation only, no external executable or user-writable script.
  $body="try {"+$operation+"; exit 0 } catch { exit 14 }"
  $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($body))
  $task='DSDPCM_EndpointName_'+[guid]::NewGuid().ToString('N')
  $action=New-ScheduledTaskAction -Execute "$env:windir\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument "-NoProfile -NonInteractive -EncodedCommand $encoded"
  $principal=New-ScheduledTaskPrincipal -UserId 'S-1-5-18' -LogonType ServiceAccount -RunLevel Highest
  $settings=New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Seconds 30) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
  $registered=$false
  try{
   Register-ScheduledTask -TaskName $task -Action $action -Principal $principal -Settings $settings|Out-Null
   $registered=$true
   $previous=(Get-ScheduledTaskInfo -TaskName $task).LastRunTime
   Start-ScheduledTask -TaskName $task
   $sw=[Diagnostics.Stopwatch]::StartNew();$done=$false
   do{
    Start-Sleep -Milliseconds 200
    $info=Get-ScheduledTaskInfo -TaskName $task
    $state=(Get-ScheduledTask -TaskName $task).State
    if($info.LastRunTime -gt $previous -and $state -notin @('Running','Queued')){$done=$true;break}
   }while($sw.Elapsed.TotalSeconds -lt 40)
   @{Task=$task;Finished=$done;Result=$info.LastTaskResult;State=[string]$state}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'_SystemWrite.json')) -Encoding UTF8
   if(-not $done -or $info.LastTaskResult -ne 0){throw 'Scoped SYSTEM write failed'}
  }finally{
   if($registered){
    try{if((Get-ScheduledTask -TaskName $task).State -in @('Running','Queued')){Stop-ScheduledTask -TaskName $task}}
    finally{Unregister-ScheduledTask -TaskName $task -Confirm:$false}
   }
  }
  Write-Host "ENDPOINT_NAME_WRITE=$label CONTEXT=SYSTEM_ONE_SHOT"
 }
 $actual=ReadNames $path
 foreach($row in $rows){
  $got=@($actual|Where-Object {$_.Name -ieq $row.Name})
  if($got.Count -ne 1 -or $got[0].Exists -ne $row.Exists -or ($row.Exists -and [string]$got[0].Value -cne [string]$row.Value)){throw "Endpoint property readback failed: $($row.Name)"}
 }
 $actual|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work ($label+'_Names.json')) -Encoding UTF8
}
function RestoreEndpointNames{
 if(-not $nameChanged -or -not $regPath -or -not $nameBackup){return}
 $actual=ReadNames $regPath
 $same=$true
 foreach($row in $nameBackup){
  $got=@($actual|Where-Object {$_.Name -ieq $row.Name})
  if($got.Count -ne 1 -or $got[0].Exists -ne $row.Exists -or ($row.Exists -and [string]$got[0].Value -cne [string]$row.Value)){$same=$false}
 }
 if(-not $same){WriteEndpointNames $regPath $nameBackup 'RollbackName'}
}
function IsNameOnlyFailure([string]$dir){
 $p=Join-Path $dir 'Failure.txt'
 return (Test-Path -LiteralPath $p) -and [bool](Get-Content -LiteralPath $p|Where-Object {$_ -ceq 'HOLD_OR_FAIL: Sound Device endpoint display name mismatch'})
}

# Inspect the actual PE resource directory and all five fixed version strings.
# Fail before signing/install on unsigned output, and before update on signed copy.
function AssertSysVersion([string]$sys,[string]$label){
 if(-not(Test-Path -LiteralPath $sys -PathType Leaf)){throw "Missing SYS: $sys"}
 $rva=0;$size=0
 $stream=[IO.File]::OpenRead($sys)
 $reader=New-Object IO.BinaryReader($stream)
 try{
  if($reader.ReadUInt16() -ne 0x5a4d){throw 'Invalid DOS header'}
  $stream.Position=0x3c
  $pe=[long]$reader.ReadUInt32()
  if($pe -lt 0x40 -or $pe+160 -gt $stream.Length){throw 'Invalid PE offset'}
  $stream.Position=$pe
  if($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664){throw 'Expected AMD64 PE'}
  $stream.Position=$pe+20
  $optionalSize=$reader.ReadUInt16()
  $optional=$pe+24
  if($optionalSize -lt 136 -or $optional+$optionalSize -gt $stream.Length){throw 'Truncated PE optional header'}
  $stream.Position=$optional
  if($reader.ReadUInt16() -ne 0x20b){throw 'Expected PE32+'}
  $stream.Position=$optional+108
  if($reader.ReadUInt32() -lt 3){throw 'Missing PE resource directory entry'}
  $stream.Position=$optional+128
  $rva=$reader.ReadUInt32();$size=$reader.ReadUInt32()
 }finally{$reader.Dispose()}
 $v=[Diagnostics.FileVersionInfo]::GetVersionInfo($sys)
 $ok=$rva -ne 0 -and $size -ne 0 -and
  $v.FileDescription -ceq 'Sound-Device' -and $v.CompanyName -ceq 'DSDPCM' -and
  $v.ProductName -ceq 'DSDPCM Sound Device' -and $v.InternalName -ceq 'AudioCodec.sys' -and
  $v.OriginalFilename -ceq 'AudioCodec.sys'
 @{Label=$label;Path=$sys;SHA256=(Hash $sys);ResourceRVA=$rva;ResourceSize=$size;
   FileDescription=$v.FileDescription;CompanyName=$v.CompanyName;ProductName=$v.ProductName;
   InternalName=$v.InternalName;OriginalFilename=$v.OriginalFilename;Match=[bool]$ok} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_SysVersion.json')) -Encoding UTF8
 if(-not $ok){throw "SYS resource/version mismatch ($label); no device update"}
 Write-Host "SYS_VERSION_MATCH=$label"
}
function WaitIdentity([string]$sysHash,[string]$infHash,[string]$label){
 $last=''
 for($i=0;$i -lt 15;$i++){
  try{AssertIdentity $sysHash $infHash $label;return}catch{$last=$_.Exception.Message;Start-Sleep -Seconds 1}
 }
 throw "Identity not confirmed: $last"
}
function PackageVerify([string]$package,[string]$label){
 foreach($ext in @('sys','inf','cat')){
  if(-not (Test-Path -LiteralPath (Join-Path $package ("AudioCodec."+$ext)) -PathType Leaf)){throw "Missing $label $ext"}
 }
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.sys')) (Join-Path $work ($label+'_VerifySys.log'))
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.cat')) (Join-Path $work ($label+'_VerifyCat.log'))
 foreach($ext in @('sys','inf')){
  Checked $sign @('verify','/pa','/v','/c',(Join-Path $package 'AudioCodec.cat'),(Join-Path $package ("AudioCodec."+$ext))) (Join-Path $work ($label+"_Catalog_$ext.log"))
 }
}
# Cache is local build evidence, not a trusted external package. Every reused
# output must match its pinned-source/config/toolchain manifest.
function CheckCache([string]$manifest,[string]$dir,[string[]]$names,[string]$identity){
 if(-not(Test-Path -LiteralPath $manifest -PathType Leaf)){return $false}
 $m=Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
 if($m.Identity -cne $identity){throw 'Cached artifact identity mismatch; no reuse'}
 foreach($name in $names){
  $row=@($m.Files | Where-Object {$_.Name -ceq $name})
  $p=Join-Path $dir $name
  if($row.Count -ne 1 -or -not(Test-Path -LiteralPath $p -PathType Leaf) -or (Hash $p) -ne $row[0].SHA256){
   throw "Cached artifact changed/missing: $name; do not reuse or silently rebuild"
  }
 }
 return $true
}
function SaveCache([string]$manifest,[string]$dir,[string[]]$names,[string]$identity){
 $rows=@(foreach($name in $names){[pscustomobject]@{Name=$name;SHA256=(Hash (Join-Path $dir $name))}})
 @{Identity=$identity;SourceSha=$sourceSha;Files=$rows;BuildEvidencePath=$work;Configuration='Release|x64|SdpcmSyntheticTrace=true'} |
  ConvertTo-Json -Depth 4 | Set-Content -LiteralPath ($manifest+'.tmp') -Encoding UTF8
 Move-Item -LiteralPath ($manifest+'.tmp') -Destination $manifest -Force
}
# Materialize exact Git blob bytes, not git archive/export conversion or
# PowerShell's text pipeline. Existing correct files retain their timestamps.
function RestoreSourceBlob([string]$checkout,[string]$blob,[string]$file){
 $parent=Split-Path -Parent $file
 New-Item -ItemType Directory -Path $parent -Force | Out-Null
 $temp=$file+'.sdpcm_'+[guid]::NewGuid().ToString('N')+'.tmp'
 $info=New-Object System.Diagnostics.ProcessStartInfo
 $info.FileName=$git
 $info.WorkingDirectory=$checkout
 $info.Arguments="cat-file blob $blob"
 $info.UseShellExecute=$false
 $info.RedirectStandardOutput=$true
 $info.CreateNoWindow=$true
 $process=New-Object System.Diagnostics.Process
 $process.StartInfo=$info
 try{
  if(-not $process.Start()){throw 'git cat-file start failed'}
  $stream=[IO.File]::Open($temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
  try{$process.StandardOutput.BaseStream.CopyTo($stream)}finally{$stream.Dispose()}
  $process.WaitForExit()
  if($process.ExitCode -ne 0){throw 'git cat-file failed'}
  $actual=(& $git hash-object --no-filters $temp)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne $blob){throw 'Raw source restoration hash mismatch'}
  if(Test-Path -LiteralPath $file -PathType Leaf){[IO.File]::Replace($temp,$file,[System.Management.Automation.Language.NullString]::Value)}
  else{[IO.File]::Move($temp,$file)}
 }finally{
  $process.Dispose()
  if(Test-Path -LiteralPath $temp){Remove-Item -LiteralPath $temp -Force}
 }
}

try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_STEP04_Field.ps1')
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 build tools unavailable'}
 $msbuild=Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
 $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 $inf2cat=$null
 if($Mode -eq 'Field'){$inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File | Select-Object -First 1 -ExpandProperty FullName}
 foreach($p in @($msbuild,$devcmd)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Required existing WDK/VS tool unavailable'}}
 $os=Get-CimInstance Win32_OperatingSystem
 @{SourceSha=$sourceSha;Mode=$Mode;OSBuild=$os.BuildNumber;OSArchitecture=$os.OSArchitecture;WDK=$ver;MSBuild=$msbuild;ScriptBlob=(& $git hash-object --no-filters $PSCommandPath);
   IsolatedRecoveryConfirmed=[bool]$ConfirmIsolatedTestHostAndRecovery;ExistingSignerUpdateConfirmed=[bool]$ConfirmExistingLabSignerAndDriverUpdate;OtherAudioStoppedConfirmed=[bool]$ConfirmOtherAudioStopped} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 if($Mode -eq 'Field'){
  foreach($p in @($sign,$devcon,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing signing/devcon tools unavailable'}}
  $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
  if(-not $cert.HasPrivateKey -or -not (Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab certificate/trust not confirmed'}
  $boot=& bcdedit.exe /enum '{current}'
  if($LASTEXITCODE -ne 0 -or -not ($boot | Select-String 'testsigning\s+Yes')){throw 'Existing test signing not confirmed; no boot changes'}
  $instance=OneAdapter
  $rollbackCopy=Join-Path $work 'Rollback'
  New-Item -ItemType Directory -Path $rollbackCopy | Out-Null
  foreach($ext in @('sys','inf','cat')){Copy-Item -LiteralPath (Join-Path $RollbackPackage ("AudioCodec."+$ext)) -Destination $rollbackCopy}
  if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys){throw 'R20 recovery SYS hash mismatch'}
  $oldInfHash=Hash (Join-Path $rollbackCopy 'AudioCodec.inf')
  $oldCatHash=Hash (Join-Path $rollbackCopy 'AudioCodec.cat')
  PackageVerify $rollbackCopy 'Rollback'
  AssertIdentity $priorSys $oldInfHash 'Before'
  $rollbackReady=$true
 }
 $phase='SOURCE'
 # One persistent, configuration-specific source/build tree. Retain intermediates
 # and successful outputs across invocations; never use /t:Rebuild or Clean.
 $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
 $vcBin=Join-Path $vs "VC\Tools\MSVC\$vcVersion\bin\Hostx64\x64"
 $toolIdentity=(@($sourceSha,'Release|x64|SdpcmSyntheticTrace=true',$ver,$vs,$vcVersion,
  (Hash $msbuild),(Hash (Join-Path $vcBin 'cl.exe')),(Hash (Join-Path $vcBin 'link.exe'))) -join '|')
 $sha256=[Security.Cryptography.SHA256]::Create()
 # Keep the original cache anchor; use existing driver intermediate files
 # and only reuse user binaries with proven unchanged build inputs.
 $cacheIdentity=$toolIdentity.Replace($sourceSha,$previousSourceSha)
 try{$key=([BitConverter]::ToString($sha256.ComputeHash([Text.Encoding]::UTF8.GetBytes($cacheIdentity)))).Replace('-','').ToLowerInvariant()}
 finally{$sha256.Dispose()}
 $cache=Join-Path $root ("STEP04_SyntheticCache_"+$key.Substring(0,24))
 if($FreshBuild){$cache=Join-Path $root ('STEP04_Fresh_'+$sourceSha.Substring(0,12)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))}
 $freshCache=$false
 New-Item -ItemType Directory -Path $cache -Force | Out-Null
 # Exclusive local cache lease for entire invocation; no parallel cache writers.
 $cacheLock=[IO.File]::Open((Join-Path $cache 'Cache.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 $checkout=Join-Path $cache 'Pinned'
 $srcRoot=Join-Path $cache 'Source'
 $readySource=Join-Path $cache 'SourceReady.txt'
 if(-not(Test-Path -LiteralPath $readySource -PathType Leaf)){
  if(-not $FreshBuild -and (Test-Path -LiteralPath $srcRoot)){throw 'Incomplete existing cache; explicit -FreshBuild required'}
  $freshCache=$true;$marker=''
 }else{
  $marker=(Get-Content -LiteralPath $readySource -Raw).Trim()
  if($marker -notin @($previousDriverSourceSha,$sourceSha)){throw 'Unexpected cache revision; explicit -FreshBuild available'}
 }
 if($marker -eq $previousDriverSourceSha){
  $priorDriverManifest=Join-Path $cache ('DriverArtifacts_'+$previousDriverSourceSha+'.json')
  $priorPack=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
  $priorIdentity=$toolIdentity.Replace($sourceSha,$previousDriverSourceSha)
  if(-not(CheckCache $priorDriverManifest $priorPack @('AudioCodec.sys','AudioCodec.inf') $priorIdentity)){
   throw 'Previous successful driver artifact manifest missing; no full build'
  }
  $priorManifest=Get-Content -LiteralPath $priorDriverManifest -Raw | ConvertFrom-Json
  if($priorManifest.SourceSha -cne $previousDriverSourceSha -or
     $priorManifest.Configuration -cne 'Release|x64|SdpcmSyntheticTrace=true'){
   throw 'Previous driver provenance mismatch'
  }
 }
 if(-not(Test-Path -LiteralPath (Join-Path $checkout '.git') -PathType Container)){
  if(Test-Path -LiteralPath $srcRoot){throw 'Source cache has no pinned Git object store; no reuse'}
  New-Item -ItemType Directory -Path $checkout -Force | Out-Null
  Checked $git @('-C',$checkout,'init') (Join-Path $work 'GitInit.log')
 }
 # Fetch only the amended commit if absent. The existing verified build
 # tree and intermediates stay in place; no new archive or full extraction.
 $got=(& $git -C $checkout rev-parse --verify --quiet ($sourceSha+'^{commit}'))
 if($LASTEXITCODE -ne 0 -or "$got".Trim() -ne $sourceSha){
  Checked $git @('-C',$checkout,'fetch','--no-tags','--depth=1',$repo,$sourceSha) (Join-Path $work 'GitFetch.log')
  $got=(& $git -C $checkout rev-parse FETCH_HEAD)
  if($LASTEXITCODE -ne 0 -or "$got".Trim() -ne $sourceSha){throw 'Pinned source SHA mismatch'}
 }
 $entries=@(& $git -C $checkout ls-tree -r $sourceSha -- product/e02)
 if($LASTEXITCODE -ne 0 -or $entries.Count -ne 44){throw 'Pinned product tree count mismatch'}
 # Only the two driver files restoring Field 09 topology differ.
 if(-not $freshCache){
  $builtEntries=@(& $git -C $checkout ls-tree -r $previousDriverSourceSha -- product/e02)
  if($LASTEXITCODE -ne 0 -or $builtEntries.Count -ne 44){throw 'Prior built source tree unavailable'}
  $changedInputs=@(
   @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf';Old='959a9ff1177891f3a07b1dc74a4851ed1393edcd';New='fb0054fd680d7d35763311ed710d7ffc12d68e85'},
   @{Path='product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp';Old='d586a1ad31be0b8892df5af6ca497b9647cee79a';New='7a6428bd85a882d6cac7833efe06474382d7ebeb'}
  )
  $builtOther=@($builtEntries);$currentOther=@($entries)
  foreach($change in $changedInputs){
   $relative=$change.Path
   $oldEntry="100644 blob $($change.Old)`t$relative"
   $newEntry="100644 blob $($change.New)`t$relative"
   if(@($builtOther | Where-Object {$_ -ceq $oldEntry}).Count -ne 1 -or
      @($currentOther | Where-Object {$_ -ceq $newEntry}).Count -ne 1){throw "Unexpected source input: $relative"}
   $builtOther=@($builtOther | Where-Object {$_ -cne $oldEntry});$currentOther=@($currentOther | Where-Object {$_ -cne $newEntry})
  }
  if($builtOther.Count -ne 42 -or $currentOther.Count -ne 42 -or
     ($builtOther -join "`n") -cne ($currentOther -join "`n")){throw 'Unexpected changes outside restored naming inputs'}
 }
 $restored=0
 $manifest=@(foreach($entry in $entries){
  if($entry -notmatch '^100644 blob ([0-9a-f]{40})\t(product/e02/.+)$'){throw "Unexpected tree entry: $entry"}
  $expected=$Matches[1];$relative=$Matches[2];$file=Join-Path $srcRoot $relative
  $actual=''
  if(Test-Path -LiteralPath $file -PathType Leaf){
   $actual=(& $git hash-object --no-filters $file)
   if($LASTEXITCODE -ne 0){throw "Cannot hash source: $relative"}
   $actual="$actual".Trim()
  }
  if($actual -ne $expected){
   $before=$actual
   RestoreSourceBlob $checkout $expected $file
   ++$restored
   Write-Host "SOURCE_RESTORED=$relative OLD=$before NEW=$expected"
  }
  $verified=(& $git hash-object --no-filters $file)
  if($LASTEXITCODE -ne 0 -or "$verified".Trim() -ne $expected){throw "Pinned source blob mismatch: $relative"}
  [pscustomobject]@{Path=$relative;Blob=$expected}
 })
 $manifest | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 Set-Content -LiteralPath $readySource -Value $sourceSha -Encoding ASCII
 Write-Host "SOURCE_RESTORED_COUNT=$restored SOURCE_VERIFIED=$($manifest.Count)/$($entries.Count)"
 $env:MSBUILDDISABLENODEREUSE='1'
 $pack=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
 $driverNames=@('AudioCodec.sys','AudioCodec.inf')
 $driverManifest=Join-Path $cache ('DriverArtifacts_'+$sourceSha+'.json')
 if($freshCache){
  $phase='USER_BUILD'
  $userNames=@('PcmReceiver.exe','PcmStep04Test.exe')
  $diagnosticUser=Join-Path $cache ('UserTools_'+$sourceSha)
  New-Item -ItemType Directory -Path $diagnosticUser -Force | Out-Null
  $userManifest=Join-Path $cache ('UserArtifacts_'+$sourceSha+'.json')
  $src=Join-Path $srcRoot 'product\e02'
  $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64 -vcvars_ver=$vcVersion
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "$src\consumer\PcmReceiver.cpp" /Fe:PcmReceiver.exe
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "$src\tools\PcmStep04Test.cpp" /Fe:PcmStep04Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
  [IO.File]::WriteAllText((Join-Path $diagnosticUser 'BuildUser.cmd'),$batch,[Text.Encoding]::Default)
  Push-Location $diagnosticUser
  try{Checked $env:ComSpec @('/d','/c','BuildUser.cmd') (Join-Path $work 'UserBuild.log')}finally{Pop-Location}
  $userBuildPerformed=$true;$userBuiltSourceSha=$sourceSha;$userTestBuiltSourceSha=$sourceSha
  SaveCache $userManifest $diagnosticUser $userNames $toolIdentity
  $user=Join-Path $work 'UserTools'
  New-Item -ItemType Directory -Path $user | Out-Null
  foreach($name in $userNames){Copy-Item -LiteralPath (Join-Path $diagnosticUser $name) -Destination $user}
  if(-not(CheckCache $userManifest $user $userNames $toolIdentity)){throw 'Fresh user output mismatch'}
  $buildDecision='USER_BUILT_FROM_PINNED_SOURCE'
 }else{
 $phase='USER_REUSE'
 $cachedUser=Join-Path $cache ('UserTools_'+$userBuiltSourceSha)
 $userNames=@('PcmReceiver.exe','PcmStep04Test.exe')
 $originalUserManifest=Join-Path $cache ('UserArtifacts_'+$userBuiltSourceSha+'.json')
 $userManifest=Join-Path $cache ('UserArtifacts_'+$sourceSha+'.json')
 $builtIdentity=$toolIdentity.Replace($sourceSha,$userBuiltSourceSha)
 if(-not(CheckCache $originalUserManifest $cachedUser $userNames $builtIdentity)){
  throw 'Original user artifact manifest missing; no rebuild'
 }
 $original=Get-Content -LiteralPath $originalUserManifest -Raw | ConvertFrom-Json
 if($original.SourceSha -cne $userBuiltSourceSha -or
    $original.Configuration -cne 'Release|x64|SdpcmSyntheticTrace=true' -or
    @($original.Files).Count -ne 2 -or -not $original.BuildEvidencePath){
  throw 'Original user manifest provenance mismatch'
 }
 $originalCopy=Join-Path $work 'OriginalUserArtifacts.json'
 Copy-Item -LiteralPath $originalUserManifest -Destination $originalCopy
 if((Hash $originalCopy) -ne (Hash $originalUserManifest)){throw 'Original user manifest copy mismatch'}
 $diagnosticUser=Join-Path $cache ('UserTools_'+$userTestBuiltSourceSha)
 $diagnosticManifest=Join-Path $cache ('UserArtifacts_'+$userTestBuiltSourceSha+'.json')
 $diagnosticIdentity=$toolIdentity.Replace($sourceSha,$userTestBuiltSourceSha)
 if(-not(CheckCache $diagnosticManifest $diagnosticUser $userNames $diagnosticIdentity)){
  throw 'Prior exact name-check tools unavailable; no rebuild'
 }
 $diag=Get-Content -LiteralPath $diagnosticManifest -Raw | ConvertFrom-Json
 if($diag.SourceSha -cne $userTestBuiltSourceSha -or
    $diag.Configuration -cne 'Release|x64|SdpcmSyntheticTrace=true' -or
    @($diag.Files).Count -ne 2 -or -not $diag.BuildEvidencePath){throw 'Prior test provenance mismatch'}
 if((Hash (Join-Path $cachedUser 'PcmReceiver.exe')) -ne (Hash (Join-Path $diagnosticUser 'PcmReceiver.exe'))){throw 'Receiver bytes changed'}
 $diagCopy=Join-Path $work 'PriorDiagnosticArtifacts.json'
 Copy-Item -LiteralPath $diagnosticManifest -Destination $diagCopy
 if((Hash $diagCopy) -ne (Hash $diagnosticManifest)){throw 'Diagnostic manifest copy mismatch'}
 $user=Join-Path $work 'UserTools'
 New-Item -ItemType Directory -Path $user | Out-Null
 foreach($name in $userNames){Copy-Item -LiteralPath (Join-Path $diagnosticUser $name) -Destination $user}
 if(-not(CheckCache $diagnosticManifest $user $userNames $diagnosticIdentity)){throw 'Reused user output copy mismatch'}
 @{Identity=$toolIdentity;SourceSha=$sourceSha;Configuration=$diag.Configuration;Files=$diag.Files;
  BuildEvidencePath=$diag.BuildEvidencePath;ReceiverBuiltSourceSha=$userBuiltSourceSha;
  TestBuiltSourceSha=$userTestBuiltSourceSha;ReuseEvidencePath=$work} |
  ConvertTo-Json -Depth 4 | Set-Content -LiteralPath ($userManifest+'.tmp') -Encoding UTF8
 Move-Item -LiteralPath ($userManifest+'.tmp') -Destination $userManifest -Force
 @{SourceSha=$sourceSha;ReceiverBuiltSourceSha=$userBuiltSourceSha;TestBuiltSourceSha=$userTestBuiltSourceSha;
  OriginalManifestPath=$originalUserManifest;OriginalManifestSHA256=(Hash $originalCopy);
  PriorDiagnosticManifestPath=$diagnosticManifest;PriorDiagnosticManifestSHA256=(Hash $diagCopy);
  ReuseBasis='Product 44/44 identical to Field 09 build of existing user EXEs; restored driver files only';
  ReceiverBuildPerformed=$false;TestBuildPerformed=$false} |
  ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $work 'UserReuse.json') -Encoding UTF8
 $buildDecision='RECEIVER_REUSED_VERIFIED;EXISTING_TEST_NAMECHECK_REUSED'
 Write-Host "RECEIVER_REUSED_VERIFIED RECEIVER_SOURCE=$userBuiltSourceSha TEST_SOURCE=$userTestBuiltSourceSha TEST_BUILD_PERFORMED=$userBuildPerformed"


 }
 $phase='SYNTHETIC_BUILD'
 $driverDir=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
 $sln=Join-Path $driverDir 'AudioCodec.sln'
 $cachedDriver=CheckCache $driverManifest $pack $driverNames $toolIdentity
 if(-not $cachedDriver){
  # Existing MSBuild intermediates retained; no Clean/Rebuild or normal build.
  $driverBuildPerformed=$true
  Checked $msbuild @($sln,'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64',
   '/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off',
   '/p:EnableInf2cat=false','/p:SdpcmSyntheticTrace=true','/v:minimal',
   "/flp:logfile=$work\Synthetic_MSBuild.log;verbosity=normal") (Join-Path $work 'Synthetic_Console.log')
 }
 $phase='RESOURCE_PRECHECK'
 $unsignedSys=Join-Path $pack 'AudioCodec.sys'
 # Record RC output path and hash as well as actual linked SYS version metadata.
 $res=@(Get-ChildItem -LiteralPath (Join-Path $driverDir 'x64\Release') -Filter Resources.res -Recurse -File)
 if($res.Count -ne 1){throw "Expected one Release x64 Resources.res; found $($res.Count)"}
 @{SourceSha=$sourceSha;ResourcePath=$res[0].FullName;ResourceSHA256=(Hash $res[0].FullName);
   BuildPerformed=$driverBuildPerformed;LinkedSysPath=$unsignedSys;LinkedSysSHA256=(Hash $unsignedSys)} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'ResourceBuildIdentity.json') -Encoding UTF8
 AssertSysVersion $unsignedSys 'Unsigned'
 if(-not $cachedDriver){SaveCache $driverManifest $pack $driverNames $toolIdentity;$buildDecision+=';DRIVER_INCREMENTAL_BUILT'}
 else{$buildDecision+=';DRIVER_REUSED_VERIFIED'}
 $driverBuiltSourceSha=$sourceSha
 # Preserve unsigned bytes separately; signing only uses copies.
 $unsigned=Join-Path $work 'UnsignedDriver'
 New-Item -ItemType Directory -Path $unsigned | Out-Null
 foreach($name in $driverNames){Copy-Item -LiteralPath (Join-Path $pack $name) -Destination $unsigned}
 if(-not(CheckCache $driverManifest $unsigned $driverNames $toolIdentity)){throw 'Verified unsigned driver copy missing'}
 $pack=$unsigned
 Copy-Item -LiteralPath $driverManifest -Destination (Join-Path $work 'DriverArtifacts.json')
 $package=Join-Path $work 'Synthetic'
 New-Item -ItemType Directory -Path $package | Out-Null
 if($Mode -eq 'Field'){
  $phase='TEST_PACKAGE'
  $signIdentity=($toolIdentity+'|'+$thumb+'|'+(Hash $sign)+'|'+(Hash $inf2cat)+'|'+(Hash (Join-Path $pack 'AudioCodec.sys'))+'|'+(Hash (Join-Path $pack 'AudioCodec.inf')))
  $signed=Join-Path $cache ('SignedTest_'+$sourceSha)
  New-Item -ItemType Directory -Path $signed -Force | Out-Null
  $signManifest=Join-Path $cache ('SignedArtifacts_'+$sourceSha+'.json')
  $signedNames=@('AudioCodec.sys','AudioCodec.inf','AudioCodec.cat')
  if(CheckCache $signManifest $signed $signedNames $signIdentity){
   $signDecision='SIGNED_TEST_REUSED'
  }else{
   foreach($name in $driverNames){Copy-Item -LiteralPath (Join-Path $pack $name) -Destination $signed -Force}
   Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $signed 'AudioCodec.sys')) (Join-Path $work 'Synthetic_SignSys.log')
   Checked $inf2cat @("/driver:$signed",'/os:10_25H2_X64','/uselocaltime') (Join-Path $work 'Synthetic_Inf2Cat.log')
   Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $signed 'AudioCodec.cat')) (Join-Path $work 'Synthetic_SignCat.log')
   $signDecision='SIGNED_TEST_CREATED'
  }
  foreach($name in $signedNames){Copy-Item -LiteralPath (Join-Path $signed $name) -Destination $package}
  # Verify once per field invocation, on the actual package used for update.
  PackageVerify $package 'Synthetic'
  AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'Signed'
  if($signDecision -eq 'SIGNED_TEST_CREATED'){SaveCache $signManifest $signed $signedNames $signIdentity}
 }else{
  foreach($name in $driverNames){Copy-Item -LiteralPath (Join-Path $pack $name) -Destination $package}
  $signDecision='NOT_NEEDED_BUILD_ONLY'
 }
 @{SourceSha=$sourceSha;PreviousSourceSha=$previousSourceSha;DriverBuiltSourceSha=$driverBuiltSourceSha;UserBuiltSourceSha=$userBuiltSourceSha;UserTestBuiltSourceSha=$userTestBuiltSourceSha;DriverBuildPerformed=$driverBuildPerformed;UserBuildPerformed=$userBuildPerformed;CachePath=$cache;ToolIdentity=$toolIdentity;BuildDecision=$buildDecision;SigningDecision=$signDecision;SourceRestored=$restored;
  DriverManifest=(Get-Content -LiteralPath $driverManifest -Raw | ConvertFrom-Json);
  UserManifest=(Get-Content -LiteralPath $userManifest -Raw | ConvertFrom-Json)} |
  ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 $phase='BUILD_READY'
 $code=0
 if($Mode -eq 'Field'){
  $code=2
  $package=Join-Path $work 'Synthetic'
  $newSys=Hash (Join-Path $package 'AudioCodec.sys')
  $newInfHash=Hash (Join-Path $package 'AudioCodec.inf')
  if(-not $rollbackReady){throw 'Recovery preflight missing'}
  AssertIdentity $priorSys $oldInfHash 'PreUpdate'
  # Durable recovery identity is saved BEFORE the only device-changing call.
  @{SourceSha=$sourceSha;AdapterInstance=$instance;Hardware=$hardware;RollbackDirectory=$rollbackCopy;
    PriorSysSHA256=$priorSys;PriorInfSHA256=$oldInfHash;PriorCatSHA256=$oldCatHash;NewSysSHA256=$newSys;NewInfSHA256=$newInfHash;
    Devcon=$devcon;State='UPDATE_ABOUT_TO_BE_ATTEMPTED';NoReboot=$true} |
   ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Recovery.json') -Encoding UTF8
  Write-Host "RECOVERY_PACKAGE=$rollbackCopy"
  $phase='FIELD_UPDATE';$updateAttempted=$true;$rollbackState='REQUIRED'
  Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
  WaitIdentity $newSys $newInfHash 'AfterUpdate'
  $phase='DISPLAY_IDENTITY'
  AssertDisplayNames
  $phase='ENDPOINT_DISCOVERY'
  $exe=Join-Path $user 'PcmStep04Test.exe'
  $measurement=Join-Path $work 'EndpointDiscovery'
  $testExit=Logged $exe @($measurement,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'DiscoveryConsole.log')
  $endpoint=GetMatchedEndpoint $measurement
  $endpoint|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'EndpointBefore.json') -Encoding UTF8
  if($testExit -ne 0){
   if(-not(IsNameOnlyFailure $measurement)){throw 'Actual PCM or topology failure; no retry'}
   $phase='ENDPOINT_RENAME'
   $regPath='SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render\'+$endpoint.Guid+'\Properties'
   $nameBackup=ReadNames $regPath
   @{EndpointId=$endpoint.EndpointId;AdapterInstance=$instance;RegistryPath=$regPath;Values=$nameBackup}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'EndpointNameBackup.json') -Encoding UTF8
   $desired=@(foreach($row in $nameBackup){
    if($row.Name -ieq $descKey){[pscustomobject]@{Name=$row.Name;Exists=$true;Value='DSDPCM'}}
    elseif($row.Exists){[pscustomobject]@{Name=$row.Name;Exists=$true;Value='DSDPCM(Sound-Device)'}}
    else{$row}
   })
   $nameChanged=$true
   WriteEndpointNames $regPath $desired 'ApplyName'
   $phase='FIELD_RUN'
   $measurement=Join-Path $work 'Measurement'
   $testExit=Logged $exe @($measurement,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'MeasurementConsole.log')
   if($testExit -ne 0 -and (IsNameOnlyFailure $measurement)){
    $phase='ENDPOINT_REFRESH'
    AssertIdentity $newSys $newInfHash 'BeforeEndpointRefresh'
    Checked $devcon @('restart',('@'+$instance)) (Join-Path $work 'EndpointRefresh.log')
    WaitIdentity $newSys $newInfHash 'AfterEndpointRefresh'
    $measurement=Join-Path $work 'MeasurementAfterRefresh'
    $testExit=Logged $exe @($measurement,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'RefreshConsole.log')
   }
  }
  AssertIdentity $newSys $newInfHash 'AfterRun'
  if($testExit -ne 0){throw "Exact endpoint or PCM gate failed: exit=$testExit; no further retry"}
  $result=Join-Path $measurement 'Results.txt'
  if(-not(Test-Path -LiteralPath $result) -or -not(Get-Content -LiteralPath $result|Where-Object {$_ -eq 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'})){throw 'Full PCM comparison gate missing'}
  $after=GetMatchedEndpoint $measurement
  if($after.EndpointId -ine $endpoint.EndpointId -or $after.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Exact live endpoint name not confirmed'}
  $after|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'EndpointAfter.json') -Encoding UTF8
  AssertIdentity $newSys $newInfHash 'Retained'
  @{SourceSha=$sourceSha;AdapterInstance=$instance;Hardware=$hardware;RollbackDirectory=$rollbackCopy;
    PriorSysSHA256=$priorSys;PriorInfSHA256=$oldInfHash;PriorCatSHA256=$oldCatHash;NewSysSHA256=$newSys;NewInfSHA256=$newInfHash;
    Devcon=$devcon;State='VERIFIED_TEST_INSTALL_RETAINED';NoReboot=$true;EndpointName='DSDPCM(Sound-Device)'} |
   ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Recovery.json') -Encoding UTF8
  $phase='FIELD_RECORDED';$code=0;$keepInstalled=$true;$rollbackState='NOT_NEEDED_SUCCESS_INSTALL_RETAINED'
  Write-Host 'OUTPUT_ENDPOINT_NAME=DSDPCM(Sound-Device)'
  Write-Host 'INSTALL_RETAINED=True (test-signed synthetic build; recovery package preserved)'
 }
}catch{
 $message=$_.Exception.Message
 Write-Warning "$phase : $message"
 Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Value $message -Encoding UTF8
 $code=2
}finally{
 if($updateAttempted -and -not ($keepInstalled -and $code -eq 0)){
  try{RestoreEndpointNames}catch{Write-Warning "NAME_RESTORE_HOLD: $($_.Exception.Message)";$_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'NameRestoreFailure.txt') -Encoding UTF8}
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Recovery adapter ownership no longer confirmed'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $oldCatHash){throw 'Recovery bytes changed'}
   # If the prior package remained in place, no extra update is needed.
   $already=$false
   try{AssertIdentity $priorSys $oldInfHash 'AlreadyRestored';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $priorSys $oldInfHash 'Restored'
   }
   $rollbackState='PRIOR_INSTALLED_FILE_IDENTITY_RESTORED'
  }catch{
   $rollbackState='HOLD';$code=2
   $_.Exception.Message | Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message). No forced removal or reboot. Use approved recovery procedure."
  }
 }
 @{SourceSha=$sourceSha;Phase=$phase;Mode=$Mode;ExitCode=$code;TestExit=$testExit;
   UpdateAttempted=$updateAttempted;InstalledRetained=$keepInstalled;Recovery=$rollbackState;IndependentApproval=$false;
   FreshBuildRequested=[bool]$FreshBuild;BuildDecision=$buildDecision;SigningDecision=$signDecision;BuildCache=$cache;DriverBuiltSourceSha=$driverBuiltSourceSha;UserBuiltSourceSha=$userBuiltSourceSha;UserTestBuiltSourceSha=$userTestBuiltSourceSha;DriverBuildPerformed=$driverBuildPerformed;UserBuildPerformed=$userBuildPerformed;FinalProductBuild=$false;SyntheticTestOnly=$true;BootTrustPowerChanged=$false} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
 if($cacheLock){$cacheLock.Dispose()}
 $manifestPath=Join-Path $work 'FileHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifestPath} | Sort-Object FullName | ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 } | Export-Csv -NoTypeInformation -LiteralPath $manifestPath
 try{
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip=$work+'.zip'
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $zip)"
 }catch{
  Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $($_.Exception.Message)"
  $code=2
 }
 Write-Host "STEP04_EXIT=$code PHASE=$phase MODE=$Mode TEST_EXIT=$testExit RECOVERY=$rollbackState"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
