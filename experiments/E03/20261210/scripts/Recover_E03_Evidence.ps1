# Recover the existing E03 preparation evidence. No build, signing, installation or playback.
param([string]$Work=(Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\E03_Preparation_20261210-145026'))
$ErrorActionPreference='Stop'
$work=(Resolve-Path -LiteralPath $Work).Path
if((Split-Path $work -Leaf) -ne 'E03_Preparation_20261210-145026'){throw 'Unexpected experiment directory'}
$status=Get-Content -LiteralPath (Join-Path $work 'PreparationStatus.json') -Raw | ConvertFrom-Json
if($status.Phase -ne 'READY_FOR_INSTALL_REVIEW' -or $status.ExitCode -ne 0 -or $status.DriverInstalled -ne $false -or $status.PcmMeasured -ne $false -or $status.Contract -ne 'original' -or $status.UpstreamSha -ne '58f72a6abc0aec3672561c4c81c6618344f64643' -or $status.FrozenCommonSha -ne '7747bda8dc5c2c42958f9a85456f3fd719532aed'){throw 'Unexpected original preparation status; preserve and review'}
$expected=@{
 'Package\cableloom.sys'='1BBC9A054D01DCE5C04172591AAFF9857F8291DFD8CCD18E97BC9E3FEEC2FD31'
 'Package\cableloom.cat'='671E894868BEBED0F7303EE3FDE604FB6CD0E29963776BB1B146B02FF364546F'
}
foreach($name in $expected.Keys){
    $actual=(Get-FileHash -LiteralPath (Join-Path $work $name) -Algorithm SHA256).Hash
    if($actual -ne $expected[$name]){throw "Existing artifact hash mismatch: $name"}
    Write-Host "ARTIFACT_HASH_MATCH=$name $actual"
}
$stamp=Get-Date -Format yyyyMMdd-HHmmss
$manifest=Join-Path $work 'FileHashes.csv'
$zip=$work+'_EvidenceRecovery_'+$stamp+'.zip'
$partial=Join-Path $work ('FileHashes.partial_'+$stamp+'.csv')
$recovery=Join-Path $work ('EvidenceRecovery_'+$stamp+'.json')
$scriptCopy=Join-Path $work ('Recover_E03_Evidence_'+$stamp+'.ps1')
foreach($p in @($zip,$partial,$recovery,$scriptCopy)){if(Test-Path -LiteralPath $p){throw "Recovery path exists: $p"}}
if(Test-Path -LiteralPath $manifest){Move-Item -LiteralPath $manifest -Destination $partial}
Copy-Item -LiteralPath $PSCommandPath -Destination $scriptCopy
@{OriginalRun='E03_Preparation_20261210-145026';OriginalScriptCommit='020a135f7fd7fac1d0fea9921e1fbb388dc0bc24';OriginalFailure='FileHashes.csv self-inclusion during Export-Csv';OriginalBuildAndSignatureStatus='PASS reported in console; not independently reverified by recovery';ArtifactHashesMatched=$true;BuildRepeated=$false;SigningRepeated=$false;Installed=$false;PcmMeasured=$false;RecoveredAt=(Get-Date -Format o)} | ConvertTo-Json | Set-Content -LiteralPath $recovery -Encoding UTF8
$files=@(Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifest} | Sort-Object FullName)
$rows=@($files | ForEach-Object {
    [pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
})
$rows | Export-Csv -NoTypeInformation -LiteralPath $manifest
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($work,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
Write-Host "MANIFEST_COUNT=$($rows.Count)"
Write-Host "MANIFEST_SHA256=$((Get-FileHash -LiteralPath $manifest -Algorithm SHA256).Hash)"
Write-Host "EVIDENCE_ZIP=$zip"
Write-Host "EVIDENCE_ZIP_SHA256=$((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)"
Write-Host 'RECOVERY_EXIT=0 NO_REBUILD NO_RESIGN NO_DEVICE_INSTALL NO_PCM_PLAYBACK'
