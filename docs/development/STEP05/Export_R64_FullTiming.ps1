# Export or package an existing R6.4 trace. No driver or WPR changes.
[CmdletBinding()]
param([string]$ResumeDirectory)
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$etlHash = 'D003CB22628CEC5D05CFD6E63DAA49225DB6DDE0E6D38868FD0BBCFEFC46CAB7'
$zipHash = 'E4CA7B1B5D0B2F26C005BF5A6DC71B61A6DAE6339CEA1EB94C37C8ABE3719D68'
function Hash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }

Add-Type -AssemblyName System.IO.Compression.FileSystem
if ($ResumeDirectory) {
    $existing = Get-Item -LiteralPath $ResumeDirectory
    $lab = Get-Item -LiteralPath $root
    if (-not $existing.PSIsContainer -or $existing.Parent.FullName -ine $lab.FullName -or
        $existing.Name -notmatch '^R64_FullTiming_\d{8}-\d{6}_[0-9a-f]{8}$') {
        throw 'Resume requires an existing R64_FullTiming directory directly under Downloads\SoundDeviceLab.'
    }
    $out = $existing.FullName
    $identity = Get-Content -LiteralPath (Join-Path $out 'ExportIdentity.json') -Raw | ConvertFrom-Json
    if ($identity.OriginalTraceSHA256 -cne $etlHash -or $identity.OriginalPcmZipSHA256 -cne $zipHash -or
        $identity.StartUs -ne 0 -or $identity.EndUs -ne 11000000) {
        throw 'The existing export identity does not match the pinned trace and full time range.'
    }
} else {
    $etls = @(Get-ChildItem -LiteralPath $root -Directory -Filter 'STEP07_R64_Trace52_*_SystemTrace' |
        ForEach-Object { Join-Path $_.FullName 'CPU_Power.etl' } |
        Where-Object { (Test-Path -LiteralPath $_ -PathType Leaf) -and (Hash $_) -ceq $etlHash })
    $zips = @(Get-ChildItem -LiteralPath $root -File -Filter 'STEP07_R64_Trace52_*.zip' |
        Where-Object { (Hash $_.FullName) -ceq $zipHash })
    if ($etls.Count -ne 1 -or $zips.Count -ne 1) { throw 'Original R64 ETL/PCM ZIP identity not uniquely available. No new measurement.' }
    $x = Get-Command xperf.exe -ErrorAction SilentlyContinue
    $xperf = if ($x) { $x.Source } else { Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\Windows Performance Toolkit\xperf.exe' }
    if (-not (Test-Path -LiteralPath $xperf -PathType Leaf)) { throw 'Existing xperf unavailable. No installation.' }
    $out = Join-Path $root ('R64_FullTiming_'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
    New-Item -ItemType Directory -Path $out | Out-Null
    $arc = [IO.Compression.ZipFile]::OpenRead($zips[0].FullName)
    try {
        foreach ($name in @('P2_observations.csv','Submissions.csv','Boundary.csv','QpcBrackets.json','Clock.csv','FileHashes.csv')) {
            $e = @($arc.Entries | Where-Object { $_.Name -ceq $name })
            if ($e.Count -ne 1) { throw "Expected unique original entry: $name" }
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e[0], (Join-Path $out $name), $false)
        }
    } finally { $arc.Dispose() }
    # Preserve a pre-roll for resolution changes already in effect at the first P1.
    $originUs = 5381046945.8
    $startUs = 0
    $endUs = 11000000
    @{
        OriginalTraceSHA256 = $etlHash
        OriginalPcmZipSHA256 = $zipHash
        OriginUs = $originUs
        StartUs = $startUs
        EndUs = $endUs
        Alignment = 'Prior empirical R64 alignment, not exact'
        DiagnosticOnly = $true
        NewMeasurement = $false
        DeviceChange = $false
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'ExportIdentity.json') -Encoding UTF8

    $stats = Join-Path (Split-Path -Parent $etls[0]) 'TraceStats.txt'
    $statsOutput = Join-Path $out 'TraceStats.txt'
    if (Test-Path -LiteralPath $stats -PathType Leaf) {
        Copy-Item -LiteralPath $stats -Destination $statsOutput
    } else {
        & $xperf -i $etls[0] -o $statsOutput -a tracestats
        if ($LASTEXITCODE -ne 0) { throw 'TraceStats export failed' }
    }
    $dump = Join-Path $out 'FullTiming.txt'
    & $xperf -i $etls[0] -o $dump -a dumper -range $startUs $endUs
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $dump -PathType Leaf) -or (Get-Item -LiteralPath $dump).Length -eq 0) {
        throw 'Full timing export failed. Partial files retained.'
    }
}

