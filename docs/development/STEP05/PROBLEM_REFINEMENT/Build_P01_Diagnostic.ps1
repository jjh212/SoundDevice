# P01-D01 fault-boundary diagnostic build; no install/signing or P01 PASS. Reuse the frozen R2 incremental cache in an isolated copy.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-f]{40}
$ErrorActionPreference = 'Stop'
$base = '1cc792f2c234e2e0985143571127f1b17b3d6677'
$candidate = $CandidateRevision
$identityHash = '6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D'
$expectedInf = '9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304'
$testerHash = 'FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
$wdk = '10.0.28000.0'
$downloads = Join-Path $env:USERPROFILE 'Downloads'
$lab = Join-Path $downloads 'SoundDeviceLab'
$driverRel = 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
$git = (Get-Command git.exe -CommandType Application).Source

function Sha256([string]$path) {
    (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function GitBlob([string]$path) {
    $value = & $git hash-object --no-filters -- $path
    if ($LASTEXITCODE -ne 0 -or $value -notmatch '^[a-f0-9]{40}$') {
        throw "Could not identify source blob: $path"
    }
    $value
}
if (-not $BuildIdentityPath) {
    $run = Join-Path $lab 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
    $BuildIdentityPath = Join-Path $run 'BuildIdentity.json'
    if (-not (Test-Path -LiteralPath $BuildIdentityPath -PathType Leaf)) {
        $stage2Name = 'STEP07_Integrated_U01_R2_Long_S2_20261211-233251_564ce6da'
        $retained = Get-ChildItem -LiteralPath $downloads -Recurse -Directory -Filter $stage2Name |
            ForEach-Object { Join-Path $_.FullName 'Original60s_BuildIdentity.json' } |
            Where-Object { (Test-Path -LiteralPath $_ -PathType Leaf) -and (Sha256 $_) -eq $identityHash } |
            Select-Object -First 1
        if ($retained) { $BuildIdentityPath = $retained }
    }
}
if (-not (Test-Path -LiteralPath $BuildIdentityPath -PathType Leaf)) {
    throw 'Frozen R2 BuildIdentity.json not found. Supply its existing path with -BuildIdentityPath.'
}
if ((Sha256 $BuildIdentityPath) -ne $identityHash) { throw 'Frozen build identity SHA256 mismatch.' }
$identity = Get-Content -LiteralPath $BuildIdentityPath -Raw | ConvertFrom-Json
if ($identity.DiagnosticSource -cne $base -or $identity.TesterSHA256 -ne $testerHash) {
    throw 'Frozen driver or tester identity mismatch.'
}
$original = (Get-Item -LiteralPath (Join-Path $identity.BuildRoot 'Source')).FullName
$packRel = Join-Path $driverRel 'x64\Release\AudioCodec'
$originalPack = Join-Path $original $packRel
function AssertFrozenPackage {
    if ((Sha256 (Join-Path $originalPack 'AudioCodec.sys')) -ne $identity.UnsignedSysSHA256 -or
        (Sha256 (Join-Path $originalPack 'AudioCodec.inf')) -ne $expectedInf) {
        throw 'Frozen incremental build outputs do not match the reference.'
    }
}
AssertFrozenPackage

$map = @(@'
Path,Frozen,Candidate
product/e02/Directory.Build.props,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb
product/e02/LICENSE,6ef3ee38d1ce61958787dda3b8c669627b248080,6ef3ee38d1ce61958787dda3b8c669627b248080
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf,fb0054fd680d7d35763311ed710d7ffc12d68e85,fb0054fd680d7d35763311ed710d7ffc12d68e85
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln,1cedca2703f1d704f8d599fa786b415249fc94e2,1cedca2703f1d704f8d599fa786b415249fc94e2
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj,e7717306aff68f7deee398502cf089de9569b58a,e7717306aff68f7deee398502cf089de9569b58a
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj.Filters,0b882019e8afcc42f75c792f1aae881081d2c7f1,0b882019e8afcc42f75c792f1aae881081d2c7f1
product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp,3bb580dbe5bd34df10be5646dadb0342dda017b7,3bb580dbe5bd34df10be5646dadb0342dda017b7
product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp,02b60c174b946d1f1148fd967d96300a8b60399b,02b60c174b946d1f1148fd967d96300a8b60399b
product/e02/audio/Acx/Samples/AudioCodec/Driver/DriverSettings.h,65aa7f5b970d25a28ba8547025cc8cd7736586ce,65aa7f5b970d25a28ba8547025cc8cd7736586ce
product/e02/audio/Acx/Samples/AudioCodec/Driver/ReadMe.txt,ebc61c6da930d73d80ff5895d2ba856fe876ccbc,ebc61c6da930d73d80ff5895d2ba856fe876ccbc
product/e02/audio/Acx/Samples/AudioCodec/Driver/Resources.rc,04205adb76e36de8d669a4d8581f2c2f8f45e8a3,04205adb76e36de8d669a4d8581f2c2f8f45e8a3
product/e02/audio/Acx/Samples/Common/CaptureCircuit.cpp,ba205a90703cd56f75248f61a0a88416d65edb7b,ba205a90703cd56f75248f61a0a88416d65edb7b
product/e02/audio/Acx/Samples/Common/CircuitHelper.cpp,bfff74b2292142e513256802ba896e92bfd6dad9,bfff74b2292142e513256802ba896e92bfd6dad9
product/e02/audio/Acx/Samples/Common/CircuitHelper.h,589381534baf7d34cd587a202b12d4de278a22b7,589381534baf7d34cd587a202b12d4de278a22b7
product/e02/audio/Acx/Samples/Common/KeywordDetector.cpp,f34767450f563a51675586db6e54b878bdfe3287,f34767450f563a51675586db6e54b878bdfe3287
product/e02/audio/Acx/Samples/Common/KeywordDetector.h,2d5293b861a915441e152770711647a95e15f532,2d5293b861a915441e152770711647a95e15f532
product/e02/audio/Acx/Samples/Common/NewDelete.cpp,583d36c5c2bd622d5ceb76940ca5334f3ff35838,583d36c5c2bd622d5ceb76940ca5334f3ff35838
product/e02/audio/Acx/Samples/Common/NewDelete.h,fb660ff9cca6b4b416d39deee81a4693dcab865a,fb660ff9cca6b4b416d39deee81a4693dcab865a
product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp,1e69408a54a8de1737e81fa6a2af5d819466e0c2,a6b10954af7b6f93a400762df9afd17dfa4fe989
product/e02/audio/Acx/Samples/Common/PcmDelivery.h,97e3fc79761f29afdc2ec903f662d7a59101af93,ee4c4e5aeef262b8e50a92e7716b0d981a5438ca
product/e02/audio/Acx/Samples/Common/Private.h,da89ef78526783348c37cc0d590e8ddd6cb78671,da89ef78526783348c37cc0d590e8ddd6cb78671
product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp,24722af2360a963fc6c381d4d3b8b623994c078c,24722af2360a963fc6c381d4d3b8b623994c078c
product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj,2e039e197cd4d83acfa7e96d1c83891da0446850,2e039e197cd4d83acfa7e96d1c83891da0446850
product/e02/audio/Acx/Samples/Common/SaveData.cpp,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93
product/e02/audio/Acx/Samples/Common/SaveData.h,8ef0b8429793b57961741ee1fb5ad30d2b60e512,8ef0b8429793b57961741ee1fb5ad30d2b60e512
product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp,0dfbd4e5c5e1cf55924d2844364550f17f7932cc,0dfbd4e5c5e1cf55924d2844364550f17f7932cc
product/e02/audio/Acx/Samples/Common/SimPeakMeter.h,7203f299c9d725561cc4040d18f6674aa127811b,7203f299c9d725561cc4040d18f6674aa127811b
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,72687caad42fb6980bbd19eb1e9237b4088641b8,0f35a47d97c029078bff31c24ce6c67f684c46d8
product/e02/audio/Acx/Samples/Common/StreamEngine.h,15280ded54dece7d834ba374558be8cbf8e0f037,15280ded54dece7d834ba374558be8cbf8e0f037
product/e02/audio/Acx/Samples/Common/ToneGenerator.cpp,fc30e3b282d3ff36bdeccf47ab255beef4fe1974,fc30e3b282d3ff36bdeccf47ab255beef4fe1974
product/e02/audio/Acx/Samples/Common/ToneGenerator.h,9de138f8371b18537b8adfbc0342d20ce50dc02c,9de138f8371b18537b8adfbc0342d20ce50dc02c
product/e02/audio/Acx/Samples/Common/Trace_macros.h,5291b39166c69de0eb620886175be6fbea95447d,5291b39166c69de0eb620886175be6fbea95447d
product/e02/audio/Acx/Samples/Common/WaveReader.cpp,4fa6eae90e4e13140fe0115a824080f51fed445a,4fa6eae90e4e13140fe0115a824080f51fed445a
product/e02/audio/Acx/Samples/Common/WaveReader.h,08516be7944832a0a6394658909241252ab76496,08516be7944832a0a6394658909241252ab76496
product/e02/audio/Acx/Samples/Inc/AudioFormats.h,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864
product/e02/audio/Acx/Samples/Inc/cpp_utils.h,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5
product/e02/audio/Acx/Samples/Shared/PcmContract.h,4635c4f17110a094595bc2a0a93dab2aa759f5d4,4635c4f17110a094595bc2a0a93dab2aa759f5d4
product/e02/audio/Acx/Samples/Shared/Public.h,f1e9da3bd6101a503f620a31fa3d2ec471009161,f1e9da3bd6101a503f620a31fa3d2ec471009161
product/e02/audio/Acx/Samples/Shared/Trace.h,01478bfca8b7de8948cea3f1c62fd3db0a9256cc,01478bfca8b7de8948cea3f1c62fd3db0a9256cc
product/e02/consumer/PcmClient.h,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed
product/e02/consumer/PcmReceiver.cpp,763bd2865e5e4905100fde30d10f104951380c06,763bd2865e5e4905100fde30d10f104951380c06
product/e02/provenance/E02_Acquisition_1ms.patch,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18
product/e02/provenance/source_blobs.csv,7bff2b546faddcda984b6f15097c68685670c320,7bff2b546faddcda984b6f15097c68685670c320
product/e02/tools/PcmStep04Test.cpp,39020080957d44d3c49fd900e399be376ce4ba6b,39020080957d44d3c49fd900e399be376ce4ba6b
'@ | ConvertFrom-Csv)
$changed = @($map | Where-Object { $_.Frozen -cne $_.Candidate })
if ($map.Count -ne 44 -or $changed.Count -ne 3) { throw 'Unexpected candidate source map.' }
foreach ($row in $map) {
    if ((GitBlob (Join-Path $original $row.Path)) -cne $row.Frozen) {
        throw "Frozen source mismatch: $($row.Path)"
    }
}

$installDir = [Environment]::GetFolderPath('ProgramFilesX86')
$vswhere = Join-Path $installDir 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if ($LASTEXITCODE -ne 0 -or -not $vs) { throw 'Existing Visual Studio MSBuild and C++ x64 tools were not found.' }
$msbuild = Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
if (-not (Test-Path -LiteralPath $msbuild -PathType Leaf)) { throw 'x64 MSBuild is unavailable.' }

$cache = Join-Path $lab ('P01DiagBuild_' + $candidate.Substring(0,12))
$source = Join-Path $cache 'Source'
if ([IO.Path]::GetFullPath($source) -ieq $original) { throw 'Candidate build must use a separate copy.' }
$null = New-Item -ItemType Directory -Path $cache -Force
$lock = [IO.File]::Open((Join-Path $cache 'Build.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    $stamp = (Get-Date -Format 'yyyyMMdd-HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $run = Join-Path $cache ('Build_' + $stamp)
    $null = New-Item -ItemType Directory -Path $run
    Write-Host "BUILD_LOG_FOLDER=$run"
    if (-not (Test-Path -LiteralPath $source -PathType Container)) {
        $null = New-Item -ItemType Directory -Path $source
        $robocopy = Join-Path $env:windir 'System32\robocopy.exe'
        & $robocopy $original $source /E /COPY:DAT /DCOPY:DAT /R:0 /W:0 /XJ /NFL /NDL /NP |
            Set-Content -LiteralPath (Join-Path $run 'CloneBuildTree.log') -Encoding UTF8
        if ($LASTEXITCODE -ge 8) { throw "Could not copy frozen incremental cache: $LASTEXITCODE" }
    }

    foreach ($row in $map) {
        $blob = GitBlob (Join-Path $source $row.Path)
        if ($blob -cne $row.Frozen -and $blob -cne $row.Candidate) {
            throw "Unexpected file in candidate cache: $($row.Path)"
        }
    }
    foreach ($row in $changed) {
        $path = Join-Path $source $row.Path
        if ((GitBlob $path) -cne $row.Candidate) {
            $download = Join-Path $run ([IO.Path]::GetFileName($row.Path))
            $uri = "https://raw.githubusercontent.com/jjh212/SoundDevice/$candidate/$($row.Path)"
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $download
            if ((GitBlob $download) -cne $row.Candidate) { throw "GitHub candidate source mismatch: $($row.Path)" }
            Copy-Item -LiteralPath $download -Destination $path
        }
    }
    foreach ($row in $map) {
        if ((GitBlob (Join-Path $source $row.Path)) -cne $row.Candidate) {
            throw "Candidate source mismatch: $($row.Path)"
        }
    }

    # A deliberate rerun may reuse the cache; recompile the changed translation units.
    foreach ($row in $changed) { (Get-Item -LiteralPath (Join-Path $source $row.Path)).LastWriteTimeUtc = [DateTime]::UtcNow }
    $driver = Join-Path $source $driverRel
    if (-not (Get-ChildItem -LiteralPath $driver -Recurse -File -Filter '*.tlog' | Select-Object -First 1)) {
        throw 'Incremental tracking cache is missing.'
    }
    $log = Join-Path $run 'Diagnostic_MSBuild.log'
    $binlog = Join-Path $run 'Diagnostic_MSBuild.binlog'
    $buildArgs = @(
        (Join-Path $driver 'AudioCodec.sln'), '/t:Build', '/m', '/nr:false',
        '/p:Configuration=Release', '/p:Platform=x64', '/p:PreferredToolArchitecture=x64',
        "/p:WindowsTargetPlatformVersion=$wdk", '/p:SignMode=Off', '/p:EnableInf2cat=false',
        '/p:SdpcmSyntheticTrace=true', '/v:minimal',
        "/flp:logfile=$log;verbosity=detailed", "/bl:$binlog"
    )
    & $msbuild @buildArgs
    if ($LASTEXITCODE -ne 0) { throw "Incremental x64 Build failed: $LASTEXITCODE" }

    $pack = Join-Path $source $packRel
    $sys = Sha256 (Join-Path $pack 'AudioCodec.sys')
    $inf = Sha256 (Join-Path $pack 'AudioCodec.inf')
    $release = Join-Path $driver 'x64\Release'
    if ($sys -eq $identity.UnsignedSysSHA256 -or (Sha256 (Join-Path $release 'AudioCodec.sys')) -ne $sys -or
        (Sha256 (Join-Path $release 'AudioCodec.inf')) -ne $inf) {
        throw 'Candidate package does not match the new linked output.'
    }
    $buildText = Get-Content -LiteralPath $log -Raw
    if ($buildText -notmatch '(?im)CL\.exe[^\r\n]*StreamEngine\.cpp' -or
        $buildText -notmatch '(?im)CL\.exe[^\r\n]*PcmDelivery\.cpp' -or
        $buildText -notmatch '(?im)link\.exe[^\r\n]*AudioCodec\.sys') {
        throw 'No compile/link proof in this build log. If already built, use the previous verified ZIP.'
    }
    AssertFrozenPackage
    foreach ($row in $map) {
        if ((GitBlob (Join-Path $original $row.Path)) -cne $row.Frozen -or
            (GitBlob (Join-Path $source $row.Path)) -cne $row.Candidate) {
            throw "Unexpected source modification during Build: $($row.Path)"
        }
    }

    $evidence = Join-Path $run 'Evidence'
    $null = New-Item -ItemType Directory -Path $evidence
    Copy-Item -LiteralPath (Join-Path $pack 'AudioCodec.sys'),(Join-Path $pack 'AudioCodec.inf') -Destination $evidence
    $map | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $evidence 'SourceBlobs.csv')
    [ordered]@{
        FrozenDriver=$base; CandidateDriver=$candidate; Configuration='Release'; Platform='x64'
        WindowsTargetPlatformVersion=$wdk; Target='Build'; SyntheticTrace=$true
        Signed=$false; Installed=$false; FieldTestRun=$false
        FrozenBuildIdentitySHA256=$identityHash; SourceBlobsVerified=$map.Count
        ReusedTesterSHA256=$testerHash; UnsignedSysSHA256=$sys; InfSHA256=$inf
        MSBuildLogSHA256=(Sha256 $log); MSBuildBinlogSHA256=(Sha256 $binlog)
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence 'BuildIdentity.json') -Encoding UTF8
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $result = Join-Path $downloads ("SoundDevice_P01Diag_$stamp" + '_UnsignedBuild.zip')
    [IO.Compression.ZipFile]::CreateFromDirectory($evidence, $result)
    $zip = [IO.Compression.ZipFile]::OpenRead($result)
    try {
        $expectedFiles = @(Get-ChildItem -LiteralPath $evidence -File)
        if ($zip.Entries.Count -ne $expectedFiles.Count) { throw 'Build evidence ZIP entry count mismatch.' }
        foreach ($file in $expectedFiles) {
            $entry = $zip.GetEntry($file.Name)
            if (-not $entry -or $entry.Length -ne $file.Length) { throw "Missing or truncated ZIP entry: $($file.Name)" }
            $sha = [Security.Cryptography.SHA256]::Create()
            $stream = $entry.Open()
            try {
                $entryHash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '')
                if ($entryHash -ne (Sha256 $file.FullName)) { throw "ZIP entry hash mismatch: $($file.Name)" }
            } finally {
                $stream.Dispose()
                $sha.Dispose()
            }
        }
    } finally {
        $zip.Dispose()
    }
    Write-Host "SEND=$result"
    Write-Host "SHA256=$(Sha256 $result)"
} finally {
    $lock.Dispose()
}
)][string]$CandidateRevision,[string]$BuildIdentityPath)
$ErrorActionPreference = 'Stop'
$base = '1cc792f2c234e2e0985143571127f1b17b3d6677'
$candidate = '6453b2a1876d1ed5f639b869f18f1edad36ec951'
$identityHash = '6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D'
$expectedInf = '9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304'
$testerHash = 'FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
$wdk = '10.0.28000.0'
$downloads = Join-Path $env:USERPROFILE 'Downloads'
$lab = Join-Path $downloads 'SoundDeviceLab'
$driverRel = 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
$git = (Get-Command git.exe -CommandType Application).Source

