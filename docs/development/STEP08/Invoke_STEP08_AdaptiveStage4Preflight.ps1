# Stage 4 preparation and explicit field dispatch.
[CmdletBinding()]
param(
    [string]$OutputRoot = (Join-Path $env:TEMP ('SoundDevice-Stage4-' + [guid]::NewGuid().ToString('N'))),
    [switch]$CheckTransitions,
    [ValidateSet('ASIO','ASIO-Fixed','Exclusive','Exclusive-Fixed','Shared-App','Shared-Windows','Recover')]
    [string]$FieldCase,
    [string]$FieldRoot = 'D:\SoundDeviceLab\STEP08_AdaptiveStage4_Field',
    [switch]$CheckFieldInputs
)
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/jjh212/SoundDevice-Evidence.git'
$inputRevision = 'dcf3300d6d791474522d2e4afff045d2a89553af'
$inputRoot = 'step08/adaptive-stage4/inputs'
$inputManifestBlob = '012b9d8c65a933a6bca181a8b81476c4ae5c5ca9'
$helperRoot = 'step08/adaptive-stage4/helpers'
$helperManifestBlob = '59374964fdb0a24066eda3ecbf77d1cb67ff7170'
$expectedHelpers = @('AppObserver.exe','D3Watch.exe','MeasureHost.exe','MeasureConsumer.exe','PcmA06ExclusiveMatrixTest.exe','PcmA06Natural30Test.exe','PcmSH02H32Test.exe','RecoveryStep04Test.exe')
$publicRepo = 'https://github.com/jjh212/SoundDevice.git'
$shared = 'af974039c17d4f8d83240c7a182f3317be138324'
$exclusive = '1882a64cc357c39b05aa04cc6e0fd31883b06577'
$asio = '6134f8cb579a71529cd42beccc936a80dd11c0be'
$inputSources = @{
    SharedAdaptive = $shared
    ExclusiveAdaptive = $exclusive
    ExclusiveFixed = $exclusive
    'ASIO-ON' = $asio
    'ASIO-OFF' = $asio
}
$expectedPaths = @(foreach ($name in 'SharedAdaptive','ExclusiveAdaptive','ExclusiveFixed') {
    "$name/AudioCodec.sys"
    "$name/AudioCodec.inf"
    "$name/Build.log"
})
$expectedPaths += 'ASIO-ON/SoundDeviceAsio.dll','ASIO-ON/Build.log','ASIO-OFF/SoundDeviceAsio.dll','ASIO-OFF/Build.log'

function Invoke-Git {
    & git.exe @args
    if ($LASTEXITCODE) { throw "Git failed at $($args -join ' ')" }
}

function Export-Tree([string]$Remote, [string]$Revision, [string]$Label, [string[]]$Paths) {
    $checkout = Join-Path $out $Label
    $zip = Join-Path $out "$Label.zip"
    $tree = Join-Path $out "$Label-files"
    Invoke-Git init --quiet $checkout
    Invoke-Git -C $checkout fetch --quiet --no-tags --depth=1 $Remote $Revision
    if ((Invoke-Git -C $checkout rev-parse FETCH_HEAD) -cne $Revision) { throw "Remote revision mismatch: $Label" }
    Invoke-Git -C $checkout -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $Revision -- @Paths
    Expand-Archive -LiteralPath $zip -DestinationPath $tree
    foreach ($path in $Paths) {
        if (Test-Path -LiteralPath (Join-Path $tree $path) -PathType Leaf) {
            $expected = Invoke-Git -C $checkout rev-parse "$($Revision):$path"
            $actual = Invoke-Git hash-object --no-filters -- (Join-Path $tree $path)
            if ($actual -cne $expected) { throw "Exported blob mismatch: $path" }
        }
    }
    return $tree
}

