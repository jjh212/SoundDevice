# Stage 4 preparation and explicit field dispatch.
[CmdletBinding()]
param(
    [string]$OutputRoot = (Join-Path $env:TEMP ('SoundDevice-Stage4-' + [guid]::NewGuid().ToString('N'))),
    [switch]$CheckTransitions,
    [ValidateSet('A06-03','A06-03-CaptureDll','ASIO','ASIO-Fixed','Exclusive','Exclusive-Fixed','D0-Diagnostic','Shared-App','Shared-Windows','Recover')]
    [string]$FieldCase,
    [string]$FieldRoot = 'D:\SoundDeviceLab\STEP08_AdaptiveStage4_Field',
    [switch]$CheckFieldInputs,
    [switch]$OrdinaryA0603,
    [switch]$A0603PlaybackInstall,
    [string]$A0603AutoControl,
    [ValidatePattern('^[A-Za-z0-9-]+_\d{8}-\d{6}_[a-f0-9]{8}$')]
    [string]$PublishRun
)
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/jjh212/SoundDevice-Evidence.git'
$inputRevision = 'dcf3300d6d791474522d2e4afff045d2a89553af'
$inputRoot = 'step08/adaptive-stage4/inputs'
$inputManifestBlob = '012b9d8c65a933a6bca181a8b81476c4ae5c5ca9'
$helperRoot = 'step08/adaptive-stage4/helpers'
$helperManifestBlob = '59374964fdb0a24066eda3ecbf77d1cb67ff7170'
$evidenceRoot = 'step08/adaptive-stage4'
$evidenceBranch = 'codex/step08-adaptive-stage4-field'
if ($A0603PlaybackInstall -and (-not $OrdinaryA0603 -or $FieldCase -cne 'A06-03' -or $A0603AutoControl -or $PublishRun)) {
    throw 'The A06-03 playback installer is an ordinary install-only operation'
}
if ($A0603AutoControl -and (-not $OrdinaryA0603 -or $FieldCase -cne 'A06-03' -or $PublishRun)) {
    throw 'Automatic controller is only for a new ordinary A06-03'
}
if ($FieldCase -ceq 'A06-03-CaptureDll' -and -not $OrdinaryA0603) { throw 'Capture DLL staging requires -OrdinaryA0603' }
if ($OrdinaryA0603) {
    if ($CheckTransitions -or ($FieldCase -and $FieldCase -notin 'A06-03','A06-03-CaptureDll','Recover') -or (-not $FieldCase -and -not $PublishRun)) {
        throw 'Ordinary staging is for A06-03, its recovery or publication only'
    }
    if ($PublishRun -and $PublishRun -cnotmatch '^A06-03_') { throw 'Expected an ordinary A06-03 run ID' }
    if (-not $PSBoundParameters.ContainsKey('FieldRoot')) { $FieldRoot = 'D:\SoundDeviceLab\STEP08_A06_Field' }
    $inputRevision = 'ff70b7f54fbea642a0aa137177ff65d5227bc1b9'
    $inputRoot = 'step08/a06-03/inputs'
    $inputManifestBlob = '1465f25b1954dcccdec996be438c8656acf856cc'
    $helperManifestBlob = $inputManifestBlob
    $evidenceRoot = 'step08/a06-03'
    $evidenceBranch = 'codex/step08-a06-03-field'
    if ($A0603PlaybackInstall) {
        $inputRevision = 'f43c3ad57b6cb976f4ba0fbcac638bae287e77e9'
        $inputRoot = 'step08/a06-03/playback-install/inputs'
        $inputManifestBlob = 'a29e942bebacbac2044d62f38bf0ca3f858c5480'
        $helperManifestBlob = $inputManifestBlob
    }
} elseif ($FieldCase -ceq 'A06-03') { throw 'Select -OrdinaryA0603 for the fixed ordinary case' }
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

function Assert-EvidenceBytes([string]$Path, $File) {
    $item = Get-Item -LiteralPath $Path
    if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        $item.Length -ne $File.Bytes -or (Get-FileHash -LiteralPath $Path).Hash -cne $File.SHA256) {
        throw "Evidence bytes differ: $($File.Name)"
    }
}