function Sha256([string]$path) {
    (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function GitBlob([string]$path) {
    $value = & $git hash-object --no-filters -- $path
    if ($LASTEXITCODE -ne 0 -or $value -notmatch '^[a-f0-9]{40}$') {
        throw "Could not identify source blob: $path"
    }
    $value
}
if (-not $BuildIdentityPath) {
    $run = Join-Path $lab 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
    $BuildIdentityPath = Join-Path $run 'BuildIdentity.json'
    if (-not (Test-Path -LiteralPath $BuildIdentityPath -PathType Leaf)) {
        $stage2Name = 'STEP07_Integrated_U01_R2_Long_S2_20261211-233251_564ce6da'
        $retained = Get-ChildItem -LiteralPath $downloads -Recurse -Directory -Filter $stage2Name |
            ForEach-Object { Join-Path $_.FullName 'Original60s_BuildIdentity.json' } |
            Where-Object { (Test-Path -LiteralPath $_ -PathType Leaf) -and (Sha256 $_) -eq $identityHash } |
            Select-Object -First 1
        if ($retained) { $BuildIdentityPath = $retained }
    }
}
if (-not (Test-Path -LiteralPath $BuildIdentityPath -PathType Leaf)) {
    throw 'Frozen R2 BuildIdentity.json not found. Supply its existing path with -BuildIdentityPath.'
}
if ((Sha256 $BuildIdentityPath) -ne $identityHash) { throw 'Frozen build identity SHA256 mismatch.' }
$identity = Get-Content -LiteralPath $BuildIdentityPath -Raw | ConvertFrom-Json
if ($identity.DiagnosticSource -cne $base -or $identity.TesterSHA256 -ne $testerHash) {
    throw 'Frozen driver or tester identity mismatch.'
}
$original = (Get-Item -LiteralPath (Join-Path $identity.BuildRoot 'Source')).FullName
$packRel = Join-Path $driverRel 'x64\Release\AudioCodec'
$originalPack = Join-Path $original $packRel
function AssertFrozenPackage {
    if ((Sha256 (Join-Path $originalPack 'AudioCodec.sys')) -ne $identity.UnsignedSysSHA256 -or
        (Sha256 (Join-Path $originalPack 'AudioCodec.inf')) -ne $expectedInf) {
        throw 'Frozen incremental build outputs do not match the reference.'
    }
}
AssertFrozenPackage

$map = @(@'
Path,Frozen,Candidate
product/e02/Directory.Build.props,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb,7687e392c1f72c2c94fc8edf59ebb6470cdfdddb
product/e02/LICENSE,6ef3ee38d1ce61958787dda3b8c669627b248080,6ef3ee38d1ce61958787dda3b8c669627b248080
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.inf,fb0054fd680d7d35763311ed710d7ffc12d68e85,fb0054fd680d7d35763311ed710d7ffc12d68e85
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln,1cedca2703f1d704f8d599fa786b415249fc94e2,1cedca2703f1d704f8d599fa786b415249fc94e2
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj,e7717306aff68f7deee398502cf089de9569b58a,e7717306aff68f7deee398502cf089de9569b58a
product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.vcxproj.Filters,0b882019e8afcc42f75c792f1aae881081d2c7f1,0b882019e8afcc42f75c792f1aae881081d2c7f1
product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp,3bb580dbe5bd34df10be5646dadb0342dda017b7,3bb580dbe5bd34df10be5646dadb0342dda017b7
product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp,02b60c174b946d1f1148fd967d96300a8b60399b,02b60c174b946d1f1148fd967d96300a8b60399b
product/e02/audio/Acx/Samples/AudioCodec/Driver/DriverSettings.h,65aa7f5b970d25a28ba8547025cc8cd7736586ce,65aa7f5b970d25a28ba8547025cc8cd7736586ce
product/e02/audio/Acx/Samples/AudioCodec/Driver/ReadMe.txt,ebc61c6da930d73d80ff5895d2ba856fe876ccbc,ebc61c6da930d73d80ff5895d2ba856fe876ccbc
product/e02/audio/Acx/Samples/AudioCodec/Driver/Resources.rc,04205adb76e36de8d669a4d8581f2c2f8f45e8a3,04205adb76e36de8d669a4d8581f2c2f8f45e8a3
product/e02/audio/Acx/Samples/Common/CaptureCircuit.cpp,ba205a90703cd56f75248f61a0a88416d65edb7b,ba205a90703cd56f75248f61a0a88416d65edb7b
product/e02/audio/Acx/Samples/Common/CircuitHelper.cpp,bfff74b2292142e513256802ba896e92bfd6dad9,bfff74b2292142e513256802ba896e92bfd6dad9
product/e02/audio/Acx/Samples/Common/CircuitHelper.h,589381534baf7d34cd587a202b12d4de278a22b7,589381534baf7d34cd587a202b12d4de278a22b7
product/e02/audio/Acx/Samples/Common/KeywordDetector.cpp,f34767450f563a51675586db6e54b878bdfe3287,f34767450f563a51675586db6e54b878bdfe3287
product/e02/audio/Acx/Samples/Common/KeywordDetector.h,2d5293b861a915441e152770711647a95e15f532,2d5293b861a915441e152770711647a95e15f532
product/e02/audio/Acx/Samples/Common/NewDelete.cpp,583d36c5c2bd622d5ceb76940ca5334f3ff35838,583d36c5c2bd622d5ceb76940ca5334f3ff35838
product/e02/audio/Acx/Samples/Common/NewDelete.h,fb660ff9cca6b4b416d39deee81a4693dcab865a,fb660ff9cca6b4b416d39deee81a4693dcab865a
product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp,1e69408a54a8de1737e81fa6a2af5d819466e0c2,1e69408a54a8de1737e81fa6a2af5d819466e0c2
product/e02/audio/Acx/Samples/Common/PcmDelivery.h,97e3fc79761f29afdc2ec903f662d7a59101af93,97e3fc79761f29afdc2ec903f662d7a59101af93
product/e02/audio/Acx/Samples/Common/Private.h,da89ef78526783348c37cc0d590e8ddd6cb78671,da89ef78526783348c37cc0d590e8ddd6cb78671
product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp,24722af2360a963fc6c381d4d3b8b623994c078c,24722af2360a963fc6c381d4d3b8b623994c078c
product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj,2e039e197cd4d83acfa7e96d1c83891da0446850,2e039e197cd4d83acfa7e96d1c83891da0446850
product/e02/audio/Acx/Samples/Common/SaveData.cpp,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93
product/e02/audio/Acx/Samples/Common/SaveData.h,8ef0b8429793b57961741ee1fb5ad30d2b60e512,8ef0b8429793b57961741ee1fb5ad30d2b60e512
product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp,0dfbd4e5c5e1cf55924d2844364550f17f7932cc,0dfbd4e5c5e1cf55924d2844364550f17f7932cc
product/e02/audio/Acx/Samples/Common/SimPeakMeter.h,7203f299c9d725561cc4040d18f6674aa127811b,7203f299c9d725561cc4040d18f6674aa127811b
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,72687caad42fb6980bbd19eb1e9237b4088641b8,3bbd12db0e08b11bee8ed9e92381007f54a05f55
product/e02/audio/Acx/Samples/Common/StreamEngine.h,15280ded54dece7d834ba374558be8cbf8e0f037,eb642a7e2d87f808f03730380ceedd0e0c0f4fdb
product/e02/audio/Acx/Samples/Common/ToneGenerator.cpp,fc30e3b282d3ff36bdeccf47ab255beef4fe1974,fc30e3b282d3ff36bdeccf47ab255beef4fe1974
product/e02/audio/Acx/Samples/Common/ToneGenerator.h,9de138f8371b18537b8adfbc0342d20ce50dc02c,9de138f8371b18537b8adfbc0342d20ce50dc02c
product/e02/audio/Acx/Samples/Common/Trace_macros.h,5291b39166c69de0eb620886175be6fbea95447d,5291b39166c69de0eb620886175be6fbea95447d
product/e02/audio/Acx/Samples/Common/WaveReader.cpp,4fa6eae90e4e13140fe0115a824080f51fed445a,4fa6eae90e4e13140fe0115a824080f51fed445a
product/e02/audio/Acx/Samples/Common/WaveReader.h,08516be7944832a0a6394658909241252ab76496,08516be7944832a0a6394658909241252ab76496
product/e02/audio/Acx/Samples/Inc/AudioFormats.h,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864,8a48b1cfac5ecc671dbbd9332dd10ce97f2a1864
product/e02/audio/Acx/Samples/Inc/cpp_utils.h,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5,f4ed622073fed0dfc9c9dd460c419fe4b1b801c5
product/e02/audio/Acx/Samples/Shared/PcmContract.h,4635c4f17110a094595bc2a0a93dab2aa759f5d4,4635c4f17110a094595bc2a0a93dab2aa759f5d4
product/e02/audio/Acx/Samples/Shared/Public.h,f1e9da3bd6101a503f620a31fa3d2ec471009161,f1e9da3bd6101a503f620a31fa3d2ec471009161
product/e02/audio/Acx/Samples/Shared/Trace.h,01478bfca8b7de8948cea3f1c62fd3db0a9256cc,01478bfca8b7de8948cea3f1c62fd3db0a9256cc
product/e02/consumer/PcmClient.h,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed,8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed
product/e02/consumer/PcmReceiver.cpp,763bd2865e5e4905100fde30d10f104951380c06,763bd2865e5e4905100fde30d10f104951380c06
product/e02/provenance/E02_Acquisition_1ms.patch,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18,bb18dc26f5c8fbde287ccf99444b8fc67bc56a18
product/e02/provenance/source_blobs.csv,7bff2b546faddcda984b6f15097c68685670c320,7bff2b546faddcda984b6f15097c68685670c320
product/e02/tools/PcmStep04Test.cpp,39020080957d44d3c49fd900e399be376ce4ba6b,39020080957d44d3c49fd900e399be376ce4ba6b
'@ | ConvertFrom-Csv)
$changed = @($map | Where-Object { $_.Frozen -cne $_.Candidate })
if ($map.Count -ne 44 -or $changed.Count -ne 2) { throw 'Unexpected candidate source map.' }
foreach ($row in $map) {
    if ((GitBlob (Join-Path $original $row.Path)) -cne $row.Frozen) {
        throw "Frozen source mismatch: $($row.Path)"
    }
}

$installDir = [Environment]::GetFolderPath('ProgramFilesX86')
$vswhere = Join-Path $installDir 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if ($LASTEXITCODE -ne 0 -or -not $vs) { throw 'Existing Visual Studio MSBuild and C++ x64 tools were not found.' }
$msbuild = Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
if (-not (Test-Path -LiteralPath $msbuild -PathType Leaf)) { throw 'x64 MSBuild is unavailable.' }

$cache = Join-Path $lab ('P01DiagBuild_' + $candidate.Substring(0,12))
$source = Join-Path $cache 'Source'
if ([IO.Path]::GetFullPath($source) -ieq $original) { throw 'Candidate build must use a separate copy.' }
$null = New-Item -ItemType Directory -Path $cache -Force
$lock = [IO.File]::Open((Join-Path $cache 'Build.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    $stamp = (Get-Date -Format 'yyyyMMdd-HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $run = Join-Path $cache ('Build_' + $stamp)
    $null = New-Item -ItemType Directory -Path $run
    Write-Host "BUILD_LOG_FOLDER=$run"
    if (-not (Test-Path -LiteralPath $source -PathType Container)) {
        $null = New-Item -ItemType Directory -Path $source
        $robocopy = Join-Path $env:windir 'System32\robocopy.exe'
        & $robocopy $original $source /E /COPY:DAT /DCOPY:DAT /R:0 /W:0 /XJ /NFL /NDL /NP |
            Set-Content -LiteralPath (Join-Path $run 'CloneBuildTree.log') -Encoding UTF8
        if ($LASTEXITCODE -ge 8) { throw "Could not copy frozen incremental cache: $LASTEXITCODE" }
    }

    foreach ($row in $map) {
        $blob = GitBlob (Join-Path $source $row.Path)
        if ($blob -cne $row.Frozen -and $blob -cne $row.Candidate) {
            throw "Unexpected file in candidate cache: $($row.Path)"
        }
    }
    foreach ($row in $changed) {
        $path = Join-Path $source $row.Path
        if ((GitBlob $path) -cne $row.Candidate) {
            $download = Join-Path $run ([IO.Path]::GetFileName($row.Path))
            $uri = "https://raw.githubusercontent.com/jjh212/SoundDevice/$candidate/$($row.Path)"
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $download
            if ((GitBlob $download) -cne $row.Candidate) { throw "GitHub candidate source mismatch: $($row.Path)" }
            Copy-Item -LiteralPath $download -Destination $path
        }
    }
    foreach ($row in $map) {
        if ((GitBlob (Join-Path $source $row.Path)) -cne $row.Candidate) {
            throw "Candidate source mismatch: $($row.Path)"
        }
    }

    $driver = Join-Path $source $driverRel
    if (-not (Get-ChildItem -LiteralPath $driver -Recurse -File -Filter '*.tlog' | Select-Object -First 1)) {
        throw 'Incremental tracking cache is missing.'
    }
    $log = Join-Path $run 'Diagnostic_MSBuild.log'
    $binlog = Join-Path $run 'Diagnostic_MSBuild.binlog'
    $buildArgs = @(
        (Join-Path $driver 'AudioCodec.sln'), '/t:Build', '/m', '/nr:false',
        '/p:Configuration=Release', '/p:Platform=x64', '/p:PreferredToolArchitecture=x64',
        "/p:WindowsTargetPlatformVersion=$wdk", '/p:SignMode=Off', '/p:EnableInf2cat=false',
        '/p:SdpcmSyntheticTrace=true', '/v:minimal',
        "/flp:logfile=$log;verbosity=detailed", "/bl:$binlog"
    )
    & $msbuild @buildArgs
    if ($LASTEXITCODE -ne 0) { throw "Incremental x64 Build failed: $LASTEXITCODE" }

    $pack = Join-Path $source $packRel
    $sys = Sha256 (Join-Path $pack 'AudioCodec.sys')
    $inf = Sha256 (Join-Path $pack 'AudioCodec.inf')
    $release = Join-Path $driver 'x64\Release'
    if ($sys -eq $identity.UnsignedSysSHA256 -or (Sha256 (Join-Path $release 'AudioCodec.sys')) -ne $sys -or
        (Sha256 (Join-Path $release 'AudioCodec.inf')) -ne $inf) {
        throw 'Candidate package does not match the new linked output.'
    }
    $buildText = Get-Content -LiteralPath $log -Raw
    if ($buildText -notmatch '(?im)CL\.exe[^\r\n]*StreamEngine\.cpp' -or
        $buildText -notmatch '(?im)link\.exe[^\r\n]*AudioCodec\.sys') {
        throw 'No compile/link proof in this build log. If already built, use the previous verified ZIP.'
    }
    AssertFrozenPackage
    foreach ($row in $map) {
        if ((GitBlob (Join-Path $original $row.Path)) -cne $row.Frozen -or
            (GitBlob (Join-Path $source $row.Path)) -cne $row.Candidate) {
            throw "Unexpected source modification during Build: $($row.Path)"
        }
    }

    $evidence = Join-Path $run 'Evidence'
    $null = New-Item -ItemType Directory -Path $evidence
    Copy-Item -LiteralPath (Join-Path $pack 'AudioCodec.sys'),(Join-Path $pack 'AudioCodec.inf') -Destination $evidence
    $map | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $evidence 'SourceBlobs.csv')
    [ordered]@{
        FrozenDriver=$base; CandidateDriver=$candidate; Configuration='Release'; Platform='x64'
        WindowsTargetPlatformVersion=$wdk; Target='Build'; SyntheticTrace=$true
        Signed=$false; Installed=$false; FieldTestRun=$false
        FrozenBuildIdentitySHA256=$identityHash; SourceBlobsVerified=$map.Count
        ReusedTesterSHA256=$testerHash; UnsignedSysSHA256=$sys; InfSHA256=$inf
        MSBuildLogSHA256=(Sha256 $log); MSBuildBinlogSHA256=(Sha256 $binlog)
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence 'BuildIdentity.json') -Encoding UTF8
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $result = Join-Path $downloads ("SoundDevice_P01Diag_$stamp" + '_UnsignedBuild.zip')
    [IO.Compression.ZipFile]::CreateFromDirectory($evidence, $result)
    $zip = [IO.Compression.ZipFile]::OpenRead($result)
    try {
        $expectedFiles = @(Get-ChildItem -LiteralPath $evidence -File)
        if ($zip.Entries.Count -ne $expectedFiles.Count) { throw 'Build evidence ZIP entry count mismatch.' }
        foreach ($file in $expectedFiles) {
            $entry = $zip.GetEntry($file.Name)
            if (-not $entry -or $entry.Length -ne $file.Length) { throw "Missing or truncated ZIP entry: $($file.Name)" }
            $sha = [Security.Cryptography.SHA256]::Create()
            $stream = $entry.Open()
            try {
                $entryHash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '')
                if ($entryHash -ne (Sha256 $file.FullName)) { throw "ZIP entry hash mismatch: $($file.Name)" }
            } finally {
                $stream.Dispose()
                $sha.Dispose()
            }
        }
    } finally {
        $zip.Dispose()
    }
    Write-Host "SEND=$result"
    Write-Host "SHA256=$(Sha256 $result)"
} finally {
    $lock.Dispose()
}
