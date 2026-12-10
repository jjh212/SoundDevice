# STEP04: pinned build and optional, explicitly authorized isolated field run.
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
$sourceSha='05867ec1651afa35396be3f29621fb06ccf02fd5'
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
$scratch=Join-Path $root ("STEP04_src_"+$stamp)
New-Item -ItemType Directory -Path $work,$scratch | Out-Null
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
   PublishedInf=$infName;InstalledSysSHA256=$sysHash;InstalledInfSHA256=$infHash;
   ExpectedSysSHA256=$expectedSys;ExpectedInfSHA256=$expectedInf;Evidence='Installed file identity, not loaded-memory attestation'} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_Identity.json')) -Encoding UTF8
 if($sysHash -ne $expectedSys -or $infHash -ne $expectedInf){throw 'Installed file identity mismatch'}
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
function BuildDriver([string]$src,[string]$label,[string]$trace){
 $sln=Join-Path $src 'product\e02\audio\Acx\Samples\AudioCodec\Driver\AudioCodec.sln'
 $pack=Join-Path $src 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
 $dst=Join-Path $work $label
 New-Item -ItemType Directory -Path $dst | Out-Null
 Checked $msbuild @($sln,'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64',
  '/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off',
  '/p:EnableInf2cat=false',"/p:SdpcmSyntheticTrace=$trace",'/v:minimal',
  "/flp:logfile=$work\${label}_MSBuild.log;verbosity=normal") (Join-Path $work ($label+'_Console.log'))
 foreach($ext in @('sys','inf')){
  $p=Join-Path $pack ("AudioCodec."+$ext)
  if(-not (Test-Path -LiteralPath $p -PathType Leaf)){throw "Missing built $label $ext"}
  Copy-Item -LiteralPath $p -Destination $dst
 }
 if($label -eq 'Synthetic' -and $Mode -eq 'Field'){
  # Reuse the previously approved lab signer only; no certificate generation/import/trust changes.
  Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $dst 'AudioCodec.sys')) (Join-Path $work 'Synthetic_SignSys.log')
 }
 Checked $inf2cat @("/driver:$dst",'/os:10_25H2_X64','/uselocaltime') (Join-Path $work ($label+'_Inf2Cat.log'))
 if($label -eq 'Synthetic' -and $Mode -eq 'Field'){
  Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $dst 'AudioCodec.cat')) (Join-Path $work 'Synthetic_SignCat.log')
  PackageVerify $dst 'Synthetic'
 }
 if(-not (Test-Path -LiteralPath (Join-Path $dst 'AudioCodec.cat') -PathType Leaf)){throw "Missing $label CAT"}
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
 $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File | Select-Object -First 1 -ExpandProperty FullName
 foreach($p in @($msbuild,$devcmd,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Required existing WDK/VS tool unavailable'}}
 $os=Get-CimInstance Win32_OperatingSystem
 @{SourceSha=$sourceSha;Mode=$Mode;OSBuild=$os.BuildNumber;OSArchitecture=$os.OSArchitecture;WDK=$ver;MSBuild=$msbuild;ScriptBlob=(& $git hash-object --no-filters $PSCommandPath);
   IsolatedRecoveryConfirmed=[bool]$ConfirmIsolatedTestHostAndRecovery;ExistingSignerUpdateConfirmed=[bool]$ConfirmExistingLabSignerAndDriverUpdate;OtherAudioStoppedConfirmed=[bool]$ConfirmOtherAudioStopped} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 if($Mode -eq 'Field'){
  foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing signing/devcon tools unavailable'}}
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
  PackageVerify $rollbackCopy 'Rollback'
  AssertIdentity $priorSys $oldInfHash 'Before'
  $rollbackReady=$true
 }
 $phase='SOURCE'
 $checkout=Join-Path $scratch 'Pinned'
 New-Item -ItemType Directory -Path $checkout | Out-Null
 Checked $git @('-C',$checkout,'init') (Join-Path $work 'GitInit.log')
 Checked $git @('-C',$checkout,'fetch','--no-tags','--depth=1',$repo,$sourceSha) (Join-Path $work 'GitFetch.log')
 $got=(& $git -C $checkout rev-parse FETCH_HEAD)
 if($LASTEXITCODE -ne 0 -or "$got".Trim() -ne $sourceSha){throw 'Pinned source SHA mismatch'}
 $archive=Join-Path $scratch 'Pinned.zip'
 Checked $git @('-C',$checkout,'archive','--format=zip',"--output=$archive",$sourceSha,'product/e02') (Join-Path $work 'GitArchive.log')
 $normal=Join-Path $scratch 'Normal';$synthetic=Join-Path $scratch 'Synthetic'
 Expand-Archive -LiteralPath $archive -DestinationPath $normal
 Expand-Archive -LiteralPath $archive -DestinationPath $synthetic
 $entries=@(& $git -C $checkout ls-tree -r $sourceSha -- product/e02)
 if($LASTEXITCODE -ne 0 -or $entries.Count -eq 0){throw 'Pinned source tree unavailable'}
 $manifest=@(foreach($entry in $entries){
  if($entry -notmatch '^\d+ blob ([0-9a-f]{40})\t(.+)$'){throw "Unexpected tree entry: $entry"}
  $expected=$Matches[1];$relative=$Matches[2]
  foreach($src in @($normal,$synthetic)){
   $file=Join-Path $src $relative
   $actual=(& $git hash-object --no-filters $file)
   if($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne $expected){throw "Source blob mismatch: $relative"}
  }
  [pscustomobject]@{Path=$relative;Blob=$expected}
 })
 $manifest | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $env:MSBUILDDISABLENODEREUSE='1'
 $phase='NORMAL_BUILD'
 BuildDriver $normal 'Normal' 'false'
 $phase='SYNTHETIC_BUILD'
 BuildDriver $synthetic 'Synthetic' 'true'
 $phase='USER_BUILD'
 $user=Join-Path $work 'UserTools'
 New-Item -ItemType Directory -Path $user | Out-Null
 $src=Join-Path $normal 'product\e02'
 $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "$src\consumer\PcmReceiver.cpp" /Fe:PcmReceiver.exe
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "$src\tools\PcmStep04Test.cpp" /Fe:PcmStep04Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $user 'BuildUser.cmd'),$batch,[Text.Encoding]::Default)
 Push-Location $user
 try{Checked $env:ComSpec @('/d','/c','BuildUser.cmd') (Join-Path $work 'UserBuild.log')}finally{Pop-Location}
 foreach($name in @('PcmReceiver.exe','PcmStep04Test.exe')){if(-not(Test-Path -LiteralPath (Join-Path $user $name) -PathType Leaf)){throw "Missing $name"}}
 $phase='BUILD_READY'
 $code=0
 if($Mode -eq 'Field'){
  $code=2
  $package=Join-Path $work 'Synthetic'
  $newSys=Hash (Join-Path $package 'AudioCodec.sys')
  $newInfHash=Hash (Join-Path $package 'AudioCodec.inf')
  if(-not $rollbackReady){throw 'Recovery preflight missing'}
  AssertIdentity $priorSys $oldInfHash 'PreUpdate'
  PackageVerify $package 'PreUpdateSynthetic'
  # Durable recovery identity is saved BEFORE the only device-changing call.
  @{SourceSha=$sourceSha;AdapterInstance=$instance;Hardware=$hardware;RollbackDirectory=$rollbackCopy;
    PriorSysSHA256=$priorSys;PriorInfSHA256=$oldInfHash;NewSysSHA256=$newSys;NewInfSHA256=$newInfHash;
    Devcon=$devcon;State='UPDATE_ABOUT_TO_BE_ATTEMPTED';NoReboot=$true} |
   ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'Recovery.json') -Encoding UTF8
  Write-Host "RECOVERY_PACKAGE=$rollbackCopy"
  $phase='FIELD_UPDATE';$updateAttempted=$true;$rollbackState='REQUIRED'
  Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
  WaitIdentity $newSys $newInfHash 'AfterUpdate'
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
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash){throw 'Recovery bytes changed'}
   PackageVerify $rollbackCopy 'PreRestore'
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
   NormalPackageUnsigned=$true;SyntheticTestOnly=$true;BootTrustPowerChanged=$false} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
