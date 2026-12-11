# A52 single-driver comparison only; independent approval 6fd1216cac5eb0eae8d92c8e55df84ee43a01e96.
[CmdletBinding()]
param([ValidateSet(1)][int]$Stage=1,
 [string]$UsageNote='External playback and routing not reported',
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate)
$ErrorActionPreference='Stop'
if($Stage -ne 1){throw 'REVIEW HOLD: Stage2/3 not authorized'}
# One approved A52 comparison; no build or signing.
# Ordinary applications may remain active; target endpoint must be safe for update/recovery.
$reviewSha='6fd1216cac5eb0eae8d92c8e55df84ee43a01e96'
$refinementDirective='9b5c97f895db9c6df5c322c4899b476ac22c641b'
$collectionState='NOT_STARTED_HOLD'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7'
$r5Source='7b933bdb447f37055ef82d9d49b01ed0c0976ecb'
$priorSource='f766e19df9a11219de8543c4594bd9d0513e76e5'
$testerSource='f9db0a61f6a49137d9bf96bfddc85d07f9eae78e'
$priorSys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$oldInfHash='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
$oldCatHash='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
$baselineDiagnosticSys='70718AE1DF6C889358077D4617E437E3D427C79AC356F9222467302404FAF1CC'
$r5InfHash='D1BD8CD079346BAC22DE963C7523F636639D110AA35D3DA5D99F211BB036E401'
$r5CatHash='D69ACB7E3EB205343BDBFE90CD27C0DF80160D4942C4E22E4D9BC5FF62D7BE4A'
$unsignedPrior='F5DE669989B851F8BD090AFA54F1784DB68C9FF34709A92CD7510E9945554552'
$newSys=$null;$newInfHash=$null;$newCatHash=$null;$compiled=$false;$signed=$false;$binaryReused=$false;$provenance=$null
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_U01_A52_Comparison_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(52);$durationPlan=@(60);$priorityPlan=@('NORMAL');$loadPlan=@(0)
$stageState='HOLD';$controlCount=0;$suppClock=$null;$testerHash=$null;$loadState='HOLD';$matrix=$null
$sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
$supplement=New-Object 'System.Collections.Generic.List[object]'
$lowest=0;$passedSeconds=0
$stopReason='NOT_STARTED';$frozenTrials=@{}
 $matrixText=@'
test_id,rate_hz,container_bits,valid_bits,encoding,mode,target_frames,payload_bytes,seconds
B01,44100,16,16,1,Ultra,48,192,3
B02,44100,24,24,1,LowLatency,66,396,3
B03,44100,32,24,1,Media,441,3528,3
B04,44100,32,32,1,HighQuality,4410,35280,3
B05,44100,32,32,3,Ultra,48,384,3
B06,48000,24,24,1,Ultra,52,312,3
B07,48000,32,24,1,LowLatency,72,576,3
B08,48000,32,32,1,Media,480,3840,3
B09,48000,32,32,3,HighQuality,4800,38400,3
B10,88200,16,16,1,Media,882,3528,3
B11,88200,24,24,1,HighQuality,8820,52920,3
B12,88200,32,24,1,Ultra,96,768,3
B13,88200,32,32,1,LowLatency,132,1056,3
B14,88200,32,32,3,Media,882,7056,3
B15,96000,16,16,1,HighQuality,9600,38400,3
B16,96000,24,24,1,Ultra,104,624,3
B17,96000,32,24,1,LowLatency,144,1152,3
B18,96000,32,32,1,Media,960,7680,3
B19,96000,32,32,3,HighQuality,9600,76800,3
B20,176400,16,16,1,Ultra,191,764,3
B21,176400,24,24,1,LowLatency,265,1590,3
B22,176400,32,24,1,Media,1764,14112,3
B23,176400,32,32,1,HighQuality,17640,141120,3
B24,176400,32,32,3,Ultra,191,1528,3
B25,192000,16,16,1,LowLatency,288,1152,3
B26,192000,24,24,1,Media,1920,11520,3
B27,192000,32,24,1,HighQuality,19200,153600,3
B28,192000,32,32,1,Ultra,208,1664,3
B29,192000,32,32,3,LowLatency,288,2304,3
B30,352800,16,16,1,Media,3528,14112,3
B31,352800,24,24,1,HighQuality,35280,211680,3
B32,352800,32,24,1,Ultra,382,3056,3
B33,352800,32,32,1,LowLatency,529,4232,3
B34,352800,32,32,3,Media,3528,28224,3
B35,384000,16,16,1,Ultra,416,1664,3
B36,384000,24,24,1,LowLatency,576,3456,3
B37,384000,32,24,1,Media,3840,30720,3
B38,384000,32,32,1,HighQuality,38400,307200,3
B39,384000,32,32,3,HighQuality,38400,307200,3
'@
 $matrix=@($matrixText|ConvertFrom-Csv)
 if($matrix.Count -ne 39 -or @($matrix.test_id|Sort-Object -Unique).Count -ne 39){throw 'B matrix identity invalid'}
 $matrixText|Set-Content -LiteralPath (Join-Path $work 'NativeMatrix.csv') -Encoding UTF8
 $controls=@(
  @{ID='C05_C06_IDLE_C07';Arg='--confirm-isolated-control';File='ControlResult.txt';Gate='IDLE_PUBLIC_CONTROL_GATE=PASS'},
  @{ID='C06_NO_CREDIT';Arg='--confirm-isolated-no-credit';File='NoCreditResult.txt';Gate='NO_CREDIT_EXACT_PREFIX_GATE=PASS'},
  @{ID='C06_ACTIVE_CANCEL';Arg='--confirm-isolated-active-cancel';File='NoCreditResult.txt';Gate='ACTIVE_QUEUED_CANCEL_EXACT_PREFIX_GATE=PASS'}
 )
