# E03 preparation only: pinned instrumented driver build and local evidence.
# No installation, PCM playback, system setting or certificate trust changes.
param([string]$SourceRoot='')
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$sha='58f72a6abc0aec3672561c4c81c6618344f64643'
$frozen='7747bda8dc5c2c42958f9a85456f3fd719532aed'
$thumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$ver='10.0.28000.0'
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Run in administrator PowerShell'}
if(-not (Test-Path -LiteralPath $root -PathType Container)){throw 'Existing lab directory unavailable'}
$work=Join-Path $root ('E03_Preparation_'+(Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $work | Out-Null
Write-Host "RESULT_FOLDER=$work"
$code=2
$phase='ENVIRONMENT'
function Invoke-Logged([string]$exe,[string[]]$arguments,[string]$log){
    $saved=$ErrorActionPreference
    try {
        $ErrorActionPreference='Continue'
        & $exe @arguments 2>&1 | Tee-Object -FilePath $log
        $rc=$LASTEXITCODE
    } finally {$ErrorActionPreference=$saved}
    if($rc -ne 0){throw "$exe exit=$rc; see $log"}
}
try {
    $scripts=Join-Path $work 'Scripts'
    New-Item -ItemType Directory -Path $scripts | Out-Null
    Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $scripts 'Build_E03_Preparation.ps1')
    $base="https://raw.githubusercontent.com/jjh212/SoundDevice/$frozen/experiments/E03/20261210/scripts"
    foreach($name in @('Probe_E03_Environment.ps1','Prepare_E03_Source.ps1')){
        Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile (Join-Path $scripts $name)
    }
    $probeArgs=@('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $scripts 'Probe_E03_Environment.ps1'))
    if($SourceRoot){$probeArgs+=@('-SourceRoot',$SourceRoot)}
    Invoke-Logged 'powershell.exe' $probeArgs (Join-Path $work 'Environment.log')
    if(-not $SourceRoot){
        $candidates=@(Get-Content -LiteralPath (Join-Path $work 'Environment.log') | Where-Object {$_ -like 'PINNED_SOURCE=*'} | ForEach-Object {$_.Substring(14)})
        if($candidates.Count -ne 1){throw 'Need exactly one pinned source path; pass -SourceRoot explicitly'}
        $SourceRoot=$candidates[0]
    }
    $SourceRoot=(Resolve-Path -LiteralPath $SourceRoot).Path
    $actual=& git -C $SourceRoot rev-parse HEAD
    if($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne $sha){throw 'Pinned source mismatch'}
    $kit=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
    $sign=Join-Path $kit "bin\$ver\x64\signtool.exe"
    $inf2cat=Get-ChildItem -LiteralPath (Join-Path $kit "bin\$ver") -Filter Inf2Cat.exe -Recurse -File | Select-Object -First 1 -ExpandProperty FullName
    if(-not (Test-Path -LiteralPath $sign -PathType Leaf) -or -not $inf2cat){throw 'Existing sign/catalog tools unavailable'}
    $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
    if(-not $cert.HasPrivateKey -or -not (Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Previous lab signer unavailable; trust unchanged'}
    $boot=& bcdedit.exe /enum '{current}'
    if($LASTEXITCODE -ne 0 -or -not ($boot | Select-String 'testsigning\s+Yes')){throw 'Existing test-signing state not confirmed; no boot changes'}
    $power=& powercfg.exe /getactivescheme
    if($LASTEXITCODE -ne 0 -or ($power -join ' ') -notmatch '381b4222-f694-41f0-9685-ff5bb260df2e'){throw 'Balanced power plan not confirmed; no changes'}
    $phase='SOURCE'
    $prepared=Join-Path $work 'Prepared'
    Invoke-Logged 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $scripts 'Prepare_E03_Source.ps1'),'-SourceRoot',$SourceRoot,'-Destination',$prepared) (Join-Path $work 'SourcePreparation.log')
    $source=Join-Path $prepared 'Source'
    $package=Join-Path $work 'Package'
    $phase='BUILD'
    # Use upstream build script, not a new compiler pipeline. Only the instrumented source is built.
    Invoke-Logged 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $source 'build-driver.ps1'),'-WdkVersion',$ver,'-SdkVersion',$ver,'-Output',$package) (Join-Path $work 'DriverBuild.log')
    $sys=Join-Path $package 'cableloom.sys'
    $inf=Join-Path $package 'cableloom.inf'
    $cat=Join-Path $package 'cableloom.cat'
    foreach($f in @($sys,$inf)){if(-not(Test-Path -LiteralPath $f -PathType Leaf)){throw "Missing build artifact: $f"}}
    $phase='SIGN'
    Invoke-Logged $sign @('sign','/fd','SHA256','/sha1',$thumb,$sys) (Join-Path $work 'SignSys.log')
    Invoke-Logged $inf2cat @("/driver:$package",'/os:10_25H2_X64','/uselocaltime') (Join-Path $work 'Inf2Cat.log')
    Invoke-Logged $sign @('sign','/fd','SHA256','/sha1',$thumb,$cat) (Join-Path $work 'SignCat.log')
    $phase='VERIFY'
    Invoke-Logged $sign @('verify','/pa','/v',$sys) (Join-Path $work 'VerifySys.log')
    Invoke-Logged $sign @('verify','/pa','/v',$cat) (Join-Path $work 'VerifyCat.log')
    Invoke-Logged $sign @('verify','/pa','/v','/c',$cat,$sys) (Join-Path $work 'VerifyCatalogSys.log')
    Invoke-Logged $sign @('verify','/pa','/v','/c',$cat,$inf) (Join-Path $work 'VerifyCatalogInf.log')
    Write-Host "PACKAGE_SYS_SHA256=$((Get-FileHash -LiteralPath $sys -Algorithm SHA256).Hash)"
    Write-Host "PACKAGE_CAT_SHA256=$((Get-FileHash -LiteralPath $cat -Algorithm SHA256).Hash)"
    $phase='READY_FOR_INSTALL_REVIEW'
    $code=0
} catch {
    $message=$_.Exception.Message
    Write-Warning "$phase : $message"
    Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Value $message -Encoding UTF8
} finally {
    @{Phase=$phase;ExitCode=$code;UpstreamSha=$sha;FrozenCommonSha=$frozen;Contract='original';DriverInstalled=$false;PcmMeasured=$false} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work 'PreparationStatus.json') -Encoding UTF8
    # Snapshot the file list before opening the manifest; never hash the manifest itself.
    $manifest=Join-Path $work 'FileHashes.csv'
    $evidenceFiles=@(Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifest} | Sort-Object FullName)
    $evidenceFiles | ForEach-Object {
        [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
    } | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $work 'FileHashes.csv')
    # Local evidence ZIP includes only this experiment directory (no private certificate keys).
    $zip=$work+'.zip'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
    Write-Host "EVIDENCE_ZIP=$zip"
    Write-Host "EVIDENCE_ZIP_SHA256=$((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)"
    Write-Host "PREP_EXIT=$code PHASE=$phase"
    Write-Host 'NO_DEVICE_INSTALL NO_PCM_PLAYBACK NO_SYSTEM_SETTING_CHANGE'
}
exit $code