function Compile-Scenario([string]$Source, [string]$Label, [string[]]$Defines) {
    $vswhere = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio/Installer/vswhere.exe'
    $vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
    if ($LASTEXITCODE -or -not $vs) { throw 'Existing MSVC x64 toolchain required for transition checks' }
    $vcvars = Join-Path $vs 'VC/Auxiliary/Build/vcvars64.bat'
    $batch = Join-Path $out "$Label.cmd"
    $exe = Join-Path $out "$Label.exe"
    $log = Join-Path $out "$Label.log"
    @(
        '@echo off'
        ('call "{0}"' -f $vcvars)
        'if errorlevel 1 exit /b 1'
        ('cl /nologo /std:c++17 /EHsc /W4 /O2 {0} "{1}" /Fe:"{2}"' -f ($Defines -join ' '),$Source,$exe)
        'if errorlevel 1 exit /b 1'
        ('"{0}"' -f $exe)
        'exit /b %errorlevel%'
    ) | Set-Content -LiteralPath $batch -Encoding Default
    Push-Location $out
    try {
        & $env:ComSpec /d /c $batch | Set-Content -LiteralPath $log -Encoding utf8
        if ($LASTEXITCODE -or -not (Select-String -LiteralPath $log -Pattern '^PASS:')) { throw "Transition scenario failed: $Label" }
    } finally {
        Pop-Location
    }
    [ordered]@{Scenario=$Label;Output=@(Get-Content -LiteralPath $log | Where-Object {$_ -match '^PASS:'} | ForEach-Object { $_.ToString() });LogSHA256=(Get-FileHash -LiteralPath $log).Hash}
}

function New-PlaybackFixture([string]$Path) {
    Add-Type -TypeDefinition @'
using System.IO;
public static class Stage4Fixture {
    public static void Write(string path) {
        const int rate = 48000, seconds = 60, frames = rate * seconds;
        const int bytes = frames * 4;
        using (var writer = new BinaryWriter(File.Create(path))) {
            writer.Write(0x46464952); writer.Write(36 + bytes);
            writer.Write(0x45564157); writer.Write(0x20746D66); writer.Write(16);
            writer.Write((short)1); writer.Write((short)2); writer.Write(rate);
            writer.Write(4 * rate); writer.Write((short)4); writer.Write((short)16);
            writer.Write(0x61746164); writer.Write(bytes);
            for (int i = 0; i < frames; i++) {
                int l = i % 120, r = (i + 40) % 160;
                writer.Write((short)((l < 60 ? l : 120 - l) * 24 - 720));
                writer.Write((short)((r < 80 ? r : 160 - r) * 18 - 720));
            }
        }
    }
}
'@
    [Stage4Fixture]::Write($Path)
}

