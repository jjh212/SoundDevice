# Read-only: no installation, playback, source changes, or boot/security changes.
param([string]$SourceRoot='')
$ErrorActionPreference='Stop'
$root="$env:USERPROFILE\Downloads\SoundDeviceLab"
$sha='58f72a6abc0aec3672561c4c81c6618344f64643'
$admin=(New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "ADMIN=$admin"
$os=Get-CimInstance Win32_OperatingSystem
Write-Host "OS_BUILD=$($os.BuildNumber) ARCH=$($os.OSArchitecture)"
$cs=Get-CimInstance Win32_ComputerSystem
Write-Host "HYPERVISOR_PRESENT=$($cs.HypervisorPresent)"
Write-Host 'Dedicated isolated driver test host and recovery/snapshot require designer confirmation; this probe does not infer them.'
& powercfg.exe /getactivescheme
& bcdedit.exe /enum '{current}' | Select-String 'testsigning|hypervisorlaunchtype'
$existing=@(Get-PnpDevice -ErrorAction Stop | Where-Object {$_.InstanceId -like 'ROOT\CABLELOOM\*' -or $_.FriendlyName -like '*Cableloom*'})
Write-Host "EXISTING_E03_DEVICES=$($existing.Count)"
$existing | Select-Object Status,Class,FriendlyName,InstanceId | Format-Table -AutoSize
$driver=@(Get-CimInstance Win32_SystemDriver -Filter "Name='Cableloom'")
Write-Host "EXISTING_E03_SERVICE=$($driver.Count)"
$dirs=if($SourceRoot){@(Get-Item -LiteralPath $SourceRoot)}else{@(Get-ChildItem -LiteralPath $root -Directory)}
$matches=@(foreach($d in $dirs){if((Test-Path (Join-Path $d.FullName 'driver\adapter.cpp')) -and (Test-Path (Join-Path $d.FullName 'build-driver.ps1'))){$head=& git -C $d.FullName rev-parse HEAD 2>$null;if($LASTEXITCODE -eq 0 -and "$head".Trim() -eq $sha){$d.FullName}}})
Write-Host "PINNED_SOURCE_COUNT=$($matches.Count)"
$matches | ForEach-Object {Write-Host "PINNED_SOURCE=$_" }
$vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
$kit=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$vs=if(Test-Path $vswhere){& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath}
Write-Host "VS_FOUND=$([bool]$vs) WDK28000_FOUND=$(Test-Path "$kit\Include\10.0.28000.0\km\portcls.h")"
$cert=@(Get-ChildItem Cert:\CurrentUser\My | Where-Object {$_.HasPrivateKey -and $_.Thumbprint -eq '4FBA74B65B856551C8AB7639AA7AD75AADAE7360'})
Write-Host "PREVIOUS_LAB_SIGNER_FOUND=$($cert.Count) TRUSTED_PUBLISHER=$(Test-Path 'Cert:\LocalMachine\TrustedPublisher\4FBA74B65B856551C8AB7639AA7AD75AADAE7360')"
Write-Host "CARGO_FOUND=$([bool](Get-Command cargo.exe -ErrorAction SilentlyContinue))"
Write-Host 'PROBE_DONE_NO_CHANGES'
