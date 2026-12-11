# Approved isolated lab only. Prepare a separate rollback package; never install or build.
[CmdletBinding()]
param([switch]$ConfirmOwnerApprovedLabCertificateAndTrust)
$ErrorActionPreference='Stop'
if(-not $ConfirmOwnerApprovedLabCertificateAndTrust){throw 'Explicit host owner approval required'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$origin=Join-Path $root 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
$prior=Join-Path $root 'STEP07_HQ02B_FrameScreen_20261211-151508_cc2e11f5'
$oldThumb='4FBA74B65B856551C8AB7639AA7AD75AADAE7360'
$expected=[ordered]@{sys='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E';inf='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0';cat='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'}
$testerHash='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function AssertOriginal {
 if((Hash (Join-Path $origin 'PcmStep04Test.exe')) -ine $testerHash){throw 'Original tester mismatch'}
 if((Hash (Join-Path $origin 'FileHashes.csv')) -ine 'ED184C49907DD443B4550B768E8812B5C7A5258F7A7C59B42BD1A5FD36E63849'){throw 'Original manifest mismatch'}
 foreach($d in @($origin,$prior)){
  foreach($ext in $expected.Keys){
   if((Hash (Join-Path $d ('Rollback\AudioCodec.'+$ext))) -ine $expected[$ext]){throw "Original rollback $ext mismatch"}
  }
 }
}
AssertOriginal
$kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
$sign=Join-Path $kits 'bin\10.0.28000.0\x64\signtool.exe'
$inf2cat=Get-ChildItem -LiteralPath (Join-Path $kits 'bin\10.0.28000.0') -Filter Inf2Cat.exe -Recurse -File|Select-Object -First 1 -ExpandProperty FullName
foreach($p in @($sign,$inf2cat)){if(-not $p -or -not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tools unavailable'}}
$boot=& bcdedit.exe /enum '{current}'
if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test signing not confirmed; no boot change'}
# Refuse duplicate issuance; no automatic trust removal on failure.
$marker=Join-Path $root 'U01_R2_Stability_LabRecovery_81f86614.used'
$work=Join-Path $root ('U01_R2_Stability_LabRecovery_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
$lock=[IO.File]::Open($marker,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
try{$bytes=[Text.Encoding]::UTF8.GetBytes($work);$lock.Write($bytes,0,$bytes.Length)}finally{$lock.Dispose()}
New-Item -ItemType Directory -Path $work|Out-Null
$package=Join-Path $work 'Rollback';$compare=Join-Path $work 'Comparison'
New-Item -ItemType Directory -Path $package,$compare|Out-Null
$phase='COPY';$thumb=$null;$cert=$null;$trustRoot=$false;$trustPublisher=$false
function Checked([string]$exe,[string[]]$arguments,[string]$logName){
 $previous=$ErrorActionPreference
 try{$ErrorActionPreference='Continue';$out=& $exe @arguments 2>&1;$rc=$LASTEXITCODE}
 finally{$ErrorActionPreference=$previous}
 @($out|ForEach-Object {"$_"})|Set-Content -LiteralPath (Join-Path $work $logName) -Encoding UTF8
 if($rc -ne 0){throw "$logName exit $rc"}
}
try{
 # Preserve the original package, and modify only new copies.
 $sys=Join-Path $package 'AudioCodec.sys';$inf=Join-Path $package 'AudioCodec.inf';$cat=Join-Path $package 'AudioCodec.cat'
 $oldCompare=Join-Path $compare 'Original.sys';$newCompare=Join-Path $compare 'Resigned.sys'
 Copy-Item -LiteralPath (Join-Path $origin 'Rollback\AudioCodec.sys') -Destination $sys
 Copy-Item -LiteralPath (Join-Path $origin 'Rollback\AudioCodec.inf') -Destination $inf
 Copy-Item -LiteralPath (Join-Path $origin 'Rollback\AudioCodec.sys') -Destination $oldCompare
 if((Hash $sys) -ine $expected.sys -or (Hash $oldCompare) -ine $expected.sys -or (Hash $inf) -ine $expected.inf){throw 'Copy identity mismatch'}
 $phase='STRIP_COPY'
 Checked $sign @('remove','/s',$oldCompare) 'StripOriginalComparison.log'
 Checked $sign @('remove','/s',$sys) 'StripRollbackCopy.log'
 $unsigned=Hash $oldCompare
 if((Hash $sys) -ine $unsigned){throw 'Unsigned comparison mismatch before signing'}
 # Check the PE embedded certificate directory, not catalog-based signature discovery.
 $fs=[IO.File]::OpenRead($sys);$reader=New-Object IO.BinaryReader($fs)
 try{
  if($reader.ReadUInt16() -ne 0x5a4d){throw 'Invalid DOS header'}
  $fs.Position=0x3c;$pe=[long]$reader.ReadUInt32()
  if($pe -lt 0x40 -or $pe+176 -gt $fs.Length){throw 'Invalid PE header'}
  $fs.Position=$pe;if($reader.ReadUInt32() -ne 0x4550){throw 'Invalid PE signature'}
  $fs.Position=$pe+24;if($reader.ReadUInt16() -ne 0x20b){throw 'Expected PE32+'}
  $fs.Position=$pe+24+144
  if($reader.ReadUInt32() -ne 0 -or $reader.ReadUInt32() -ne 0){throw 'Embedded certificate directory still present'}
 }finally{$reader.Dispose()}
 $phase='ISSUE'
 $cert=New-SelfSignedCertificate -Type CodeSigningCert -Subject ('CN=DSDPCM Isolated Lab '+(Get-Date -Format yyyyMMdd-HHmmss)) -CertStoreLocation 'Cert:\CurrentUser\My' -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 -KeyExportPolicy NonExportable -NotAfter (Get-Date).AddDays(7)
 $thumb=$cert.Thumbprint
 if(-not $cert.HasPrivateKey -or $thumb -eq $oldThumb -or (Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'New signer identity or validity mismatch'}
 $eku=@($cert.Extensions|Where-Object {$_.Oid.Value -eq '2.5.29.37'})
 if($eku.Count -ne 1 -or -not ($eku[0].EnhancedKeyUsages.Value -contains '1.3.6.1.5.5.7.3.3')){throw 'Code signing EKU missing'}
 $phase='APPROVED_PUBLIC_TRUST'
 $public=Join-Path $work 'LabSigner.cer'
 Export-Certificate -Cert $cert -FilePath $public -Type CERT|Out-Null
 $publicCert=New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($public)
 if($publicCert.Thumbprint -ine $thumb -or $publicCert.HasPrivateKey){throw 'Public certificate identity mismatch'}
 Import-Certificate -FilePath $public -CertStoreLocation 'Cert:\LocalMachine\Root'|Out-Null
 $trustRoot=Test-Path -LiteralPath ('Cert:\LocalMachine\Root\'+$thumb)
 Import-Certificate -FilePath $public -CertStoreLocation 'Cert:\LocalMachine\TrustedPublisher'|Out-Null
 $trustPublisher=Test-Path -LiteralPath ('Cert:\LocalMachine\TrustedPublisher\'+$thumb)
 if(-not($trustRoot -and $trustPublisher)){throw 'Approved trust registration incomplete'}
 $phase='SIGN_ROLLBACK_COPY'
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Signer margin exhausted'}
 Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,$sys) 'SignRollbackSys.log'
 Checked $inf2cat @("/driver:$package",'/os:10_25H2_X64','/uselocaltime') 'Inf2Cat.log'
 Checked $sign @('sign','/fd','SHA256','/sha1',$thumb,$cat) 'SignRollbackCat.log'
 $phase='VERIFY'
 foreach($p in @($sys,$cat)){
  Checked $sign @('verify','/pa','/v',$p) ((Split-Path -Leaf $p)+'.Verify.log')
  $sig=Get-AuthenticodeSignature -LiteralPath $p
  if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ine $thumb -or (Get-Date).AddMinutes(60) -ge $sig.SignerCertificate.NotAfter){throw 'Rollback signer verification failed'}
 }
 foreach($p in @($sys,$inf)){
  Checked $sign @('verify','/pa','/v','/c',$cat,$p) ((Split-Path -Leaf $p)+'.Catalog.log')
 }
 Copy-Item -LiteralPath $sys -Destination $newCompare
 Checked $sign @('remove','/s',$newCompare) 'StripResignedComparison.log'
 $newUnsigned=Hash $newCompare
 if($newUnsigned -ine $unsigned){throw 'Stripped SYS hashes differ; equivalence HOLD'}
 if((Hash $inf) -ine $expected.inf){throw 'Rollback INF changed'}
 AssertOriginal
 $bootAfter=& bcdedit.exe /enum '{current}'
 if($LASTEXITCODE -ne 0 -or (($bootAfter|Out-String) -cne ($boot|Out-String))){throw 'Boot policy differs from preflight'}
 $evidence=[ordered]@{
  UTC=[DateTime]::UtcNow.ToString('o');IndependentPreparationReview='81f86614980d2123cec600e9893cf4e692f5a2c5';OwnerApprovedLabCertificateAndTrust=$true;Candidate='f4aeed9a055d5c8e96be52bdca382d199235f5ce'
  OriginalSys=$expected.sys;OriginalInf=$expected.inf;OriginalCat=$expected.cat;OriginalTester=$testerHash;OriginalFilesPreserved=$true
  RollbackSys=(Hash $sys);RollbackInf=(Hash $inf);RollbackCat=(Hash $cat);OriginalStrippedSysSHA256=$unsigned;RollbackStrippedSysSHA256=$newUnsigned;StrippedSysExact=$true;InfExact=$true
  SignerThumbprint=$thumb;SignerNotBefore=$cert.NotBefore.ToString('o');SignerNotAfter=$cert.NotAfter.ToString('o');TrustedRoot=$trustRoot;TrustedPublisher=$trustPublisher;NonExportableRequested=$true;PublicCertificateSHA256=(Hash $public)
  SysSignatureValid=$true;CatSignatureValid=$true;CatalogSysExit=0;CatalogInfExit=0;BuildPerformed=$false;InstallPerformed=$false;BootPolicyChanged=$false;RecoveryRuntimeVerified=$false
  ToolLogs=@(Get-ChildItem -LiteralPath $work -File -Filter '*.log'|ForEach-Object{[pscustomobject]@{File=$_.Name;SHA256=(Hash $_.FullName)}})
 }
 $ep=Join-Path $package 'RollbackEquivalenceEvidence.json'
 $evidence|ConvertTo-Json -Depth 6|Set-Content -LiteralPath $ep -Encoding UTF8
 Write-Output 'LAB_RECOVERY_EVIDENCE_BEGIN'
 Write-Output ($evidence|ConvertTo-Json -Depth 6)
 Write-Output "ROLLBACK_EVIDENCE_SHA256=$(Hash $ep)"
 Write-Output "ROLLBACK_PACKAGE=$package"
 Write-Output 'LAB_RECOVERY_EVIDENCE_END'
}catch{
 $failure=[ordered]@{Phase=$phase;Error=$_.Exception.Message;SignerThumbprint=$thumb;TrustedRoot=$trustRoot;TrustedPublisher=$trustPublisher;Work=$work;BuildPerformed=$false;InstallPerformed=$false}
 $failure|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work 'Failure.json') -Encoding UTF8
 Write-Output 'LAB_RECOVERY_FAILURE_BEGIN'
 Write-Output ($failure|ConvertTo-Json)
 Write-Output 'LAB_RECOVERY_FAILURE_END'
 exit 2
}