function Publish-FieldReceipt([string]$RunId) {
    if ($RunId -cnotmatch '^[A-Za-z0-9-]+_\d{8}-\d{6}_[a-f0-9]{8}$') { throw 'Invalid publication run ID' }
    Write-Host "PUBLISH_RUN=$RunId"
    $runs = Join-Path ([IO.Path]::GetFullPath($FieldRoot)) 'Runs'
    $runPath = Join-Path $runs $RunId
    if ((Get-Item -LiteralPath $runPath).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Publication run directory is a reparse point' }
    $ready = Join-Path $runPath 'PublishReady.json'
    $publication = Get-Content -Raw -LiteralPath $ready | ConvertFrom-Json
    $readyHash = (Get-FileHash -LiteralPath $ready).Hash
    $archive = $publication.Archive
    if ($publication.Schema -ne 1 -or $publication.RunId -cne $RunId -or $archive -cne 'Full.7z' -or
        $publication.BundleDirectory -cnotmatch '^Full-[a-f0-9]{8}$') {
        throw 'Unexpected Full archive publication receipt'
    }
    $source = Join-Path $runPath $publication.BundleDirectory
    if ((Get-Item -LiteralPath $source).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Full archive directory is a reparse point' }
    $files = @($publication.Files)
    $volumePattern = '^'+[regex]::Escape($archive)+'\.(\d{3,})$'
    $volumes = @($files | Where-Object {$_.Name -cmatch $volumePattern})
    $sidecars = @("$archive.SHA256.txt","$archive.Files.csv","$archive.RunStatus.json")
    if (-not $volumes.Count -or $files.Count -ne $volumes.Count + $sidecars.Count -or
        @($files.Name | Sort-Object -Unique).Count -ne $files.Count -or
        @($sidecars | Where-Object {$_ -cnotin $files.Name}).Count) { throw 'Missing or duplicate publication members' }
    for ($i=1; $i -le $volumes.Count; $i++) {
        if ($volumes[$i-1].Name -cne ("$archive.{0:D3}" -f $i)) { throw 'Full archive has a missing or out-of-order volume' }
    }
    foreach ($file in $files) {
        if ($file.SHA256 -cnotmatch '^[A-F0-9]{64}$' -or $file.Bytes -le 0 -or $file.Bytes -gt 48MB) { throw 'Invalid Full publication member identity' }
        Assert-EvidenceBytes (Join-Path $source $file.Name) $file
    }
    $hashLines = @(Get-Content -LiteralPath (Join-Path $source "$archive.SHA256.txt"))
    if ($hashLines.Count -ne $volumes.Count) { throw 'Archive hash file volume count differs' }
    for ($i=0; $i -lt $volumes.Count; $i++) {
        if ($hashLines[$i] -cne "$($volumes[$i].SHA256)  $($volumes[$i].Name)") { throw 'Archive hash file differs from publication receipt' }
    }

    $bundle = $readyHash.Substring(0,16).ToLowerInvariant()
    $publicationRef = "refs/heads/$evidenceBranch-$RunId-$bundle"
    $relative = "$evidenceRoot/results/$RunId/$bundle"
    $checkout = Join-Path $out 'pub'
    Invoke-Git init --quiet $checkout
    $remoteHead = Invoke-Git -C $checkout ls-remote --refs $repo $publicationRef
    $base = if ($remoteHead) { ($remoteHead -split '\s+')[0] } else { $inputRevision }
    $fetch = if ($remoteHead) { $publicationRef } else { $base }
    Invoke-Git -C $checkout fetch --quiet --no-tags --depth=1 $repo $fetch
    if ((Invoke-Git -C $checkout rev-parse FETCH_HEAD) -cne $base) { throw 'Remote evidence head changed during publication; retry the same run ID' }
    Invoke-Git -C $checkout checkout --quiet --detach $base
    $destination = Join-Path $checkout $relative
    $destReady = Join-Path $destination 'PublishReady.json'
    if (-not $remoteHead) {
        $null = New-Item -ItemType Directory -Path $destination
        '* -text -filter' | Set-Content -LiteralPath (Join-Path $destination '.gitattributes') -Encoding ascii
        Copy-Item -LiteralPath $ready -Destination $destReady
    }
    if ((Get-FileHash -LiteralPath $destReady).Hash -cne $readyHash) { throw 'Published receipt changed; refusing to replace its bytes' }
    $remaining = @(foreach ($file in $files) {
        $target = Join-Path $destination $file.Name
        if (Test-Path -LiteralPath $target) { Assert-EvidenceBytes $target $file }
        else { $file }
    })
    for ($offset=0; $offset -lt $remaining.Count; $offset+=8) {
        $last = [Math]::Min($offset+7,$remaining.Count-1)
        foreach ($file in $remaining[$offset..$last]) {
            $target = Join-Path $destination $file.Name
            Copy-Item -LiteralPath (Join-Path $source $file.Name) -Destination $target
            Assert-EvidenceBytes $target $file
        }
        Invoke-Git -C $checkout add -- $relative
        Invoke-Git -C $checkout commit --quiet -m "Publish Full Stage 4 evidence for $RunId"
        Invoke-Git -C $checkout push --quiet $repo "HEAD:$publicationRef"
    }
    $revision = Invoke-Git -C $checkout rev-parse HEAD
    $verification = Join-Path $out 'readback'
    Invoke-Git init --quiet $verification
    Invoke-Git -C $verification fetch --quiet --no-tags --depth=1 $repo $publicationRef
    if ((Invoke-Git -C $verification rev-parse FETCH_HEAD) -cne $revision) { throw 'Remote publication commit differs' }
    Invoke-Git -C $verification -c core.autocrlf=true checkout --quiet --detach $revision
    $remote = Join-Path $verification $relative
    if ((Get-FileHash -LiteralPath (Join-Path $remote 'PublishReady.json')).Hash -cne $readyHash) { throw 'Remote publication receipt bytes differ' }
    foreach ($file in $files) {
        Assert-EvidenceBytes (Join-Path $remote $file.Name) $file
    }
    Write-Host "REMOTE_EVIDENCE=https://github.com/jjh212/SoundDevice-Evidence/tree/$revision/$relative"
    Write-Host "REMOTE_FULL_VERIFIED=$($volumes.Count) volume(s), recovery pending=$($publication.RecoveryPending)"
}

$out = [IO.Path]::GetFullPath($OutputRoot)
$null = New-Item -ItemType Directory -Path $out -ErrorAction Stop
if ($PublishRun) {
    if ($FieldCase -or $CheckTransitions -or $CheckFieldInputs) { throw 'PublishRun is a standalone evidence operation' }
    Publish-FieldReceipt $PublishRun
    return
}
if ($OrdinaryA0603) {
    $binaryNames = @('AudioCodec.sys','AudioCodec.inf','SoundDeviceAsio.dll')
    $helperNames = @('PcmA06Natural30Test.exe','AppObserver.exe','RecoveryStep04Test.exe','D3Watch.exe','PcmSH02H32Test.exe')
    $expectedVariant = 'ORDINARY_FIXED'
    if ($A0603PlaybackInstall) {
        $helperNames = @('PcmA06Natural30Test.exe','AppObserver.exe','RecoveryStep04Test.exe')
        $expectedVariant = 'PLAYBACK_INSTALL_ONLY'
    }
    $names = $binaryNames + $helperNames
    $paths = @("$inputRoot/Manifest.json") + @($names | ForEach-Object {"$inputRoot/$_"})
    $inputTree = Export-Tree $repo $inputRevision 'OrdinaryInputs' $paths
    $ordinaryTree = Join-Path $inputTree $inputRoot
    $manifest = Join-Path $ordinaryTree 'Manifest.json'
    if ((Invoke-Git hash-object --no-filters -- $manifest) -cne $inputManifestBlob) { throw 'Ordinary A06-03 manifest blob mismatch' }
    $ordinaryManifest = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
    if ($ordinaryManifest.Case -cne 'A06-03' -or $ordinaryManifest.Variant -cne $expectedVariant -or
        $ordinaryManifest.Files.Count -ne $names.Count -or @(Compare-Object $names @($ordinaryManifest.Files.Path) -CaseSensitive).Count) {
        throw 'Unexpected fixed ordinary manifest'
    }
    foreach ($row in $ordinaryManifest.Files) {
        Assert-EvidenceBytes (Join-Path $ordinaryTree $row.Path) ([pscustomobject]@{Name=$row.Path;Bytes=$row.Bytes;SHA256=$row.SHA256})
    }
    $rows = @($ordinaryManifest.Files | Where-Object {$_.Path -cin $binaryNames})
    $helperRows = @($ordinaryManifest.Files | Where-Object {$_.Path -cin $helperNames})
} else {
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
if ($FieldCase -ceq 'A06-03-CaptureDll') {
    $supportRevision='5d38c4e507bfce9027dbf2d29dba0efc301ded3c'
    $supportRoot='step08/a06-03/live-capture/input'
    $supportBlob='fbeb05c65b8b751bc48a2be58c1bfbf794bb0c4d'
    $supportNames=@('SoundDeviceAsio.dll','A0603Capture.exe')
    $supportPaths=@("$supportRoot/Manifest.json") + @($supportNames|ForEach-Object {"$supportRoot/$_"})
    $supportTree=Join-Path (Export-Tree $repo $supportRevision 'CaptureSupport' $supportPaths) $supportRoot
    $supportManifest=Join-Path $supportTree 'Manifest.json'
    if ((Invoke-Git hash-object --no-filters -- $supportManifest) -cne $supportBlob) { throw 'Capture-support manifest blob mismatch' }
    $support=Get-Content -Raw -LiteralPath $supportManifest|ConvertFrom-Json
    if ($support.Schema -ne 1 -or $support.Source -cne 'a05192a37960883f0504f0b3661bce3aa234b553' -or
        $support.Files.Count -ne 2 -or @(Compare-Object $supportNames @($support.Files.Name) -CaseSensitive).Count) {
        throw 'Unexpected capture-support manifest'
    }
    foreach ($row in $support.Files) { Assert-EvidenceBytes (Join-Path $supportTree $row.Name) $row }
    $preflight.CaptureSupport=[ordered]@{Revision=$supportRevision;ManifestBlob=$supportBlob;VerifiedFiles=$support.Files.Count;DllReplacement='NOT_RUN'}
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
        'D0-Diagnostic' {'Adaptive-D0-Diagnostic'}
        default {$FieldCase}
    }
    $options = @{Case=$case;AdaptiveStage4Tree=$tree;OutputRoot=$FieldRoot}
    if ($OrdinaryA0603) {
        $options.Remove('AdaptiveStage4Tree')
        $options.OrdinaryA0603Tree=$ordinaryTree
        if ($FieldCase -ceq 'A06-03-CaptureDll') { $options.A0603CaptureSupportTree=$supportTree }
        if ($A0603AutoControl) { $options.A0603AutoControl=$A0603AutoControl }
        if ($A0603PlaybackInstall) { $options.A0603PlaybackInstall=$true }
    }
    if ($FieldCase.EndsWith('-Fixed')) { $options.AdaptiveFixedControl=$true }
    if (-not $A0603PlaybackInstall -and (($OrdinaryA0603 -and $FieldCase -ceq 'A06-03') -or
        (-not $CheckFieldInputs -and $FieldCase -in 'Shared-App','Shared-Windows','A06-03'))) {
        $fixture = Join-Path $out 'Stage4-48k-stereo.wav'
        New-PlaybackFixture $fixture
        Write-Host "PLAYBACK_FIXTURE=$fixture SHA256=$((Get-FileHash -LiteralPath $fixture).Hash)"
        if ($OrdinaryA0603) {
            $prepared = Join-Path $env:USERPROFILE 'Downloads\Stage4-48k-stereo.wav'
            if (-not (Test-Path -LiteralPath $prepared -PathType Leaf) -or
                (Get-FileHash -LiteralPath $prepared).Hash -cne (Get-FileHash -LiteralPath $fixture).Hash) {
                throw 'Prepared Downloads WAV is missing or differs from the fixed 60-second fixture'
            }
            $fixture = $prepared
            Write-Host "APP_PLAYBACK_FIXTURE=$fixture SHA256=$((Get-FileHash -LiteralPath $fixture).Hash)"
            if ($A0603AutoControl) {
                $player='D:\11.Music\foobar2000-DarkOne\foobar2000.exe'
                if ((Get-FileHash -LiteralPath $player).Hash -cne 'C9B869BF1855D0D2D996307FBA1BE307A5571A9C8522B6C212547C3B42BADB56') {
                    throw 'Designated automatic player identity differs'
                }
                Write-Host "A0603_AUTO_CONTROL=$A0603AutoControl"
            }
        }
        $options.AdaptiveFixture=$fixture
    }
    if ($CheckFieldInputs) {
        $options.AdaptiveCheckOnly=$true
        & $fieldPath @options
        return
    }
    if ($FieldCase -ceq 'A06-03-CaptureDll') {
        & $fieldPath @options
        $preflight.CaptureSupport.DllReplacement='COMPLETED'
        $preflight | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $preflightPath -Encoding utf8
        return
    }
    $pointer = Join-Path $out 'FieldReceiptPointer.json'
    $options.AdaptiveReceiptPointer=$pointer
    $fieldError = $null
    try { & $fieldPath @options } catch { $fieldError = $_ }
    if (-not $A0603PlaybackInstall -and (Test-Path -LiteralPath $pointer -PathType Leaf)) {
        $publishedRun = (Get-Content -Raw -LiteralPath $pointer | ConvertFrom-Json).RunId
        try { Publish-FieldReceipt $publishedRun }
        catch {
            $publicationError = "Evidence publication failed. Re-run with -PublishRun $publishedRun. $($_.Exception.Message)"
            if (-not $fieldError) { throw $publicationError }
            Write-Warning $publicationError
        }
    }
    if ($fieldError) { throw $fieldError }
}
if ($FieldCase) {
    Invoke-FieldCase $FieldCase
    if ($CheckFieldInputs) { $preflight.CheckedFieldCases += $FieldCase }
} elseif ($CheckFieldInputs) {
    foreach ($mode in 'ASIO','ASIO-Fixed','Exclusive','Exclusive-Fixed','D0-Diagnostic','Shared-App','Shared-Windows','Recover') {
        Invoke-FieldCase $mode
        $preflight.CheckedFieldCases += $mode
    }
}
if ($CheckFieldInputs) { $preflight | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $preflightPath -Encoding utf8 }
