# E03-E07 common user-mode PCM runner. No driver installation or OS setting changes.
param(
    [Parameter(Mandatory=$true)][string]$CandidateConfig,
    [Parameter(Mandatory=$true)][string]$EndpointId,
    [Parameter(Mandatory=$true)][string]$OutputRoot,
    [ValidateSet('query','run')][string]$Mode='query',
    [switch]$ApproveMeasurement,
    [string]$CommonSource=(Join-Path $PSScriptRoot 'SdLabTest_Common.cpp')
)
$ErrorActionPreference='Stop'
if ($Mode -eq 'run' -and -not $ApproveMeasurement) { throw 'Explicit measurement approval required; no PCM played' }
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Administrator PowerShell required for ETW' }
$cfg=Get-Content -LiteralPath $CandidateConfig -Raw | ConvertFrom-Json
if ($cfg.candidate -cnotmatch '^E0[3-7]$' -or $cfg.skipEvidence -cnotin @('observed','unavailable')) { throw 'Invalid candidate configuration' }
$guid=[guid]$cfg.providerGuid
if ($guid -eq [guid]::Empty -or [string]::IsNullOrWhiteSpace($EndpointId) -or [string]::IsNullOrWhiteSpace($cfg.p1Boundary) -or [string]::IsNullOrWhiteSpace($cfg.timestamp)) { throw 'Incomplete candidate identity or P1 definition' }
if ($EndpointId -match '[\r\n"]') { throw 'Invalid endpoint ID' }
$power=& powercfg.exe /getactivescheme
if ($LASTEXITCODE -ne 0 -or ($power -join ' ') -notmatch '381b4222-f694-41f0-9685-ff5bb260df2e') { throw 'Balanced power plan not confirmed; no changes made' }
$vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if (-not $vs) { throw 'Visual C++ installation not found' }
$devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
if (-not (Test-Path -LiteralPath $devcmd -PathType Leaf)) { throw 'VsDevCmd not found' }
if (-not (Test-Path -LiteralPath $CommonSource -PathType Leaf)) { throw 'Common source missing' }
if (-not (Test-Path -LiteralPath $OutputRoot -PathType Container)) { throw 'Output root must already exist' }
$run=Join-Path $OutputRoot ("PCM_"+$cfg.candidate+"_"+$Mode+"_"+(Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run | Out-Null
$run=(Resolve-Path -LiteralPath $run).Path
Write-Host "RESULT_FOLDER=$run"
Copy-Item -LiteralPath $CommonSource -Destination (Join-Path $run 'SdLabTest_Common.cpp')
Copy-Item -LiteralPath $CandidateConfig -Destination (Join-Path $run 'CandidateConfig.json')
Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $run 'Run_Common_Acquisition.ps1')
@{Candidate=$cfg.candidate;EndpointId=$EndpointId;ProviderGuid=$guid.ToString('B');SkipEvidence=$cfg.skipEvidence;P1Boundary=$cfg.p1Boundary;Timestamp=$cfg.timestamp;Mode=$Mode;MeasurementApproved=[bool]$ApproveMeasurement} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $run 'RunIdentity.json') -Encoding UTF8
@('POWER_OVERLAY=not independently queried; designer must confirm same Optimal and idle conditions', $power) | Set-Content -LiteralPath (Join-Path $run 'PowerCondition.txt') -Encoding UTF8
$batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE SdLabTest_Common.cpp /Fe:SdLabTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
[IO.File]::WriteAllText((Join-Path $run 'build.cmd'),$batch,[Text.Encoding]::ASCII)
$code=2
Push-Location $run
try {
    & $env:ComSpec /d /c build.cmd 2>&1 | Tee-Object -FilePath (Join-Path $run 'Build.log')
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path '.\SdLabTest.exe')) { throw 'Common test build failed' }
    $saved=$ErrorActionPreference
    try {
        $ErrorActionPreference='Continue'
        & .\SdLabTest.exe $run $Mode $cfg.candidate $EndpointId ($guid.ToString('B')) $cfg.skipEvidence 2>&1 | Tee-Object -FilePath (Join-Path $run 'Console.txt')
        $code=$LASTEXITCODE
    } finally { $ErrorActionPreference=$saved }
    foreach($name in @('Contract.csv','Results.csv','Clock.csv','Verdicts.csv')){
        if(Test-Path -LiteralPath $name){Write-Host "=== $name ===";Get-Content -LiteralPath $name}
    }
    Get-ChildItem -LiteralPath $run -Filter '*_integrity.csv' | ForEach-Object {Write-Host $_.Name;Get-Content -LiteralPath $_.FullName}
} finally {
    Get-ChildItem -LiteralPath $run -File | Where-Object Name -ne 'FileHashes.csv' | ForEach-Object {
        [pscustomobject]@{Name=$_.Name;Bytes=$_.Length;SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash}
    } | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $run 'FileHashes.csv')
    Write-Host "TEST_EXIT=$code RESULT_FOLDER=$run"
    Pop-Location
}
exit $code