$planIds=@('A_52','A_72','A_480','A_4800')+@($matrix.test_id)+@('C01_RESTART_1','C01_RESTART_2')+@($controls.ID)+@('C02_FULL_EOS','C03_PARTIAL_EOS','C04_ZERO_EOS','C06_INFLIGHT_CANCEL_RACE','C08_POWER_RELEASE','C09_PRIOR_DEFECTS')
$planIds|ForEach-Object {[pscustomobject]@{ID=$_;State=$(if($_ -eq 'A_52'){'PLANNED'}else{'OUT_OF_SCOPE_HOLD'})}}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'PlannedCases.csv')
$caseResults=@{}
$remainingSignal=123 # B39*3s + two C01 3s repeats; not a wall-clock estimate.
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
# Read-only environment evidence, not a proof of silence/independent approval.
function Save-UsageContext([string]$label){
 $names=@('foobar2000','oxmuseEngine','msedge','chrome','firefox','brave','opera','vivaldi','msedgewebview2','vlc','Spotify','audiodg','explorer')
 $observed=@(Get-Process -ErrorAction Stop|Where-Object {$_.ProcessName -in $names}|Select-Object ProcessName,Id,CPU,WorkingSet64,PrivateMemorySize64)
 @{UTC=[DateTime]::UtcNow.ToString('o');Stage=1;OperatorUsageNote=$UsageNote;RelevantProcessSnapshot=$observed;Evidence='Process snapshot and operator note; external endpoint/playback not independently observed; no unloaded or controlled load claim; Resources.csv contains tester counters'}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work ($label+'_Usage.json')) -Encoding UTF8
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_U01_A52_DriverComparison.ps1')
 $tokens=$null;$parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$parseErrors)
 @{UTC=[DateTime]::UtcNow.ToString('o');PSVersion=$PSVersionTable.PSVersion.ToString();ParserErrorCount=@($parseErrors).Count;RunnerSHA256=(Hash $PSCommandPath);IndependentReview=$reviewSha}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ParserPreflight.json') -Encoding UTF8
 if(@($parseErrors).Count -ne 0){throw 'PowerShell parser errors; no build/install/run'}
 $collectionState='IN_PROGRESS'
 $loadState='ORDINARY_USE_OBSERVED_REVIEW_PENDING'
 Save-UsageContext 'Preflight'
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'AvailableFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required for raw trace evidence (conservative proposal, not measured bound)'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer/trust insufficient; no trust change'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 AssertIdentity $priorSys $oldInfHash 'Before'
 $priorRun=Join-Path $root 'STEP07_HQ02B_FrameScreen_20261211-151508_cc2e11f5'
 $buildIdentity=Join-Path $priorRun 'BuildIdentity.json'
 if((Hash $buildIdentity) -ne 'B7A139EF51F8B1CCB21D6221A4374170FA680CA8E8609193BA97B17FD9154F1D'){throw 'Prior build identity changed'}
 Copy-Item -LiteralPath $buildIdentity -Destination (Join-Path $work 'PriorBuildIdentity.json')
 $priorStatus=Join-Path $priorRun 'RunStatus.json'
 if((Hash $priorStatus) -ne '6B5F070ED36C8C15AC8F36BAE7259878C4EC8189D2B1C165A62C81F1EDE32F94'){throw 'Prior HQ02-B result identity mismatch'}
 Copy-Item -LiteralPath $priorStatus -Destination (Join-Path $work 'PriorRunStatus.json')
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 CopyExactPackage (Join-Path $priorRun 'Rollback') $rollbackCopy @($priorSys,$oldInfHash,$oldCatHash)
 $r5Package=Join-Path $priorRun 'Diagnostic'
 if((Hash (Join-Path $r5Package 'AudioCodec.sys')) -ne $baselineDiagnosticSys -or (Hash (Join-Path $r5Package 'AudioCodec.inf')) -ne $r5InfHash -or (Hash (Join-Path $r5Package 'AudioCodec.cat')) -ne $r5CatHash){throw 'Frozen HQ02-B package identity changed'}
 PackageVerify $rollbackCopy 'Rollback'
 $phase='COMPARISON_PROVENANCE'
 # Both original runs are read-only; exact package/tester are copied to this run.
 function OpenVerifiedRun([string]$name,[long]$zipBytes,[string]$zipSHA,[int]$count,[string]$label){
  $dir=Join-Path $root $name;$archive=$dir+'.zip';$zipVerified=$false
  if(Test-Path -LiteralPath $archive -PathType Leaf){
   if((Get-Item -LiteralPath $archive).Length -ne $zipBytes -or (Hash $archive) -cne $zipSHA){throw "$label original ZIP identity mismatch"}
   $zipVerified=$true
  }
  if(-not(Test-Path -LiteralPath $dir -PathType Container)){
   if(-not $zipVerified){throw "$label original directory and verified ZIP unavailable"}
   Add-Type -AssemblyName System.IO.Compression.FileSystem
   $dir=Join-Path $work ($label+'_OriginalSnapshot')
   [IO.Compression.ZipFile]::ExtractToDirectory($archive,$dir)
  }
  $mf=Join-Path $dir 'FileHashes.csv'
  $entries=@(Import-Csv -LiteralPath $mf)
  $raw=@(Get-ChildItem -LiteralPath $dir -Recurse -File -Force|Where-Object {$_.FullName -ne $mf})
  if($entries.Count -ne $count -or $raw.Count -ne $count){throw "$label manifest count mismatch"}
  $index=@{}
  foreach($entry in $entries){
   $rel=[string]$entry.RelativePath
   if([string]::IsNullOrWhiteSpace($rel) -or $index.ContainsKey($rel) -or $entry.SHA256 -notmatch '^[A-Fa-f0-9]{64}$'){throw "$label invalid manifest entry"}
   $index[$rel]=$entry
  }
  foreach($file in $raw){
   $rel=$file.FullName.Substring($dir.Length+1)
   if(-not $index.ContainsKey($rel)){throw "$label unlisted file: $rel"}
   $entry=$index[$rel]
   if($file.Length -ne [long]$entry.Bytes -or (Hash $file.FullName) -ine $entry.SHA256){throw "$label manifest mismatch: $rel"}
  }
  [pscustomobject]@{Directory=$dir;OriginalRun=$name;ZipSHA256Reported=$zipSHA;ZipVerified=$zipVerified;ManifestSHA256=(Hash $mf);ManifestFilesVerified=$count}
 }
 function AssertSourceMap([string]$dir,[string]$expectedMap,[string]$label){
  $actual=@(Import-Csv -LiteralPath (Join-Path $dir 'SourceBlobs.csv'))
  $expected=@($expectedMap|ConvertFrom-Csv)
  if($actual.Count -ne 44 -or $expected.Count -ne 44){throw "$label source map count"}
  foreach($row in $expected){
   $match=@($actual|Where-Object {$_.Path -ceq $row.Path})
   if($match.Count -ne 1 -or $match[0].Base -cne $row.Base -or $match[0].Diagnostic -cne $row.Diagnostic){throw "$label source map mismatch: $($row.Path)"}
  }
 }
 $driverOrigin=OpenVerifiedRun 'STEP07_Integrated_S1_20261211-194121_cdeded6c' 378602534 'D9DBA1A166ADEE10616A40467528EB470A8A4B18F09870D5B6A4E2A9C2064767' 1014 'Driver'
 $testerOrigin=OpenVerifiedRun 'STEP07_Integrated_S1_20261211-202153_fdd762a6' 19515679 '283342E7CAD7E07C37FAED9A091C287F1758C0F49E97CB5A3DFD971ED57AA0EE' 83 'Tester'
 $driverDir=$driverOrigin.Directory;$testerDir=$testerOrigin.Directory
 $driverMap=@'
