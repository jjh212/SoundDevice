[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Probe,
    [Parameter(Mandatory)][string]$Manifest,
    [Parameter(Mandatory)][string]$AdapterInstance,
    [Parameter(Mandatory)][string]$OutputRoot
)
$ErrorActionPreference = 'Stop'
$manifestData = Get-Content -LiteralPath $Manifest -Raw | ConvertFrom-Json
$expectedSys = @($manifestData.Files | Where-Object Name -ieq 'AudioCodec.sys')
$expectedInf = @($manifestData.Files | Where-Object Name -ieq 'AudioCodec.inf')
if ($expectedSys.Count -ne 1 -or $expectedInf.Count -ne 1) {
    throw 'Candidate manifest is missing a unique SYS or INF hash.'
}

function Read-InstalledIdentity {
    $pnp = Get-PnpDevice -InstanceId $AdapterInstance -PresentOnly
    $serviceName = (Get-PnpDeviceProperty -InstanceId $AdapterInstance -KeyName DEVPKEY_Device_Service).Data
    $publishedInf = (Get-PnpDeviceProperty -InstanceId $AdapterInstance -KeyName DEVPKEY_Device_DriverInfPath).Data
    if ($pnp.Status -ne 'OK' -or $serviceName -ine 'AudioCodec' -or $publishedInf -notmatch '^oem[0-9]+\.inf$') {
        throw 'Sound Device is not bound to a healthy AudioCodec instance.'
    }
    $image = [string](Get-ItemProperty 'HKLM:/SYSTEM/CurrentControlSet/Services/AudioCodec' -Name ImagePath).ImagePath
    if ($image.StartsWith('\SystemRoot\', [StringComparison]::OrdinalIgnoreCase)) {
        $image = Join-Path $env:windir $image.Substring(12)
    }
    $identity = [ordered]@{
        Instance = $AdapterInstance
        PublishedInf = $publishedInf
        SysSHA256 = (Get-FileHash -LiteralPath $image -Algorithm SHA256).Hash
        InfSHA256 = (Get-FileHash -LiteralPath (Join-Path $env:windir "INF/$publishedInf") -Algorithm SHA256).Hash
    }
    if ($identity.SysSHA256 -ne $expectedSys[0].SHA256 -or $identity.InfSHA256 -ne $expectedInf[0].SHA256) {
        throw 'Installed driver files differ from the candidate manifest.'
    }
    return $identity
}

$identityBefore = Read-InstalledIdentity
if (Test-Path -LiteralPath $OutputRoot) { throw 'OutputRoot must be a new directory.' }
New-Item -ItemType Directory -Path $OutputRoot | Out-Null
$probePath = (Resolve-Path -LiteralPath $Probe).Path
$results = foreach ($route in 'exclusive', 'app-shared', 'default-shared') {
    foreach ($rate in 705600, 768000) {
        $folder = Join-Path $OutputRoot "$route-$rate"
        $log = Join-Path $OutputRoot "$route-$rate-console.txt"
        $saved = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            & $probePath $folder $route $AdapterInstance $rate 2>&1 | Set-Content -LiteralPath $log
            $code = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $saved
        }
        [ordered]@{ Route = $route; RequestedRateHz = $rate; ExitCode = $code; Directory = $folder }
    }
}
$identityAfter = Read-InstalledIdentity
[ordered]@{
    CandidateSource = $manifestData.Source
    ProbeSHA256 = (Get-FileHash -LiteralPath $probePath -Algorithm SHA256).Hash
    Before = $identityBefore
    After = $identityAfter
    Results = @($results)
} | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath (Join-Path $OutputRoot 'Preflight.json')
if (@($results | Where-Object ExitCode -ne 0).Count) { exit 1 }

