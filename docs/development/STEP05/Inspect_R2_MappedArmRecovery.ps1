# Read-only recovery inspection; no device, driver store, routing, registry or trust changes.
# Reuse the existing frozen tester's --identify-only topology probe.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$prior=Join-Path $root 'STEP07_U01_R2_Stability_S2_20261212-030647_8211bdaa'
$work=Join-Path $root ('MappedArmRecoveryInspect_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $work|Out-Null
$instance='ROOT\MEDIA\0002'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Pin([string]$p,[string]$expected){if((Hash $p) -cne $expected){throw "File identity mismatch: $([IO.Path]::GetFileName($p))"}}
function Prop([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
$old=@{sys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E';inf='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0';cat='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'}
$rollback=@{sys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB';inf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED';cat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'}
$candidate=@{sys='24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8';inf='0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018';cat='64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E'}
$info=[ordered]@{UTC=[DateTime]::UtcNow.ToString('o');Candidate='e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7';RecoveryDisposition='HOLD';DeviceOrTrustChanged=$false;PriorEvidence=$null;LiveDevice=$null;EndpointHistory=$null;StoreMatches=@();RollbackPackage=$null;CandidatePackage=$null;Signer=$null;ActualApplicationRoutingVerified=$false;Errors=@()}
try{
 Pin (Join-Path $prior 'RunStatus.json') 'D1602A79A621DB854F50D99D0883884507E098AA134E4AE4D6730D673D411179'
 Pin (Join-Path $prior 'BeforeEndpoint.json') '158C8462A16BF80D0D386E44A67888F2C4154C4AD659807BCED834EF2C824827'
 Pin (Join-Path $prior 'RestoredEndpoint.json') 'E5CDAB8A034A57A561F74E524C0FB52FD64F28B126D6B4485F1100F402CB9FF5'
 $before=Get-Content -LiteralPath (Join-Path $prior 'BeforeEndpoint.json') -Raw|ConvertFrom-Json
 $after=Get-Content -LiteralPath (Join-Path $prior 'RestoredEndpoint.json') -Raw|ConvertFrom-Json
 $info.PriorEvidence=@{OriginalEndpoint=$before.EndpointId;RestoredEndpoint=$after.EndpointId;OriginalGuid=$before.Guid;RestoredGuid=$after.Guid}
}catch{$info.Errors+=@("Prior evidence: "+$_.Exception.Message)}
try{
 $dev=@(Get-PnpDevice -PresentOnly -Class MEDIA|Where-Object {@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data) -icontains 'ROOT\AudioCodec'})
 if($dev.Count -ne 1 -or $dev[0].InstanceId -ine $instance -or $dev[0].Status -ne 'OK'){throw 'Expected unique healthy adapter not found'}
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 if($svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or (Prop $instance 'DEVPKEY_Device_Service') -ine 'AudioCodec'){throw 'Service binding mismatch'}
 $binary=([string]$svc[0].PathName).Trim('"')
 if($binary.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$binary=Join-Path $env:windir $binary.Substring(12)}elseif($binary.StartsWith('\??\')){$binary=$binary.Substring(4)}elseif($binary.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$binary=Join-Path $env:windir $binary}
 $published=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 if($published -notmatch '^oem[0-9]+\.inf$'){throw 'Unexpected published INF'}
 $sysHash=Hash $binary;$infHash=Hash (Join-Path "$env:windir\INF" $published)
 $info.LiveDevice=@{Instance=$instance;PublishedInf=$published;Service=$svc[0].State;SysSHA256=$sysHash;InfSHA256=$infHash;OriginalFilePair=($sysHash -ceq $old.sys -and $infHash -ceq $old.inf);PriorRollbackFilePair=($sysHash -ceq $rollback.sys -and $infHash -ceq $rollback.inf);EndpointId=$null}
 $exe=Join-Path $prior 'PcmStep04Test.exe'
 Pin $exe 'FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
 $dir=Join-Path $work 'Endpoint'
 & $exe $dir '--identify-only' $instance|Out-Null
 if($LASTEXITCODE -ne 0){throw 'Existing topology probe failed'}
 $rows=@(Get-Content -LiteralPath (Join-Path $dir 'EndpointIdentity.txt') -Encoding UTF8|Where-Object {$c=$_ -split '\|',6;$c.Count -eq 6 -and $c[4] -ceq '1' -and $c[2] -ieq $instance -and $c[3] -ceq '0'})
 if($rows.Count -ne 1){throw 'Unique active endpoint unavailable'}
 $c=$rows[0] -split '\|',6
 if($c[0] -notmatch '^\{0\.0\.0\.00000000\}\.\{[0-9a-fA-F-]{36}\}$' -or $c[5] -cne 'DSDPCM(Sound-Device)'){throw 'Unexpected endpoint identity'}
 $info.LiveDevice.EndpointId=$c[0]
}catch{$info.Errors+=@("Live device: "+$_.Exception.Message)}
try{
 if(-not $info.PriorEvidence){throw 'Pinned endpoint history unavailable'}
 $render='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'
 $info.EndpointHistory=@(foreach($guid in (@($before.Guid,$after.Guid)|Select-Object -Unique)){
  if($guid -notmatch '^\{[0-9a-fA-F-]{36}\}$'){throw 'Unexpected historical GUID'}
  $key=Join-Path $render $guid
  $id='SWD\MMDEVAPI\{0.0.0.00000000}.'+$guid
  $p=Get-PnpDevice -InstanceId $id -ErrorAction SilentlyContinue
  $state=$null;if(Test-Path -LiteralPath $key){$state=(Get-ItemProperty -LiteralPath $key -Name DeviceState -ErrorAction SilentlyContinue).DeviceState}
  [pscustomobject]@{Guid=$guid;RegistryPresent=(Test-Path -LiteralPath $key);DeviceState=$state;PnpStatus=$p.Status;IsLive=($info.LiveDevice.EndpointId -ieq ('{0.0.0.00000000}.'+$guid))}
 })
}catch{$info.Errors+=@("Endpoint history: "+$_.Exception.Message)}
try{
 $store=Join-Path $env:windir 'System32\DriverStore\FileRepository'
 $info.StoreMatches=@(Get-ChildItem -LiteralPath $store -Directory -Filter 'audiocodec.inf_*'|ForEach-Object{
  $d=$_.FullName;$h=@{};foreach($ext in @('sys','inf','cat')){$p=Join-Path $d ('AudioCodec.'+$ext);$h[$ext]=if(Test-Path -LiteralPath $p -PathType Leaf){Hash $p}else{$null}}
  $kind=if($h.sys -ceq $old.sys -and $h.inf -ceq $old.inf -and $h.cat -ceq $old.cat){'ORIGINAL'}elseif($h.sys -ceq $rollback.sys -and $h.inf -ceq $rollback.inf -and $h.cat -ceq $rollback.cat){'PRIOR_ROLLBACK'}elseif($h.sys -ceq $candidate.sys -and $h.inf -ceq $candidate.inf -and $h.cat -ceq $candidate.cat){'CANDIDATE'}else{$null}
  if($kind){[pscustomobject]@{Kind=$kind;StoreDirectory=$_.Name;Sys=$h.sys;Inf=$h.inf;Cat=$h.cat}}
 })
}catch{$info.Errors+=@("Driver store: "+$_.Exception.Message)}
try{
 $sign=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\bin\10.0.28000.0\x64\signtool.exe'
 function Verify([string[]]$argsList){$saved=$ErrorActionPreference;try{$ErrorActionPreference='Continue';$null=& $sign @argsList 2>&1;if($LASTEXITCODE -ne 0){throw 'SignTool verification failed'}}finally{$ErrorActionPreference=$saved}}
 function VerifyPackage([string]$dir,$expected){
  foreach($ext in @('sys','inf','cat')){Pin (Join-Path $dir ('AudioCodec.'+$ext)) $expected[$ext]}
  foreach($ext in @('sys','cat')){$p=Join-Path $dir ('AudioCodec.'+$ext);$s=Get-AuthenticodeSignature -LiteralPath $p;if($s.Status -ne 'Valid' -or $s.SignerCertificate.Thumbprint -ine $thumb){throw "Package signature mismatch: $ext"};Verify @('verify','/pa','/v',$p)}
  foreach($ext in @('sys','inf')){Verify @('verify','/pa','/v','/c',(Join-Path $dir 'AudioCodec.cat'),(Join-Path $dir ('AudioCodec.'+$ext)))}
 }
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 $info.Signer=@{Thumbprint=$cert.Thumbprint;NotAfter=$cert.NotAfter.ToString('o');HasPrivateKey=$cert.HasPrivateKey;Margin60Minutes=((Get-Date) -ge $cert.NotBefore -and (Get-Date).AddMinutes(60) -lt $cert.NotAfter);Root=(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb");Publisher=(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")}
}catch{$info.Errors+=@("Signer: "+$_.Exception.Message)}
try{
 Pin (Join-Path $prior 'RollbackEquivalenceEvidence.json') '2913E3226B43AA162622D4B817B8E3D1153659BC22877C4BCF2666281E6BFEAA'
 VerifyPackage (Join-Path $prior 'Rollback') $rollback
 $info.RollbackPackage=@{ExactAndSignatureVerified=$true;PriorEndpointRecoveryFailed=$true}
}catch{$info.Errors+=@("Rollback package: "+$_.Exception.Message)}
try{
 $zip=Join-Path $env:USERPROFILE 'Downloads\SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip'
 Pin $zip '8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31'
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $pkg=Join-Path $work 'CandidateFiles';New-Item -ItemType Directory -Path $pkg|Out-Null
 $a=[IO.Compression.ZipFile]::OpenRead($zip)
 try{foreach($ext in @('sys','inf','cat')){
  $entries=@($a.Entries|Where-Object {($_.FullName -replace '\\','/') -ieq ('LabPackage/AudioCodec.'+$ext)})
  if($entries.Count -ne 1){throw "Missing or duplicate candidate $ext"}
  [IO.Compression.ZipFileExtensions]::ExtractToFile($entries[0],(Join-Path $pkg ('AudioCodec.'+$ext)),$false)
 }}finally{$a.Dispose()}
 VerifyPackage $pkg $candidate
 $info.CandidatePackage=@{ExactAndSignatureVerified=$true;ZipSHA256=(Hash $zip)}
}catch{$info.Errors+=@("Candidate package: "+$_.Exception.Message)}
$info|ConvertTo-Json -Depth 8|Set-Content -LiteralPath (Join-Path $work 'RecoveryInspection.json') -Encoding UTF8
Write-Output 'MAPPED_ARM_RECOVERY_INSPECTION_BEGIN'
Write-Output ($info|ConvertTo-Json -Depth 8)
Write-Output "RECOVERY_INSPECTION_SHA256=$(Hash (Join-Path $work 'RecoveryInspection.json'))"
Write-Output "RESULT_FOLDER=$work"
Write-Output 'MAPPED_ARM_RECOVERY_INSPECTION_END'
if($info.Errors.Count){exit 2}
