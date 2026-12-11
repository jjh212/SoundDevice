# Recover the verified existing Stage 2 archive and package only the requested CSVs.
[CmdletBinding()]
param([string]$SourceZip, [string]$RunFolder, [string]$FirstVolume)
$ErrorActionPreference = 'Stop'
$downloads = Join-Path $env:USERPROFILE 'Downloads'
$zipName = 'STEP07_Integrated_U01_R2_Long_S2_20261211-233251_564ce6da.zip'
$zipHash = '47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534'
$zipBytes = 589779284
$runFolderName = [IO.Path]::GetFileNameWithoutExtension($zipName)
$specified = @($SourceZip,$RunFolder,$FirstVolume | Where-Object { $_ })
if ($specified.Count -gt 1) { throw 'Specify just one source path.' }

function Find-7Zip {
    $found = Get-Command 7z.exe -CommandType Application -ErrorAction SilentlyContinue
    $path = if ($found) { $found.Source } else { Join-Path $env:ProgramFiles '7-Zip\7z.exe' }
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw 'Installed 7-Zip is required to use split volumes.' }
    return $path
}

function Test-Original([System.IO.FileInfo]$file) {
    return ($file -and $file.Length -eq $zipBytes -and
        (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -eq $zipHash)
}

$original = $null
$folder = $null
$volume = $null
if ($SourceZip) {
    $original = Get-Item -LiteralPath $SourceZip
    if (-not (Test-Original $original)) { throw 'The supplied ZIP does not match the frozen Stage 2 archive.' }
} elseif ($RunFolder) {
    $folder = Get-Item -LiteralPath $RunFolder
} elseif ($FirstVolume) {
    $volume = Get-Item -LiteralPath $FirstVolume
} else {
    $original = Get-ChildItem -LiteralPath $downloads -Recurse -File -Filter $zipName |
        Where-Object { Test-Original $_ } | Select-Object -First 1
    if (-not $original) {
        $folder = Get-ChildItem -LiteralPath $downloads -Recurse -Directory -Filter $runFolderName | Select-Object -First 1
    }
    if (-not $original -and -not $folder) {
        $pairs = @(Get-ChildItem -LiteralPath $downloads -Recurse -File -Filter '*.001' |
            Where-Object {
                if ($_.Length -ne 314572800) { return $false }
                $secondPath = $_.FullName.Substring(0, $_.FullName.Length - 4) + '.002'
                (Test-Path -LiteralPath $secondPath -PathType Leaf) -and
                    (Get-Item -LiteralPath $secondPath).Length -eq 275206710
            })
        $named = @($pairs | Where-Object { $_.Name -match '564ce6da|233251' })
        if ($named.Count -eq 1) { $volume = $named[0] }
        elseif ($pairs.Count -eq 1) { $volume = $pairs[0] }
        elseif ($pairs.Count -gt 1) {
            throw 'Several volume pairs match the recorded sizes. Run with -FirstVolume and the exact .001 path.'
        }
    }
}
if (-not $original -and -not $folder -and -not $volume) {
    throw 'No matching run folder, ZIP, or two-volume archive was found under Downloads. You can pass -RunFolder, -SourceZip, or -FirstVolume if it was saved elsewhere.'
}

$runName = 'SoundDevice_S2_Selected_' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
$out = Join-Path $downloads $runName
$seven = $null
if ($volume) {
    if ($volume.Extension -ne '.001' -or $volume.Length -ne 314572800) { throw 'Unexpected first volume identity.' }
    $secondPath = $volume.FullName.Substring(0, $volume.FullName.Length - 4) + '.002'
    $second = Get-Item -LiteralPath $secondPath
    if ($second.Length -ne 275206710) { throw 'Unexpected second volume size.' }
    $seven = Find-7Zip
    $recovered = Join-Path (Join-Path $downloads 'SoundDeviceLab') ($runName + '_Recovered')
    $null = New-Item -ItemType Directory -Path $recovered -Force
    & $seven e $volume.FullName $zipName "-o$recovered" -aos
    if ($LASTEXITCODE -ne 0) { throw 'The split archive could not be restored.' }
    $original = Get-Item -LiteralPath (Join-Path $recovered $zipName)
    if (-not (Test-Original $original)) { throw 'Restored ZIP SHA256 does not match.' }
}

$sourceKind = 'ZIP_SHA256_VERIFIED'
$cases = @('A_72','A_480','A_4800','B05','B12','B25')
$names = @('P2_observations','Submissions','Boundary','Clock','DelayMetrics')
if ($folder) {
    $status = Get-Content -LiteralPath (Join-Path $folder.FullName 'RunStatus.json') -Raw | ConvertFrom-Json
    if ($status.Stage -ne 2 -or
        $status.DiagnosticSource -ne '1cc792f2c234e2e0985143571127f1b17b3d6677' -or
        $status.RunnerSHA256 -ne '71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93' -or
        $status.SignedSysSHA256 -ne '7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E') {
        throw 'Retained run folder does not match the frozen Stage 2 identity.'
    }
    $manifest = @{}
    Import-Csv -LiteralPath (Join-Path $folder.FullName 'FileHashes.csv') | ForEach-Object {
        if ($manifest.ContainsKey($_.RelativePath)) { throw 'Duplicate retained manifest entry.' }
        $manifest.Add($_.RelativePath, $_)
    }
    $sourceKind = 'RETAINED_RUN_SELECTED_FILES_VERIFIED'
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$null = New-Item -ItemType Directory -Path $out
if ($folder) {
    foreach ($case in $cases) {
        foreach ($name in $names) {
            $relative = "$case\$name.csv"
            $inputFile = Join-Path $folder.FullName $relative
            if (-not (Test-Path -LiteralPath $inputFile -PathType Leaf)) { continue }
            $expected = $manifest[$relative]
            if (-not $expected -or (Get-Item -LiteralPath $inputFile).Length -ne [long]$expected.Bytes -or
                (Get-FileHash -LiteralPath $inputFile -Algorithm SHA256).Hash -ne $expected.SHA256) {
                throw "Retained file does not match the original manifest: $relative"
            }
            Copy-Item -LiteralPath $inputFile -Destination (Join-Path $out ($case + '_' + $name + '.csv'))
        }
    }
} else {
    $zip = [IO.Compression.ZipFile]::OpenRead($original.FullName)
    try {
        foreach ($entry in $zip.Entries) {
            if (($entry.FullName -replace '\\','/') -match '(?:^|/)(A_72|A_480|A_4800|B05|B12|B25)/(P2_observations|Submissions|Boundary|Clock|DelayMetrics)\.csv$') {
                $destination = Join-Path $out ($Matches[1] + '_' + $Matches[2] + '.csv')
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $destination, $false)
            }
        }
    } finally { $zip.Dispose() }
}
$missing = @($cases | Where-Object { -not (Test-Path -LiteralPath (Join-Path $out ($_ + '_P2_observations.csv')) -PathType Leaf) })
if ($missing.Count) { throw "Selected P1/P2 observations missing for: $($missing -join ', ')." }
[pscustomobject]@{
    SourceName=$zipName
    ExpectedOriginalZipSHA256=$zipHash
    SourceKind=$sourceKind
    Cases=$cases
} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'EvidenceIdentity.json') -Encoding UTF8

$result = "$out.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($out, $result)
$deliver = @(Get-Item -LiteralPath $result)
if ($deliver[0].Length -gt 500000000) {
    if (-not $seven) { $seven = Find-7Zip }
    & $seven a -t7z -mx=0 -v450m "$out.7z" $result
    if ($LASTEXITCODE -ne 0) { throw 'Output splitting failed; original selection ZIP is retained.' }
    & $seven t "$out.7z.001"
    if ($LASTEXITCODE -ne 0) { throw 'Output split verification failed.' }
    $deliver = @(Get-ChildItem -LiteralPath $downloads -File -Filter ($runName + '.7z.*') | Sort-Object Name)
    if ($deliver.Count -lt 2 -or @($deliver | Where-Object Length -gt 500000000).Count) { throw 'Unexpected output volume inventory.' }
}
foreach ($file in $deliver) {
    Write-Host "SEND=$($file.FullName)"
    Write-Host "SHA256=$((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash)"
}
