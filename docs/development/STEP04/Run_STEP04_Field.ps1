# STEP04: reuse verified successful synthetic driver; build only corrected user tools.
# Based on E02 Prepare_1ms.ps1 / R20 identity checks. No boot/trust/power changes.
[CmdletBinding()]
param(
 [ValidateSet('Build','Field')][string]$Mode='Build',
 [switch]$ConfirmIsolatedTestHostAndRecovery,
 [switch]$ConfirmExistingLabSignerAndDriverUpdate,
 [switch]$ConfirmOtherAudioStopped,
 [string]$RollbackPackage=(Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\E01_E02_1ms_20261210-035959\E02')
)
$ErrorActionPreference='Stop'
$sourceSha='0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b'
$driverBuiltSourceSha='73266da35bff3eb7caa43dc8e16f58c2a69b961a'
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
$devcon=$null;$rollbackReady=$false;$rollbackCopy=$null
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
 if($desc -cne 'DSDPCM (Sound-Device)' -or
    ($d.FriendlyName -and [string]$d.FriendlyName -notlike '*DSDPCM (Sound-Device)*') -or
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
 # Keep the original cache anchor; only the explicitly proven unchanged
 # driver inputs may reuse a binary built at the earlier revision.
 $cacheIdentity=$toolIdentity.Replace($sourceSha,$previousSourceSha)
 try{$key=([BitConverter]::ToString($sha256.ComputeHash([Text.Encoding]::UTF8.GetBytes($cacheIdentity)))).Replace('-','').ToLowerInvariant()}
 finally{$sha256.Dispose()}
 $cache=Join-Path $root ("STEP04_SyntheticCache_"+$key.Substring(0,24))
 New-Item -ItemType Directory -Path $cache -Force | Out-Null
 # Exclusive local cache lease for entire invocation; no parallel cache writers.
 $cacheLock=[IO.File]::Open((Join-Path $cache 'Cache.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 $checkout=Join-Path $cache 'Pinned'
 $srcRoot=Join-Path $cache 'Source'
 $readySource=Join-Path $cache 'SourceReady.txt'
 if(Test-Path -LiteralPath $readySource -PathType Leaf){
  $marker=(Get-Content -LiteralPath $readySource -Raw).Trim()
  if($marker -notin @($previousSourceSha,$driverBuiltSourceSha,$sourceSha)){throw 'Unexpected source cache revision; no reuse'}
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
 # Recheck both complete pinned product trees locally. Only PcmClient.h
 # may differ; this user-mode header is not a driver build input.
 $builtEntries=@(& $git -C $checkout ls-tree -r $driverBuiltSourceSha -- product/e02)
 if($LASTEXITCODE -ne 0 -or $builtEntries.Count -ne 44){throw 'Successful driver source tree unavailable; no reuse'}
 $clientPath='product/e02/consumer/PcmClient.h'
 $oldClient=@($builtEntries | Where-Object {$_.EndsWith("`t$clientPath",[StringComparison]::Ordinal)})
 $newClient=@($entries | Where-Object {$_.EndsWith("`t$clientPath",[StringComparison]::Ordinal)})
 if($oldClient.Count -ne 1 -or $newClient.Count -ne 1 -or
    $oldClient[0] -cne "100644 blob c261788320a388c5224caef116fa4b290fb10b7c`t$clientPath" -or
    $newClient[0] -cne "100644 blob 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed`t$clientPath"){
  throw 'Unexpected consumer header identity; no driver reuse'
 }
 $builtOther=@($builtEntries | Where-Object {$_ -cne $oldClient[0]})
 $currentOther=@($entries | Where-Object {$_ -cne $newClient[0]})
 if(($builtOther -join "`n") -cne ($currentOther -join "`n")){
  throw 'Product build inputs changed outside approved user header; no driver reuse'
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
 $phase='DRIVER_REUSE'
 # No driver build fallback: the earlier successful manifest and exact
 # unsigned SYS/INF bytes are mandatory. Preserve original manifest.
 $originalDriverManifest=Join-Path $cache ('DriverArtifacts_'+$driverBuiltSourceSha+'.json')
 $builtIdentity=$toolIdentity.Replace($sourceSha,$driverBuiltSourceSha)
 if(-not(CheckCache $originalDriverManifest $pack $driverNames $builtIdentity)){
  throw 'Successful driver artifact manifest missing; no rebuild or installation'
 }
 $original=Get-Content -LiteralPath $originalDriverManifest -Raw | ConvertFrom-Json
 if($original.SourceSha -cne $driverBuiltSourceSha -or
    $original.Configuration -cne 'Release|x64|SdpcmSyntheticTrace=true' -or
    @($original.Files).Count -ne 2 -or -not $original.BuildEvidencePath){
  throw 'Successful driver manifest provenance mismatch'
 }
 # Keep exact unsigned bytes in this run's evidence even if user build fails.
 $reusedDriver=Join-Path $work 'ReusedDriver'
 New-Item -ItemType Directory -Path $reusedDriver | Out-Null
 foreach($name in $driverNames){Copy-Item -LiteralPath (Join-Path $pack $name) -Destination $reusedDriver}
 $originalCopy=Join-Path $work 'OriginalDriverArtifacts.json'
 Copy-Item -LiteralPath $originalDriverManifest -Destination $originalCopy
 if((Hash $originalCopy) -ne (Hash $originalDriverManifest) -or
    -not(CheckCache $originalCopy $reusedDriver $driverNames $builtIdentity)){
  throw 'Reused driver evidence copy identity mismatch'
 }
 $reuse=@{Identity=$toolIdentity;SourceSha=$sourceSha;BuiltSourceSha=$driverBuiltSourceSha;
  BuiltIdentity=$builtIdentity;Configuration=$original.Configuration;Files=$original.Files;
  BuildEvidencePath=$original.BuildEvidencePath;ReuseEvidencePath=$work;
  OriginalManifestPath=$originalDriverManifest;OriginalManifestSHA256=(Hash $originalCopy);
  ReuseBasis='Exact product tree path/blob/mode match for 43 of 44 files; only consumer/PcmClient.h differs; verified original driver manifest and SYS/INF hashes';
  DriverBuildPerformed=$false}
 $reuse | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath ($driverManifest+'.tmp') -Encoding UTF8
 Move-Item -LiteralPath ($driverManifest+'.tmp') -Destination $driverManifest -Force
 Copy-Item -LiteralPath $driverManifest -Destination (Join-Path $work 'DriverReuse.json')
 # Sign/package only the verified run-local copies, never the cached originals.
 $pack=$reusedDriver
 $buildDecision='DRIVER_REUSED_VERIFIED'
 Write-Host "DRIVER_REUSED_VERIFIED BUILT_SOURCE=$driverBuiltSourceSha CURRENT_SOURCE=$sourceSha DRIVER_BUILD_PERFORMED=false"
 $phase='USER_BUILD'
 $cachedUser=Join-Path $cache ('UserTools_'+$sourceSha)
 New-Item -ItemType Directory -Path $cachedUser -Force | Out-Null
 $userNames=@('PcmReceiver.exe','PcmStep04Test.exe')
 $userManifest=Join-Path $cache ('UserArtifacts_'+$sourceSha+'.json')
 if(CheckCache $userManifest $cachedUser $userNames $toolIdentity){
  $buildDecision+=';USER_REUSED'
 }else{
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
  [IO.File]::WriteAllText((Join-Path $cachedUser 'BuildUser.cmd'),$batch,[Text.Encoding]::Default)
  Push-Location $cachedUser
  try{Checked $env:ComSpec @('/d','/c','BuildUser.cmd') (Join-Path $work 'UserBuild.log')}finally{Pop-Location}
  SaveCache $userManifest $cachedUser $userNames $toolIdentity
  $buildDecision+=';USER_BUILT'
 }
 $user=Join-Path $work 'UserTools'
 New-Item -ItemType Directory -Path $user | Out-Null
 foreach($name in $userNames){Copy-Item -LiteralPath (Join-Path $cachedUser $name) -Destination $user}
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
  if($signDecision -eq 'SIGNED_TEST_CREATED'){SaveCache $signManifest $signed $signedNames $signIdentity}
 }else{
  foreach($name in $driverNames){Copy-Item -LiteralPath (Join-Path $pack $name) -Destination $package}
  $signDecision='NOT_NEEDED_BUILD_ONLY'
 }
 @{SourceSha=$sourceSha;PreviousSourceSha=$previousSourceSha;DriverBuiltSourceSha=$driverBuiltSourceSha;CachePath=$cache;ToolIdentity=$toolIdentity;BuildDecision=$buildDecision;SigningDecision=$signDecision;SourceRestored=$restored;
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
  $phase='FIELD_RUN'
  $testExit=Logged (Join-Path $user 'PcmStep04Test.exe') @((Join-Path $work 'Measurement'),'--confirm-isolated-synthetic',$instance) (Join-Path $work 'MeasurementConsole.log')
  AssertIdentity $newSys $newInfHash 'AfterRun'
  if($testExit -ne 0){throw "PcmStep04Test exit=$testExit; preserve first run; no retry"}
  $result=Join-Path $work 'Measurement\Results.txt'
  if(-not (Test-Path -LiteralPath $result) -or -not (Get-Content -LiteralPath $result | Where-Object {$_ -eq 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'})){
   throw 'Expected actual full comparison gate missing'
  }
  $phase='FIELD_RECORDED';$code=0
 }
}catch{
 $message=$_.Exception.Message
 Write-Warning "$phase : $message"
 Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Value $message -Encoding UTF8
 $code=2
}finally{
 if($updateAttempted){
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
   UpdateAttempted=$updateAttempted;Recovery=$rollbackState;IndependentApproval=$false;
   BuildDecision=$buildDecision;SigningDecision=$signDecision;BuildCache=$cache;DriverBuiltSourceSha=$driverBuiltSourceSha;DriverBuildPerformed=$false;FinalProductBuild=$false;SyntheticTestOnly=$true;BootTrustPowerChanged=$false} |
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
