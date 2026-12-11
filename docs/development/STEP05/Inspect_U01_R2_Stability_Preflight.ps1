# Read-only: no build, sign, trust change, install or playback.
param([string]$RunnerPath,[string]$ReviewedRunnerSHA256)
$ErrorActionPreference='Stop'
if($RunnerPath){
 $tokens=$null;$errors=$null
 $actual=(Get-FileHash -LiteralPath $RunnerPath -Algorithm SHA256).Hash
 $null=[System.Management.Automation.Language.Parser]::ParseFile($RunnerPath,[ref]$tokens,[ref]$errors)
 [pscustomobject]@{RunnerSHA256=$actual;HashMatch=($actual -ieq $ReviewedRunnerSHA256);ParserErrorCount=@($errors).Count;PSVersion=$PSVersionTable.PSVersion.ToString()}
 if(@($errors).Count -ne 0 -or $actual -ine $ReviewedRunnerSHA256){throw 'Runner parser/hash HOLD'}
}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
Get-ChildItem Cert:\CurrentUser\My | Where-Object {$_.Thumbprint -eq '4FBA74B65B856551C8AB7639AA7AD75AADAE7360' -or (Test-Path -LiteralPath ('Cert:\LocalMachine\TrustedPublisher\'+$_.Thumbprint))} | ForEach-Object {
 [pscustomobject]@{Thumbprint=$_.Thumbprint;NotBefore=$_.NotBefore;NotAfter=$_.NotAfter;HasPrivateKey=$_.HasPrivateKey;TrustedPublisher=(Test-Path -LiteralPath ("Cert:\LocalMachine\TrustedPublisher\"+$_.Thumbprint));TimeMargin60=((Get-Date).AddMinutes(60) -lt $_.NotAfter)}
} | Format-Table -AutoSize
$origin=Join-Path $root 'STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0'
$biPath=Join-Path $origin 'BuildIdentity.json'
if(Test-Path -LiteralPath $biPath){
 $bi=Get-Content -LiteralPath $biPath -Raw|ConvertFrom-Json
 [pscustomobject]@{BuildIdentitySHA256=(Get-FileHash -LiteralPath $biPath -Algorithm SHA256).Hash;BuildRoot=$bi.BuildRoot;CachePresent=(Test-Path -LiteralPath (Join-Path $bi.BuildRoot 'Source'))}
}
foreach($relative in @('PcmStep04Test.exe','Rollback\AudioCodec.sys','Rollback\AudioCodec.inf','Rollback\AudioCodec.cat')){
 $p=Join-Path $origin $relative
 if(Test-Path -LiteralPath $p){Get-FileHash -LiteralPath $p -Algorithm SHA256
  if($p -match '\.(sys|cat)$'){Get-AuthenticodeSignature -LiteralPath $p|Select-Object Status,@{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}},@{n='NotAfter';e={$_.SignerCertificate.NotAfter}}}
 }
}