Path,Base,Diagnostic
product/e02/Directory.Build.props,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb
product/e02/LICENSE,6ef3ee38d1ce61958787dda3b8c669627b248080,6ef3ee38d1ce61958787dda3b8c669627b248080
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf,fb0054fd680d7d35763311ed710d7ffc12d68e85,fb0054fd680d7d35763311ed710d7ffc12d68e85
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln,1cedca2703f1d704f8d599fa786b415249fc94e2,1cedca2703f1d704f8d599fa786b415249fc94e2
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj,e7717306aff68f7deee398502cf089de9569b58a,e7717306aff68f7deee398502cf089de9569b58a
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj.Filters,0b882019e8afcc42f75c792f1aae881081d2c7f1,0b882019e8afcc42f75c792f1aae881081d2c7f1
product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp,3bb580dbe5bd34df10be5646dadb0342dda017b7,3bb580dbe5bd34df10be5646dadb0342dda017b7
product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp,02b60c174b946d1f1148fd967d96300a8b60399b,02b60c174b946d1f1148fd967d96300a8b60399b
product/e02/audio/Acx/Samples/AudioCodec/Driver/DriverSettings.h,65aa7f5b970d25a28ba8547025cc8cd7736586ce,65aa7f5b970d25a28ba8547025cc8cd7736586ce
product/e02/audio/Acx/Samples/AudioCodec/Driver/ReadMe.txt,ebc61c6da930d73d80ff5895d2ba856fe876ccbc,ebc61c6da930d73d80ff5895d2ba856fe876ccbc
product/e02/audio/Acx/Samples/AudioCodec/Driver/Resources.rc,04205adb76e36de8d669a4d8581f2c2f8f45e8a3,04205adb76e36de8d669a4d8581f2c2f8f45e8a3
product/e02/audio/Acx/Samples/Common/CaptureCircuit.cpp,ba205a90703cd56f75248f61a0a88416d65edb7b,ba205a90703cd56f75248f61a0a88416d65edb7b
product/e02/audio/Acx/Samples/Common/CircuitHelper.cpp,bfff74b2292142e513256802ba896e92bfd6dad9,bfff74b2292142e513256802ba896e92bfd6dad9
product/e02/audio/Acx/Samples/Common/CircuitHelper.h,589381534baf7d34cd587a202b12d4de278a22b7,589381534baf7d34cd587a202b12d4de278a22b7
product/e02/audio/Acx/Samples/Common/KeywordDetector.cpp,f34767450f563a51675586db6e54b878bdfe3287,f34767450f563a51675586db6e54b878bdfe3287
product/e02/audio/Acx/Samples/Common/KeywordDetector.h,2d5293b861a915441e152770711647a95e15f532,2d5293b861a915441e152770711647a95e15f532
product/e02/audio/Acx/Samples/Common/NewDelete.cpp,583d36c5c2bd622d5ceb76940ca5334f3ff35838,583d36c5c2bd622d5ceb76940ca5334f3ff35838
product/e02/audio/Acx/Samples/Common/NewDelete.h,fb660ff9cca6b4b416d39deee81a4693dcab865a,fb660ff9cca6b4b416d39deee81a4693dcab865a
product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp,c30155a1cbf3af18ae58b6e3b5bf399ee09e8de3,1e69408a54a8de1737e81fa6a2af5d819466e0c2
product/e02/audio/Acx/Samples/Common/PcmDelivery.h,97e3fc79761f29afdc2ec903f662d7a59101af93,97e3fc79761f29afdc2ec903f662d7a59101af93
product/e02/audio/Acx/Samples/Common/Private.h,da89ef78526783348c37cc0d590e8ddd6cb78671,da89ef78526783348c37cc0d590e8ddd6cb78671
product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp,7a6428bd85a882d6cac7833efe06474382d7ebeb,24722af2360a963fc6c381d4d3b8b623994c078c
product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj,2e039e197cd4d83acfa7e96d1c83891da0446850,2e039e197cd4d83acfa7e96d1c83891da0446850
product/e02/audio/Acx/Samples/Common/SaveData.cpp,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93
product/e02/audio/Acx/Samples/Common/SaveData.h,8ef0b8429793b57961741ee1fb5ad30d2b60e512,8ef0b8429793b57961741ee1fb5ad30d2b60e512
product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp,0dfbd4e5c5e1cf55924d2844364550f17f7932cc,0dfbd4e5c5e1cf55924d2844364550f17f7932cc
product/e02/audio/Acx/Samples/Common/SimPeakMeter.h,7203f299c9d725561cc4040d18f6674aa127811b,7203f299c9d725561cc4040d18f6674aa127811b
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,65bc9dbd8e0b8dd21dae006647834a20384e57d1,65bc9dbd8e0b8dd21dae006647834a20384e57d1
product/e02/audio/Acx/Samples/Common/StreamEngine.h,b05501b05ee8c9c7bc64ed0639991cecdb9b12b7,b05501b05ee8c9c7bc64ed0639991cecdb9b12b7
product/e02/audio/Acx/Samples/Common/ToneGenerator.cpp,fc30e3b282d3ff36bdeccf47ab255beef4fe1974,fc30e3b282d3ff36bdeccf47ab255beef4fe1974
product/e02/audio/Acx/Samples/Common/ToneGenerator.h,9de138f8371b18537b8adfbc0342d20ce50dc02c,9de138f8371b18537b8adfbc0342d20ce50dc02c
product/e02/audio/Acx/Samples/Common/Trace_macros.h,5291b39166c69de0eb620886175be6fbea95447d,5291b39166c69de0eb620886175be6fbea95447d
product/e02/audio/Acx/Samples/Common/WaveReader.cpp,4fa6eae90e4e13140fe0115a824080f51fed445a,4fa6eae90e4e13140fe0115a824080f51fed445a
product/e02/audio/Acx/Samples/Common/WaveReader.h,08516be7944832a0a6394658909241252ab76496,08516be7944832a0a6394658909241252ab76496
product/e02/audio/Acx/Samples/Inc/AudioFormats.h,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864
product/e02/audio/Acx/Samples/Inc/cpp_utils.h,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5
product/e02/audio/Acx/Samples/Shared/PcmContract.h,4635c4f17110a094595bc2a0a93dab2aa759f5d4,4635c4f17110a094595bc2a0a93dab2aa759f5d4
product/e02/audio/Acx/Samples/Shared/Public.h,f1e9da3bd6101a503f620a31fa3d2ec471009161,f1e9da3bd6101a503f620a31fa3d2ec471009161
product/e02/audio/Acx/Samples/Shared/Trace.h,01478bfca8b7de8948cea3f1c62fd3db0a9256cc,01478bfca8b7de8948cea3f1c62fd3db0a9256cc
product/e02/consumer/PcmClient.h,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed
product/e02/consumer/PcmReceiver.cpp,763bd2865e5e4905100fde30d10f104951380c06,763bd2865e5e4905100fde30d10f104951380c06
product/e02/provenance/E02_Acquisition_1ms.patch,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18
product/e02/provenance/source_blobs.csv,7bff2b546faddcda984b6f15097c68685670c320,7bff2b546faddcda984b6f15097c68685670c320
product/e02/tools/PcmStep04Test.cpp,855cce69021fe14718e5a2682dda9122107f164e,c806f699c99c9a2d26dafb58dd5839f41db6e8f9
'@
 $testerMap=@'
