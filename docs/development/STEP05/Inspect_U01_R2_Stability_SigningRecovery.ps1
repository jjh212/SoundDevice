# Limited signing/recovery evidence collection. No build, sign, install or trust/boot changes.
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$origin=Join-Path $root 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
$prior=Join-Path $root 'STEP07_HQ02B_FrameScreen_20261211-151508_cc2e11f5'
$expected=[ordered]@{
 'PcmStep04Test.exe'='FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041'
 'Rollback\AudioCodec.sys'='3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E'
 'Rollback\AudioCodec.inf'='1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0'
 'Rollback\AudioCodec.cat'='9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325'
}
$manifestHash='ED184C49907DD443B4550B768E8812B5C7A5258F7A7C59B42BD1A5FD36E63849'
$zipHash='8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB'
$sign=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\bin\10.0.28000.0\x64\signtool.exe'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Verify([string[]]$argsList){
 if(-not(Test-Path -LiteralPath $sign -PathType Leaf)){return $null}
 $old=$ErrorActionPreference
 try{$ErrorActionPreference='Continue';$null=& $sign @argsList 2>&1;return [int]$LASTEXITCODE}finally{$ErrorActionPreference=$old}
}
$now=Get-Date
$certs=@(Get-ChildItem Cert:\CurrentUser\My | Where-Object {
 $_.Thumbprint -eq '4FBA74B65B856551C8AB7639AA7AD75AADAE7360' -or
 (Test-Path -LiteralPath ('Cert:\LocalMachine\TrustedPublisher\'+$_.Thumbprint))
 }|ForEach-Object{
 [pscustomobject]@{Thumbprint=$_.Thumbprint;NotBefore=$_.NotBefore.ToString('o');NotAfter=$_.NotAfter.ToString('o');HasPrivateKey=$_.HasPrivateKey;TrustedPublisher=(Test-Path -LiteralPath ('Cert:\LocalMachine\TrustedPublisher\'+$_.Thumbprint));CurrentlyValid=($now -ge $_.NotBefore -and $now -lt $_.NotAfter);TimeMargin60=($now.AddMinutes(60) -lt $_.NotAfter);PlanningMargin24h=($now.AddHours(24) -lt $_.NotAfter)}
 })
$rows=New-Object 'System.Collections.Generic.List[object]'
$catalog=New-Object 'System.Collections.Generic.List[object]'
$tmp=$null;$archive=$null;$mode='OriginalDirectory';$errorMessage=$null;$manifestOK=$false;$zipOK=$null
function InspectFiles([string]$label,[string]$folder,[string[]]$keys){
 foreach($key in $keys){
  $p=Join-Path $folder $key
  $exists=Test-Path -LiteralPath $p -PathType Leaf
  $actual=$null;$status=$null;$thumb=$null;$expiry=$null;$verifyCode=$null
  if($exists){
   $actual=Hash $p
   if($key -match '\.(sys|cat)$'){
    $sig=Get-AuthenticodeSignature -LiteralPath $p
    $status=[string]$sig.Status
    if($sig.SignerCertificate){$thumb=$sig.SignerCertificate.Thumbprint;$expiry=$sig.SignerCertificate.NotAfter.ToString('o')}
    $verifyCode=Verify @('verify','/pa','/v',$p)
   }
  }
  $rows.Add([pscustomobject]@{Source=$label;File=$key;Exists=$exists;SHA256=$actual;ExpectedSHA256=$expected[$key];HashMatch=($exists -and $actual -ieq $expected[$key]);SignatureStatus=$status;SignerThumbprint=$thumb;SignerNotAfter=$expiry;SignToolExit=$verifyCode})
 }
 $cat=Join-Path $folder 'Rollback\AudioCodec.cat'
 foreach($ext in @('sys','inf')){
  $member=Join-Path $folder ('Rollback\AudioCodec.'+$ext)
  $rc=$null
  if((Test-Path -LiteralPath $cat -PathType Leaf) -and (Test-Path -LiteralPath $member -PathType Leaf)){$rc=Verify @('verify','/pa','/v','/c',$cat,$member)}
  $catalog.Add([pscustomobject]@{Source=$label;Member=$ext;SignToolExit=$rc})
 }
}
try{
 $mf=Join-Path $origin 'FileHashes.csv'
 $complete=(Test-Path -LiteralPath $mf -PathType Leaf)
 foreach($key in $expected.Keys){if(-not(Test-Path -LiteralPath (Join-Path $origin $key) -PathType Leaf)){$complete=$false}}
 $source=$origin
 if(-not $complete){
  $mode='VerifiedOriginalZipSelectedCopies'
  $zip=$origin+'.zip'
  if(-not(Test-Path -LiteralPath $zip -PathType Leaf)){throw 'Original directory incomplete and original ZIP unavailable'}
  $zipOK=((Get-Item -LiteralPath $zip).Length -eq 380663693 -and (Hash $zip) -ieq $zipHash)
  if(-not $zipOK){throw 'Original ZIP identity mismatch'}
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $archive=[IO.Compression.ZipFile]::OpenRead($zip)
  $tmp=Join-Path ([IO.Path]::GetTempPath()) ('U01R2_RecoveryReadOnly_'+[guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $tmp|Out-Null
  foreach($key in @('FileHashes.csv')+@($expected.Keys)){
   $entry=@($archive.Entries|Where-Object {($_.FullName -replace '\\','/') -ceq ($key -replace '\\','/')})
   if($entry.Count -ne 1){throw "ZIP entry identity mismatch: $key"}
   $dst=Join-Path $tmp $key
   New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force|Out-Null
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entry[0],$dst,$false)
  }
  $source=$tmp;$mf=Join-Path $source 'FileHashes.csv'
 }
 if((Hash $mf) -ine $manifestHash){throw 'Original manifest hash mismatch'}
 $manifest=@(Import-Csv -LiteralPath $mf)
 if($manifest.Count -ne 994){throw 'Original manifest row count mismatch'}
 foreach($key in $expected.Keys){
  $entry=@($manifest|Where-Object {$_.RelativePath -ceq $key})
  if($entry.Count -ne 1 -or $entry[0].SHA256 -ine $expected[$key] -or [long]$entry[0].Bytes -ne (Get-Item -LiteralPath (Join-Path $source $key)).Length){throw "Original manifest target mismatch: $key"}
 }
 $manifestOK=$true
 InspectFiles 'Original60s' $source @($expected.Keys)
 InspectFiles 'PriorHQ02B' $prior @('Rollback\AudioCodec.sys','Rollback\AudioCodec.inf','Rollback\AudioCodec.cat')
}catch{$errorMessage=$_.Exception.Message}
finally{
 if($archive){$archive.Dispose()}
 if($tmp -and (Test-Path -LiteralPath $tmp -PathType Container)){Remove-Item -LiteralPath $tmp -Recurse -Force}
}
$result=[ordered]@{UTC=[DateTime]::UtcNow.ToString('o');SourceMode=$mode;OriginalZipHashMatch=$zipOK;OriginalManifestTargetRowsMatch=$manifestOK;FullManifestRehashPerformed=$false;SignToolPresent=(Test-Path -LiteralPath $sign -PathType Leaf);Certificates=$certs;Files=@($rows.ToArray());CatalogChecks=@($catalog.ToArray());Error=$errorMessage;BuildSignInstallPerformed=$false;TrustBootChanged=$false}
Write-Output 'SIGNING_RECOVERY_EVIDENCE_BEGIN'
Write-Output ($result|ConvertTo-Json -Depth 6)
Write-Output 'SIGNING_RECOVERY_EVIDENCE_END'
if($errorMessage){exit 2}