function Describe-File([System.IO.FileInfo]$file) {
    [pscustomobject]@{File=$file.Name; Bytes=$file.Length; SHA256=(Hash $file.FullName)}
}

$inputNames = @(
    'P2_observations.csv', 'Submissions.csv', 'Boundary.csv', 'QpcBrackets.json',
    'Clock.csv', 'FileHashes.csv', 'ExportIdentity.json', 'TraceStats.txt', 'FullTiming.txt'
)
$manifestName = 'ExportHashes.csv'
$unexpected = @(Get-ChildItem -LiteralPath $out -Force | Where-Object {
    $_.PSIsContainer -or ($_.Name -cnotin $inputNames -and $_.Name -cne $manifestName)
})
if ($unexpected.Count -gt 0) { throw 'Unexpected items in the evidence directory.' }
$inputFiles = @(
    foreach ($name in $inputNames) {
        $file = Get-Item -LiteralPath (Join-Path $out $name)
        if ($file.PSIsContainer -or $file.Length -eq 0) { throw "Incomplete export input: $name" }
        $file
    }
)
# Finish reading all inputs before opening the manifest for writing.
$manifestRows = @($inputFiles | ForEach-Object { Describe-File $_ })
$manifestRows | Export-Csv -LiteralPath (Join-Path $out $manifestName) -NoTypeInformation -Encoding UTF8

$downloads = Split-Path -Parent $root
$name = Split-Path -Leaf $out
$archive = Join-Path $downloads ($name + '.zip')
[IO.Compression.ZipFile]::CreateFromDirectory($out, $archive, [IO.Compression.CompressionLevel]::Optimal, $false)
$zip = Get-Item -LiteralPath $archive
$archiveIdentity = Describe-File $zip
$delivery = @($zip)
if ($zip.Length -gt 500000000) {
    $seven = Get-Command 7z.exe -ErrorAction SilentlyContinue
    $sevenPath = if ($seven) { $seven.Source } else { Join-Path $env:ProgramFiles '7-Zip\7z.exe' }
    if (-not (Test-Path -LiteralPath $sevenPath -PathType Leaf)) {
        throw "7-Zip is required for this oversized ZIP. The unsplit ZIP is retained at $archive."
    }
    $volumeBase = Join-Path $downloads ($name + '.7z')
    & $sevenPath a -t7z -mx=0 -v450m $volumeBase $archive
    if ($LASTEXITCODE -ne 0) { throw '7-Zip split failed. The original ZIP was retained.' }
    & $sevenPath t ($volumeBase + '.001')
    if ($LASTEXITCODE -ne 0) { throw '7-Zip volume verification failed. The original ZIP was retained.' }
    $delivery = @(Get-ChildItem -LiteralPath $downloads -File -Filter ($name + '.7z.*') | Sort-Object Name)
    if ($delivery.Count -lt 2 -or @($delivery | Where-Object Length -gt 500000000).Count -gt 0) {
        throw 'Unexpected split volume inventory. The original ZIP was retained.'
    }
}
$hashList = Join-Path $downloads ($name + '_SHA256.csv')
$hashRows = foreach ($file in $delivery) {
    if ($file.FullName -eq $zip.FullName) { $archiveIdentity } else { Describe-File $file }
}
if ($delivery.Count -gt 1) { $hashRows = @($archiveIdentity) + @($hashRows) }
$hashRows | Export-Csv -LiteralPath $hashList -NoTypeInformation -Encoding UTF8
Write-Host "HASH_LIST=$hashList"
foreach ($file in $delivery) { Write-Host "SEND=$($file.FullName)" }
Write-Host 'Trace exports can contain host metadata. Share only through the designated private evidence channel.'
