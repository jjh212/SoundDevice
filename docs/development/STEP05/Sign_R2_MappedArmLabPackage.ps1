# B01 lab signing of verified unsigned build. No installation.
[CmdletBinding()]
param([string]$UnsignedBuildZip)
$ErrorActionPreference = 'Stop'
$downloads = Join-Path $env:USERPROFILE 'Downloads'
$lab = Join-Path $downloads 'SoundDeviceLab'
$candidate = '6453b2a1876d1ed5f639b869f18f1edad36ec951'
$signer = '0E68E3B06A37FF62454387597B7BB463242015CB'
$expectedZip = 'A838F23D09A1C505C6A0935DB4121DBC821FFEB301C43865637AF8E139FB78C2'
$expectedSys = 'AD86F7A80365747B1DD47E93D05D3858C237303CA2D515F9C4F616ED2625DA37'
$expectedInf = 'E94784AA98F783B6BE5D42082F2229BD52A22B55CE6463E4535CAD84774C9EF9'
$expectedIdentity = '2F7F3D89A30A51EA839E3A3E974936C16A5869233FCD7FCF8046EA6A7BB00CAC'
$expectedMap = 'DFE702B975DAC6470456BBDE5042CABA7F3C374C6B10340F805A256ACD68CD16'
$wdk = '10.0.28000.0'

function Sha256([string]$path) {
    (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}

function Invoke-Checked([string]$tool, [string[]]$arguments, [string]$logName) {
    $log = Join-Path $evidence $logName
    & $tool @arguments 2>&1 | Tee-Object -FilePath $log
    if ($LASTEXITCODE -ne 0) { throw "$logName failed with exit code $LASTEXITCODE." }
}

function Assert-SignerTime {
    if ((Get-Date) -lt $cert.NotBefore -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter) {
        throw 'Existing lab signer does not have the required 60-minute validity margin.'
    }
}

function Get-PeSignatureOffsets([byte[]]$bytes) {
    if ($bytes.Length -lt 64 -or [BitConverter]::ToUInt16($bytes, 0) -ne 0x5a4d) {
        throw 'Invalid PE DOS header.'
    }
    $pe = [long][BitConverter]::ToUInt32($bytes, 0x3c)
    $optional = $pe + 24
    if ($pe -lt 64 -or $optional + 152 -gt $bytes.Length -or
        [BitConverter]::ToUInt32($bytes, [int]$pe) -ne 0x4550 -or
        [BitConverter]::ToUInt16($bytes, [int]($pe + 4)) -ne 0x8664 -or
        [BitConverter]::ToUInt16($bytes, [int]($pe + 20)) -lt 152 -or
        [BitConverter]::ToUInt16($bytes, [int]$optional) -ne 0x20b -or
        [BitConverter]::ToUInt32($bytes, [int]($optional + 108)) -lt 5) {
        throw 'Expected AMD64 PE32+ with a security directory.'
    }
    [pscustomobject]@{Checksum=[int]($optional+64); Security=[int]($optional+144)}
}

function Assert-SignedImage([string]$unsignedPath, [string]$signedPath) {
    $unsigned = [IO.File]::ReadAllBytes($unsignedPath)
    $signed = [IO.File]::ReadAllBytes($signedPath)
    $u = Get-PeSignatureOffsets $unsigned
    $s = Get-PeSignatureOffsets $signed
    $start = [long][BitConverter]::ToUInt32($signed, $s.Security)
    $length = [long][BitConverter]::ToUInt32($signed, ($s.Security + 4))
    if ($u.Security -ne $s.Security -or $u.Checksum -ne $s.Checksum -or
        [BitConverter]::ToUInt64($unsigned, $u.Security) -ne 0 -or
        $start -lt $unsigned.Length -or $start -gt $unsigned.Length + 7 -or
        $start % 8 -ne 0 -or $length -lt 8 -or $start + $length -ne $signed.Length) {
        throw 'Signed image has an unexpected certificate table layout.'
    }
    for ($i = $unsigned.Length; $i -lt $start; $i++) {
        if ($signed[$i] -ne 0) { throw 'Unexpected nonzero Authenticode alignment padding.' }
    }
    [Array]::Clear($unsigned, $u.Checksum, 4)
    [Array]::Clear($signed, $s.Checksum, 4)
    [Array]::Clear($signed, $s.Security, 8)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $unsignedImage = [BitConverter]::ToString($sha.ComputeHash($unsigned))
        $signedImage = [BitConverter]::ToString($sha.ComputeHash($signed, 0, $unsigned.Length))
        if ($unsignedImage -cne $signedImage) { throw 'Signed SYS image differs beyond PE signature fields.' }
        return $unsignedImage.Replace('-', '')
    } finally { $sha.Dispose() }
}

if (-not $UnsignedBuildZip) {
    $UnsignedBuildZip = Join-Path $downloads 'SoundDevice_PhaseB01_20261212-200557_4ef014be_UnsignedBuild.zip'
}
if ((Sha256 $UnsignedBuildZip) -ne $expectedZip) { throw 'Verified unsigned build ZIP SHA256 mismatch.' }

$kits = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) "Windows Kits\10\bin\$wdk"
$sign = Join-Path $kits 'x64\signtool.exe'
$inf2cat = Get-ChildItem -LiteralPath $kits -Filter Inf2Cat.exe -Recurse -File |
    Select-Object -First 1 -ExpandProperty FullName
