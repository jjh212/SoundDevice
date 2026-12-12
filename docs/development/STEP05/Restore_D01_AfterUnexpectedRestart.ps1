# Emergency recovery only: no test, no reboot, no new driver package or trust change.
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$instance='ROOT\MEDIA\0002'
$hardware='ROOT\AudioCodec'
$sys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$inf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$cat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$d01Sys='728EED2A1E6D9D859DF261CC1EE4AA6B739DEE979E1DE57BA10559D2E196FDCE'
$d01Inf='5260B006A1D9C8421A48844AD0BAC2559AA70BC86E28BCF18576929F08295AA7'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Prop([string]$key){(Get-PnpDeviceProperty -InstanceId $instance -KeyName $key).Data}
function Identity {
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 if($svc.Count -ne 1 -or (Prop 'DEVPKEY_Device_Service') -ine 'AudioCodec'){throw 'Unexpected service identity'}
 $published=[string](Prop 'DEVPKEY_Device_DriverInfPath')
 if($published -notmatch '^oem[0-9]+\.inf$'){throw 'Unexpected INF binding'}
 $p=([string]$svc[0].PathName).Trim('"')
 if($p.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p.Substring(12)}
 elseif($p.StartsWith('\??\')){$p=$p.Substring(4)}
 elseif($p.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p}
 [pscustomobject]@{Instance=$instance;PnPStatus=$d.Status;ServiceState=$svc[0].State;PublishedInf=$published;SysSHA256=(Hash $p);InfSHA256=(Hash (Join-Path "$env:windir\INF" $published))}
}
# Preserve original test files and record reboot evidence without exporting memory dumps.
$run=Get-ChildItem -LiteralPath $root -Directory -Filter 'STEP07_D01_Stability_S2_*'|Sort-Object LastWriteTime -Descending|Select-Object -First 1
if($run){Write-Host "INTERRUPTED_RESULT=$($run.FullName)"}
try {
 Get-WinEvent -FilterHashtable @{LogName='System';Id=41,1001,6008;StartTime=(Get-Date).AddHours(-2)} -MaxEvents 12 -ErrorAction Stop |
  Select-Object TimeCreated,Id,ProviderName,Message|Format-List|Out-Host
}catch{Write-Host 'Recent reboot event unavailable; continue recovery.'}
Get-ChildItem -LiteralPath "$env:windir\Minidump" -Filter '*.dmp' -File -ErrorAction SilentlyContinue |
 Sort-Object LastWriteTime -Descending|Select-Object -First 3 Name,Length,LastWriteTime|Format-Table|Out-Host
$devices=@(Get-PnpDevice -PresentOnly -Class MEDIA|Where-Object {
 @((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data) -icontains $hardware
})
if($devices.Count -ne 1 -or $devices[0].InstanceId -ine $instance){throw 'HOLD: unexpected adapter; no update'}
$before=Identity
Write-Host "BEFORE=$($before|ConvertTo-Json -Compress)"
if($before.SysSHA256 -notin @($sys,$d01Sys) -or $before.InfSHA256 -notin @($inf,$d01Inf)){throw 'HOLD: unknown installed file identity; no update'}
if($before.SysSHA256 -eq $sys -and $before.InfSHA256 -eq $inf -and $before.PnPStatus -eq 'OK' -and $before.ServiceState -eq 'Running'){
 Write-Host 'RECOVERY=ALREADY_ROLLBACK_FILE_AND_BINDING_OK'
 return
}
$store=@(Get-WindowsDriver -Online -All|Where-Object {
 $_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and
 (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and
 (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -eq $inf
})
if($store.Count -ne 1){throw 'HOLD: exact staged rollback unavailable; no update'}
$pkg=Split-Path -Parent $store[0].OriginalFileName
if((Hash (Join-Path $pkg 'AudioCodec.sys')) -ne $sys -or (Hash (Join-Path $pkg 'AudioCodec.cat')) -ne $cat){throw 'HOLD: rollback package hash mismatch'}
foreach($ext in @('sys','cat')){
 $sig=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
 if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ne $thumb -or (Get-Date) -ge $sig.SignerCertificate.NotAfter){throw 'HOLD: existing rollback signature invalid'}
}
$kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$devcon=Join-Path $kits 'Tools\10.0.28000.0\x64\devcon.exe'
if(-not(Test-Path -LiteralPath $devcon -PathType Leaf)){throw 'HOLD: existing DevCon unavailable'}
# Exact previously approved staged rollback only. No /r, no removal.
& $devcon update (Join-Path $pkg 'AudioCodec.inf') $hardware
$rc=$LASTEXITCODE
Write-Host "RESTORE_EXIT=$rc"
if($rc -ne 0){throw 'HOLD: recovery update did not complete; no automatic reboot or retry'}
$after=Identity
for($i=0;$i -lt 14 -and ($after.SysSHA256 -ne $sys -or $after.InfSHA256 -ne $inf -or $after.ServiceState -ne 'Running' -or $after.PnPStatus -ne 'OK');$i++){
 Start-Sleep -Seconds 1
 $after=Identity
}
Write-Host "AFTER=$($after|ConvertTo-Json -Compress)"
if($after.SysSHA256 -ne $sys -or $after.InfSHA256 -ne $inf -or $after.ServiceState -ne 'Running' -or $after.PnPStatus -ne 'OK' -or $after.PublishedInf -ine $store[0].Driver){throw 'HOLD: rollback binding or installed files not confirmed'}
Write-Host 'RECOVERY=ROLLBACK_FILE_AND_BINDING_OK'