function Publish-FieldReceipt([string]$Pointer) {
    $receipt = Get-Content -Raw -LiteralPath $Pointer | ConvertFrom-Json
    $runName = Split-Path $receipt.Run -Leaf
    if ($runName -cnotmatch '^[A-Za-z0-9-]+_\d{8}-\d{6}_[a-f0-9]{8}$') { throw 'Invalid run receipt name' }
    $checkout = Join-Path $out 'FieldResultsGit'
    Invoke-Git init --quiet $checkout
    Invoke-Git -C $checkout fetch --quiet --no-tags --depth=1 $repo $inputRevision
    if ((Invoke-Git -C $checkout rev-parse FETCH_HEAD) -cne $inputRevision) { throw 'Remote evidence base differs' }
    Invoke-Git -C $checkout checkout --quiet --detach $inputRevision
    $relative = "step08/adaptive-stage4/results/$runName"
    $destination = Join-Path $checkout $relative
    $null = New-Item -ItemType Directory -Path $destination
    $parts = @($receipt.ReviewParts)
    $hashes = @{}
    foreach ($line in Get-Content -LiteralPath $receipt.ReviewHashList) {
        if ($line -cnotmatch '^([A-F0-9]{64})  ([^\\/:]+)$') { throw 'Invalid review archive hash row' }
        $hashes.Add($Matches[2],$Matches[1])
    }
    if ($parts.Count -ne $hashes.Count) { throw 'Review archive part count mismatch' }
    foreach ($part in $parts) {
        if ((Get-FileHash -LiteralPath $part).Hash -cne $hashes[(Split-Path -Leaf $part)]) { throw 'Review archive hash mismatch' }
    }
    $publishable = $parts.Count -gt 0 -and @($parts | Where-Object {(Get-Item -LiteralPath $_).Length -ge 95MB}).Count -eq 0
    foreach ($name in 'RunStatus.json','FrameEvidence.json','RecoveryReceipt.json','CandidatePackage.json','AdaptiveInputIdentity.json','PlaybackFixture.json','FileHashes.csv') {
        $file = Join-Path $receipt.Evidence $name
        if (Test-Path -LiteralPath $file -PathType Leaf) { Copy-Item -LiteralPath $file -Destination $destination }
    }
    Copy-Item -LiteralPath $receipt.ReviewHashList,$receipt.FullHashList -Destination $destination
    if ($publishable) { Copy-Item -LiteralPath $parts -Destination $destination }
    [ordered]@{Case=$FieldCase;Inputs=$inputRevision;ReviewPartsUploaded=$publishable;RawFileHashes='FileHashes.csv'} |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $destination 'RemoteReceipt.json') -Encoding utf8
    Invoke-Git -C $checkout add -- $relative
    Invoke-Git -C $checkout commit --quiet -m "Record adaptive Stage 4 field evidence $runName"
    $revision = Invoke-Git -C $checkout rev-parse HEAD
    Invoke-Git -C $checkout push --quiet $repo "HEAD:refs/heads/codex/step08-adaptive-stage4-field-$runName"
    Write-Host "REMOTE_EVIDENCE=https://github.com/jjh212/SoundDevice-Evidence/tree/$revision/$relative"
    if (-not $publishable) { Write-Warning 'Review archives exceeded the Git size limit. The remote receipt contains their hashes and the run status.' }
}

$out = [IO.Path]::GetFullPath($OutputRoot)
$null = New-Item -ItemType Directory -Path $out -ErrorAction Stop
$paths = @("$inputRoot/Manifest.json","$helperRoot/Manifest.json") +
    @($expectedPaths | ForEach-Object {"$inputRoot/$_"}) +
    @($expectedHelpers | ForEach-Object {"$helperRoot/$_"})
