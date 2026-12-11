# Read-only existing recovery state and package identity. Never install/stage/remove.
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$run=Join-Path $root 'STEP07_U01_R2_Stability_S1_20261212-014759_0c2b44a9'
$rollback=Join-Path $root 'U01_R2_Stability_LabRecovery_20261212-014321_b7d211d4\Rollback'
$work=Join-Path $root ('StabilityRecoveryInspect_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $work|Out-Null
$instance='ROOT\MEDIA\0002'
$orig='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
$expected=@{sys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB';inf='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0';cat='5B386D25B05FD757404CBF031D32D8DFF230FEE260BDA0DD4DFF3666088BC1C1'}
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Verify([string[]]$arguments){
 $saved=$ErrorActionPreference
 try{$ErrorActionPreference='Continue';$null=& $sign @arguments 2>&1;return [int]$LASTEXITCODE}finally{$ErrorActionPreference=$saved}
}
$sign=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\bin\10.0.28000.0\x64\signtool.exe'
$info=[ordered]@{UTC=[DateTime]::UtcNow.ToString('o');Adapter=$instance;LowLoadStatusSHA256=$null;InstalledSysSHA256=$null;InstalledInfSHA256=$null;PublishedInf=$null;ServiceState=$null;LiveEndpointVerified=$false;EndpointId=$null;RollbackPackageVerified=$false;ExactStagedRollbackCount=0;ExactStagedRollbackInf=$null;StorePackages=@();SetupApiEvidence=$null;Error=$null;DeviceOrTrustChanged=$false}
try{
 $info.LowLoadStatusSHA256=Hash (Join-Path $run 'RunStatus.json')
 if($info.LowLoadStatusSHA256 -cne '15D6138388029B7ED82B4A1B5E7AE6814CCAD8B248D32F02E9B67C6C5761112F' -or (Hash (Join-Path $run 'BuildIdentity.json')) -cne '209A079777A9DF667F898B39C86A564B8373159F47EB9A9FB9B3FDA7B39E1C5D'){throw 'Frozen low-load evidence mismatch'}
 $devices=@(Get-PnpDevice -PresentOnly -Class MEDIA|Where-Object {@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data) -icontains 'ROOT\AudioCodec'})
 if($devices.Count -ne 1 -or $devices[0].InstanceId -ine $instance -or $devices[0].Status -ne 'OK'){throw 'Adapter identity/status mismatch'}
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 if($svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or (Get-PnpDeviceProperty -InstanceId $instance -KeyName DEVPKEY_Device_Service).Data -ine 'AudioCodec'){throw 'Service binding mismatch'}
 $info.ServiceState=$svc[0].State
 $binary=([string]$svc[0].PathName).Trim('"')
 if($binary.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$binary=Join-Path $env:windir $binary.Substring(12)}elseif($binary.StartsWith('\??\')){$binary=$binary.Substring(4)}elseif($binary.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$binary=Join-Path $env:windir $binary}
 $info.PublishedInf=[string](Get-PnpDeviceProperty -InstanceId $instance -KeyName DEVPKEY_Device_DriverInfPath).Data
 if($info.PublishedInf -notmatch '^oem[0-9]+\.inf$'){throw 'Unexpected INF binding'}
 $info.InstalledSysSHA256=Hash $binary
 $info.InstalledInfSHA256=Hash (Join-Path "$env:windir\INF" $info.PublishedInf)
 if($info.InstalledInfSHA256 -cne $expected.inf -or ($info.InstalledSysSHA256 -cne $orig -and $info.InstalledSysSHA256 -cne $expected.sys)){throw 'Installed file identity mismatch'}
 $exe=Join-Path $run 'PcmStep04Test.exe'
 if((Hash $exe) -cne 'FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'){throw 'Tester mismatch'}
 $epDir=Join-Path $work 'Endpoint'
 & $exe $epDir '--identify-only' $instance|Out-Null
 if($LASTEXITCODE -ne 0){throw 'Existing topology probe failed'}
 $rows=@(Get-Content -LiteralPath (Join-Path $epDir 'EndpointIdentity.txt') -Encoding UTF8|Where-Object {$c=$_ -split '\|',6;$c.Count -eq 6 -and $c[4] -ceq '1' -and $c[2] -ieq $instance -and $c[3] -ceq '0'})
 if($rows.Count -ne 1){throw 'Unique live endpoint unavailable'}
 $c=$rows[0] -split '\|',6
 if($c[0] -notmatch '^\{0\.0\.0\.00000000\}\.\{[0-9a-fA-F-]{36}\}$' -or $c[5] -cne 'DSDPCM(Sound-Device)'){throw 'Endpoint identity mismatch'}
 $info.LiveEndpointVerified=$true;$info.EndpointId=$c[0]
 # Historical SetupAPI evidence kept local; only matching sections and hash recorded.
 try{
  $log=Get-Content -LiteralPath (Join-Path $env:windir 'INF\setupapi.dev.log') -Raw
  $sections=[regex]::Matches($log,'(?ms)^>>>  \[.*?(?=^>>>  \[|\z)')
  $selected=@($sections|Where-Object {$_.Value -match 'STEP07_U01_R2_Stability_S1_20261212-014759_0c2b44a9'}|ForEach-Object {$_.Value})
  if($selected.Count){$sp=Join-Path $work 'SetupAPI_SelectedSections.txt';$selected|Set-Content -LiteralPath $sp -Encoding UTF8;$info.SetupApiEvidence=@{Sections=$selected.Count;SHA256=(Hash $sp);File=$sp}}
 }catch{$info.SetupApiEvidence=@{Error=$_.Exception.Message}}
 $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
 if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb")){throw 'Signer/trust margin unavailable'}
 if((Hash (Join-Path $rollback 'RollbackEquivalenceEvidence.json')) -cne 'D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37'){throw 'Rollback evidence mismatch'}
 foreach($ext in @('sys','inf','cat')){
  $p=Join-Path $rollback ('AudioCodec.'+$ext)
  if((Hash $p) -cne $expected[$ext]){throw "Rollback $ext mismatch"}
  if($ext -ne 'inf'){
   $sig=Get-AuthenticodeSignature -LiteralPath $p
   if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ine $thumb -or (Verify @('verify','/pa','/v',$p)) -ne 0){throw "Rollback $ext signature mismatch"}
  }
 }
 foreach($ext in @('sys','inf')){if((Verify @('verify','/pa','/v','/c',(Join-Path $rollback 'AudioCodec.cat'),(Join-Path $rollback ('AudioCodec.'+$ext)))) -ne 0){throw 'Rollback catalog membership failed'}}
 $info.RollbackPackageVerified=$true
 $store=Join-Path $env:windir 'System32\DriverStore\FileRepository'
 $found=@(Get-ChildItem -LiteralPath $store -Directory -Filter 'audiocodec.inf_*'|ForEach-Object{
  $d=$_.FullName;$hashes=@{};foreach($ext in @('sys','inf','cat')){$p=Join-Path $d ('AudioCodec.'+$ext);$hashes[$ext]=if(Test-Path -LiteralPath $p -PathType Leaf){Hash $p}else{$null}}
  [pscustomobject]@{InfPath=(Join-Path $d 'AudioCodec.inf');Sys=$hashes.sys;Inf=$hashes.inf;Cat=$hashes.cat;Exact=($hashes.sys -ceq $expected.sys -and $hashes.inf -ceq $expected.inf -and $hashes.cat -ceq $expected.cat)}
 })
 $info.StorePackages=$found
 $exact=@($found|Where-Object {$_.Exact})
 $info.ExactStagedRollbackCount=$exact.Count
 if($exact.Count -eq 1){$info.ExactStagedRollbackInf=$exact[0].InfPath}
}catch{$info.Error=$_.Exception.Message}
$ep=Join-Path $work 'RecoveryInspection.json'
$info|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $ep -Encoding UTF8
Write-Output 'RECOVERY_INSPECTION_BEGIN'
Write-Output ($info|ConvertTo-Json -Depth 8)
Write-Output "RECOVERY_INSPECTION_SHA256=$(Hash $ep)"
Write-Output "RECOVERY_INSPECTION_FILE=$ep"
Write-Output 'RECOVERY_INSPECTION_END'
if($info.Error){exit 2}
