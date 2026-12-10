# STEP04: reuse Field 09 signed package (same PCM SYS as Field 08); no compilation.
[CmdletBinding()]
param(
 [switch]$ConfirmIsolatedTestHostAndRecovery,
 [switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [switch]$ConfirmOtherAudioStopped
)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmOtherAudioStopped)){throw 'Explicit existing lab confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
$sourceSha='f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5'
$hardware='ROOT\AudioCodec'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$prior=Join-Path $root 'STEP04_20261210-214944_54c93837'
$work=Join-Path $root ('STEP04_NAME_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $work | Out-Null
$priorSys='E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C'
$oldInfHash='6E3A04231A7F8480B39731791CDB1EEFCEC35516C033D80D249E3C2F6537AB29'
$oldCatHash='FDFC52A987CCC7CAE1459B9015587F45B322614F1BFA4DBE5EB7C21EBBE0CAF6'
$newSys='F6E2864E29F869D163AABAC0D24A51F16EC542E847D4A59B3E267D1C749F34B5'
$newInfHash='3C4759F64F3BA9F6FA50796C325184DCAF36A85E341234ACCF479049CCA598ED'
$newCatHash='AE3CC6446482D8ACBF194796B83BDA4193179437B3E92CCFAF5F599226BDB508'
$kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$sign=Join-Path $kits 'bin\10.0.28000.0\x64\signtool.exe'
$devcon=Join-Path $kits 'Tools\10.0.28000.0\x64\devcon.exe'
$rollbackCopy=Join-Path $work 'Rollback'
$package=Join-Path $work 'Synthetic'
$user=Join-Path $work 'UserTools'
$instance=$null;$updateAttempted=$false;$keepInstalled=$false;$nameChanged=$false
$backup=$null;$regPath=$null;$code=2;$phase='PREFLIGHT';$testExit=$null;$rollbackState='NOT_NEEDED'
$friendlyKey='{a45c254e-df1c-4efd-8020-67d146a850e0},14'
$descKey='{a45c254e-df1c-4efd-8020-67d146a850e0},2'
Write-Host "RESULT_FOLDER=$work"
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


function CopyPinned([string]$from,[string]$to,[hashtable]$hashes){
 New-Item -ItemType Directory -Path $to | Out-Null
 foreach($n in $hashes.Keys){
  $f=Join-Path $from $n
  if((Hash $f) -ne $hashes[$n]){throw "Pinned artifact mismatch: $f"}
  Copy-Item -LiteralPath $f -Destination $to
  if((Hash (Join-Path $to $n)) -ne $hashes[$n]){throw "Artifact copy mismatch: $n"}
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
function RestoreNames {
 if(-not $nameChanged -or -not $backup -or -not $regPath){return}
 $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($regPath,$true)
 if(-not $k){throw 'Cannot reopen endpoint name backup for rollback'}
 try{
  foreach($row in $backup){
   if($row.Exists){$k.SetValue($row.Name,[string]$row.Value,[Microsoft.Win32.RegistryValueKind]::String)}
   else{$k.DeleteValue($row.Name,$false)}
  }
  $k.Flush()
  $nameChanged=$false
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
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Install_STEP04_Name.ps1')
 if(-not(Test-Path -LiteralPath $sign) -or -not(Test-Path -LiteralPath $devcon)){throw 'Existing WDK tools unavailable'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not ($boot | Select-String 'testsigning\s+Yes')){throw 'Existing test signing not confirmed'}
 $instance=OneAdapter
 if($instance -ine 'ROOT\MEDIA\0002'){throw 'Prior verified adapter instance changed'}
 CopyPinned (Join-Path $prior 'Rollback') $rollbackCopy @{'AudioCodec.sys'=$priorSys;'AudioCodec.inf'=$oldInfHash;'AudioCodec.cat'=$oldCatHash}
 CopyPinned (Join-Path $prior 'Synthetic') $package @{'AudioCodec.sys'=$newSys;'AudioCodec.inf'=$newInfHash;'AudioCodec.cat'=$newCatHash}
 CopyPinned (Join-Path $prior 'UserTools') $user @{'PcmReceiver.exe'='2B4F4722F1B60067F565A0D7E6CF382F988A3F00B71FFF52D3F18E481288F3C2';'PcmStep04Test.exe'='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'}
 PackageVerify $rollbackCopy 'Rollback'
 PackageVerify $package 'Synthetic'
 AssertIdentity $priorSys $oldInfHash 'Before'
 @{SourceSha=$sourceSha;PriorSysSHA256=$priorSys;PriorInfSHA256=$oldInfHash;PriorCatSHA256=$oldCatHash;NewSysSHA256=$newSys;NewInfSHA256=$newInfHash;AdapterInstance=$instance;RollbackDirectory=$rollbackCopy;Devcon=$devcon;DriverBuildPerformed=$false;UserBuildPerformed=$false} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Recovery.json') -Encoding UTF8
 Write-Host 'BUILD_PERFORMED=False SIGNING_PERFORMED=False'
 $phase='INSTALL';$updateAttempted=$true
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'AfterUpdate'
 AssertDisplayNames
 # Existing tester first resolves the actual connected adapter topology.
 # If its exact name gate already passes, this is the one PCM test.
 $phase='ENDPOINT_DISCOVERY'
 $probe=Join-Path $work 'EndpointDiscovery'
 $exe=Join-Path $user 'PcmStep04Test.exe'
 $testExit=Logged $exe @($probe,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'DiscoveryConsole.log')
 $endpoint=GetMatchedEndpoint $probe
 $endpoint | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'EndpointBefore.json') -Encoding UTF8
 $measurement=$probe
 if($testExit -ne 0){
  $failure=Join-Path $probe 'Failure.txt'
  if(-not(Test-Path -LiteralPath $failure) -or -not(Get-Content -LiteralPath $failure | Where-Object {$_ -match 'Sound Device endpoint display name mismatch'})){throw 'Unexpected PCM/test failure; no name edit'}
  if($endpoint.FriendlyName -ceq 'DSDPCM(Sound-Device)'){throw 'Name failure inconsistent with endpoint evidence'}
  $phase='ENDPOINT_RENAME'
  $regPath='SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render\'+$endpoint.Guid+'\Properties'
  $backup=ReadNames $regPath
  @{EndpointId=$endpoint.EndpointId;AdapterInstance=$instance;RegistryPath=$regPath;Values=$backup} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $work 'EndpointNameBackup.json') -Encoding UTF8
  try{
   $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($regPath,$true)
   if(-not $k){throw 'Endpoint property store is not writable with existing rights'}
   try{
    $nameChanged=$true
    $k.SetValue($descKey,'DSDPCM',[Microsoft.Win32.RegistryValueKind]::String)
    $k.SetValue($friendlyKey,'DSDPCM(Sound-Device)',[Microsoft.Win32.RegistryValueKind]::String)
    $k.Flush()
   }finally{$k.Dispose()}
   ReadNames $regPath | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $work 'EndpointNameWritten.json') -Encoding UTF8
   Write-Host 'ENDPOINT_REGISTRY_NAME_WRITTEN=DSDPCM(Sound-Device)'
  }catch{
   $_.Exception.Message | Set-Content -LiteralPath (Join-Path $work 'EndpointRenameFailure.txt') -Encoding UTF8
   if($nameChanged){RestoreNames}
   throw 'Endpoint name write unavailable with existing permissions; no ACL or global system changes'
  }
  $phase='FIELD_RUN'
  $measurement=Join-Path $work 'Measurement'
  $testExit=Logged $exe @($measurement,'--confirm-isolated-synthetic',$instance) (Join-Path $work 'MeasurementConsole.log')
 }
 if($testExit -ne 0){throw "Endpoint/PCM gate failed: exit=$testExit"}
 $after=GetMatchedEndpoint $measurement
 if($after.EndpointId -ine $endpoint.EndpointId -or $after.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Exact live MMDevice endpoint name not confirmed'}
 if(-not(Get-Content -LiteralPath (Join-Path $measurement 'Results.txt') | Where-Object {$_ -eq 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'})){throw 'PCM comparison gate missing'}
 $after | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'EndpointAfter.json') -Encoding UTF8
 AssertIdentity $newSys $newInfHash 'Retained'
 $keepInstalled=$true;$code=0;$phase='FIELD_RECORDED';$rollbackState='NOT_NEEDED_SUCCESS_INSTALL_RETAINED'
 Write-Host 'OUTPUT_ENDPOINT_NAME=DSDPCM(Sound-Device)'
 Write-Host 'INSTALL_RETAINED=True'
}catch{
 Write-Warning "$phase : $($_.Exception.Message)"
 $_.Exception.Message | Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 $code=2
}finally{
 if($updateAttempted -and -not $keepInstalled){
  try{RestoreNames}catch{Write-Warning "NAME_RESTORE_HOLD: $($_.Exception.Message)";$_.Exception.Message | Set-Content -LiteralPath (Join-Path $work 'NameRestoreFailure.txt')}
  try{
   if((OneAdapter) -ine $instance){throw 'Recovery adapter identity changed'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $oldCatHash){throw 'Recovery package identity changed'}
   $already=$false
   try{AssertIdentity $priorSys $oldInfHash 'AlreadyRestored';$already=$true}catch{}
   if(-not $already){Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log');WaitIdentity $priorSys $oldInfHash 'Restored'}
   $rollbackState='PRIOR_INSTALLED_FILE_IDENTITY_RESTORED'
  }catch{$rollbackState='HOLD';Write-Warning "RECOVERY_HOLD: $($_.Exception.Message)"}
 }
 @{SourceSha=$sourceSha;Phase=$phase;ExitCode=$code;TestExit=$testExit;InstalledRetained=$keepInstalled;Recovery=$rollbackState;DriverBuildPerformed=$false;UserBuildPerformed=$false;SyntheticTestOnly=$true;IndependentApproval=$false} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
 $manifest=Join-Path $work 'FileHashes.csv'
 Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifest} | ForEach-Object {[pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}} | Export-Csv -NoTypeInformation -LiteralPath $manifest
 try{Add-Type -AssemblyName System.IO.Compression.FileSystem;$zip=$work+'.zip';[IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false);Write-Host "EVIDENCE_ZIP=$zip";Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $zip)"}catch{Write-Warning "ZIP_FAILED_RAW_RETAINED=$work";$code=2}
 Write-Host "STEP04_EXIT=$code PHASE=$phase TEST_EXIT=$testExit RECOVERY=$rollbackState"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