Path,Base,Diagnostic
product/e02/Directory.Build.props,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb
product/e02/LICENSE,6ef3ee38d1ce61958787dda3b8c669627b248080,6ef3ee38d1ce61958787dda3b8c669627b248080
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf,fb0054fd680d7d35763311ed710d7ffc12d68e85,fb0054fd680d7d35763311ed710d7ffc12d68e85
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln,1cedca2703f1d704f8d599fa786b415249fc94e2,1cedca2703f1d704f8d599fa786b415249fc94e2
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj,e7717306aff68f7deee398502cf089de9569b58a,e7717306aff68f7deee398502cf089de9569b58a
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj.Filters,0b882019e8afcc42f75c792f1aae881081d2c7f1,0b882019e8afcc42f75c792f1aae881081d2c7f1
product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp,3bb580dbe5bd34df10be5646dadb0342dda017b7,3bb580dbe5bd34df10be5646dadb0342dda017b7
product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp,02b60c174b946d1f1148fd967d96300a8b60399b,02b60c174b946d1f1148fd967d96300a8b60399b
product/e02/audio/Acx/Samples/AudioCodec/Driver/DriverSettings.h,65aa7f5b970d25a28ba8547025cc8cd7736586ce,65aa7f5b970d25a28ba8547025cc8cd7736586ce
product/e02/audio/Acx/Samples/AudioCodec/Driver/ReadMe.txt,ebc61c6da930d73d80ff5895d2ba856fe876ccbc,ebc61c6da930d73d80ff5895d2ba856fe876ccbc
product/e02/audio/Acx/Samples/AudioCodec/Driver/Resources.rc,04205adb76e36de8d669a4d8581f2c2f8f45e8a3,04205adb76e36de8d669a4d8581f2c2f8f45e8a3
product/e02/audio/Acx/Samples/Common/CaptureCircuit.cpp,ba205a90703cd56f75248f61a0a88416d65edb7b,ba205a90703cd56f75248f61a0a88416d65edb7b
product/e02/audio/Acx/Samples/Common/CircuitHelper.cpp,bfff74b2292142e513256802ba896e92bfd6dad9,bfff74b2292142e513256802ba896e92bfd6dad9
product/e02/audio/Acx/Samples/Common/CircuitHelper.h,589381534baf7d34cd587a202b12d4de278a22b7,589381534baf7d34cd587a202b12d4de278a22b7
product/e02/audio/Acx/Samples/Common/KeywordDetector.cpp,f34767450f563a51675586db6e54b878bdfe3287,f34767450f563a51675586db6e54b878bdfe3287
product/e02/audio/Acx/Samples/Common/KeywordDetector.h,2d5293b861a915441e152770711647a95e15f532,2d5293b861a915441e152770711647a95e15f532
product/e02/audio/Acx/Samples/Common/NewDelete.cpp,583d36c5c2bd622d5ceb76940ca5334f3ff35838,583d36c5c2bd622d5ceb76940ca5334f3ff35838
product/e02/audio/Acx/Samples/Common/NewDelete.h,fb660ff9cca6b4b416d39deee81a4693dcab865a,fb660ff9cca6b4b416d39deee81a4693dcab865a
product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp,c30155a1cbf3af18ae58b6e3b5bf399ee09e8de3,1e69408a54a8de1737e81fa6a2af5d819466e0c2
product/e02/audio/Acx/Samples/Common/PcmDelivery.h,97e3fc79761f29afdc2ec903f662d7a59101af93,97e3fc79761f29afdc2ec903f662d7a59101af93
product/e02/audio/Acx/Samples/Common/Private.h,da89ef78526783348c37cc0d590e8ddd6cb78671,da89ef78526783348c37cc0d590e8ddd6cb78671
product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp,7a6428bd85a882d6cac7833efe06474382d7ebeb,24722af2360a963fc6c381d4d3b8b623994c078c
product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj,2e039e197cd4d83acfa7e96d1c83891da0446850,2e039e197cd4d83acfa7e96d1c83891da0446850
product/e02/audio/Acx/Samples/Common/SaveData.cpp,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93
product/e02/audio/Acx/Samples/Common/SaveData.h,8ef0b8429793b57961741ee1fb5ad30d2b60e512,8ef0b8429793b57961741ee1fb5ad30d2b60e512
product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp,0dfbd4e5c5e1cf55924d2844364550f17f7932cc,0dfbd4e5c5e1cf55924d2844364550f17f7932cc
product/e02/audio/Acx/Samples/Common/SimPeakMeter.h,7203f299c9d725561cc4040d18f6674aa127811b,7203f299c9d725561cc4040d18f6674aa127811b
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,65bc9dbd8e0b8dd21dae006647834a20384e57d1,df3415d7b429a86ea05afa921677d39461d350e7
product/e02/audio/Acx/Samples/Common/StreamEngine.h,b05501b05ee8c9c7bc64ed0639991cecdb9b12b7,ebbc8f4af0f57a3a98fc5626d70dc4625feb4764
product/e02/audio/Acx/Samples/Common/ToneGenerator.cpp,fc30e3b282d3ff36bdeccf47ab255beef4fe1974,fc30e3b282d3ff36bdeccf47ab255beef4fe1974
product/e02/audio/Acx/Samples/Common/ToneGenerator.h,9de138f8371b18537b8adfbc0342d20ce50dc02c,9de138f8371b18537b8adfbc0342d20ce50dc02c
product/e02/audio/Acx/Samples/Common/Trace_macros.h,5291b39166c69de0eb620886175be6fbea95447d,5291b39166c69de0eb620886175be6fbea95447d
product/e02/audio/Acx/Samples/Common/WaveReader.cpp,4fa6eae90e4e13140fe0115a824080f51fed445a,4fa6eae90e4e13140fe0115a824080f51fed445a
product/e02/audio/Acx/Samples/Common/WaveReader.h,08516be7944832a0a6394658909241252ab76496,08516be7944832a0a6394658909241252ab76496
product/e02/audio/Acx/Samples/Inc/AudioFormats.h,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864
product/e02/audio/Acx/Samples/Inc/cpp_utils.h,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5
product/e02/audio/Acx/Samples/Shared/PcmContract.h,4635c4f17110a094595bc2a0a93dab2aa759f5d4,4635c4f17110a094595bc2a0a93dab2aa759f5d4
product/e02/audio/Acx/Samples/Shared/Public.h,f1e9da3bd6101a503f620a31fa3d2ec471009161,f1e9da3bd6101a503f620a31fa3d2ec471009161
product/e02/audio/Acx/Samples/Shared/Trace.h,01478bfca8b7de8948cea3f1c62fd3db0a9256cc,01478bfca8b7de8948cea3f1c62fd3db0a9256cc
product/e02/consumer/PcmClient.h,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed
product/e02/consumer/PcmReceiver.cpp,763bd2865e5e4905100fde30d10f104951380c06,763bd2865e5e4905100fde30d10f104951380c06
product/e02/provenance/E02_Acquisition_1ms.patch,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18
product/e02/provenance/source_blobs.csv,7bff2b546faddcda984b6f15097c68685670c320,7bff2b546faddcda984b6f15097c68685670c320
product/e02/tools/PcmStep04Test.cpp,855cce69021fe14718e5a2682dda9122107f164e,39020080957d44d3c49fd900e399be376ce4ba6b
'@
 AssertSourceMap $driverDir $driverMap 'Driver'
 AssertSourceMap $testerDir $testerMap 'Tester'
 $expectedSys='50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5'
 $expectedInf='AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599'
 $expectedCat='5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661'
 $expectedTester='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
 $driverOldTester='926D6998CC2CD061061D841EB498909BF01F4A30C558D9456EBC177541D4DD9C'
 $origTesterSys='936E93ED2F6B28881BD8C92E90069DCDABE49FA1047AEB1E45985434D311851C'
 $origTesterInf='A237BBAE686C38D136B97C8ACBCCF82EBD362B94F9DE657450B863F72A6E5E50'
 $origTesterCat='01BECD72A788A0C9DE3D06FCBB4FDDECF709F9FE4F4306BCACA8E881672E7C34'
 foreach($origin in @(
  @{Label='Driver';Dir=$driverDir;Source=$sourceSha;Sys=$expectedSys;Inf=$expectedInf;Cat=$expectedCat;Tester=$driverOldTester;Runner='DD8831D840F82329E3DD4C94E7A0E9CD8691200702F70E6F71AD1313425F78E5';Attempted=45;Controls=2},
  @{Label='Tester';Dir=$testerDir;Source=$testerSource;Sys=$origTesterSys;Inf=$origTesterInf;Cat=$origTesterCat;Tester=$expectedTester;Runner='D2BB496239917B6E0C02F19021D56DCF1DFB75626E1327CA282535CD45B2E6F5';Attempted=1;Controls=0}
 )){
  $biFile=Join-Path $origin.Dir 'BuildIdentity.json';$stFile=Join-Path $origin.Dir 'RunStatus.json'
  $bi=Get-Content -LiteralPath $biFile -Raw|ConvertFrom-Json
  $st=Get-Content -LiteralPath $stFile -Raw|ConvertFrom-Json
  foreach($id in @($bi,$st)){
   if($id.DiagnosticSource -cne $origin.Source -or $id.TesterSource -cne $origin.Source -or
      $id.SignedSysSHA256 -cne $origin.Sys -or $id.InfSHA256 -cne $origin.Inf -or $id.CatSHA256 -cne $origin.Cat -or $id.TesterSHA256 -cne $origin.Tester -or
      $id.UserBuildPerformed -ne $true -or $id.DriverBuildPerformed -ne $true -or $id.DriverSigningPerformed -ne $true){throw "$($origin.Label) original identity mismatch"}
  }
  if($st.Stage -ne 1 -or $st.ExitCode -ne 2 -or $st.StageState -cne 'HOLD' -or $st.CollectionState -cne 'INCOMPLETE_HOLD' -or $st.AttemptedNormal -ne $origin.Attempted -or $st.ControlsPassed -ne $origin.Controls -or
     $st.RunnerSHA256 -cne $origin.Runner -or $st.Recovery -cne 'ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED'){throw "$($origin.Label) original status mismatch"}
  if((Hash (Join-Path $origin.Dir 'Run_Integrated_60_180_180.ps1')) -cne $origin.Runner){throw "$($origin.Label) original runner mismatch"}
  $oldRollback=Join-Path $origin.Dir 'Rollback'
  if((Hash (Join-Path $oldRollback 'AudioCodec.sys')) -cne $priorSys -or (Hash (Join-Path $oldRollback 'AudioCodec.inf')) -cne $oldInfHash -or (Hash (Join-Path $oldRollback 'AudioCodec.cat')) -cne $oldCatHash){throw "$($origin.Label) rollback mismatch"}
  foreach($name in @('BuildIdentity.json','RunStatus.json','FileHashes.csv','SourceBlobs.csv','TesterSourceBlobs.csv')){
   Copy-Item -LiteralPath (Join-Path $origin.Dir $name) -Destination (Join-Path $work ($origin.Label+'_Original_'+$name))
  }
 }
 # Earlier A52 completed PCM/cleanup even though its overall integrated status was HOLD.
 $a=@(Import-Csv -LiteralPath (Join-Path $driverDir 'Trials.csv')|Where-Object {$_.TestId -ceq 'A_52'})
 if($a.Count -ne 1 -or $a[0].SecondsTarget -ne '60' -or $a[0].NegotiatedFrames -ne '52' -or $a[0].PcmGate -ne 'True' -or $a[0].CleanupConfirmed -ne 'True'){throw 'Prior A52 completed prefix/full evidence not confirmed'}
 $newSys=$expectedSys;$newInfHash=$expectedInf;$newCatHash=$expectedCat;$testerHash=$expectedTester
 CopyExactPackage (Join-Path $driverDir 'Diagnostic') $package @($newSys,$newInfHash,$newCatHash)
 $exe=Join-Path $work 'PcmStep04Test.exe'
 Copy-Item -LiteralPath (Join-Path $testerDir 'PcmStep04Test.exe') -Destination $exe
 if((Hash $exe) -cne $testerHash){throw 'Current tester bytes mismatch'}
 PackageVerify $package 'Diagnostic'
 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 foreach($pkg in @($package,$rollbackCopy)){
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ("AudioCodec."+$ext))
   if(-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ine $thumb -or
      (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Package $ext signer identity/validity mismatch"}
  }
 }
 $provenance=[ordered]@{DriverOrigin=$driverOrigin;TesterOrigin=$testerOrigin;DriverSource=$sourceSha;TesterSource=$testerSource;DriverBuildIdentitySHA256=(Hash (Join-Path $driverDir 'BuildIdentity.json'));DriverRunStatusSHA256=(Hash (Join-Path $driverDir 'RunStatus.json'));TesterBuildIdentitySHA256=(Hash (Join-Path $testerDir 'BuildIdentity.json'));TesterRunStatusSHA256=(Hash (Join-Path $testerDir 'RunStatus.json'));DriverSourceMapSHA256=(Hash (Join-Path $driverDir 'SourceBlobs.csv'));TesterSourceMapSHA256=(Hash (Join-Path $testerDir 'SourceBlobs.csv'));DriverSourceMapFilesVerified=44;TesterSourceMapFilesVerified=44;IndependentReview=$reviewSha;RunnerSHA256=(Hash $PSCommandPath);Evidence='Exact prior driver and current tester locally verified; diagnostic comparison only'}
 $provenance|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $work 'ComparisonProvenance.json') -Encoding UTF8
 $binaryReused=$true
 @{DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$false;DriverBuildPerformed=$false;DriverSigningPerformed=$false;UserBinaryReused=$true;DriverBinaryReused=$true;BinaryReused=$true;SyntheticTrace=$true;OriginalArtifactProvenance=$provenance}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint';$rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Stage=1;FramePlan=$framePlan;Mode='exclusive/event';SecondsPerStage=$durationPlan;PlannedNormal=1;IntegratedPlannedNormal=45;MinimumDeclaredHns=10000;PayloadCapBytes=307200;RetainedOutputCapBytes=2458368;ReceiverCredits=7;ReceiverMMCSS='Pro Audio';ReceiverPriority='NORMAL';LoadThreads=0;SyntheticDiagnostic=$true;Load='Ordinary use allowed; no controlled load or unloaded claim';FieldApproval=$true;FieldScope='STAGE1_U01_A52_DRIVER_COMPARISON_ONLY';IndependentReview=$reviewSha;BinaryReused=$true;OriginalArtifactProvenance=$provenance}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 # Those links are not yet implemented; fail closed instead of treating local JSON or
 # process/attestation alone as independent review or proof of DSD512 playback.
 if($Stage -ne 1){throw 'REVIEW HOLD: actual load/output evidence and independent frozen-adoption linkage incomplete'}
 $phase='UPDATE'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before update; no update'}
 AssertIdentity $priorSys $oldInfHash 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;PriorSys=$priorSys;PriorInf=$oldInfHash;PriorCat=$oldCatHash;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 # Consume the one authorized comparison only when about to update the device.
 $approvalMarker=Join-Path $root ('U01_A52_Comparison_'+$reviewSha+'.used')
 $marker=[IO.File]::Open($approvalMarker,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{
  $bytes=[Text.Encoding]::UTF8.GetBytes((@{Approval=$reviewSha;UTC=[DateTime]::UtcNow.ToString('o');ResultFolder=$work;RunnerSHA256=(Hash $PSCommandPath)}|ConvertTo-Json))
  $marker.Write($bytes,0,$bytes.Length)
 }finally{$marker.Dispose()}
 Copy-Item -LiteralPath $approvalMarker -Destination (Join-Path $work 'SingleExecutionApproval.json')
 $updateAttempted=$true;$recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work 'Update.log')
 WaitIdentity $newSys $newInfHash 'DiagnosticInstalled'
 $null=Probe 'DiagnosticEndpoint'
 # Existing HQ04 trial body, format and gate connections only.
 function Invoke-NormalTrial([string]$label,[int]$rate,[int]$bits,[int]$valid,[int]$encoding,[int]$seconds,[int]$frames){
   $priority='NORMAL';$loadThreads=0;$i=1
   $script:phase=$label;++$script:attempted
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result='STARTED_HOLD';Reason='Completion evidence not yet recorded';CleanupConfirmed=$false;PreArmReject=$false}
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $label
   Write-Host "FRAMES=$frames TRIAL=$i/$($durationPlan.Count) PRIORITY=$priority LOAD_THREADS=$loadThreads SECONDS=$seconds STAGE=$Stage EXTERNAL_LOAD_EVIDENCE=$loadState"
   $savedPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
   try{
    [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$priority,'Process')
    $startUtc=[DateTime]::UtcNow.ToString('o')
    $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,"$rate","$bits","$valid","$encoding","$seconds","$loadThreads","$frames") (Join-Path $work ($label+'_Console.log'))
   }finally{$endUtc=[DateTime]::UtcNow.ToString('o');[Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$savedPriority,'Process')}
   $negotiation=Join-Path $dir 'Negotiation.txt'
   $negotiated=0
   if(Test-Path -LiteralPath $negotiation -PathType Leaf){
    $match=@(Get-Content -LiteralPath $negotiation | Where-Object {$_ -match '^negotiated_frames=\d+$'})
    if($match.Count -eq 1){$negotiated=[int]($match[0].Split('=')[1])}
   }
   $result=Join-Path $dir 'Results.txt'
   $pcmPass=$false
   if(Test-Path -LiteralPath $result -PathType Leaf){
    $lines=Get-Content -LiteralPath $result
    $pcmPass=($lines -ccontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS')
   }
   $boundary=Join-Path $dir 'Boundary.csv'
   $rows=@()
   if(Test-Path -LiteralPath $boundary -PathType Leaf){$rows=@(Import-Csv -LiteralPath $boundary)}
   $faults=@($rows|Where-Object {$_.branch -eq '13'}).Count
   $late=@($rows|Where-Object {$_.branch -eq '11'}).Count
   $recoveries=@($rows|Where-Object {$_.branch -eq '53'}).Count
   $spacing=@($rows|Where-Object {$_.branch -eq '54'}).Count
   $repayments=@($rows|Where-Object {$_.branch -eq '55'})
   $repayHns=[long]0
   foreach($r in $repayments){$repayHns+=([long]$r.eos_bytes*4294967296+[long]$r.flags)}
   $repayMs=$repayHns/10000.0
   $rebaseRows=@($rows|Where-Object {$_.branch -eq '56'})
   $rebaseHns=[long]0
   foreach($r in $rebaseRows){$rebaseHns+=([long]$r.eos_bytes*4294967296+[long]$r.flags)}
   $rebaseMs=$rebaseHns/10000.0
   $leadRows=@($rows|Where-Object {$_.branch -eq '57'})
   $guardRows=@($rows|Where-Object {$_.branch -eq '58'})
   $leadLastMs=$null
   if($leadRows.Count -gt 0){$lastLead=$leadRows[-1];$leadLastMs=([long]$lastLead.eos_bytes*4294967296+[long]$lastLead.flags)/10000.0}
   $notifySeen=(@($rows|Where-Object {$_.branch -eq '50'}).Count -gt 0)
   $slotSeen=(@($rows|Where-Object {$_.branch -eq '40' -or $_.branch -eq '41'}).Count -gt 0)
   $scheduling=Join-Path $dir 'ConsumerScheduling.txt'
   $schedulingOk=$false
   if(Test-Path -LiteralPath $scheduling -PathType Leaf){$sl=Get-Content -LiteralPath $scheduling;$schedulingOk=($sl -ccontains 'actual_credits=7' -and $sl -ccontains 'receiver_mmcss_registered=1' -and $sl -ccontains ('receiver_relative_priority='+$priority) -and $sl -ccontains 'receiver_priority_applied=1')}
   $loadOk=$false
   $trialContext=Join-Path $dir 'Context.txt'
   if(Test-Path -LiteralPath $trialContext -PathType Leaf){$ctx=Get-Content -LiteralPath $trialContext;$loadOk=($ctx -ccontains ('load_threads='+$loadThreads) -and $ctx -ccontains 'resource_counters_valid=1')}
   $diagnosticSeen=($notifySeen -and (($rate -ne 48000 -or $bits -ne 16 -or $valid -ne 16 -or $encoding -ne 1) -or $slotSeen) -and $schedulingOk -and $loadOk)
   $clockRows=@()
   $clockPath=Join-Path $dir 'Clock.csv'
   if(Test-Path -LiteralPath $clockPath -PathType Leaf){$clockRows=@(Import-Csv -LiteralPath $clockPath)}
   $clock=$null
   if($clockRows.Count -eq 1){$clock=$clockRows[0]}
   $clockMeasured=($null -ne $clock -and $clock.frames -eq "$frames" -and $clock.seconds -eq "$seconds" -and $clock.measurement_status -ceq 'MEASURED')
   $minHns=$null;$defaultHns=$null;$periodOk=$false;$periodValid=$false;$requestedHns=[long][math]::Round(10000000.0*$frames/$rate,0,[MidpointRounding]::AwayFromZero)
   $periodFile=Join-Path $dir 'DevicePeriod.txt'
   if(Test-Path -LiteralPath $periodFile -PathType Leaf){
    $pr=Get-Content -LiteralPath $periodFile
    $mn=@($pr|Where-Object {$_ -match '^minimum_hns=\d+$'})
    $df=@($pr|Where-Object {$_ -match '^default_hns=\d+$'})
    if($mn.Count -eq 1 -and $df.Count -eq 1){
     $minHns=[long]($mn[0].Split('=')[1]);$defaultHns=[long]($df[0].Split('=')[1])
     $periodValid=($pr -ccontains 'get_device_period_hr=0x0' -and $minHns -gt 0 -and $defaultHns -gt 0 -and $defaultHns -ge $minHns)
      $periodOk=($periodValid -and $minHns -le $requestedHns)
    }
   }
   $contextOk=$false;$sessionOk=$false;$sessionId=[uint64]0
   if(Test-Path -LiteralPath $trialContext){
    $ctx=Get-Content -LiteralPath $trialContext
    $contextOk=($ctx -ccontains "sample_rate=$rate" -and $ctx -ccontains "container_bits=$bits" -and $ctx -ccontains "valid_bits=$valid" -and $ctx -ccontains "encoding=$encoding" -and $ctx -ccontains 'channels=2' -and $ctx -ccontains 'max_payload=307200' -and $ctx -ccontains 'max_requests=8' -and $ctx -ccontains 'max_retained_output_bytes=2458368')
    $ss=@($ctx|Where-Object {$_ -match '^session_id=[0-9]+$'})
    if($ss.Count -eq 1){$sessionId=[uint64]($ss[0].Split('=')[1]);$sessionOk=($sessionId -gt 0 -and $sessions.Add($sessionId))}
   }
   $rawOk=$true
   foreach($name in @('P1.etl','P2.bin','P2_observations.csv','Submissions.csv','TerminalStatus.bin','Caps.bin','Resources.csv','BoundaryStatus.txt','DelayMetrics.csv','DelayObservations.csv')){
    $p=Join-Path $dir $name
    if(-not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -le 0){$rawOk=$false}
   }
    $perf='SHORT_FORMAT_NOT_LONG_RUN_APPROVAL'
    $delay=@();$d=@{};$timingEvidence=$false
    if($rawOk -and $clockMeasured){
     $delay=@(Import-Csv -LiteralPath (Join-Path $dir 'DelayMetrics.csv'))
     foreach($z in $delay){if($d.ContainsKey($z.metric)){throw 'Duplicate delay metric'};$d[$z.metric]=$z}
     $timingEvidence=($delay.Count -eq 3 -and $d.ContainsKey('T01') -and $d.ContainsKey('T12') -and $d.ContainsKey('T02') -and @($delay|Where-Object {$_.measurement_status -cne 'MEASURED'}).Count -eq 0)
     foreach($v0 in @($clock.effective_rate_hz,$clock.drift_ms,$clock.rate_error_ppm,$clock.phase_pp_ms,$clock.intervals,$clock.jitter_p99_ms,$clock.jitter_max_ms,$d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms)){
      $v=0.0
      if(-not [double]::TryParse([string]$v0,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or [double]::IsNaN($v) -or [double]::IsInfinity($v)){$timingEvidence=$false}
     }
     if($timingEvidence -and ([double]$clock.effective_rate_hz -le 0 -or [long]$clock.intervals -le 0)){$timingEvidence=$false}
    }
   if($seconds -ge 60){
    $perf='HOLD'
    # R2 comparison/investigation criteria authorized for collection, not product adoption.
    $limits=(@{52=@(3.1,3.5,4.1,3.2,4.0,5.1,20,6);72=@(3.1,3.5,4.1,3.2,4.0,5.1,20,6);480=@(20.1,20.5,21.1,20.2,21,22.1,5,2);4800=@(200.1,200.5,201.1,200.2,201,202.1,5,2)})[$frames]
     if($timingEvidence){
      if($true){

      $values=@($d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms,$clock.rate_error_ppm,$clock.phase_pp_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$clock.jitter_p99_ms,$clock.jitter_max_ms)
      $allLimits=@($limits)+@(.10,.50,1.0,.6,1.0)
      $perfOk=$true
      for($k=0;$k -lt $values.Count;$k++){
       $v=0.0
       if(-not [double]::TryParse([string]$values[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v)){$perfOk=$false;continue}
       if($k -eq 6){$v=[math]::Abs($v)}
       if([double]::IsNaN($v) -or [double]::IsInfinity($v) -or $v -lt 0 -or $v -gt $allLimits[$k]){$perfOk=$false}
      }
      $perf=if($perfOk){'PROPOSAL_WITHIN'}else{'PROPOSAL_EXCEEDED'}
     }
    }
   }
    # Actual v1 terminal evidence, not the performance proposal, controls continuation.
    $clean=$false;$preArmReject=$false
    $terminalFile=Join-Path $dir 'TerminalStatus.bin'
    if(Test-Path -LiteralPath $terminalFile -PathType Leaf){
     $tb=[IO.File]::ReadAllBytes($terminalFile)
     if($tb.Length -eq 104 -and [BitConverter]::ToUInt32($tb,0) -eq 1 -and [BitConverter]::ToUInt32($tb,4) -eq 104){
      $state=[BitConverter]::ToUInt32($tb,16);$reason=[BitConverter]::ToUInt32($tb,20)
      $clean=($state -eq 5 -and $reason -in @(2,3) -and $sessionId -gt 0 -and [BitConverter]::ToUInt64($tb,8) -eq $sessionId -and [BitConverter]::ToUInt64($tb,24) -eq [BitConverter]::ToUInt64($tb,40) -and [BitConverter]::ToUInt64($tb,32) -eq [BitConverter]::ToUInt64($tb,48) -and [BitConverter]::ToUInt64($tb,56) -eq [uint64]::MaxValue -and [BitConverter]::ToUInt64($tb,64) -eq 0 -and [BitConverter]::ToUInt32($tb,72) -eq 0 -and [BitConverter]::ToUInt32($tb,76) -eq 0 -and [BitConverter]::ToUInt64($tb,80) -gt 0 -and [BitConverter]::ToUInt32($tb,96) -eq 0 -and [BitConverter]::ToUInt32($tb,100) -eq 0)
     }
    }
    # Known pre-ARM rejection only; no terminal, caps or trace may exist.
    $failureFile=Join-Path $dir 'Failure.txt'
    if($rc -eq 2 -and -not (Test-Path -LiteralPath $terminalFile) -and -not (Test-Path -LiteralPath (Join-Path $dir 'Caps.bin')) -and -not (Test-Path -LiteralPath (Join-Path $dir 'P1.etl')) -and (Test-Path -LiteralPath $failureFile)){
     $f=Get-Content -LiteralPath $failureFile -Raw
     $requestConfirmed=$false
      if(Test-Path -LiteralPath $negotiation -PathType Leaf){
       $requestRows=Get-Content -LiteralPath $negotiation
       $requestConfirmed=(@($requestRows|Where-Object {$_ -ceq "requested_frames=$frames"}).Count -eq 1 -and @($requestRows|Where-Object {$_ -ceq "requested_100ns=$requestedHns"}).Count -eq 1)
      }
      # Only identified pre-ARM rejection; invalid period/identity stays HOLD.
      $periodRejected=($periodValid -and $requestedHns -lt $minHns -and $f -match '^HOLD_OR_FAIL: requested period below live minimum or invalid device period\s*$')
      $formatRejected=($periodOk -and $f -match '(?i)^HOLD_OR_FAIL: (exact (extensible|PCM) format unsupported|Initialize exclusive/event) HRESULT=0x88890008\s*$')
      $frameRejected=($periodOk -and $negotiated -gt 0 -and $negotiated -ne $frames -and $f -match '^HOLD_OR_FAIL: exact requested frames not negotiated\s*$')
      $preArmReject=($requestConfirmed -and ($periodRejected -or $formatRejected -or $frameRejected))
      if($preArmReject){$null=GetMatchedEndpoint $dir}
    }
    $integrity=($contextOk -and $sessionOk -and $rawOk -and $negotiated -eq $frames -and $pcmPass -and $diagnosticSeen -and $faults -eq 0 -and $late -eq 0 -and $periodOk -and $clean)
    $continuity=($timingEvidence -and $clock.gaps_over_2T -eq '0' -and $clock.clock_gate -ceq 'PASS')
    $pass=($integrity -and $continuity -and $rc -eq 0)
    $caseResult=if($preArmReject){'FAIL_NEGOTIATION'}elseif(-not $pass){'FAIL_OR_HOLD_INTEGRITY_CONTINUITY'}elseif($seconds -lt 60){'SHORT_SCREEN_OK_LONG_RUN_NOT_APPROVED'}elseif($perf -eq 'PROPOSAL_EXCEEDED'){'PERFORMANCE_PROPOSAL_EXCEEDED'}elseif($perf -eq 'PROPOSAL_WITHIN'){'PERFORMANCE_PROPOSAL_WITHIN_REVIEW_PENDING'}else{'HOLD_PERFORMANCE_EVIDENCE'}
    # Compare existing measured outputs only; do not recompute measurement or
    # change quantile definitions. The 3s B results are observations, not 60s PASS.
    $ultraGoal='NOT_APPLICABLE';$ultraGoalExceeded='';$ultraR2='NOT_APPLICABLE';$ultraR2Exceeded=''
    $ultraMapped=[long][math]::Floor((52.0*$rate+24000)/48000)
    if($frames -eq $ultraMapped){
     $ultraGoal='HOLD_EVIDENCE';$ultraR2='HOLD_EVIDENCE'
     if($timingEvidence){
      $metricNames=@('T01_P50','T01_P99','T01_MAX','T12_P50','T12_P99','T12_MAX','T02_P50','T02_P99','T02_MAX','Jitter_P99','Jitter_MAX','AbsPPM','PhasePP')
      $observed=@($d.T01.p50_ms,$d.T01.p99_ms,$d.T01.max_ms,$d.T12.p50_ms,$d.T12.p99_ms,$d.T12.max_ms,$d.T02.p50_ms,$d.T02.p99_ms,$d.T02.max_ms,$clock.jitter_p99_ms,$clock.jitter_max_ms,$clock.rate_error_ppm,$clock.phase_pp_ms)
      $goalLimits=@(2.04,2.66,3.48,.036,.451,.758,2.09,2.78,3.51,.486,.953,9.25,4.02)
      $r2Limits=@(3.1,3.5,4.1,.10,.50,1.0,3.2,4.0,5.1,.6,1.0,20,6)
      $goalExceeded=@();$r2Exceeded=@();$valid=$true
      for($k=0;$k -lt $metricNames.Count;$k++){
       $v=0.0
       if(-not [double]::TryParse([string]$observed[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or [double]::IsNaN($v) -or [double]::IsInfinity($v)){$valid=$false;continue}
       if($k -eq 11){$v=[math]::Abs($v)}
       if($v -lt 0){$valid=$false;continue}
       if($v -gt $goalLimits[$k]){$goalExceeded+=$metricNames[$k]}
       if($v -gt $r2Limits[$k]){$r2Exceeded+=$metricNames[$k]}
      }
      if(-not $integrity){$goalExceeded+='INTEGRITY';$r2Exceeded+='INTEGRITY'}
      if(-not $continuity){$goalExceeded+='CONTINUITY';$r2Exceeded+='CONTINUITY'}
      $ultraGoalExceeded=$goalExceeded -join '|';$ultraR2Exceeded=$r2Exceeded -join '|'
      if($valid){
       $prefix=if($seconds -lt 60){'SHORT_OBSERVATION_'}else{'LONG_OBSERVATION_'}
       $ultraGoal=$prefix+$(if($goalExceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
       $ultraR2=$prefix+$(if($r2Exceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
      }
     }
    }
    $regression='NOT_APPLICABLE';$regressionDetails=''
    if($Stage -gt 1 -and $label -like 'A_*'){
     $regression='HOLD_BASELINE_OR_TIMING'
     if($timingEvidence -and $frozenTrials.ContainsKey($label)){
      $base=$frozenTrials[$label]
      if($base.Frames -eq "$frames" -and $base.Rate -eq "$rate" -and $base.ContainerBits -eq "$bits" -and $base.ValidBits -eq "$valid" -and $base.Encoding -eq "$encoding" -and $base.TimingEvidence -eq 'True' -and $base.SecondsTarget -eq '60'){
       $current=@($clock.jitter_p99_ms,$clock.jitter_max_ms,$d.T12.p99_ms,$clock.phase_pp_ms,$clock.rate_error_ppm)
       $previous=@($base.JitterP99Ms,$base.JitterMaxMs,$base.T12P99,$base.PhasePPMs,$base.RateErrorPpm)
       $thresholds=@(.10,.26,.10,$(if($frames -in @(52,72)){1.0}else{.25}),$(if($frames -in @(52,72)){10.0}else{2.0}))
       $names=@('JitterP99','JitterMax','T12P99','PhasePP','AbsPpm');$deltaRows=@();$validCompare=$true;$triggered=$false
       for($k=0;$k -lt $names.Count;$k++){
        $v=0.0;$b=0.0
        if(-not [double]::TryParse([string]$current[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or -not [double]::TryParse([string]$previous[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$b) -or [double]::IsNaN($v) -or [double]::IsInfinity($v) -or [double]::IsNaN($b) -or [double]::IsInfinity($b)){$validCompare=$false;continue}
        if($k -eq 4){$v=[math]::Abs($v);$b=[math]::Abs($b)}
        $delta=$v-$b;if($delta -gt $thresholds[$k]){$triggered=$true}
        $deltaRows+=("$($names[$k]):delta=$delta;proposal=$($thresholds[$k])")
       }
       $regressionDetails=$deltaRows -join '|'
       if($validCompare){$regression=if($triggered){'PROPOSED_INVESTIGATION_TRIGGER'}else{'NO_PROPOSED_TRIGGER_REVIEW_PENDING'}}
      }
     }
    }
    $caseResults[$label]=[pscustomobject]@{ID=$label;Result=$caseResult;Reason=$perf;CleanupConfirmed=$clean;PreArmReject=$preArmReject}
   $trials.Add([pscustomobject]@{TestId=$label;StartUtc=$startUtc;EndUtc=$endUtc;SessionId=$sessionId;Rate=$rate;ContainerBits=$bits;ValidBits=$valid;Encoding=$encoding;SessionUnique=$sessionOk;ContextMatch=$contextOk;RawEvidence=$rawOk;PerformanceProposal=$perf;UltraR62Goal=$ultraGoal;UltraR62Exceeded=$ultraGoalExceeded;UltraR2Observation=$ultraR2;UltraR2Exceeded=$ultraR2Exceeded;RegressionProposal=$regression;RegressionDetails=$regressionDetails;CaseResult=$caseResult;IntegrityGate=$integrity;ContinuityGate=$continuity;TimingEvidence=$timingEvidence;CleanupConfirmed=$clean;PreArmReject=$preArmReject;PhasePPMs=$clock.phase_pp_ms;RateErrorPpm=$clock.rate_error_ppm;Intervals=$clock.intervals;T01P50=$d.T01.p50_ms;T01P99=$d.T01.p99_ms;T01Max=$d.T01.max_ms;T12P50=$d.T12.p50_ms;T12P99=$d.T12.p99_ms;T12Max=$d.T12.max_ms;T02P50=$d.T02.p50_ms;T02P99=$d.T02.p99_ms;T02Max=$d.T02.max_ms;DeclaredHns=10000;ReportedMinimumHns=$minHns;ReportedDefaultHns=$defaultHns;DevicePeriodValid=$periodValid;RequestedHns=$requestedHns;PeriodAdmissible=$periodOk;Frames=$frames;Trial=$i;ReceiverPriority=$priority;LoadThreads=$loadThreads;InternalWorkerResourceEvidence=$loadOk;ExternalLoadEvidence=$loadState;SecondsTarget=$seconds;NegotiatedFrames=$negotiated;TestExit=$rc;PcmGate=$pcmPass;ClockMeasured=$clockMeasured;MeasurementStatus=$clock.measurement_status;EffectiveHz=$clock.effective_rate_hz;DriftMs=$clock.drift_ms;SpanFrames=$clock.span_frames;ClockElapsedMs=$clock.elapsed_ms;ClockNominalMs=$clock.nominal_ms;JitterP50Ms=$clock.jitter_p50_ms;JitterP95Ms=$clock.jitter_p95_ms;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;GapsOver2T=$clock.gaps_over_2T;Branch11=$late;Branch13=$faults;Branch53=$recoveries;Branch54=$spacing;Branch55=$repayments.Count;RepaidMs=$repayMs;Branch56=$rebaseRows.Count;Added56Ms=$rebaseMs;Branch57=$leadRows.Count;LastSampledLeadMs=$leadLastMs;Branch58=$guardRows.Count;ConsumerSchedulingConfirmed=$schedulingOk;DiagnosticEventsPresent=$diagnosticSeen;SlotObservationsPresent=$slotSeen;NormalScreenPass=$pass;RawDirectory=$label;ResourcesEvidence=(Join-Path $label 'Resources.csv');DelayEvidence=(Join-Path $label 'DelayMetrics.csv');ClockEvidence=(Join-Path $label 'Clock.csv')})
   $trials|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'Trials.csv')
   # Identity checked at group boundaries.
   Write-Host "FRAMES=$frames TRIAL=$i PCM=$pcmPass CLOCK_MEASURED=$clockMeasured BRANCH53=$recoveries BRANCH54=$spacing BRANCH55=$($repayments.Count) REPAID_MS=$repayMs BRANCH56=$($rebaseRows.Count) ADDED56_MS=$rebaseMs BRANCH57=$($leadRows.Count) LEAD_MS=$leadLastMs BRANCH58=$($guardRows.Count) PASS=$pass"
    if(-not ($clean -or $preArmReject)){throw "Unsafe or unknown cleanup at $label; no next trial"}
    if(-not $pass){
     AssertIdentity $newSys $newInfHash ("AfterFailed_"+$label)
     $null=Probe ("AfterFailed_"+$label+"_Endpoint")
    }
    if($pass){++$script:completed;$script:passedSeconds+=$seconds}

 }
 AssertIdentity $newSys $newInfHash 'BeforeA'
 Save-UsageContext 'BeforeA'
 foreach($frames in $framePlan){Invoke-NormalTrial ('A_'+$frames) 48000 16 16 1 $durationPlan[0] $frames}
 AssertIdentity $newSys $newInfHash 'AfterA'

 Save-UsageContext 'AfterA'
 if($attempted -ne 1){throw 'HOLD: A52 comparison not attempted exactly once'}
 $phase='COMPARISON_COMPLETE_STAGE_HOLD'
 $stopReason='OUTSIDE_APPROVED_COMPARISON: other modes/formats/controls and integrated approval remain HOLD'
 $collectionState='COLLECTED_REVIEW_PENDING'
 $code=0 # Evidence collected only; not adoption.
}catch{
  $stopReason=$_.Exception.Message
 $collectionState='INCOMPLETE_HOLD'
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 if($suppClock){$suppClock.Stop()}
 if($attempted -gt 0 -and -not(Test-Path -LiteralPath (Join-Path $work 'AfterA_Usage.json'))){
  try{Save-UsageContext 'AfterA'}catch{Write-Warning 'AfterA process snapshot unavailable'}
 }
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
   $code=2;$collectionState='RECOVERY_HOLD'
   $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'RecoveryFailure.txt') -Encoding UTF8
   Write-Warning "RECOVERY_HOLD: $($_.Exception.Message); no forced reboot/removal or registry change"
  }
 }
 if($suppClock){$suppClock.Stop()}
  foreach($id in $planIds){
   if(-not $caseResults.ContainsKey($id)){
    $record=@($supplement|Where-Object {$_.ID -ceq $id})
    $result=if($id -ne 'A_52'){'OUT_OF_SCOPE_HOLD'}else{'NOT_RUN_HOLD'}
    $caseResults[$id]=[pscustomobject]@{ID=$id;Result=$result;Reason=$(if($id -ne 'A_52'){'Outside approved comparison'}else{$stopReason});CleanupConfirmed=$false;PreArmReject=$false}
   }
   if($caseResults[$id].Result -eq 'STARTED_HOLD'){$caseResults[$id].Reason=$stopReason}
   if($id -notlike 'A_*' -and -not @($supplement|Where-Object {$_.ID -ceq $id}).Count){
    $supplement.Add([pscustomobject]@{ID=$id;ElapsedSeconds=0;TotalSeconds=$null;Result=$caseResults[$id].Result})
   }
  }
  $planIds|ForEach-Object {$caseResults[$_]}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'AllCaseResults.csv')

 $supplement|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SupplementResults.csv')
 $manifest=Join-Path $work 'FileHashes.csv'
 $zip=$work+'.zip'
 function Write-FinalEvidence([string]$archiveState){
  @{Stage=$Stage;Phase=$phase;StageState=$stageState;CollectionState=$collectionState;IndependentReview=$reviewSha;RunnerSHA256=(Hash $PSCommandPath);LoadState=$loadState;ExitCode=$code;ArchiveState=$archiveState;PlannedNormal=1;IntegratedPlannedNormal=45;PlannedControls=0;AttemptedNormal=$attempted;PassedNormal=$completed;PassedSignalSeconds=$passedSeconds;ControlsPassed=$controlCount;SupplementSeconds=$(if($suppClock){$suppClock.Elapsed.TotalSeconds}else{0});DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$built;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;BinaryReused=$binaryReused;UserBinaryReused=$binaryReused;DriverBinaryReused=$binaryReused;OriginalArtifactProvenance=$provenance;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;FieldApproval=$true;FieldScope='STAGE1_U01_A52_DRIVER_COMPARISON_ONLY';RefinementDirective=$refinementDirective;Stage2And3Authorized=$false}|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
  Get-ChildItem -LiteralPath $work -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
   [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
  }|Export-Csv -NoTypeInformation -LiteralPath $manifest
 }
 try{
  Write-FinalEvidence 'ARCHIVE_EXPECTED_VERIFY_EXTERNAL_HASH'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
  $zipHash=Hash $zip
  Write-Host "EVIDENCE_ZIP=$zip"
  Write-Host "EVIDENCE_ZIP_SHA256=$zipHash"
 }catch{
  $code=2;$stageState='HOLD';$collectionState='ARCHIVE_HOLD';$archiveError=$_.Exception.Message
  # Raw record must agree with final exit, and manifest must cover revised status.
  # A partial/failed archive must never be advertised as valid.
  $archiveError|Set-Content -LiteralPath (Join-Path $work 'ArchiveFailure.txt') -Encoding UTF8
  Write-FinalEvidence 'ZIP_FAILED_RAW_ONLY'
  Write-Warning "ZIP_FAILED_RAW_RETAINED=$work : $archiveError"
 }
 Write-Host "STEP07_A52_COMPARISON_EXIT=$code STAGE=$Stage NORMAL=$completed/1 CONTROLS=$controlCount STATE=$stageState COLLECTION=$collectionState RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
