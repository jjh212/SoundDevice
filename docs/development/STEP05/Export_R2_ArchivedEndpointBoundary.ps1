# Offline comparison of archived endpoint observations; no live device access.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\STEP07_U01_R2_Stability_S2_20261212-030647_8211bdaa'
$manifest = Join-Path $root 'FileHashes.csv'
function Hash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
$expectedManifest = 'E58E4EBE9C54FF9DE8DDECCA57147323FB0173B98FB16D9027C3948B5204394A'
if ((Hash $manifest) -cne $expectedManifest) { throw 'Original manifest SHA256 mismatch' }
$rows = @(Import-Csv -LiteralPath $manifest)
$labels = @('BeforeEndpoint','AfterStagingEndpoint','DiagnosticEndpoint','RestoredEndpoint')
$observations = @()
foreach ($label in $labels) {
    $name = $label + '.json'
    $entries = @($rows | Where-Object { $_.RelativePath -ceq $name })
    if ($entries.Count -ne 1) { throw "Missing or ambiguous manifest entry: $name" }
    $p = Join-Path $root $name
    $h = Hash $p
    if ($h -ine $entries[0].SHA256 -or (Get-Item -LiteralPath $p).Length -ne [long]$entries[0].Bytes) { throw "Evidence mismatch: $name" }
    $j = Get-Content -LiteralPath $p -Raw | ConvertFrom-Json
    $id = [string]$j.EndpointId
    if ($id -notmatch '^\{0\.0\.0\.00000000\}\.\{[0-9a-fA-F-]{36}\}$') { throw "Invalid endpoint identity: $name" }
    $observations += [pscustomobject]@{ Label = $label; EndpointId = $id; SHA256 = $h }
}
$changes = @()
for ($i = 1; $i -lt $observations.Count; $i++) {
    if ($observations[$i-1].EndpointId -ine $observations[$i].EndpointId) {
        $changes += [pscustomobject]@{ From = $observations[$i-1].Label; To = $observations[$i].Label }
    }
}
$first = $null
if ($changes.Count -gt 0) { $first = $changes[0] }
[ordered]@{
    EvidenceManifestSHA256 = $expectedManifest
    Observations = $observations
    Changes = $changes
    FirstObservedChange = $first
    SetupApiArchivedEntries = @($rows | Where-Object { $_.RelativePath -match '(?i)setupapi' } | Select-Object RelativePath,Bytes,SHA256)
    Scope = 'Archived observations only; no direct cause or route restoration claim'
    DeviceChanged = $false
} | ConvertTo-Json -Depth 6
