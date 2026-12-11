# Stage2 only; autonomous implementation authority, independent verification pending.
[CmdletBinding()]
param([ValidateSet(2)][int]$Stage=2,
 [Parameter(Mandatory=$true)][string]$ExpectedRunnerSHA256,
 [string]$UsageNote,
 [switch]$ConfirmIsolatedTestHostAndRecovery,[switch]$ConfirmExistingLabSignerAndDriverUpdate)
$ErrorActionPreference='Stop'
$authority='1c5fe8eff69273a3ba6c9fd35fc7a6652afbc68e'
$refinementDirective='6e195201c796042595d4826bf9db7bd580f0ef5d'
if($Stage -ne 2 -or $ExpectedRunnerSHA256 -notmatch '^[0-9a-fA-F]{64}$' -or
 (Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256).Hash -ine $ExpectedRunnerSHA256){throw 'HOLD: Stage2 and pinned runner required'}
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$inspectionHash='8234C55EA4DE3119D1569E7DBCCEED6203EBA451267DA4FDE334ADF3815856C3'
$inspectionRoot=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$matchesFound=@(Get-ChildItem -LiteralPath $inspectionRoot -Directory -Filter 'StabilityRecoveryInspect_*'|ForEach-Object {
 $f=Join-Path $_.FullName 'RecoveryInspection.json'
 if((Test-Path -LiteralPath $f -PathType Leaf) -and (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -ieq $inspectionHash){$f}
})
if($matchesFound.Count -ne 1){throw 'HOLD: exact original recovery inspection required'}
$RecoveryInspectionFile=$matchesFound[0]
$inspection=Get-Content -LiteralPath $RecoveryInspectionFile -Raw|ConvertFrom-Json
if($inspection.Error -or $inspection.DeviceOrTrustChanged -ne $false -or $inspection.LiveEndpointVerified -ne $true -or $inspection.RollbackPackageVerified -ne $true -or
 $inspection.InstalledSysSHA256 -ine '3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E' -or
 $inspection.InstalledInfSHA256 -ine '1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0' -or
 $inspection.Adapter -ine 'ROOT\MEDIA\0002' -or $inspection.PublishedInf -ine 'oem73.inf' -or $inspection.ServiceState -ne 'Running' -or
 $inspection.LowLoadStatusSHA256 -ine '15D6138388029B7ED82B4A1B5E7AE6814CCAD8B248D32F02E9B67C6C5761112F'){throw 'HOLD: original read-only recovery evidence mismatch'}
$loadDescription='Designer-provided YouTube and web browsing low load; external physical DAC; unrelated to PCM capture'
if(-not $UsageNote){$UsageNote=$loadDescription}
$collectionState='NOT_STARTED_HOLD'
if(-not ($ConfirmIsolatedTestHostAndRecovery -and $ConfirmExistingLabSignerAndDriverUpdate)){throw 'Existing isolated host/recovery and update confirmations required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sourceSha='532154898b0440741345ec999798a68a61e8526c'
$frozenDriver='1cc792f2c234e2e0985143571127f1b17b3d6677'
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
$newSys=$null;$newInfHash=$null;$newCatHash=$null;$compiled=$false;$signed=$false;$userReused=$false;$provenance=$null;$unsignedSys=$null;$driverBuildAttempted=$false;$driverSignAttempted=$false;$driverReused=$false
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf=$null;$restoreCat=$null;$stagedInf=$null;$stagedDir=$null;$recoveryEvidenceHash=$null;$executionRecordHash=$null
$beforeSys=$inspection.InstalledSysSHA256
$beforeInf=$inspection.InstalledInfSHA256
$recoveryExpected='EQUIVALENT_ROLLBACK_FILE_AND_LIVE_ENDPOINT_CONFIRMED'
$ver='10.0.28000.0'
$hardware='ROOT\AudioCodec'
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $root ('STEP07_U01_R2_Stability_S'+$Stage+'_'+$stamp)
New-Item -ItemType Directory -Path $work|Out-Null
Write-Host "RESULT_FOLDER=$work"
$phase='PREFLIGHT';$code=2;$updateAttempted=$false;$recovery='NOT_NEEDED'
$instance=$null;$rollbackReady=$false;$built=$false;$completed=0;$attempted=0
$trials=New-Object 'System.Collections.Generic.List[object]'
$framePlan=@(52,72,480,4800);$durationPlan=@(180);$priorityPlan=@('NORMAL');$loadPlan=@(0)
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
$planIds=@($framePlan|ForEach-Object {"A_$_"})+@($matrix.test_id)+@('C01_RESTART_1','C01_RESTART_2')+@($controls.ID)+@('C02_FULL_EOS','C03_PARTIAL_EOS','C04_ZERO_EOS','C06_INFLIGHT_CANCEL_RACE','C08_POWER_RELEASE','C09_PRIOR_DEFECTS')
$planIds|ForEach-Object {[pscustomobject]@{ID=$_;State='PLANNED'}}|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'PlannedCases.csv')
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
 @{UTC=[DateTime]::UtcNow.ToString('o');Stage=$Stage;OperatorUsageNote=$UsageNote;RelevantProcessSnapshot=$observed;Evidence='Process snapshot and operator note; actual external playback/routing not independently observed; no unloaded or controlled load claim; Resources.csv tester counters'}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work ($label+'_Usage.json')) -Encoding UTF8
}
try{
 Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work 'Run_U01_R2_Stability_Long.ps1')
 $tokens=$null;$parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath,[ref]$tokens,[ref]$parseErrors)
 @{UTC=[DateTime]::UtcNow.ToString('o');PSVersion=$PSVersionTable.PSVersion.ToString();ParserErrorCount=@($parseErrors).Count;RunnerSHA256=(Hash $PSCommandPath);ImplementationAuthority=$authority;IndependentVerificationPending=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'ParserPreflight.json') -Encoding UTF8
 if(@($parseErrors).Count -ne 0){throw 'PowerShell parser errors; no build/install/run'}
 $collectionState='IN_PROGRESS'
 $loadState='DESIGNER_LOW_LOAD_DECLARED_REVIEW_PENDING'
 Copy-Item -LiteralPath $RecoveryInspectionFile -Destination (Join-Path $work 'OriginalRecoveryInspection.json')
 if((Hash (Join-Path $work 'OriginalRecoveryInspection.json')) -ine $inspectionHash){throw 'Recovery inspection changed during copy'}
 Save-UsageContext 'Preflight'
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'AvailableFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required for raw trace evidence (conservative proposal, not measured bound)'}
 $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
 $sign=Join-Path $kits "bin\$ver\x64\signtool.exe"
 $devcon=Join-Path $kits "Tools\$ver\x64\devcon.exe"
 foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb")){throw 'Existing lab signer/trust insufficient; no trust change'}
 $boot=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
 $instance=OneAdapter
 if($instance -ine $inspection.Adapter -or (Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Reviewed adapter or published INF changed'}
 AssertIdentity $beforeSys $beforeInf 'Before'
 $priorRun=Join-Path $root 'STEP07_HQ02B_FrameScreen_20261211-151508_cc2e11f5'
 $buildIdentity=Join-Path $priorRun 'BuildIdentity.json'
 if((Hash $buildIdentity) -ne 'B7A139EF51F8B1CCB21D6221A4374170FA680CA8E8609193BA97B17FD9154F1D'){throw 'Prior build identity changed'}
 Copy-Item -LiteralPath $buildIdentity -Destination (Join-Path $work 'PriorBuildIdentity.json')
 $priorStatus=Join-Path $priorRun 'RunStatus.json'
 if((Hash $priorStatus) -ne '6B5F070ED36C8C15AC8F36BAE7259878C4EC8189D2B1C165A62C81F1EDE32F94'){throw 'Prior HQ02-B result identity mismatch'}
 Copy-Item -LiteralPath $priorStatus -Destination (Join-Path $work 'PriorRunStatus.json')
 $rollbackCopy=Join-Path $work 'Rollback'
 $package=Join-Path $work 'Diagnostic'
 CopyExactPackage (Join-Path $priorRun 'Rollback') (Join-Path $work 'OriginalRollbackEvidence') @($priorSys,$oldInfHash,$oldCatHash)
 $rollbackPreparationError=$null
 try{
 # Existing signed SYS and evidence; only DriverVer version bytes may change.
 $lab=Join-Path $root 'U01_R2_Stability_LabRecovery_20261212-014321_b7d211d4\Rollback'
 $labEvidence=Join-Path $lab 'RollbackEquivalenceEvidence.json'
 if((Hash $labEvidence) -ine 'D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37' -or
    (Hash (Join-Path $lab 'AudioCodec.sys')) -ine $restoreSys -or
    (Hash (Join-Path $lab 'AudioCodec.inf')) -ine $oldInfHash -or
    (Hash (Join-Path $lab 'AudioCodec.cat')) -ine '5B386D25B05FD757404CBF031D32D8DFF230FEE260BDA0DD4DFF3666088BC1C1'){throw 'Existing signed rollback identity mismatch'}
 Copy-Item -LiteralPath $labEvidence -Destination (Join-Path $work 'PriorRollbackEquivalenceEvidence.json')
 $oldEvidence=Get-Content -LiteralPath $labEvidence -Raw|ConvertFrom-Json
 if($oldEvidence.StrippedSysExact -ne $true -or $oldEvidence.OriginalStrippedSysSHA256 -ine '3FCC6528B7873A5D1EF8CA4DD76305CF4DCBE04DC8769D59CE7818FF4C4DDEE2' -or
    $oldEvidence.RollbackStrippedSysSHA256 -ine $oldEvidence.OriginalStrippedSysSHA256 -or $oldEvidence.SignerThumbprint -ine $thumb){throw 'Prior SYS equivalence mismatch'}
 New-Item -ItemType Directory -Path $rollbackCopy|Out-Null
 $rollbackSysFile=Join-Path $rollbackCopy 'AudioCodec.sys'
 $rollbackInfFile=Join-Path $rollbackCopy 'AudioCodec.inf'
 $rollbackCatFile=Join-Path $rollbackCopy 'AudioCodec.cat'
 Copy-Item -LiteralPath (Join-Path $lab 'AudioCodec.sys') -Destination $rollbackSysFile
 $origInfFile=Join-Path $lab 'AudioCodec.inf'
 $raw=[IO.File]::ReadAllBytes($origInfFile)
 $encoding=[Text.Encoding]::GetEncoding(28591)
 if($raw.Length -ge 2 -and $raw[0] -eq 255 -and $raw[1] -eq 254){$encoding=[Text.Encoding]::Unicode}
 elseif($raw.Length -ge 2 -and $raw[0] -eq 254 -and $raw[1] -eq 255){$encoding=[Text.Encoding]::BigEndianUnicode}
 elseif($raw -contains 0){throw 'Unknown INF byte encoding'}
 $infText=$encoding.GetString($raw)
 if([Convert]::ToBase64String($encoding.GetBytes($infText)) -cne [Convert]::ToBase64String($raw)){throw 'INF encoding roundtrip not exact'}
 $verPattern='(?im)^[ \t]*DriverVer[ \t]*=[ \t]*(?<date>\d{1,2}/\d{1,2}/\d{4})[ \t]*,[ \t]*(?<version>\d+\.\d+\.\d+\.\d+)[ \t]*(?=\r?$)'
 $vm=[regex]::Matches($infText,$verPattern)
 if($vm.Count -ne 1){throw 'Expected exactly one original DriverVer'}
 $storeRoot=Join-Path $env:windir 'System32\DriverStore\FileRepository'
 $usedVersions=@(Get-ChildItem -LiteralPath $storeRoot -Directory -Filter 'audiocodec.inf_*'|ForEach-Object {
  $f=Join-Path $_.FullName 'AudioCodec.inf'
  $m=[regex]::Matches((Get-Content -LiteralPath $f -Raw),$verPattern)
  if($m.Count -ne 1){throw "Cannot establish noncolliding DriverVer: $($_.Name)"}
  ([version]$m[0].Groups['version'].Value).ToString()
 })
 $newVersion=$null
 for($i=1;$i -lt 65535;$i++){if($usedVersions -notcontains "0.0.0.$i"){$newVersion="0.0.0.$i";break}}
 if(-not $newVersion){throw 'No unused rollback DriverVer available'}
 $vg=$vm[0].Groups['version']
 $newText=$infText.Substring(0,$vg.Index)+$newVersion+$infText.Substring($vg.Index+$vg.Length)
 [IO.File]::WriteAllBytes($rollbackInfFile,$encoding.GetBytes($newText))
 $written=$encoding.GetString([IO.File]::ReadAllBytes($rollbackInfFile))
 $newMatch=[regex]::Matches($written,$verPattern)
 if($newMatch.Count -ne 1 -or $newMatch[0].Groups['version'].Value -cne $newVersion){throw 'Rollback DriverVer verification failed'}
 $ng=$newMatch[0].Groups['version']
 $restoredText=$written.Substring(0,$ng.Index)+$vg.Value+$written.Substring($ng.Index+$ng.Length)
 if([Convert]::ToBase64String($encoding.GetBytes($restoredText)) -cne [Convert]::ToBase64String($raw)){throw 'Rollback INF differs outside DriverVer version bytes'}
 $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
 if(-not $inf2cat){throw 'Existing Inf2Cat unavailable'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer margin exhausted before rollback CAT'}
 Checked $inf2cat @("/driver:$rollbackCopy",'/os:10_25H2_X64','/uselocaltime') (Join-Path $work 'Rollback_Inf2Cat.log')
 Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,$rollbackCatFile) (Join-Path $work 'Rollback_SignCat.log')
 if((Hash $rollbackSysFile) -ine $restoreSys -or (Hash $origInfFile) -ine $oldInfHash){throw 'Rollback SYS or original INF changed'}
 $restoreInf=Hash $rollbackInfFile;$restoreCat=Hash $rollbackCatFile
 if($restoreInf -ieq $oldInfHash){throw 'Rollback INF not distinct'}
 $rollbackProof=[ordered]@{Authority=$authority;Candidate=$sourceSha;OriginalSys=$priorSys;OriginalInf=$oldInfHash;OriginalCat=$oldCatHash;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;OriginalDriverVer=$vm[0].Value;NewDriverVer=$newMatch[0].Value;DriverVerOnlyByteExact=$true;PreviousEvidenceSHA256=(Hash $labEvidence);OriginalStrippedSysSHA256=$oldEvidence.OriginalStrippedSysSHA256;RollbackStrippedSysSHA256=$oldEvidence.RollbackStrippedSysSHA256;SignedSysReusedExact=$true;SignerThumbprint=$thumb;RecoveryRuntimeVerified=$false}
 PackageVerify $rollbackCopy 'Rollback'
 foreach($ext in @('sys','cat')){
  $sig=Get-AuthenticodeSignature -LiteralPath (Join-Path $rollbackCopy ('AudioCodec.'+$ext))
  if($sig.Status -ne 'Valid' -or -not $sig.SignerCertificate -or $sig.SignerCertificate.Thumbprint -ine $thumb -or (Get-Date).AddMinutes(60) -ge $sig.SignerCertificate.NotAfter){throw 'REVIEW HOLD: rollback signer/validity mismatch before build'}
 }
 $rollbackProof.PackageSignatureAndCatalogVerified=$true
 $rollbackProof|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $work 'RollbackEquivalenceEvidence.json') -Encoding UTF8
 $recoveryEvidenceHash=Hash (Join-Path $work 'RollbackEquivalenceEvidence.json')
 }catch{
  $rollbackPreparationError=$_.Exception.Message
  $rollbackPreparationError|Set-Content -LiteralPath (Join-Path $work 'RollbackPreparationFailure.txt') -Encoding UTF8
  Write-Warning 'Rollback preparation HOLD; continue candidate build, no installation'
 }
 $r5Package=Join-Path $priorRun 'Diagnostic'
 if((Hash (Join-Path $r5Package 'AudioCodec.sys')) -ne $baselineDiagnosticSys -or (Hash (Join-Path $r5Package 'AudioCodec.inf')) -ne $r5InfHash -or (Hash (Join-Path $r5Package 'AudioCodec.cat')) -ne $r5CatHash){throw 'Frozen HQ02-B package identity changed'}
 $phase='LONG_REUSE_PROVENANCE'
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
 $origin=OpenVerifiedRun 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0' 380663693 '8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB' 994 'R2'
 $originDir=$origin.Directory
 $pinned=@{
  'BuildIdentity.json'='6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D'
  'RunStatus.json'='519ABBF727D8C07F9E40E89FE34CFA5AA2FE79F58214DC17F348C5C7B639CC26'
  'FileHashes.csv'='ED184C49907DD443B4550B768E8812B5C7A5258F7A7C59B42BD1A5FD36E63849'
  'SourceBlobs.csv'='70AAF86E07484611027E19BA0C0F2EE48D470505B6880C12267803D0A601D9C2'
  'TesterSourceBlobs.csv'='75F8D91E92227537F6188AF97FD00390F58D1BB780774BEB8C0431B9D5A18EDC'
  'TesterReuseProvenance.json'='0B3E4B49394DDAF0D5C7F208357DC5EEBD4029D88A08B74F1371FBF7012CD1DD'
  'Trials.csv'='0293E7BD66965EEF402DB91FF8D1B80E7927D35776A2EBD390F2200474162CE0'
  'Run_Integrated_U01_R2.ps1'='B9171347E610436640CE7E6CB04B52444836F32F1585FE15404219A5A315E9A6'
 }
 foreach($name in $pinned.Keys){
  if((Hash (Join-Path $originDir $name)) -cne $pinned[$name]){throw "Original R2 identity mismatch: $name"}
 }
 $bi=Get-Content -LiteralPath (Join-Path $originDir 'BuildIdentity.json') -Raw|ConvertFrom-Json
 $st=Get-Content -LiteralPath (Join-Path $originDir 'RunStatus.json') -Raw|ConvertFrom-Json
 $expectedSys='7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E'
 $expectedInf='9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304'
 $expectedCat='C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D'
 $expectedTester='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
 foreach($id in @($bi,$st)){
  if($id.DiagnosticSource -cne $frozenDriver -or $id.TesterSource -cne $testerSource -or
     $id.SignedSysSHA256 -cne $expectedSys -or $id.InfSHA256 -cne $expectedInf -or $id.CatSHA256 -cne $expectedCat -or $id.TesterSHA256 -cne $expectedTester -or
     $id.RunnerSHA256 -cne $pinned['Run_Integrated_U01_R2.ps1'] -or $id.IndependentReview -cne '20fe91aa554c7564d757d2dc39cc5b0525cef2e5' -or
     $id.UserBuildPerformed -ne $false -or $id.UserBinaryReused -ne $true -or $id.DriverBuildPerformed -ne $true -or $id.DriverSigningPerformed -ne $true){throw 'Original R2 build identity mismatch'}
 }
 if($st.Stage -ne 1 -or $st.ExitCode -ne 0 -or $st.StageState -cne 'HOLD' -or $st.CollectionState -cne 'COLLECTED_REVIEW_PENDING' -or
    $st.AttemptedNormal -ne 45 -or $st.PassedNormal -ne 45 -or $st.ControlsPassed -ne 3 -or $st.PassedSignalSeconds -ne 363 -or
    $st.IntegratedApproval -ne $false -or $st.Stage2And3Authorized -ne $false -or
    $st.Recovery -cne 'ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED'){throw 'Original R2 status mismatch'}
 $expectedMap=@'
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
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,65bc9dbd8e0b8dd21dae006647834a20384e57d1,72687caad42fb6980bbd19eb1e9237b4088641b8
product/e02/audio/Acx/Samples/Common/StreamEngine.h,b05501b05ee8c9c7bc64ed0639991cecdb9b12b7,15280ded54dece7d834ba374558be8cbf8e0f037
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
 AssertSourceMap $originDir $expectedMap 'R2'
 $testerRows=@(Import-Csv -LiteralPath (Join-Path $originDir 'TesterSourceBlobs.csv'))
 $testerExpected=@(
  @{Path='product/e02/tools/PcmStep04Test.cpp';Blob='39020080957d44d3c49fd900e399be376ce4ba6b'},
  @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed'},
  @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4'}
 )
 if($testerRows.Count -ne 3){throw 'Tester source map count mismatch'}
 foreach($f in $testerExpected){
  $match=@($testerRows|Where-Object {$_.Path -ceq $f.Path})
  if($match.Count -ne 1 -or $match[0].Blob -cne $f.Blob){throw "Tester source mismatch: $($f.Path)"}
 }
 $oldRollback=Join-Path $originDir 'Rollback'
 if((Hash (Join-Path $oldRollback 'AudioCodec.sys')) -cne $priorSys -or (Hash (Join-Path $oldRollback 'AudioCodec.inf')) -cne $oldInfHash -or (Hash (Join-Path $oldRollback 'AudioCodec.cat')) -cne $oldCatHash){throw 'Original R2 rollback identity mismatch'}
 $exe=Join-Path $work 'PcmStep04Test.exe'
 Copy-Item -LiteralPath (Join-Path $originDir 'PcmStep04Test.exe') -Destination $exe
 $testerHash=Hash $exe
 if($testerHash -cne $expectedTester){throw 'Original R2 tester bytes mismatch'}
 $userReused=$true
 foreach($file in @('BuildIdentity.json','RunStatus.json','FileHashes.csv','TesterReuseProvenance.json','Trials.csv','SourceBlobs.csv')){
  Copy-Item -LiteralPath (Join-Path $originDir $file) -Destination (Join-Path $work ('Original60s_'+$file))
 }
 Copy-Item -LiteralPath (Join-Path $originDir 'TesterSourceBlobs.csv') -Destination (Join-Path $work 'TesterSourceBlobs.csv')
 $map=@($expectedMap|ConvertFrom-Csv|ForEach-Object {
  [pscustomobject]@{Path=$_.Path;Frozen=$_.Diagnostic;Candidate=$(if($_.Path -ceq 'product/e02/audio/Acx/Samples/Common/StreamEngine.cpp'){'0d9ac082b1f423bf974d8fad19a197d6c6d15817'}else{$_.Diagnostic})}
 })
 $map|Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'SourceBlobs.csv')
 $provenance=[ordered]@{OriginalRun=$origin.OriginalRun;OriginalManifestSHA256=$origin.ManifestSHA256;OriginalManifestFilesVerified=$origin.ManifestFilesVerified;OriginalPinnedHashes=$pinned;FrozenDriver=$frozenDriver;DriverSource=$sourceSha;TesterSource=$testerSource;DriverSourceMapFilesVerified=44;TesterSourceMapFilesVerified=3;ImplementationAuthority=$authority;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);RollbackEvidenceSHA256=$recoveryEvidenceHash;OriginalRollbackSys=$priorSys;OriginalRollbackInf=$oldInfHash;OriginalRollbackCat=$oldCatHash;PreparedRollbackSys=$restoreSys;PreparedRollbackInf=$restoreInf;PreparedRollbackCat=$restoreCat;Signer=$thumb}
 $provenance|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'LongReuseProvenance.json') -Encoding UTF8
 $buildRoot=$null;$buildLogHash=$null;$buildBinLogHash=$null
 $approvalMarker=Join-Path $root ('U01_R2_Stability_'+$sourceSha+'_S'+$Stage+'.used')
 if(Test-Path -LiteralPath $approvalMarker){throw 'Stage execution already consumed'}
 function Consume-Stage {
  $marker=[IO.File]::Open($approvalMarker,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
  try{$bytes=[Text.Encoding]::UTF8.GetBytes((@{Authority=$authority;Stage=$Stage;UTC=[DateTime]::UtcNow.ToString('o');ResultFolder=$work;RunnerSHA256=(Hash $PSCommandPath)}|ConvertTo-Json));$marker.Write($bytes,0,$bytes.Length)}finally{$marker.Dispose()}
  Copy-Item -LiteralPath $approvalMarker -Destination (Join-Path $work 'SingleExecutionAuthority.json')
 }
 # Stage 2 owns the single candidate build; no Stage 1 marker.
  $phase='CACHE_PREFLIGHT'
 $git=(Get-Command git.exe -ErrorAction Stop).Source
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 unavailable'}
 $msbuild=Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
 $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits "bin\$ver") -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
 foreach($p in @($msbuild,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing build/sign tool unavailable'}}
 $original=Join-Path $bi.BuildRoot 'Source'
 $buildRoot=Join-Path $root ('StabilityBuild_'+$stamp)
 $srcRoot=Join-Path $buildRoot 'Source'
 $origPack=Join-Path $original 'product\e02\audio\Acx\Samples\AudioCodec\Driver\x64\Release\AudioCodec'
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $bi.UnsignedSysSHA256 -or (Hash (Join-Path $origPack 'AudioCodec.inf')) -ne $expectedInf){throw 'Frozen unsigned cache mismatch'}
 foreach($f in $map){
  $actual=& $git hash-object --no-filters (Join-Path $original $f.Path)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Frozen){throw "Frozen cache blob mismatch: $($f.Path)"}
 }
 New-Item -ItemType Directory -Path $srcRoot -Force|Out-Null
 $rc=Logged (Join-Path $env:windir 'System32\robocopy.exe') @($original,$srcRoot,'/E','/COPY:DAT','/DCOPY:DAT','/R:0','/W:0','/XJ','/NFL','/NDL','/NP') (Join-Path $work 'CloneBuildTree.log')
 if($rc -ge 8){throw "Build tree copy failed $rc"}
 foreach($f in $map){
  $dest=Join-Path $srcRoot $f.Path
  $actual=& $git hash-object --no-filters $dest
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Frozen){throw "Clone blob mismatch: $($f.Path)"}
  if($f.Frozen -cne $f.Candidate){Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$sourceSha+"/"+$f.Path) -OutFile $dest}
  $actual=& $git hash-object --no-filters $dest
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Candidate){throw "Candidate blob mismatch: $($f.Path)"}
 }
 $driverDir=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
 if(-not (Get-ChildItem -LiteralPath $driverDir -Recurse -File -Filter '*.tlog'|Select-Object -First 1)){throw 'Incremental tracking cache absent'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before build'}
 Consume-Stage
 $driverDir=Join-Path $srcRoot 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
 $sln=Join-Path $driverDir 'AudioCodec.sln'
 $env:MSBUILDDISABLENODEREUSE='1'
 $driverBuildAttempted=$true
 Checked $msbuild @($sln,'/t:Build','/m','/nr:false','/p:Configuration=Release','/p:Platform=x64',
 '/p:PreferredToolArchitecture=x64',"/p:WindowsTargetPlatformVersion=$ver",'/p:SignMode=Off','/p:EnableInf2cat=false','/p:SdpcmSyntheticTrace=true','/v:minimal',"/flp:logfile=$work\Diagnostic_MSBuild.log;verbosity=detailed","/bl:$work\Diagnostic_MSBuild.binlog") (Join-Path $work 'Diagnostic_Console.log')
 $compiled=$true
 $buildLogHash=Hash (Join-Path $work 'Diagnostic_MSBuild.log');$buildBinLogHash=Hash (Join-Path $work 'Diagnostic_MSBuild.binlog')
 $log=Get-Content -LiteralPath (Join-Path $work 'Diagnostic_MSBuild.log') -Raw
 if($log -notmatch '(?im)CL\.exe[^\r\n]*StreamEngine\.cpp' -or $log -notmatch '(?im)link\.exe[^\r\n]*AudioCodec\.sys'){throw 'Changed TU/link command evidence unavailable'}
 $pack=Join-Path $driverDir 'x64\Release\AudioCodec'
 $unsignedSys=Hash (Join-Path $pack 'AudioCodec.sys')
 if($unsignedSys -eq $bi.UnsignedSysSHA256){throw 'Candidate SYS unchanged; no install'}
 $release=Join-Path $driverDir 'x64\Release'
 $stampedInf=Hash (Join-Path $pack 'AudioCodec.inf')
 if((Hash (Join-Path $release 'AudioCodec.sys')) -ne $unsignedSys -or (Hash (Join-Path $release 'AudioCodec.inf')) -ne $stampedInf){throw 'Link/stamp output and packaged output differ'}
 $oldLines=@(Get-Content -LiteralPath (Join-Path $work 'OriginalRollbackEvidence\AudioCodec.inf'))
 $newLines=@(Get-Content -LiteralPath (Join-Path $pack 'AudioCodec.inf'))
 $oldVer=@($oldLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 $newVer=@($newLines|Where-Object {$_ -match '^\s*DriverVer\s*='})
 if($oldVer.Count -ne 1 -or $newVer.Count -ne 1 -or $newVer[0] -notmatch '^\s*DriverVer\s*=\s*\d{2}/\d{2}/\d{4},\d+\.\d+\.\d+\.\d+\s*$'){throw 'Invalid INF DriverVer stamp'}
 $oldOther=@($oldLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 $newOther=@($newLines|Where-Object {$_ -notmatch '^\s*DriverVer\s*='})
 if($oldOther.Count -ne $newOther.Count -or [string]::Join([Environment]::NewLine,$oldOther) -cne [string]::Join([Environment]::NewLine,$newOther)){throw 'INF differs beyond DriverVer'}
 @{UnsignedSysSHA256=$unsignedSys;InfSHA256=$stampedInf;OriginalDriverVer=$oldVer[0];CandidateDriverVer=$newVer[0];OnlyDriverVerMayDiffer=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'UnsignedBuildIdentity.json') -Encoding UTF8
 AssertSysVersion (Join-Path $pack 'AudioCodec.sys') 'DiagnosticUnsigned'
 foreach($f in $map){
  $actual=& $git hash-object --no-filters (Join-Path $original $f.Path)
  if($LASTEXITCODE -ne 0 -or "$actual".Trim() -cne $f.Frozen){throw 'Frozen cache changed'}
 }
 # Verify original cache still has its exact original files before update.
 if((Hash (Join-Path $origPack 'AudioCodec.sys')) -ne $bi.UnsignedSysSHA256 -or (Hash (Join-Path $origPack 'AudioCodec.inf')) -ne $expectedInf){throw 'Frozen U01-R2 build cache changed; no install'}
 $phase='SIGN'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before sign'}
 $driverSignAttempted=$true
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
 if($newSys -eq $expectedSys -or $newSys -eq $restoreSys){throw 'Candidate signed SYS equals baseline'}





















 AssertSysVersion (Join-Path $package 'AudioCodec.sys') 'DiagnosticSigned'
 @{Stage=$Stage;DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;UnsignedSysSHA256=$unsignedSys;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$false;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$true;DriverBinaryReused=$driverReused;DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;SourceMapSHA256=(Hash (Join-Path $work 'SourceBlobs.csv'));BuildRoot=$buildRoot;BuildLogSHA256=$buildLogHash;BuildBinLogSHA256=$buildBinLogHash;Signer=$thumb;SignerNotAfter=$cert.NotAfter;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;OriginalArtifactProvenance=$provenance;ImplementationAuthority=$authority;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);SyntheticTrace=$true}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'BuildIdentity.json') -Encoding UTF8
 if($rollbackPreparationError){throw "HOLD: candidate built; safe rollback preparation failed: $rollbackPreparationError"}
 $phase='BEFORE_ENDPOINT'
 $beforeEndpoint=Probe 'BeforeEndpoint'
 if($beforeEndpoint.EndpointId -ine $inspection.EndpointId){throw 'Original endpoint changed'}
 if($newInfHash -ieq $restoreInf){throw 'Candidate and rollback INF identity collision'}
 $phase='ROLLBACK_STAGE_ONLY'
 AssertIdentity $beforeSys $beforeInf 'BeforeStaging'
 # Staging only, with no /install or device update.
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer margin exhausted before staging'}
 Checked (Join-Path $env:windir 'System32\pnputil.exe') @('/add-driver',$rollbackInfFile) (Join-Path $work 'Rollback_StageOnly.log')
 $staged=@(Get-WindowsDriver -Online -All | Where-Object {
  $_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and
  (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and
  (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -ieq $restoreInf
 })
 if($staged.Count -ne 1){throw 'HOLD: unique exact staged rollback INF not found'}
 $stagedInf=[string]$staged[0].Driver;$stagedDir=Split-Path -Parent $staged[0].OriginalFileName
 function AssertStagedRollback {
  if($stagedInf -notmatch '^oem[0-9]+\.inf$' -or (Hash (Join-Path "$env:windir\INF" $stagedInf)) -ine $restoreInf -or
     (Hash (Join-Path $stagedDir 'AudioCodec.inf')) -ine $restoreInf -or
     (Hash (Join-Path $stagedDir 'AudioCodec.sys')) -ine $restoreSys -or
     (Hash (Join-Path $stagedDir 'AudioCodec.cat')) -ine $restoreCat){throw 'Exact staged rollback identity lost'}
 }
 AssertStagedRollback
 AssertIdentity $beforeSys $beforeInf 'AfterStaging'
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Binding changed during staging-only'}
 $afterStaging=Probe 'AfterStagingEndpoint'
 if($afterStaging.EndpointId -ine $beforeEndpoint.EndpointId){throw 'Endpoint changed during staging-only'}
 $staging=[ordered]@{Authority=$authority;PublishedInf=$stagedInf;StoreDirectory=$stagedDir;Sys=$restoreSys;Inf=$restoreInf;Cat=$restoreCat;BindingUnchanged=$true;EndpointUnchanged=$true;StagingOnly=$true;RecoveryRuntimeVerified=$false}
 $staging|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'RollbackStagingEvidence.json') -Encoding UTF8
 $execution=[ordered]@{ImplementationAuthority=$authority;Stage=2;Stage1Disposition='SKIPPED_BY_DESIGNER';Stage3Authorized=$false;Candidate=$sourceSha;RunnerSHA256=(Hash $PSCommandPath);OriginalInspectionSHA256=$inspectionHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;StagingEvidenceSHA256=(Hash (Join-Path $work 'RollbackStagingEvidence.json'));RollbackPublishedInf=$stagedInf;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;Signer=$thumb;CandidateSys=$newSys;CandidateInf=$newInfHash;CandidateCat=$newCatHash;TesterSHA256=$testerHash;BeforeSys=$beforeSys;BeforeInf=$beforeInf;SelfChecked=$true;IndependentVerificationPending=$true}
 $execution|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'Stage2ExecutionIdentity.json') -Encoding UTF8
 $executionRecordHash=Hash (Join-Path $work 'Stage2ExecutionIdentity.json')
 $rollbackReady=$true
 $os=Get-CimInstance Win32_OperatingSystem
 $cpu=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors)
 $plan=(& powercfg.exe /getactivescheme|Out-String).Trim()
 @{OSBuild=$os.BuildNumber;CPU=$cpu;PowerPlan=$plan;Stage=$Stage;FramePlan=$framePlan;Mode='exclusive/event';SecondsPerStage=$durationPlan;SupplementMaxSeconds=180;PlannedNormal=45;PlannedSignalSeconds=843;MinimumDeclaredHns=10000;PayloadCapBytes=307200;RetainedOutputCapBytes=2458368;ReceiverCredits=7;ReceiverMMCSS='Pro Audio';ReceiverPriority='NORMAL';LoadThreads=0;SyntheticDiagnostic=$true;Load=$loadDescription;FieldApproval=$true;FieldScope='STABILITY_U01_R2_LONG_EVIDENCE_ONLY';RefinementDirective=$refinementDirective;ImplementationAuthority=$authority;IndependentVerificationPending=$true;OriginalArtifactProvenance=$provenance}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'Context.json') -Encoding UTF8
 # Identical collection in each stage; separate approved scope checked above.
 $phase='UPDATE'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer validity margin exhausted before update; no update'}
 foreach($pkg in @($package,$rollbackCopy)){
  foreach($ext in @('sys','cat')){
   $signature=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ("AudioCodec."+$ext))
   if(-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ine $thumb -or
      (Get-Date).AddMinutes(60) -ge $signature.SignerCertificate.NotAfter){throw "Package $ext signer identity/validity mismatch before update"}
  }
 }
 if((Hash $exe) -cne $testerHash -or -not $userReused -or -not $compiled -or -not $signed -or $driverReused){throw 'Candidate binary identity lost before update'}
 if((Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Reused driver package changed before update'}
 $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($work))
 $drive.AvailableFreeSpace|Set-Content -LiteralPath (Join-Path $work 'PreUpdateFreeBytes.txt') -Encoding ASCII
 if($drive.AvailableFreeSpace -lt 12GB){throw 'At least 12 GiB free required before long collection'}
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing signer/trust gate failed immediately before update'}
 AssertIdentity $beforeSys $beforeInf 'PreUpdate'
 @{State='UPDATE_ABOUT_TO_BE_ATTEMPTED';Adapter=$instance;RollbackPackage=$rollbackCopy;BeforeSys=$beforeSys;BeforeInf=$beforeInf;OriginalSys=$priorSys;OriginalInf=$oldInfHash;OriginalCat=$oldCatHash;RestoreSys=$restoreSys;RestoreInf=$restoreInf;RestoreCat=$restoreCat;RollbackPublishedInf=$stagedInf;OriginalEndpoint=$beforeEndpoint;Devcon=$devcon}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work 'RecoveryPlan.json') -Encoding UTF8
 if(-not (Test-Path -LiteralPath (Join-Path $work 'SingleExecutionAuthority.json'))){throw 'Stage marker missing'}
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $restoreCat){throw 'Recovery package changed before update'}
 AssertStagedRollback
 if((Hash (Join-Path $work 'Stage2ExecutionIdentity.json')) -ine $executionRecordHash -or
    (Hash (Join-Path $work 'RollbackEquivalenceEvidence.json')) -ine $recoveryEvidenceHash -or
    (Hash (Join-Path $work 'RollbackStagingEvidence.json')) -ine $execution.StagingEvidenceSHA256){throw 'Pinned execution evidence changed'}
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $inspection.PublishedInf){throw 'Pre-update binding changed'}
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
      $goalExceeded=@();$r2Exceeded=@();$ultraMetricsValid=$true
      for($k=0;$k -lt $metricNames.Count;$k++){
       $v=0.0
       if(-not [double]::TryParse([string]$observed[$k],[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$v) -or [double]::IsNaN($v) -or [double]::IsInfinity($v)){$ultraMetricsValid=$false;continue}
       if($k -eq 11){$v=[math]::Abs($v)}
       if($v -lt 0){$ultraMetricsValid=$false;continue}
       if($v -gt $goalLimits[$k]){$goalExceeded+=$metricNames[$k]}
       if($v -gt $r2Limits[$k]){$r2Exceeded+=$metricNames[$k]}
      }
      if(-not $integrity){$goalExceeded+='INTEGRITY';$r2Exceeded+='INTEGRITY'}
      if(-not $continuity){$goalExceeded+='CONTINUITY';$r2Exceeded+='CONTINUITY'}
      $ultraGoalExceeded=$goalExceeded -join '|';$ultraR2Exceeded=$r2Exceeded -join '|'
      if($ultraMetricsValid){
       $prefix=if($seconds -lt 60){'SHORT_OBSERVATION_'}else{'LONG_OBSERVATION_'}
       $ultraGoal=$prefix+$(if($goalExceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
       $ultraR2=$prefix+$(if($r2Exceeded.Count){'EXCEEDED'}else{'WITHIN_REVIEW_PENDING'})
      }
     }
    }
    $regression='NOT_APPLICABLE';$regressionDetails=''
    if($false -and $label -like 'A_*'){ # Keep the legacy comparison path inactive as in Stage1/2; compare after collection.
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

 $suppClock=[Diagnostics.Stopwatch]::StartNew()
 function AssertSupplementBudget([int]$reserve){
  if($suppClock.Elapsed.TotalSeconds+$reserve -gt 180){throw 'HOLD: supplemental deadline; no new scenario; safe recovery'}
 }
 foreach($case in $matrix){
   AssertSupplementBudget ([int]$case.seconds)
   if($suppClock.Elapsed.TotalSeconds+$remainingSignal -gt 180){throw 'HOLD: remaining mandatory signal alone exceeds supplemental budget'}
  $sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL'
  try{
   Invoke-NormalTrial $case.test_id ([int]$case.rate_hz) ([int]$case.container_bits) ([int]$case.valid_bits) ([int]$case.encoding) ([int]$case.seconds) ([int]$case.target_frames)
   if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome=$caseResults[$case.test_id].Result
    $remainingSignal-=[int]$case.seconds
  }finally{$supplement.Add([pscustomobject]@{ID=$case.test_id;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome})}
 }
  # Same condition repeated using existing tester, new session and zero sequence checks.
  foreach($id in @('C01_RESTART_1','C01_RESTART_2')){
   AssertSupplementBudget 3
   if($suppClock.Elapsed.TotalSeconds+$remainingSignal -gt 180){throw 'HOLD: remaining mandatory signal exceeds supplemental budget'}
   $sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL'
   try{
    Invoke-NormalTrial $id 48000 16 16 1 3 72
    if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome=$caseResults[$id].Result;$remainingSignal-=3
   }finally{$supplement.Add([pscustomobject]@{ID=$id;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome})}
  }

 foreach($control in $controls){
  AssertSupplementBudget 1
  $phase=$control.ID;$sw=[Diagnostics.Stopwatch]::StartNew();$outcome='HOLD_OR_FAIL';$controlStartUtc=[DateTime]::UtcNow.ToString('o')
   $caseResults[$phase]=[pscustomobject]@{ID=$phase;Result='STARTED_HOLD';Reason='Completion evidence not yet recorded';CleanupConfirmed=$false;PreArmReject=$false}
  try{
   if((Hash $exe) -ne $testerHash){throw 'Tester bytes changed'}
   $dir=Join-Path $work $phase
   $rc=Logged $exe @($dir,$control.Arg,$instance) (Join-Path $work ($phase+'_Console.log'))
   if($rc -ne 0 -or -not ((Get-Content -LiteralPath (Join-Path $dir $control.File)) -ccontains $control.Gate)){throw 'Control evidence missing or failed'}
   if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: safe completion exceeded supplemental budget'}
    $outcome='CONTROL_SCREEN_OK';++$controlCount
    $caseResults[$phase]=[pscustomobject]@{ID=$phase;Result=$outcome;Reason='Existing direct control gate; independent review pending';CleanupConfirmed=$true;PreArmReject=$false}
  }finally{$supplement.Add([pscustomobject]@{ID=$phase;ElapsedSeconds=$sw.Elapsed.TotalSeconds;TotalSeconds=$suppClock.Elapsed.TotalSeconds;Result=$outcome});[pscustomobject]@{ID=$phase;StartUtc=$controlStartUtc;EndUtc=[DateTime]::UtcNow.ToString('o')}|Export-Csv -Append -NoTypeInformation -LiteralPath (Join-Path $work 'ControlIntervals.csv')}
 }
 AssertIdentity $newSys $newInfHash 'AfterSupplement'
 Save-UsageContext 'AfterSupplement'
 $suppClock.Stop()
 if($suppClock.Elapsed.TotalSeconds -gt 180){throw 'HOLD: supplemental deadline exceeded including final evidence checks'}
 if($attempted -ne 45 -or $controlCount -ne 3){throw 'HOLD: approved collection incomplete'}
 $phase='COLLECTION_COMPLETE_STAGE_HOLD'
 $stopReason='OUTSIDE_APPROVED_COLLECTION: actual EOS/in-flight race/power/release/prior defect closure and historical raw review remain HOLD'
 $collectionState='COLLECTED_REVIEW_PENDING'
 $code=0 # Collection finished, not STEP PASS, not adoption.

}catch{
  $stopReason=$_.Exception.Message
 $collectionState='INCOMPLETE_HOLD'
 $_.Exception.Message|Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 Write-Warning "$phase : $($_.Exception.Message)"
 $code=2
}finally{
 if($suppClock){$suppClock.Stop()}
 if($attempted -gt 0){try{Save-UsageContext 'FinalTrialState'}catch{Write-Warning 'Final usage snapshot unavailable'}}
 if($updateAttempted){
  try{
   if(-not $rollbackReady -or (OneAdapter) -ine $instance){throw 'Recovery adapter ownership unconfirmed'}
    AssertStagedRollback
    if((Get-Date) -ge $cert.NotAfter -or (Get-Date) -lt $cert.NotBefore -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Rollback signer expired or trust unavailable'}
   if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -ne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -ne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -ne $restoreCat){throw 'Recovery package changed'}
   $already=$false
   try{AssertIdentity $restoreSys $restoreInf 'AlreadyReviewedRollback';$already=$true}catch{}
   if(-not $already){
    Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work 'Restore.log')
    WaitIdentity $restoreSys $restoreInf 'Restored'
   }
   AssertIdentity $restoreSys $restoreInf 'FinalPreparedRollback'
    AssertStagedRollback
    if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw 'Restored published INF differs from exact staged rollback'}
   $recovery='DRIVER_FILE_RESTORED_ENDPOINT_HOLD'
   if((Hash $exe) -ne $testerHash){throw 'Endpoint probe binary changed'}
    $restoredEndpoint=Probe 'RestoredEndpoint'
    if($restoredEndpoint.EndpointId -ine $beforeEndpoint.EndpointId){throw 'Restored endpoint identity differs'}
    $recovery=$recoveryExpected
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
    $result=if($record.Count){$record[0].Result}else{'NOT_RUN_HOLD'}
    $caseResults[$id]=[pscustomobject]@{ID=$id;Result=$result;Reason=$stopReason;CleanupConfirmed=$false;PreArmReject=$false}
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
  @{Stage=$Stage;Phase=$phase;StageState=$stageState;CollectionState=$collectionState;ImplementationAuthority=$authority;IndependentVerificationPending=$true;RunnerSHA256=(Hash $PSCommandPath);LoadState=$loadState;ExitCode=$code;ArchiveState=$archiveState;PlannedNormal=45;LongSeconds=180;SupplementMaxSeconds=180;PlannedSignalSeconds=843;AttemptedNormal=$attempted;PassedNormal=$completed;PassedSignalSeconds=$passedSeconds;ControlsPassed=$controlCount;SupplementSeconds=$(if($suppClock){$suppClock.Elapsed.TotalSeconds}else{0});DiagnosticSource=$sourceSha;TesterSource=$testerSource;TesterSHA256=$testerHash;SignedSysSHA256=$newSys;InfSHA256=$newInfHash;CatSHA256=$newCatHash;UserBuildPerformed=$built;DriverBuildPerformed=$compiled;DriverSigningPerformed=$signed;UserBinaryReused=$userReused;DriverBinaryReused=$driverReused;BinaryReused=($userReused -and $driverReused);DriverBuildAttempted=$driverBuildAttempted;DriverSigningAttempted=$driverSignAttempted;UnsignedSysSHA256=$unsignedSys;OriginalArtifactProvenance=$provenance;UpdateAttempted=$updateAttempted;Recovery=$recovery;DiagnosticOnly=$true;IntegratedApproval=$false;FieldApproval=$true;FieldScope='STABILITY_U01_R2_LONG_EVIDENCE_ONLY';RefinementDirective=$refinementDirective;Stage1Disposition='SKIPPED_BY_DESIGNER';Stage2Authorized=$true;Stage3Authorized=$false;Stage2And3Authorized=$false;RollbackSys=$restoreSys;RollbackInf=$restoreInf;RollbackCat=$restoreCat;RollbackPublishedInf=$stagedInf;ExecutionRecordSHA256=$executionRecordHash;RollbackEvidenceSHA256=$recoveryEvidenceHash;Signer=$thumb}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath (Join-Path $work 'RunStatus.json') -Encoding UTF8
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
 Write-Host "STEP07_INTEGRATED_EXIT=$code STAGE=$Stage NORMAL=$completed/45 CONTROLS=$controlCount STATE=$stageState COLLECTION=$collectionState RECOVERY=$recovery"
 Write-Host "RESULT_FOLDER=$work"
}
exit $code