if (-not (Test-Path -LiteralPath $sign -PathType Leaf) -or -not $inf2cat) {
    throw 'Existing pinned WDK SignTool or Inf2Cat not found.'
}
$cert = Get-Item -LiteralPath "Cert:\CurrentUser\My\$signer"
if (-not $cert.HasPrivateKey -or
    -not (Test-Path -LiteralPath "Cert:\LocalMachine\Root\$signer") -or
    -not (Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$signer")) {
    throw 'Existing lab signing key or trust entries are unavailable.'
}
Assert-SignerTime

$stamp = (Get-Date -Format 'yyyyMMdd-HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
$work = Join-Path $lab ('PhaseB01Signing_' + $stamp)
$unsigned = Join-Path $work 'Unsigned'
$evidence = Join-Path $work 'Evidence'
$package = Join-Path $evidence 'LabPackage'
$null = New-Item -ItemType Directory -Path $unsigned,$package -Force
Write-Host "SIGNING_LOG_FOLDER=$evidence"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$pins = @{
    'AudioCodec.sys'=$expectedSys; 'AudioCodec.inf'=$expectedInf
    'BuildIdentity.json'=$expectedIdentity; 'SourceBlobs.csv'=$expectedMap
}
$inputArchive = [IO.Compression.ZipFile]::OpenRead($UnsignedBuildZip)
try {
    if ($inputArchive.Entries.Count -ne $pins.Count) { throw 'Unexpected unsigned archive inventory.' }
    foreach ($name in $pins.Keys) {
        $entry = $inputArchive.GetEntry($name)
        if (-not $entry) { throw "Missing unsigned archive member: $name" }
        $targetPath = Join-Path $unsigned $name
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $targetPath, $false)
        if ((Sha256 $targetPath) -ne $pins[$name]) { throw "Unsigned member SHA256 mismatch: $name" }
    }
} finally { $inputArchive.Dispose() }

$sys = Join-Path $package 'AudioCodec.sys'
$inf = Join-Path $package 'AudioCodec.inf'
$cat = Join-Path $package 'AudioCodec.cat'
Copy-Item -LiteralPath (Join-Path $unsigned 'AudioCodec.sys'),(Join-Path $unsigned 'AudioCodec.inf') -Destination $package
Assert-SignerTime
Invoke-Checked $sign @('sign','/fd','SHA256','/sha1',$signer,$sys) 'SignSys.log'
$normalizedImageHash = Assert-SignedImage (Join-Path $unsigned 'AudioCodec.sys') $sys
Invoke-Checked $inf2cat @("/driver:$package",'/os:10_25H2_X64','/uselocaltime') 'Inf2Cat.log'
if ((Sha256 $inf) -ne $expectedInf) { throw 'INF changed during catalog generation.' }
Assert-SignerTime
Invoke-Checked $sign @('sign','/fd','SHA256','/sha1',$signer,$cat) 'SignCat.log'
foreach ($file in @($sys,$cat)) {
    $sig = Get-AuthenticodeSignature -LiteralPath $file
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ne $signer) {
        throw "Unexpected package trust or signer: $file"
    }
    Invoke-Checked $sign @('verify','/pa','/v',$file) ('Verify_' + [IO.Path]::GetFileName($file) + '.log')
}
foreach ($file in @($sys,$inf)) {
    Invoke-Checked $sign @('verify','/pa','/v','/c',$cat,$file) ('Catalog_' + [IO.Path]::GetFileName($file) + '.log')
}
Assert-SignerTime
Copy-Item -LiteralPath (Join-Path $unsigned 'BuildIdentity.json'),(Join-Path $unsigned 'SourceBlobs.csv') -Destination $evidence
[ordered]@{
    CandidateDriver=$candidate; InputZipSHA256=$expectedZip; UnsignedSysSHA256=$expectedSys
    SignedSysSHA256=(Sha256 $sys); InfSHA256=(Sha256 $inf); CatSHA256=(Sha256 $cat)
    NormalizedImageSHA256=$normalizedImageHash; SignedImageEquivalent=$true
    SignerThumbprint=$signer; SignerExpiresUtc=$cert.NotAfter.ToUniversalTime().ToString('o')
    CatalogPlatform='10_25H2_X64'; AuthenticodePolicyVerified=$true; CatalogMembershipVerified=$true
    LabOnly=$true; Installed=$false; FieldTestRun=$false; FieldApproval=$false
} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence 'SigningIdentity.json') -Encoding UTF8

$result = Join-Path $downloads ("SoundDevice_PhaseB01_$stamp" + '_LabSigned.zip')
[IO.Compression.ZipFile]::CreateFromDirectory($evidence, $result)
$zip = [IO.Compression.ZipFile]::OpenRead($result)
try {
    $pairs = @(
        @('LabPackage/AudioCodec.sys',$sys), @('LabPackage/AudioCodec.inf',$inf), @('LabPackage/AudioCodec.cat',$cat)
    )
    foreach ($pair in $pairs) {
        $matchesInZip = @($zip.Entries | Where-Object { ($_.FullName -replace '\\','/') -ieq $pair[0] })
        $entry = $matchesInZip | Select-Object -First 1
        if ($matchesInZip.Count -ne 1 -or $entry.Length -ne (Get-Item -LiteralPath $pair[1]).Length) {
            throw "Missing or truncated lab ZIP entry: $($pair[0])"
        }
        $stream = $entry.Open()
        $sha = [Security.Cryptography.SHA256]::Create()
        try {
            $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','')
            if ($hash -ne (Sha256 $pair[1])) { throw "Lab ZIP entry hash mismatch: $($pair[0])" }
        } finally {
            $stream.Dispose()
            $sha.Dispose()
        }
    }
} finally { $zip.Dispose() }
Write-Host "SEND=$result"
Write-Host "SHA256=$(Sha256 $result)"
