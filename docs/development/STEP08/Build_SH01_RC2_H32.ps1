# SH01: shared Golden 0.5 ms declaration, existing source/cache and signer, separate candidate.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$OutputDirectory,[Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-f]{40}$')][string]$Revision)
$ErrorActionPreference='Stop'
$base='98540ef6b512fa67be6d9455a35388505b1fbad6'
$candidate=$Revision
if($candidate -cne '3bab03b503fd7594a49da7c5d745736a104d9a59'){throw 'Unexpected SH01 product revision'}
$expectedInf='754E37AA63F8FAA347FFDA3FF94294A4FE4ADE6D7635213AD564F4DEB4716E9E'
$testerSourceBlob='387fd12e60bd71a55ae67b6f8983388874cb292f'
$wdk = '10.0.28000.0'
$downloads = Join-Path $env:USERPROFILE 'Downloads'
$lab = Join-Path $downloads 'SoundDeviceLab'
$driverRel = 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
$git = (Get-Command git.exe -CommandType Application).Source

function Sha256([string]$path) {
    (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function GitBlob([string]$path) {
    if(-not(Test-Path -LiteralPath $path -PathType Leaf)){return 'ABSENT'}
    $value = & $git hash-object --no-filters -- $path
    if ($LASTEXITCODE -ne 0 -or $value -notmatch '^[a-f0-9]{40}$') {
        throw "Could not identify source blob: $path"
    }
    $value
}
$prior='D:\SoundDeviceLab\SH01_SharedPeriodContractMatrix30\CandidateSignedRecovery'
if((Sha256 (Join-Path $prior 'AudioCodec.sys')) -cne 'A57CC21B1F025682B8E870BF32F5352847D6E45DD9B8D117F1393C41FC851FD4' -or
   (Sha256 (Join-Path $prior 'AudioCodec.inf')) -cne $expectedInf -or
   (Sha256 (Join-Path $prior 'AudioCodec.cat')) -cne 'E1AA5E19E0D958C5BBCAFB34853E2E1F1F333E6269FEC2850F38CAE968E309F8'){throw 'Frozen signed SH01 rc.1 package mismatch'}
$receipt0=Get-Content -LiteralPath (Join-Path $prior 'SigningIdentity.json') -Raw|ConvertFrom-Json
$BuildIdentityPath=Join-Path $prior 'BuildEvidence\BuildIdentity.json'
$identityHash=Sha256 $BuildIdentityPath
$identity=Get-Content -LiteralPath $BuildIdentityPath -Raw|ConvertFrom-Json
if($receipt0.CandidateDriver -cne $base -or $identity.CandidateDriver -cne $base -or $receipt0.BuildIdentitySHA256 -cne $identityHash -or $receipt0.UnsignedSysSHA256 -cne $identity.UnsignedSysSHA256 -or $receipt0.SignedSysSHA256 -cne (Sha256 (Join-Path $prior 'AudioCodec.sys')) -or -not $receipt0.SignedImageEquivalent){throw 'SH01 rc.1 receipt mismatch'}
$original=(Get-Item -LiteralPath (Join-Path $lab 'SH01Build_98540ef6b512\Source')).FullName
$packRel=Join-Path $driverRel 'x64\Release\AudioCodec'
$originalPack=Join-Path $original $packRel
function AssertFrozenPackage {
 if((Sha256 (Join-Path $originalPack 'AudioCodec.sys')) -cne $identity.UnsignedSysSHA256 -or (Sha256 (Join-Path $originalPack 'AudioCodec.inf')) -cne $expectedInf){throw 'SH01 rc.1 cache outputs mismatch'}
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
product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp,f6d5cd0807c110f132a9eb73a85a292d8c25a1fa,f6d5cd0807c110f132a9eb73a85a292d8c25a1fa
product/e02/audio/Acx/Samples/AudioCodec/Driver/Driver.cpp,83f3da01debbd59b5d5ff012a2fc5d174cb51b1c,83f3da01debbd59b5d5ff012a2fc5d174cb51b1c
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
product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp,1212ba84d60d8a82a8c137ba5d6aecb909b4e87d,a9baaa4153aed9ec6e4adaad844b701859ed8704
product/e02/audio/Acx/Samples/Common/PcmDelivery.h,5a905d6262b23f082433ef73bc3e45f246f1e5fd,25fa1c8750836964bc5612f82339927110063f43
product/e02/audio/Acx/Samples/Common/Private.h,da89ef78526783348c37cc0d590e8ddd6cb78671,da89ef78526783348c37cc0d590e8ddd6cb78671
product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp,5e75359152752a38c2819e3388620c898ca8b1b1,5e75359152752a38c2819e3388620c898ca8b1b1
product/e02/audio/Acx/Samples/Common/SamplesCommon.vcxproj,2e039e197cd4d83acfa7e96d1c83891da0446850,2e039e197cd4d83acfa7e96d1c83891da0446850
product/e02/audio/Acx/Samples/Common/SaveData.cpp,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93,b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93
product/e02/audio/Acx/Samples/Common/SaveData.h,8ef0b8429793b57961741ee1fb5ad30d2b60e512,8ef0b8429793b57961741ee1fb5ad30d2b60e512
product/e02/audio/Acx/Samples/Common/SimPeakMeter.cpp,0dfbd4e5c5e1cf55924d2844364550f17f7932cc,0dfbd4e5c5e1cf55924d2844364550f17f7932cc
product/e02/audio/Acx/Samples/Common/SimPeakMeter.h,7203f299c9d725561cc4040d18f6674aa127811b,7203f299c9d725561cc4040d18f6674aa127811b
product/e02/audio/Acx/Samples/Common/StreamEngine.cpp,9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47,d493fb17124887fd6dad7dc9fa55c1c70085fdd9
product/e02/audio/Acx/Samples/Common/StreamEngine.h,7f2660379b429da658ee73b9bce802a7f0b3b459,4227a93e7b68dfe1a148503f61336f2050895d2e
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
if ($map.Count -ne 44 -or $changed.Count -ne 4) { throw 'Unexpected candidate source map.' }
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

$cache = Join-Path $lab ('SH01Rc2Build_' + $candidate.Substring(0,12))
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
    if ($buildText -notmatch '(?im)CL\.exe[^\r\n]*StreamEngine\.cpp' -or $buildText -notmatch '(?im)CL\.exe[^\r\n]*PcmDelivery\.cpp' -or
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
    $map | ForEach-Object {[pscustomobject]@{Path=$_.Path;PriorSHA256=(Sha256 (Join-Path $original $_.Path));CandidateSHA256=(Sha256 (Join-Path $source $_.Path))}} | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $evidence 'SourceSHA256.csv')
    foreach($row in $changed){$name=[IO.Path]::GetFileName($row.Path);Copy-Item -LiteralPath (Join-Path $source $row.Path) -Destination (Join-Path $evidence $name)}
    [ordered]@{
        FrozenDriver=$base; CandidateDriver=$candidate; Configuration='Release'; Platform='x64'
        WindowsTargetPlatformVersion=$wdk; Target='Build'; SyntheticTrace=$true
        Signed=$false; Installed=$false; FieldTestRun=$false
        FrozenBuildIdentitySHA256=$identityHash; SourceBlobsVerified=$map.Count
        ContractMinimumHns=5000; TesterSourceBlob=$testerSourceBlob; UnsignedSysSHA256=$sys; InfSHA256=$inf
        MSBuildLogSHA256=(Sha256 $log); MSBuildBinlogSHA256=(Sha256 $binlog)
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence 'BuildIdentity.json') -Encoding UTF8
    Copy-Item -LiteralPath $log,$binlog -Destination $evidence
    $signer='0E68E3B06A37FF62454387597B7BB463242015CB'
    $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$signer"
    if(-not $cert.HasPrivateKey -or (Get-Date) -lt $cert.NotBefore -or (Get-Date) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$signer") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$signer")){throw 'Existing lab signer unavailable'}
    $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) "Windows Kits\10\bin\$wdk"
    $sign=Join-Path $kits 'x64\signtool.exe'
    $inf2cat=Get-ChildItem -LiteralPath $kits -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
    if(-not(Test-Path -LiteralPath $sign) -or -not $inf2cat){throw 'Pinned WDK signing tools unavailable'}
    if(Test-Path -LiteralPath $OutputDirectory){throw 'Output package already exists; do not overwrite'}
    $stage=Join-Path $run 'Signed'
    New-Item -ItemType Directory -Path $stage|Out-Null
    Copy-Item -LiteralPath (Join-Path $evidence 'AudioCodec.sys'),(Join-Path $evidence 'AudioCodec.inf') -Destination $stage
    $signedSys=Join-Path $stage 'AudioCodec.sys';$signedInf=Join-Path $stage 'AudioCodec.inf';$signedCat=Join-Path $stage 'AudioCodec.cat'
    function CheckedSign([string]$tool,[string[]]$arguments,[string]$name){
        & $tool @arguments 2>&1|Tee-Object -FilePath (Join-Path $evidence $name)|Out-Host
        if($LASTEXITCODE -ne 0){throw "$name failed: $LASTEXITCODE"}
    }
    CheckedSign $sign @('sign','/fd','SHA256','/sha1',$signer,$signedSys) 'SignSys.log'
    CheckedSign $inf2cat @("/driver:$stage",'/os:10_25H2_X64','/uselocaltime') 'Inf2Cat.log'
    if((Sha256 $signedInf) -cne $inf){throw 'INF changed during catalog generation'}
    CheckedSign $sign @('sign','/fd','SHA256','/sha1',$signer,$signedCat) 'SignCat.log'
    foreach($p in @($signedSys,$signedCat)){
        $signature=Get-AuthenticodeSignature -LiteralPath $p
        if($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ine $signer){throw 'Signature mismatch'}
        CheckedSign $sign @('verify','/pa','/v',$p) ('Verify_'+[IO.Path]::GetFileName($p)+'.log')
    }
    foreach($p in @($signedSys,$signedInf)){CheckedSign $sign @('verify','/pa','/v','/c',$signedCat,$p) ('Catalog_'+[IO.Path]::GetFileName($p)+'.log')}
    # Authenticode is allowed to change only PE checksum/security directory and append certificate.
    $u=[IO.File]::ReadAllBytes((Join-Path $evidence 'AudioCodec.sys'));$v=[IO.File]::ReadAllBytes($signedSys)
    $opt=[int][BitConverter]::ToUInt32($u,60)+24;$opt2=[int][BitConverter]::ToUInt32($v,60)+24
    if($opt -ne $opt2 -or [BitConverter]::ToUInt64($u,$opt+144) -ne 0){throw 'Unexpected unsigned PE security directory'}
    $off=[long][BitConverter]::ToUInt32($v,$opt+144);$len=[long][BitConverter]::ToUInt32($v,$opt+148)
    if($off -lt $u.Length -or $off -gt $u.Length+7 -or $off%8 -ne 0 -or $len -lt 8 -or $off+$len -ne $v.Length){throw 'Signed PE layout mismatch'}
    for($i=$u.Length;$i -lt $off;$i++){if($v[$i] -ne 0){throw 'Unexpected PE alignment padding'}}
    [Array]::Clear($u,$opt+64,4);[Array]::Clear($v,$opt+64,4);[Array]::Clear($v,$opt+144,8)
    $sha=[Security.Cryptography.SHA256]::Create()
    try{if([BitConverter]::ToString($sha.ComputeHash($u)) -cne [BitConverter]::ToString($sha.ComputeHash($v,0,$u.Length))){throw 'Signed image differs beyond signature fields'}}finally{$sha.Dispose()}
    $receipt=[ordered]@{CandidateDriver=$candidate;BaseDriver=$base;UnsignedSysSHA256=$sys;SignedSysSHA256=(Sha256 $signedSys);InfSHA256=(Sha256 $signedInf);CatSHA256=(Sha256 $signedCat);SignerThumbprint=$signer;SignedImageEquivalent=$true;SourceMapSHA256=(Sha256 (Join-Path $evidence 'SourceBlobs.csv'));BuildIdentitySHA256=(Sha256 (Join-Path $evidence 'BuildIdentity.json'))}
    $receipt|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $stage 'SigningIdentity.json') -Encoding UTF8
    Copy-Item -LiteralPath $evidence -Destination (Join-Path $stage 'BuildEvidence') -Recurse
    # Stage is on C:; copy to a unique sibling then rename on the destination volume.
    $temp=$OutputDirectory+'.tmp.'+[guid]::NewGuid().ToString('N')
    Copy-Item -LiteralPath $stage -Destination $temp -Recurse
    foreach($pair in @(@('AudioCodec.sys',$receipt.SignedSysSHA256),@('AudioCodec.inf',$receipt.InfSHA256),@('AudioCodec.cat',$receipt.CatSHA256))){
        if((Sha256 (Join-Path $temp $pair[0])) -cne $pair[1]){throw 'Package copy mismatch'}
    }
    [IO.Directory]::Move($temp,$OutputDirectory)
    Write-Host "SH01_SIGNED_PACKAGE=$OutputDirectory"
} finally {
    $lock.Dispose()
}
