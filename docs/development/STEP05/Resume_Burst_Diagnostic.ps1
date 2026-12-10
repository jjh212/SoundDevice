# STEP07 resume already-built diagnostic: no build, always restore successful STEP04 package.
[CmdletBinding()]
param([switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,[switch]$ConfirmOtherAudioStopped)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmOtherAudioStopped)){throw 'All confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
if(-not(Test-Path -LiteralPath $root -PathType Container)){throw 'Lab root unavailable'}
$sourceSha='9fd10704f749fee5e14b91232870f0480dc52b11'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='d65c0cb52b058b5cc69f016a49481abc200d59cf'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$testerHash='B4827531696DFDFB87CC1A2110B39CEE11077991B768EDF92A9A3154ACA3C008'
$unsignedPrior='3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2'
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ("STEP07_BURST_RESUME_"+$stamp)
$buildRoot=Join-Path $root 'BurstDiagBuild_20261210-231935_de2603c8'
$buildRun=Join-Path $root 'STEP07_BURST_20261210-231935_de2603c8'
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$testExit=$null;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$beforeEndpoint=$null;$beforeNames=$null;$beforePath=$null
$newSys=$null;$newInfHash=$null;$rollbackReady=$false;$cacheLock=$null;$compiled=$false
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
 $devices=@(Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction Stop | Where-Object {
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

# Only the existing verified two-property operation; no ownership/ACL/system fallback.
function WriteNames([string]$path,[object[]]$rows,[string]$label){
 if($path -notmatch '^SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\MMDevices\\Audio\\Render\\\{[0-9a-fA-F-]{36}\}\\Properties$'){throw 'Invalid endpoint path'}
 if($rows.Count -ne 2 -or @($rows|Where-Object {$_.Name -in @($descKey,$friendlyKey)}).Count -ne 2 -or @($rows.Name|Select-Object -Unique).Count -ne 2){throw 'Invalid property scope'}
 $rights=[System.Security.AccessControl.RegistryRights]::QueryValues -bor [System.Security.AccessControl.RegistryRights]::SetValue
 $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($path,[Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,$rights)
 if(-not $k){throw 'Endpoint key unavailable'}
 try{
  foreach($row in $rows){
   if($row.Exists){$k.SetValue([string]$row.Name,[string]$row.Value,[Microsoft.Win32.RegistryValueKind]::String)}
   elseif($k.GetValueNames() -contains $row.Name){$k.DeleteValue([string]$row.Name,$false)}
  }
  $k.Flush()
 }finally{$k.Dispose()}
 $actual=ReadNames $path
 AssertNames $actual $rows
 $actual|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $work ($label+'_Names.json')) -Encoding UTF8
}
function AssertNames([object[]]$actual,[object[]]$expected){
 foreach($row in $expected){
  $got=@($actual|Where-Object {$_.Name -ieq $row.Name})
  if($got.Count -ne 1 -or $got[0].Exists -ne $row.Exists -or ($row.Exists -and [string]$got[0].Value -cne [string]$row.Value)){throw 'Endpoint property mismatch'}
 }
}
function EndpointPath($ep){'SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render\'+$ep.Guid+'\Properties'}
function PresentEndpoint($ep){
 $d=@(Get-PnpDevice -PresentOnly -InstanceId ('SWD\MMDEVAPI\'+$ep.EndpointId) -ErrorAction Stop)
 if($d.Count -ne 1 -or $d[0].Status -ne 'OK'){throw 'Original render endpoint not confirmed'}
}
function Trial([string]$dir,[string]$log){
 Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,'48000','16','16','1','60','0') (Join-Path $work $log)
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Resume_Burst_Diagnostic.ps1')
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'VS x64 unavailable'}
 $msbuild=Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
 $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
 $vcBin=Join-Path $vs "VC\Tools\MSVC\$vcVersion\bin\Hostx64\x64"
 if((Hash $msbuild) -ne '3B6653078E066A29358E7B81E0DA45A22BF8F6E782899E5F79EAD399AA5097DF' -or
    (Hash (Join-Path $vcBin 'cl.exe')) -ne 'B0A1818EBAE6DA7F18230A84E76CE839212584AC4C2AB55B97A0D5268085DA57' -or
    (Hash (Join-Path $vcBin 'link.exe')) -ne 'A8C42E25C91CA2453E1110540AC08F0FC12D7539454A11B9AF8BAEECB469837D'){throw 'Toolchain identity changed'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
 foreach($p in @($sign,$devcon,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if(-not $cert.HasPrivateKey -or (Get-Date) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer unavailable/expired; no trust changes'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 AssertIdentity $priorSys $oldInfHash 'Before'
 $cache=Join-Path $root 'STEP04_SyntheticCache_8aa46dbf244529e6c7600da3'
 $cacheLock=[IO.File]::Open((Join-Path $cache 'Cache.lock'),[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 if((Get-Content -LiteralPath (Join-Path $cache 'SourceReady.txt') -Raw).Trim() -cne $priorSource){throw 'Original cache revision not retained'}
 $priorRun=Join-Path $root 'STEP04_20261210-221703_1bb195da'
 $rollbackCopy=Join-Path $work 'Rollback'
 New-Item -ItemType Directory -Path $rollbackCopy|Out-Null
 foreach($ext in @('sys','inf','cat')){Copy-Item -LiteralPath (Join-Path $priorRun ("Synthetic\AudioCodec."+$ext)) -Destination $rollbackCopy}
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $oldCatHash){throw 'Exact successful STEP04 recovery package mismatch'}
 PackageVerify $rollbackCopy 'Rollback'
 $priorA=Join-Path $root 'STEP05_07_A_20261210-225739_a9c65f75'
 $priorExe=Join-Path $priorA 'PcmStep04Test.exe'
 if((Hash $priorExe) -ne $testerHash){throw 'Previously compiled 60s tester mismatch'}
 $exe=Join-Path $work 'PcmStep04Test.exe'
 Copy-Item -LiteralPath $priorExe -Destination $exe
 if((Hash $exe) -ne $testerHash){throw 'Tester copy mismatch'}
 $priorMeasurement=Join-Path $priorA 'A_48000_PCM16_60s'
 if((Hash (Join-Path $priorMeasurement 'EndpointIdentity.txt')) -ne '0A7E712F6EAA8F34F980271CB0C32F49C9AEB3DDA6C487661520DA31287C7E9C'){throw 'Prior endpoint topology evidence mismatch'}
 $beforeEndpoint=GetMatchedEndpoint $priorMeasurement
 if($beforeEndpoint.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Prior live name evidence mismatch'}
 PresentEndpoint $beforeEndpoint
 $beforePath=EndpointPath $beforeEndpoint
 $beforeNames=ReadNames $beforePath
 $expectedNames=@([pscustomobject]@{Name=$friendlyKey;Exists=$false;Value=$null},[pscustomobject]@{Name=$descKey;Exists=$true;Value='DSDPCM'})
 AssertNames $beforeNames $expectedNames
 @{Endpoint=$beforeEndpoint;Names=$beforeNames;Path=$beforePath}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'OriginalEndpoint.json') -Encoding UTF8
 $rollbackReady=$true
 $phase='REUSE_BUILD'
 # Verify the exact prior result manifest and logs already examined by implementer.
 $priorManifest=Join-Path $buildRun 'FileHashes.csv'
 if((Hash $priorManifest) -ne '3EFD3B976249EBD012A58687674BBA85CEBDAF8EC6DBC1513B0921193AAB0AE4'){throw 'Prior build evidence manifest mismatch'}
 $priorRows=@(Import-Csv -LiteralPath $priorManifest)
 if($priorRows.Count -ne 17){throw 'Prior build evidence count mismatch'}
 foreach($row in $priorRows){
  if([IO.Path]::IsPathRooted($row.RelativePath) -or $row.RelativePath -match '(^|[\\/])\.\.([\\/]|$)'){throw 'Invalid prior manifest path'}
  $f=Join-Path $buildRun $row.RelativePath
  if((Get-Item -LiteralPath $f).Length -ne [long]$row.Bytes -or (Hash $f) -ne $row.SHA256){throw "Prior evidence changed: $($row.RelativePath)"}
 }
 $status=Get-Content -LiteralPath (Join-Path $buildRun 'RunStatus.json') -Raw|ConvertFrom-Json
 if($status.Phase -ne 'DRIVER_BUILD' -or -not $status.DriverBuildPerformed -or $status.UpdateAttempted -or $status.DiagnosticSource -cne $sourceSha){throw 'Prior result is not the expected built/not-installed diagnostic'}
 foreach($name in @('Diagnostic_MSBuild.log','Diagnostic_Console.log','SourceBlobs.csv','RunStatus.json','FileHashes.csv')){
  Copy-Item -LiteralPath (Join-Path $buildRun $name) -Destination (Join-Path $work ('Prior_'+$name))
 }
 $original=Join-Path $cache 'Source'
 $srcRoot=Join-Path $buildRoot 'Source'
 $origPack=Join-Path $original 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $unsignedPrior -or (Hash (Join-Path $origPack 'AudioCodec.inf')) -ne $oldInfHash){throw 'Original unsigned cache mismatch'}
 $files=@(
  @{Path='product/e02/Directory.Build.props';Base='7687e392c1f72c2c94fc8edf59ebb6470cdfdddb';Diagnostic='7687e392c1f72c2c94fc8edf59ebb6470cdfdddb'},
  @{Path='product/e02/LICENSE';Base='6ef3ee38d1ce61958787dda3b8c669627b248080';Diagnostic='6ef3ee38d1ce61958787dda3b8c669627b248080'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf';Base='fb0054fd680d7d35763311ed710d7ffc12d68e85';Diagnostic='fb0054fd680d7d35763311ed710d7ffc12d68e85'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln';Base='1cedca2703f1d704f8d599fa786b415249fc94e2';Diagnostic='1cedca2703f1d704f8d599fa786b415249fc94e2'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj';Base='e7717306aff68f7deee398502cf089de9569b58a';Diagnostic='e7717306aff68f7deee398502cf089de9569b58a'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj.Filters';Base='0b882019e8afcc42f75c792f1aae881081d2c7f1';Diagnostic='0b882019e8afcc42f75c792f1aae881081d2c7f1'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp';Base='3bb580dbe5bd34df10be5646dadb0342dda017b7';Diagnostic='3bb580dbe5bd34df10be5646dadb0342dda017b7'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp';Base='02b60c174b946d1f1148fd967d96300a8b60399b';Diagnostic='02b60c174b946d1f1148fd967d96300a8b60399b'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/DriverSettings.h';Base='65aa7f5b970d25a28ba8547025cc8cd7736586ce';Diagnostic='65aa7f5b970d25a28ba8547025cc8cd7736586ce'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/ReadMe.txt';Base='ebc61c6da930d73d80ff5895d2ba856fe876ccbc';Diagnostic='ebc61c6da930d73d80ff5895d2ba856fe876ccbc'},
  @{Path='product/e02/audio/Acx/Samples/AudioCodec/Driver/Resources.rc';Base='04205adb76e36de8d669a4d8581f2c2f8f45e8a3';Diagnostic='04205adb76e36de8d669a4d8581f2c2f8f45e8a3'},
  @{Path='product/e02/audio/Acx/Samples/Common/CaptureCircuit.cpp';Base='ba205a90703cd56f75248f61a0a88416d65edb7b';Diagnostic='ba205a90703cd56f75248f61a0a88416d65edb7b'},
  @{Path='product/e02/audio/Acx/Samples/Common/CircuitHelper.cpp';Base='bfff74b2292142e513256802ba896e92bfd6dad9';Diagnostic='bfff74b2292142e513256802ba896e92bfd6dad9'},
  @{Path='product/e02/audio/Acx/Samples/Common/CircuitHelper.h';Base='589381534baf7d34cd587a202b12d4de278a22b7';Diagnostic='589381534baf7d34cd587a202b12d4de278a22b7'},
  @{Path='product/e02/audio/Acx/Samples/Common/KeywordDetector.cpp';Base='f34767450f563a51675586db6e54b878bdfe3287';Diagnostic='f34767450f563a51675586db6e54b878bdfe3287'},
  @{Path='product/e02/audio/Acx/Samples/Common/KeywordDetector.h';Base='2d5293b861a915441e152770711647a95e15f532';Diagnostic='2d5293b861a915441e152770711647a95e15f532'},
  @{Path='product/e02/audio/Acx/Samples/Common/NewDelete.cpp';Base='583d36c5c2bd622d5ceb76940ca5334f3ff35838';Diagnostic='583d36c5c2bd622d5ceb76940ca5334f3ff35838'},
  @{Path='product/e02/audio/Acx/Samples/Common/NewDelete.h';Base='fb660ff9cca6b4b416d39deee81a4693dcab865a';Diagnostic='fb660ff9cca6b4b416d39deee81a4693dcab865a'},
  @{Path='product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp';Base='7c95b8904a24d1f940ceb65bc0aa01cc7c095833';Diagnostic='c8b8105fca3a8600106f4c1947d0fe811e4dfe72'},
  @{Path='product/e02/audio/Acx/Samples/Common/PcmDelivery.h';Base='5e418fe034612a99a80e3ae35fdec2830e5205de';Diagnostic='97e3fc79761f29afdc2ec903f662d7a59101af93'},
  @{Path='product/e02/audio/Acx/Samples/Common/Private.h';Base='da89ef78526783348c37cc0d590e8ddd6cb78671';Diagnostic='da89ef78526783348c37cc0d590e8ddd6cb78671'},
  @{Path='product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp';Base='7a6428bd85a882d6cac7833efe06474382d7ebeb';Diagnostic='7a6428bd85a882d6cac7833efe06474382d7ebeb'},
  @{Path='product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj';Base='2e039e197cd4d83acfa7e96d1c83891da0446850';Diagnostic='2e039e197cd4d83acfa7e96d1c83891da0446850'},
  @{Path='product/e02/audio/Acx/Samples/Common/SaveData.cpp';Base='b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93';Diagnostic='b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93'},
  @{Path='product/e02/audio/Acx/Samples/Common/SaveData.h';Base='8ef0b8429793b57961741ee1fb5ad30d2b60e512';Diagnostic='8ef0b8429793b57961741ee1fb5ad30d2b60e512'},
  @{Path='product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp';Base='0dfbd4e5c5e1cf55924d2844364550f17f7932cc';Diagnostic='0dfbd4e5c5e1cf55924d2844364550f17f7932cc'},
  @{Path='product/e02/audio/Acx/Samples/Common/SimPeakMeter.h';Base='7203f299c9d725561cc4040d18f6674aa127811b';Diagnostic='7203f299c9d725561cc4040d18f6674aa127811b'},
  @{Path='product/e02/audio/Acx/Samples/Common/StreamEngine.cpp';Base='aa3440521d8c8c2d58c144cf98aaff948092d038';Diagnostic='7b137bf0929e7e2a1b419b9b348bad63f5c64def'},
  @{Path='product/e02/audio/Acx/Samples/Common/StreamEngine.h';Base='b897a73fc709537aa8b5a2eaedd386bfa51886af';Diagnostic='b897a73fc709537aa8b5a2eaedd386bfa51886af'},
  @{Path='product/e02/audio/Acx/Samples/Common/ToneGenerator.cpp';Base='fc30e3b282d3ff36bdeccf47ab255beef4fe1974';Diagnostic='fc30e3b282d3ff36bdeccf47ab255beef4fe1974'},
  @{Path='product/e02/audio/Acx/Samples/Common/ToneGenerator.h';Base='9de138f8371b18537b8adfbc0342d20ce50dc02c';Diagnostic='9de138f8371b18537b8adfbc0342d20ce50dc02c'},
  @{Path='product/e02/audio/Acx/Samples/Common/Trace_macros.h';Base='5291b39166c69de0eb620886175be6fbea95447d';Diagnostic='5291b39166c69de0eb620886175be6fbea95447d'},
  @{Path='product/e02/audio/Acx/Samples/Common/WaveReader.cpp';Base='4fa6eae90e4e13140fe0115a824080f51fed445a';Diagnostic='4fa6eae90e4e13140fe0115a824080f51fed445a'},
  @{Path='product/e02/audio/Acx/Samples/Common/WaveReader.h';Base='08516be7944832a0a6394658909241252ab76496';Diagnostic='08516be7944832a0a6394658909241252ab76496'},
  @{Path='product/e02/audio/Acx/Samples/Inc/AudioFormats.h';Base='8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864';Diagnostic='8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864'},
  @{Path='product/e02/audio/Acx/Samples/Inc/cpp_utils.h';Base='f4ed622073fed0dfc9c9dd460c419fe4b1b801c5';Diagnostic='f4ed622073fed0dfc9c9dd460c419fe4b1b801c5'},
  @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Base='4635c4f17110a094595bc2a0a93dab2aa759f5d4';Diagnostic='4635c4f17110a094595bc2a0a93dab2aa759f5d4'},
  @{Path='product/e02/audio/Acx/Samples/Shared/Public.h';Base='f1e9da3bd6101a503f620a31fa3d2ec471009161';Diagnostic='f1e9da3bd6101a503f620a31fa3d2ec471009161'},
  @{Path='product/e02/audio/Acx/Samples/Shared/Trace.h';Base='01478bfca8b7de8948cea3f1c62fd3db0a9256cc';Diagnostic='01478bfca8b7de8948cea3f1c62fd3db0a9256cc'},
  @{Path='product/e02/consumer/PcmClient.h';Base='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed';Diagnostic='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed'},
  @{Path='product/e02/consumer/PcmReceiver.cpp';Base='763bd2865e5e4905100fde30d10f104951380c06';Diagnostic='763bd2865e5e4905100fde30d10f104951380c06'},
  @{Path='product/e02/provenance/E02_Acquisition_1ms.patch';Base='bb18dc26f5c8fbde287ccf99444b8fc67bc56a18';Diagnostic='bb18dc26f5c8fbde287ccf99444b8fc67bc56a18'},
  @{Path='product/e02/provenance/source_blobs.csv';Base='7bff2b546faddcda984b6f15097c68685670c320';Diagnostic='7bff2b546faddcda984b6f15097c68685670c320'},
  @{Path='product/e02/tools/PcmStep04Test.cpp';Base='55310bc6bb3874107fc6b2ae265cb3c0c71b3385';Diagnostic='55310bc6bb3874107fc6b2ae265cb3c0c71b3385'}
 )
 foreach($f in $files){
  $dest=Join-Path $srcRoot $f.Path
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Diagnostic){throw "Diagnostic blob mismatch: $($f.Path)"}
 }
 $files|ForEach-Object {[pscustomobject]$_}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $driverDir=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
 $release=Join-Path $driverDir 'x64\Release'
 $pack=Join-Path $release 'AudioCodec'
 $unsignedSys=Hash (Join-Path $pack 'AudioCodec.sys')
 $stampedInf=Hash (Join-Path $pack 'AudioCodec.inf')
 if($unsignedSys -eq $unsignedPrior){throw 'Diagnostic SYS equals baseline; no install'}
 if((Hash (Join-Path $release 'AudioCodec.sys')) -ne $unsignedSys -or (Hash (Join-Path $release 'AudioCodec.inf')) -ne $stampedInf){throw 'Packaged output differs from linker/stamp output'}
 # Exactly one DriverVer line in each file; every other line must be identical.
 $oldLines=@(Get-Content -LiteralPath (Join-Path $rollbackCopy 'AudioCodec.inf'))
 $newLines=@(Get-Content -LiteralPath (Join-Path $pack 'AudioCodec.inf'))
 $oldVer=@($oldLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 $newVer=@($newLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 if($oldVer.Count -ne 1 -or $newVer.Count -ne 1 -or $newVer[0] -notmatch '^\s*DriverVer\s*=\s*12/10/2026,23\.19\.57\.826\s*$'){throw 'Unexpected INF version stamp'}
 $oldOther=@($oldLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 $newOther=@($newLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 if($oldOther.Count -ne $newOther.Count -or ($oldOther -join "`n") -cne ($newOther -join "`n")){throw 'INF differs beyond DriverVer; no install'}
 AssertSysVersion (Join-Path $pack 'AudioCodec.sys') 'DiagnosticUnsigned'
 @{PriorBuildRun=$buildRun;PriorBuildLogSHA256=(Hash (Join-Path $buildRun 'Diagnostic_MSBuild.log'));SourceVerified=44;UnsignedSysSHA256=$unsignedSys;StampedInfSHA256=$stampedInf;OriginalInfSHA256=$oldInfHash;OriginalDriverVer=$oldVer[0];DiagnosticDriverVer=$newVer[0];OnlyDriverVerDiffers=$true;LinkerAndPackageMatch=$true;ArtifactHashesFirstRecordedNow=$true;DriverBuildPerformed=$false;DriverBuildReused=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ReuseIdentity.json') -Encoding UTF8
 Write-Host "DRIVER_BUILD_REUSED=True SOURCE_VERIFIED=44 INF_DRIVER_VER_ONLY=True"
 $phase='SIGN'
 $package=Join-Path $work 'Diagnostic'
 New-Item -ItemType Directory -Path $package|Out-Null
 foreach($ext in @('sys','inf')){Copy-Item -LiteralPath (Join-Path $pack ("AudioCodec."+$ext)) -Destination $package}
 Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $package 'AudioCodec.sys')) (Join-Path $work 'SignSys.log')
 Checked $inf2cat @("/driver:$package",'/os:10_25H2_X64','/uselocaltime') (Join-Path $work 'Inf2Cat.log')
 Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,(Join-Path $package 'AudioCodec.cat')) (Join-Path $work 'SignCat.log')
 PackageVerify $package 'Diagnostic'
 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 $newSys=Hash (Join-Path $package 'AudioCodec.sys')
 $newInfHash=Hash (Join-Path $package 'AudioCodec.inf')
 @{DiagnosticSource=$sourceSha;PriorSource=$priorSource;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=(Hash (Join-Path $package 'AudioCodec.cat'));BuildRoot=$buildRoot;UserBuildPerformed=$false;DriverBuildPerformed=$false;DriverBuildReused=$true;SyntheticTrace=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 $phase='UPDATE'
 AssertIdentity $priorSys $oldInfHash 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;PriorSys=$priorSys;PriorInf=$oldInfHash;PriorCat=$oldCatHash;OriginalEndpoint=$beforeEndpoint;OriginalNames=$beforeNames;Devcon=$devcon;NoForcedReboot=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $phase='DIAGNOSTIC_TRIAL'
 $measurement=Join-Path $work 'Measurement'
 $testExit=Trial $measurement 'MeasurementConsole.log'
 # If Windows reset display properties, existing tester stops before PCM.
 # Only for the same topology-verified original endpoint, restore exact name
 # once; no retry after actual PCM failure.
 if($testExit -ne 0 -and (IsNameOnlyFailure $measurement)){
  $ep=GetMatchedEndpoint $measurement
  if($ep.EndpointId -ine $beforeEndpoint.EndpointId){throw 'Endpoint identity changed; stop without renaming'}
  WriteNames (EndpointPath $ep) $beforeNames 'DiagnosticName'
  $measurement=Join-Path $work 'MeasurementAfterName'
  $testExit=Trial $measurement 'MeasurementAfterNameConsole.log'
 }
 AssertIdentity $newSys $newInfHash 'AfterDiagnostic'
 $boundary=Join-Path $measurement 'Boundary.csv'
 if(-not(Test-Path -LiteralPath $boundary -PathType Leaf)){throw 'Diagnostic boundary evidence missing'}
 $rows=@(Import-Csv -LiteralPath $boundary)
 $matches=@($rows|Where-Object {$_.branch -eq '40' -or $_.branch -eq '41'}).Count
 $faults=@($rows|Where-Object {$_.branch -eq '13'}).Count
 if($matches -eq 0 -or @($rows|Where-Object {$_.branch -eq '50'}).Count -eq 0){throw 'Diagnostic event identity unconfirmed'}
 $disposition=if($faults -gt 0){'FAULT_CAPTURED'}elseif($testExit -eq 0){'NO_REPRODUCTION_IN_ONE_TRIAL'}else{'OTHER_FAILURE_CAPTURED'}
 @{TestExit=$testExit;Branch13Count=$faults;SlotObservationRows=$matches;TraceRows=$rows.Count;MeasurementDirectory=$measurement;Disposition=$disposition}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'DiagnosticResult.json') -Encoding UTF8
 $phase='DIAGNOSTIC_RECORDED';$code=0
 Write-Host "DIAGNOSTIC_CAPTURED=True TEST_EXIT=$testExit BRANCH13=$faults (not a product PASS)"
}catch{
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 # Restore the original retained successful package on every outcome.
 if($updateAttempted){
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Recovery adapter ownership unconfirmed'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $priorSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $oldInfHash -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $oldCatHash){throw 'Recovery package changed'}
   $already=$false
   try{AssertIdentity $priorSys $oldInfHash 'AlreadyOriginal';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $priorSys $oldInfHash 'Restored'
   }
   PresentEndpoint $beforeEndpoint
   $actualNames=ReadNames $beforePath
   $same=$false
   try{AssertNames $actualNames $beforeNames;$same=$true}catch{}
   if(-not $same){WriteNames $beforePath $beforeNames 'RestoreName'}
   AssertNames (ReadNames $beforePath) $beforeNames
   AssertIdentity $priorSys $oldInfHash 'FinalOriginal'
   $recovery='ORIGINAL_FILE_IDENTITY_AND_ENDPOINT_PROPERTIES_RESTORED'
  }catch{
   $recovery='HOLD';$code=2
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced reboot/removal"
  }
 }
 if($cacheLock){$cacheLock.Dispose()}
 @{Phase=$phase;ExitCode=$code;TestExit=$testExit;DiagnosticSource=$sourceSha;PriorSource=$priorSource;TesterSource=$testerSource;DriverBuildPerformed=$false;DriverBuildReused=(Test-Path -LiteralPath (Join-Path $work 'ReuseIdentity.json'));UserBuildPerformed=$false;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;LiveNameAfterRestoreIndependentlyVerified=$false}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
 }catch{$code=2;Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $($_.Exception.Message)"}
 Write-Host "STEP07_BURST_EXIT=$code PHASE=$phase TEST_EXIT=$testExit RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
