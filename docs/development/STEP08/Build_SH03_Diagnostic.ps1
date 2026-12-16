# SH03 lab-only trace image. Build once from an immutable Git tree.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$OutputDirectory,
    [Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-f]{40}$')][string]$Revision,
    [Parameter(Mandatory=$true)][string]$RunDirectory
)
$ErrorActionPreference = 'Stop'
$base = '277573779fe0a0fab1560ccfd28f4319241c65ad'
$candidate = '738b55692537c565b2b4f29f31c242e8235dc2e9'
$wdk = '10.0.28000.0'
$git = (Get-Command git.exe -CommandType Application).Source
$checkout = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))
$driverRel = 'product\e02\audio\Acx\Samples\AudioCodec\Driver'
$run = Join-Path $RunDirectory 'DriverBuild'
$source = Join-Path $run 'Source'
$evidence = Join-Path $run 'Evidence'
$kitsRoot = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$expectedChanges = @(
    'product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp',
    'product/e02/audio/Acx/Samples/Common/SaveData.cpp',
    'product/e02/tools/PcmFinal68f180Test.cpp'
)

function Sha256([string]$path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }

if ($Revision -cne $candidate) { throw 'Unexpected SH03 candidate revision' }
if ((& $git -C $checkout rev-parse ($candidate+'^')).Trim() -cne $base -or $LASTEXITCODE) {
    throw 'Unexpected SH03 product base'
}
$changed = @(& $git -C $checkout diff --name-only $base $candidate -- product/e02)
if ($LASTEXITCODE -or @(Compare-Object $expectedChanges $changed).Count) { throw 'SH03 product diff mismatch' }

$vswhere = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if ($LASTEXITCODE -or -not $vs) { throw 'Existing x64 Visual Studio tools unavailable' }
$msbuild = Join-Path $vs 'MSBuild\Current\Bin\amd64\MSBuild.exe'
$null = New-Item -ItemType Directory -Path $run, $evidence
$archive = Join-Path $run 'ProductSource.zip'
# Windows Git can apply checkout line endings when creating an archive.
& $git -C $checkout -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$archive" $candidate product/e02
if ($LASTEXITCODE) { throw 'Could not export the pinned driver tree' }
Expand-Archive -LiteralPath $archive -DestinationPath $source

$tree = @(& $git -C $checkout ls-tree -r $candidate -- product/e02)
if ($LASTEXITCODE -or -not $tree.Count) { throw 'Could not identify Git source blobs' }
$sourceMap = foreach ($entry in $tree) {
    if ($entry -notmatch '^100[67]\d{2} blob ([0-9a-f]{40})\t(.+)$') { throw "Unexpected tree entry: $entry" }
    $expected = $Matches[1]
    $relative = $Matches[2]
    $file = Join-Path $source $relative
    $blob = & $git hash-object --no-filters $file
    if ($LASTEXITCODE -or $blob -cne $expected) { throw "Exported source mismatch: $relative" }
    [pscustomobject]@{ Path=$relative; Blob=$blob; SHA256=(Sha256 $file) }
}
$mapPath = Join-Path $evidence 'SourceBlobs.csv'
$sourceMap | Export-Csv -NoTypeInformation -LiteralPath $mapPath

$driver = Join-Path $source $driverRel
$log = Join-Path $evidence 'Diagnostic_MSBuild.log'
$binlog = Join-Path $evidence 'Diagnostic_MSBuild.binlog'
$buildArgs = @(
    (Join-Path $driver 'AudioCodec.sln'), '/t:Build', '/m', '/nr:false',
    '/p:Configuration=Release', '/p:Platform=x64', '/p:PreferredToolArchitecture=x64',
    "/p:WindowsTargetPlatformVersion=$wdk", '/p:SignMode=Off', '/p:EnableInf2cat=false',
    '/p:SdpcmSyntheticTrace=true', '/v:minimal',
    "/flp:logfile=$log;verbosity=detailed", "/bl:$binlog"
)
& $msbuild @buildArgs
if ($LASTEXITCODE) { throw "SH03 trace driver build failed: $LASTEXITCODE" }
$buildText = Get-Content -LiteralPath $log -Raw
foreach ($file in @('PcmDelivery','SaveData')) {
    if ($buildText -notmatch "(?im)CL\.exe[^\r\n]*SDPCM_SYNTHETIC_TRACE[^\r\n]*$file\.cpp") {
        throw "Trace compile of $file.cpp was not recorded"
    }
}
if ($buildText -notmatch '(?im)link\.exe[^\r\n]*AudioCodec\.sys') { throw 'Driver link was not recorded' }

$release = Join-Path $driver 'x64\Release'
$pack = Join-Path $release 'AudioCodec'
$sys = Sha256 (Join-Path $pack 'AudioCodec.sys')
$inf = Sha256 (Join-Path $pack 'AudioCodec.inf')
if ((Sha256 (Join-Path $release 'AudioCodec.sys')) -cne $sys -or
    (Sha256 (Join-Path $release 'AudioCodec.inf')) -cne $inf -or
    $inf -cne '46B29E48239EDD58E189C3F82013521688729C062061137FA71394BC465B313D') {
    throw 'Driver package/output or baseline INF mismatch'
}
Copy-Item -LiteralPath (Join-Path $pack 'AudioCodec.sys'),(Join-Path $pack 'AudioCodec.inf') -Destination $evidence
[ordered]@{
    BaseDriver=$base; CandidateDriver=$candidate; Configuration='Release'; Platform='x64'
    WindowsTargetPlatformVersion=$wdk; SyntheticTrace=$true; ContractMinimumHns=5000
    UnsignedSysSHA256=$sys; InfSHA256=$inf; SourceArchiveSHA256=(Sha256 $archive)
    MSBuildLogSHA256=(Sha256 $log); MSBuildBinlogSHA256=(Sha256 $binlog)
} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $evidence 'BuildIdentity.json') -Encoding UTF8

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
# Publish the verified package by renaming a unique sibling on the destination volume.
$temp=$OutputDirectory+'.tmp.'+[guid]::NewGuid().ToString('N')
Copy-Item -LiteralPath $stage -Destination $temp -Recurse
foreach($pair in @(@('AudioCodec.sys',$receipt.SignedSysSHA256),@('AudioCodec.inf',$receipt.InfSHA256),@('AudioCodec.cat',$receipt.CatSHA256))){
    if((Sha256 (Join-Path $temp $pair[0])) -cne $pair[1]){throw 'Package copy mismatch'}
}
[IO.Directory]::Move($temp,$OutputDirectory)
Write-Host "SH03_SIGNED_PACKAGE=$OutputDirectory"
