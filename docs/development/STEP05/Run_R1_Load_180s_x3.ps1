# Three 180-second trials. Reuse signed diagnostic package; restore original.
[CmdletBinding()]
param([switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate,[switch]$ConfirmYouTubeOnSeparateOutput)
$ErrorActionPreference='Stop'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate -and $ConfirmYouTubeOnSeparateOutput)){throw 'All confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='41f846ec8770d63bb033d272453bf32135c2b81b'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='241fe91821a18ed6faa343e1fef3d0c042f81751'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$baselineDiagnosticSys='F615680C1E3A11D7F37EF44840EE4B2C6F296CD8C865EE8081D7C59869B28936'
$unsignedPrior='3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2'
$newSys=$null;$newInfHash=$null;$newCatHash=$null;$compiled=$false;$signed=$false
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_R1_Load_180s_x3_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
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

function Probe([string]$label){
 $dir=Join-Path $work $label
 Checked $exe @($dir,'--identify-only',$instance) (Join-Path $work ($label+'.log'))
 $ep=GetMatchedEndpoint $dir
 if($ep.FriendlyName -cne 'DSDPCM(Sound-Device)'){throw 'Live endpoint name mismatch'}
 $ep|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $ep
}
function CopyExactPackage([string]$src,[string]$dst,[string[]]$expected){
 New-Item -ItemType Directory -Path $dst|Out-Null
 $i=0
 foreach($ext in @('sys','inf','cat')){
  $name='AudioCodec.'+$ext
  Copy-Item -LiteralPath (Join-Path $src $name) -Destination $dst
  if((Hash (Join-Path $dst $name)) -ne $expected[$i]){throw "Package identity mismatch: $name"}
  ++$i
 }
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_R1_Load_180s_x3.ps1')
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 if($drive.AvailableFreeSpace -lt 4GB){throw 'At least 4 GiB free required for raw trace evidence'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if((Get-Date).AddMinutes(30) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer/trust insufficient; no trust change'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 AssertIdentity $priorSys $oldInfHash 'Before'
 $priorRun=Join-Path $root 'STEP07_BURST_RESUME_20261210-232303_7a2ee106'
 $buildIdentity=Join-Path $priorRun 'BuildIdentity.json'
 if((Hash $buildIdentity) -ne 'FA550EEAA6AE57B40B6C00B610B8336FDD85053A2BB4F27B93CEAA4C6E748AF3'){throw 'Prior build identity changed'}
 Copy-Item -LiteralPath $buildIdentity -Destination (Join-Path $work 'PriorBuildIdentity.json')
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($priorSys,$oldInfHash,$oldCatHash)
 PackageVerify $rollbackCopy 'Rollback'
 $phase='USER_REUSE'
 $previousRun=Join-Path $root 'STEP07_180s_x3_20261210-233515_af57a17a'
 $previousIdentity=Join-Path $previousRun 'BuildIdentity.json'
 if((Hash $previousIdentity) -ne 'CCC8F10551C4118E71FE31A469AAFE6D874134C286AD9CD938D74BEF0437D359'){throw 'Previous tester identity mismatch'}
 $previousStatus=Join-Path $previousRun 'RunStatus.json'
 if((Hash $previousStatus) -ne 'CD3E731A4EAA9B8C19CA76B8BFB563D90DF8D23E46C500FD91E9FB452011AE29'){throw 'Previous 3/3 result identity mismatch'}
 $exe=Join-Path $work 'PcmStep04Test.exe'
 $testerHash='7D34AF2BC2E7AAF99307AD5648944DB92A85CFFFAEFEAE6977F0B0A1F813D9CA'
 Copy-Item -LiteralPath (Join-Path $previousRun 'PcmStep04Test.exe') -Destination $exe
 if((Hash $exe) -ne $testerHash){throw 'Previous tester binary mismatch'}
 Copy-Item -LiteralPath $previousIdentity -Destination (Join-Path $work 'PreviousTesterIdentity.json')
 Copy-Item -LiteralPath $previousStatus -Destination (Join-Path $work 'PreviousTrialStatus.json')
 @{DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;DriverBuildPerformed=$false;DriverSigningPerformed=$false;UserBuildPerformed=$false;UserBinaryReused=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 Write-Host 'EXACT_TESTER_REUSED=True USER_BUILD=False'
 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 $rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Format='48000/16/16/PCM/stereo';FramesPerPacket=72;Mode='exclusive/event';SecondsPerTrial=180;PlannedTrials=3;OtherAudioStoppedConfirmed=$false;YouTubeSeparateOutputConfirmed=$true;YouTubeOutput='Motherboard onboard sound (operator-confirmed shared mode)';Load='Interactive playback, seeking, video/tab switching; operator-reported routing';SyntheticDiagnostic=$true}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 unavailable'}
 $msbuild=Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
 $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
 foreach($p in @($msbuild,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing build/sign tool unavailable'}}
 $cache=Join-Path $root 'STEP04_SyntheticCache_8aa46dbf244529e6c7600da3'
 $buildRoot=Join-Path $root ('R1Build_'+$stamp)
 $phase='SOURCE'
 # Clone existing incremental tree into independent build root; no cache writes.
 $original=Join-Path $cache 'Source'
 $srcRoot=Join-Path $buildRoot 'Source'
 $origPack=Join-Path $original 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $unsignedPrior -or (Hash (Join-Path $origPack 'AudioCodec.inf')) -ne $oldInfHash){throw 'Original unsigned cache mismatch'}
 New-Item -ItemType Directory -Path $srcRoot -Force|Out-Null
 $rc=Logged (Join-Path $env:windir 'System32\robocopy.exe') @($original,$srcRoot,'/E','/COPY:DAT','/DCOPY:DAT','/R:0','/W:0','/XJ','/NFL','/NDL','/NP') (Join-Path $work 'CloneBuildTree.log')
 if($rc -ge 8){throw "Build tree copy failed $rc"}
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
  @{Path='product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp';Base='7c95b8904a24d1f940ceb65bc0aa01cc7c095833';Diagnostic='5a2a42108aa2dbfe7654f61b850589ad2bc45797'},
  @{Path='product/e02/audio/Acx/Samples/Common/PcmDelivery.h';Base='5e418fe034612a99a80e3ae35fdec2830e5205de';Diagnostic='97e3fc79761f29afdc2ec903f662d7a59101af93'},
  @{Path='product/e02/audio/Acx/Samples/Common/Private.h';Base='da89ef78526783348c37cc0d590e8ddd6cb78671';Diagnostic='da89ef78526783348c37cc0d590e8ddd6cb78671'},
  @{Path='product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp';Base='7a6428bd85a882d6cac7833efe06474382d7ebeb';Diagnostic='7a6428bd85a882d6cac7833efe06474382d7ebeb'},
  @{Path='product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj';Base='2e039e197cd4d83acfa7e96d1c83891da0446850';Diagnostic='2e039e197cd4d83acfa7e96d1c83891da0446850'},
  @{Path='product/e02/audio/Acx/Samples/Common/SaveData.cpp';Base='b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93';Diagnostic='b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93'},
  @{Path='product/e02/audio/Acx/Samples/Common/SaveData.h';Base='8ef0b8429793b57961741ee1fb5ad30d2b60e512';Diagnostic='8ef0b8429793b57961741ee1fb5ad30d2b60e512'},
  @{Path='product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp';Base='0dfbd4e5c5e1cf55924d2844364550f17f7932cc';Diagnostic='0dfbd4e5c5e1cf55924d2844364550f17f7932cc'},
  @{Path='product/e02/audio/Acx/Samples/Common/SimPeakMeter.h';Base='7203f299c9d725561cc4040d18f6674aa127811b';Diagnostic='7203f299c9d725561cc4040d18f6674aa127811b'},
  @{Path='product/e02/audio/Acx/Samples/Common/StreamEngine.cpp';Base='aa3440521d8c8c2d58c144cf98aaff948092d038';Diagnostic='60d897cb31b51e4fa147bc2d98cabc556b2f2576'},
  @{Path='product/e02/audio/Acx/Samples/Common/StreamEngine.h';Base='b897a73fc709537aa8b5a2eaedd386bfa51886af';Diagnostic='87ef87f95665cce5c8dddb10ccc08355f1cf7a55'},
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
  @{Path='product/e02/tools/PcmStep04Test.cpp';Base='55310bc6bb3874107fc6b2ae265cb3c0c71b3385';Diagnostic='8160e29cdfea6afaf2773684fb88d4f3affd2ef4'}
 )
 foreach($f in $files){
  $dest=Join-Path $srcRoot $f.Path
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Base){throw "Base blob mismatch: $($f.Path)"}
  if($f.Base -cne $f.Diagnostic){
   Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$sourceSha+"/"+$f.Path) -OutFile $dest
  }
  $actual=(& $git hash-object --no-filters $dest)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Diagnostic){throw "Diagnostic blob mismatch: $($f.Path)"}
 }
 $files|ForEach-Object {[pscustomobject]$_}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $phase='DRIVER_BUILD'
 $driverDir=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
 $sln=Join-Path $driverDir 'AudioCodec.sln'
 $env:MSBUILDDISABLENODEREUSE='1'
 Checked $msbuild @($sln,'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64',
 '/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off','/p:EnableInf2cat=false','/p:SdpcmSyntheticTrace=true','/v:minimal',"/flp:logfile=$work\Diagnostic_MSBuild.log;verbosity=normal") (Join-Path $work 'Diagnostic_Console.log')
 $compiled=$true
 $pack=Join-Path $driverDir 'x64\Release\AudioCodec'
 $unsignedSys=Hash (Join-Path $pack 'AudioCodec.sys')
 if($unsignedSys -eq $unsignedPrior){throw 'Candidate SYS unchanged; no install'}
 $release=Join-Path $driverDir 'x64\Release'
 $stampedInf=Hash (Join-Path $pack 'AudioCodec.inf')
 if((Hash (Join-Path $release 'AudioCodec.sys')) -ne $unsignedSys -or (Hash (Join-Path $release 'AudioCodec.inf')) -ne $stampedInf){throw 'Link/stamp output and packaged output differ'}
 $oldLines=@(Get-Content -LiteralPath (Join-Path $rollbackCopy 'AudioCodec.inf'))
 $newLines=@(Get-Content -LiteralPath (Join-Path $pack 'AudioCodec.inf'))
 $oldVer=@($oldLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 $newVer=@($newLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 if($oldVer.Count -ne 1 -or $newVer.Count -ne 1 -or $newVer[0] -notmatch '^\s*DriverVer\s*=\s*\d{2}/\d{2}/\d{4},\d+\.\d+\.\d+\.\d+\s*
 AssertSysVersion (Join-Path $pack 'AudioCodec.sys') 'DiagnosticUnsigned'
 # Verify original cache still has its exact original files before update.
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $unsignedPrior){throw 'Original build cache changed; no install'}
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
 $newCatHash=Hash (Join-Path $package 'AudioCodec.cat')
 $signed=$true
 if($newSys -eq $baselineDiagnosticSys -or $newSys -eq $priorSys){throw 'Candidate signed SYS equals baseline'}
 @{DiagnosticSource=$sourceSha;PriorSource=$priorSource;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=(Hash (Join-Path $package 'AudioCodec.cat'));BuildRoot=$buildRoot;UserBuildPerformed=$false;DriverBuildPerformed=$true;DriverSigningPerformed=$true;UserBinaryReused=$true;SyntheticTrace=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
){throw 'Invalid INF DriverVer stamp'}
 $oldOther=@($oldLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 $newOther=@($newLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 if($oldOther.Count -ne $newOther.Count -or [string]::Join([Environment]::NewLine,$oldOther) -cne [string]::Join([Environment]::NewLine,$newOther)){throw 'INF differs beyond DriverVer'}
 @{UnsignedSysSHA256=$unsignedSys;InfSHA256=$stampedInf;OriginalDriverVer=$oldVer[0];CandidateDriverVer=$newVer[0];OnlyDriverVerMayDiffer=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'UnsignedBuildIdentity.json') -Encoding UTF8
 AssertSysVersion (Join-Path $pack 'AudioCodec.sys') 'DiagnosticUnsigned'
 # Verify original cache still has its exact original files before update.
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $unsignedPrior){throw 'Original build cache changed; no install'}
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
 @{DiagnosticSource=$sourceSha;PriorSource=$priorSource;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=(Hash (Join-Path $package 'AudioCodec.cat'));BuildRoot=$buildRoot;UserBuildPerformed=$false;DriverBuildPerformed=$true;SyntheticTrace=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 $phase='UPDATE'
 AssertIdentity $priorSys $oldInfHash 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;PriorSys=$priorSys;PriorInf=$oldInfHash;PriorCat=$oldCatHash;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $null=Probe 'DiagnosticEndpoint'
 for($i=1;$i -le 3;$i++){
  $phase="TRIAL_$i";$attempted=$i
  if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
  $dir=Join-Path $work ("Trial_"+$i)
  Write-Host "TRIAL=$i/3 SECONDS=180 YOUTUBE_INTERACTIVE_LOAD=True"
  $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,'48000','16','16','1','180','0') (Join-Path $work ("Trial_"+$i+'_Console.log'))
  $result=Join-Path $dir 'Results.txt'
  $pass=$false
  if(Test-Path -LiteralPath $result -PathType Leaf){
   $lines=Get-Content -LiteralPath $result
   $pass=($rc -eq 0 -and $lines -ccontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS')
  }
  $boundary=Join-Path $dir 'Boundary.csv'
  $rows=@()
  if(Test-Path -LiteralPath $boundary -PathType Leaf){$rows=@(Import-Csv -LiteralPath $boundary)}
  $faults=@($rows|Where-Object {$_.branch -eq '13'}).Count
  $recoveries=@($rows|Where-Object {$_.branch -eq '53'}).Count
  Write-Host "R1_RECOVERY_EVENTS=$recoveries"
  $diagnosticSeen=(@($rows|Where-Object {$_.branch -eq '40' -or $_.branch -eq '41'}).Count -gt 0 -and @($rows|Where-Object {$_.branch -eq '50'}).Count -gt 0)
  $pass=($pass -and $diagnosticSeen -and $faults -eq 0)
  $trials.Add([pscustomobject]@{Trial=$i;SecondsTarget=180;TestExit=$rc;PcmGate=$pass;Branch13=$faults;Branch53=$recoveries;DiagnosticEventsPresent=$diagnosticSeen})
  $trials|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'Trials.csv')
  AssertIdentity $newSys $newInfHash ("AfterTrial_"+$i)
  if(-not $pass){throw "Trial $i failed; evidence retained; stop without further replay"}
  ++$completed
  Write-Host ("TRIAL_"+$i+"_PCM_GATE=PASS")
 }
 $phase='THREE_TRIALS_RECORDED';$code=0
 Write-Host 'THREE_TRIALS_PCM_GATE=PASS (R1 candidate only; no product approval)'
}catch{
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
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
   AssertIdentity $priorSys $oldInfHash 'FinalOriginal'
   $recovery='DRIVER_FILE_RESTORED_ENDPOINT_HOLD'
   if((Hash $exe) -ne $testerHash){throw 'Endpoint probe binary changed'}
   $null=Probe 'RestoredEndpoint'
   $recovery='ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED'
  }catch{
   if($recovery -ne 'DRIVER_FILE_RESTORED_ENDPOINT_HOLD'){$recovery='HOLD'}
   $code=2
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced reboot/removal or registry change"
  }
 }
 @{Phase=$phase;ExitCode=$code;PlannedTrials=3;AttemptedTrials=$attempted;PassedTrials=$completed;TargetSecondsPerTrial=180;PassedSignalSeconds=(180*$completed);DiagnosticSource=$sourceSha;TesterSource=$testerSource;PriorSource=$priorSource;UserBuildPerformed=$false;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;YouTubeTestPerformed=($attempted -gt 0);YouTubeSeparateOutputConfirmed=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
 Write-Host "STEP07_R1_LOAD_EXIT=$code PASSED=$completed/3 RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