$inputTree = Export-Tree $repo $inputRevision 'PrivateInputs' $paths
$manifest = Join-Path $inputTree "$inputRoot/Manifest.json"
if ((Invoke-Git hash-object --no-filters -- $manifest) -cne $inputManifestBlob) { throw 'Input manifest blob mismatch' }
$rows = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
if ($rows.Count -ne $expectedPaths.Count -or @(Compare-Object $expectedPaths @($rows.Path) -CaseSensitive).Count) { throw 'Unexpected private manifest path list' }
foreach ($row in $rows) {
    $path = Join-Path $inputTree "$inputRoot/$($row.Path)"
    $variant = ($row.Path -split '/',2)[0]
    if ($row.SHA256 -cnotmatch '^[A-F0-9]{64}$' -or $row.Source -cne $inputSources[$variant] -or
        (Get-Item -LiteralPath $path).Length -ne $row.Bytes -or (Get-FileHash -LiteralPath $path).Hash -cne $row.SHA256) {
        throw "Private artifact mismatch: $($row.Path)"
    }
}
$helpers = Join-Path $inputTree "$helperRoot/Manifest.json"
if ((Invoke-Git hash-object --no-filters -- $helpers) -cne $helperManifestBlob) { throw 'Helper manifest blob mismatch' }
$helperRows = Get-Content -Raw -LiteralPath $helpers | ConvertFrom-Json
if ($helperRows.Count -ne $expectedHelpers.Count -or @(Compare-Object $expectedHelpers @($helperRows.Path) -CaseSensitive).Count) {
    throw 'Unexpected helper list'
}
foreach ($row in $helperRows) {
    $path = Join-Path $inputTree "$helperRoot/$($row.Path)"
    if ((Get-Item -LiteralPath $path).Length -ne $row.Bytes -or (Get-FileHash -LiteralPath $path).Hash -cne $row.SHA256) {
        throw "Helper artifact mismatch: $($row.Path)"
    }
}
$checks = @()
if ($CheckTransitions) {
    $common = 'product/e02/audio/Acx/Samples/Common'
    $wasPaths = @("$common/AdaptiveSupplyPolicy.h","$common/AdaptiveSupplyPolicyTest.cpp")
    foreach ($pair in @(@('Shared',$shared),@('Exclusive',$exclusive))) {
        $path = Export-Tree $publicRepo $pair[1] $pair[0] $wasPaths
        $checks += Compile-Scenario (Join-Path $path $wasPaths[1]) $pair[0] @()
    }
    $asioRoot = 'step08/asio-v110-d3/source'
    $asioPaths = @('AdaptiveSupplyPolicy.h','R3Schedule.h','Rc3RepaymentPolicy.h','AdaptiveSupplyScheduleTest.cpp') | ForEach-Object {"$asioRoot/$_"}
    $path = Export-Tree $repo $asio 'PrivateASIOSource' $asioPaths
    $checks += Compile-Scenario (Join-Path $path "$asioRoot/AdaptiveSupplyScheduleTest.cpp") 'ASIO' @('/DSDPCM_ADAPTIVE_SUPPLY')
}
$preflight = [ordered]@{
    InputRevision=$inputRevision
    ManifestBlob=$inputManifestBlob
    VerifiedFiles=$rows.Count
    VerifiedHelpers=$helperRows.Count
    HelperManifestBlob=$helperManifestBlob
    Checks=$checks
    CheckedFieldCases=@()
    Sign='NOT_RUN'
    Install='NOT_RUN'
    Playback='NOT_RUN'
}
$preflightPath=Join-Path $out 'PreflightReceipt.json'
$preflight | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $preflightPath -Encoding utf8
Write-Host "PASS: $($rows.Count) pinned inputs; $($helperRows.Count) helpers; $($checks.Count) fixed transition scenarios"
function Invoke-FieldCase([string]$FieldCase) {
    $fieldPath = Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1'
    $tree = Join-Path $inputTree 'step08/adaptive-stage4'
    $case = switch -Wildcard ($FieldCase) {
        'ASIO*' {'A06-03'}
        'Exclusive*' {'Adaptive-Exclusive'}
        default {$FieldCase}
    }
    $options = @{Case=$case;AdaptiveStage4Tree=$tree;OutputRoot=$FieldRoot}
    if ($FieldCase.EndsWith('-Fixed')) { $options.AdaptiveFixedControl=$true }
    if ($CheckFieldInputs) {
        $options.AdaptiveCheckOnly=$true
        & $fieldPath @options
        return
    }
    if ($FieldCase -in 'Shared-App','Shared-Windows') {
        $fixture = Join-Path $out 'Stage4-48k-stereo.wav'
        New-PlaybackFixture $fixture
        Write-Host "PLAYBACK_FIXTURE=$fixture SHA256=$((Get-FileHash -LiteralPath $fixture).Hash)"
        $options.AdaptiveFixture=$fixture
    }
    $pointer = Join-Path $out 'FieldReceiptPointer.json'
    $options.AdaptiveReceiptPointer=$pointer
    $fieldError = $null
    try { & $fieldPath @options } catch { $fieldError = $_ }
    if (Test-Path -LiteralPath $pointer -PathType Leaf) {
        try { Publish-FieldReceipt $pointer }
        catch {
            if (-not $fieldError) { throw }
            Write-Warning "Field evidence publication also failed: $($_.Exception.Message)"
        }
    }
    if ($fieldError) { throw $fieldError }
}
if ($FieldCase) {
    Invoke-FieldCase $FieldCase
    if ($CheckFieldInputs) { $preflight.CheckedFieldCases += $FieldCase }
} elseif ($CheckFieldInputs) {
    foreach ($mode in 'ASIO','ASIO-Fixed','Exclusive','Exclusive-Fixed','Shared-App','Shared-Windows','Recover') {
        Invoke-FieldCase $mode
        $preflight.CheckedFieldCases += $mode
    }
}
if ($CheckFieldInputs) { $preflight | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $preflightPath -Encoding utf8 }
