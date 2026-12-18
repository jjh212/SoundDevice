[CmdletBinding()]
param([string]$RestoreRun, [switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
$kit = $PSScriptRoot
$device = 'ROOT\MEDIA\0002'
$hardware = 'ROOT\AudioCodec'
$signer = '0E68E3B06A37FF62454387597B7BB463242015CB'
$candidate = @{
    SYS = '1DE9A0624C76804AD1DD1AC9110D1D5CEE2DB10B6EBDAD7C739DB6F5CF2B688C'
    INF = '8B4DB0E0E1BC1D648C2EFFCC62C25F196B80BF99AE188A942506F4BB49FA7669'
    CAT = 'EBD14083194A51DAE35725A6645442E013F1F3D618CEE8DDA992EF11E18E7D5F'
}
$rc1 = @{
    SYS = '54041F8E8D4AE75665841E2BF2B86BDF6CA9190C27124097F6E261CDCC6B8E34'
    INF = '6FDE0D52EC0B9A53EADC63673CD8B8C0E8F820330E1CF84D8040F90D2DB0584A'
    CAT = 'ACF4F1D66604F769A883FDE9D17DCD2FEAB5C7A28CC6C40E7BCC0C593313E1DD'
}
$candidateDir = Join-Path $kit Field-Candidate
$restoreDir = Join-Path $kit RC1-Restore
$tester = Join-Path $kit PcmUpgradeWindowsProbe.exe
$observer = Join-Path $kit AppObserver.exe
$recoveryCheck = Join-Path $kit RcExclusiveCheck.exe
$wdk = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10'
$devcon = Join-Path $wdk 'Tools\10.0.28000.0\x64\devcon.exe'
$signtool = Join-Path $wdk 'bin\10.0.28000.0\x64\signtool.exe'

function Hash([string]$File) { (Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash }

function Run([string]$Exe, [string[]]$Arguments, [string]$Log) {
    $previous = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $Exe @Arguments 2>&1 | Tee-Object -FilePath $Log | Out-Host
        return $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previous
    }
}

function Check-Inputs {
    $tools = ConvertFrom-Json -InputObject (Get-Content (Join-Path $kit ToolManifest.json) -Raw)
    foreach ($item in $tools) {
        if ((Hash (Join-Path $kit $item.Name)) -ne $item.SHA256) {
            throw "Test tool hash mismatch: $($item.Name)"
        }
    }
    foreach ($entry in @(@{ Directory = $candidateDir; Expected = $candidate },
                         @{ Directory = $restoreDir; Expected = $rc1 })) {
        foreach ($type in 'SYS','INF','CAT') {
            $file = Join-Path $entry.Directory ('AudioCodec.' + $type.ToLowerInvariant())
            if ((Hash $file) -ne $entry.Expected[$type]) { throw "Package hash mismatch: $file" }
            if ($type -ne 'INF') {
                $signature = Get-AuthenticodeSignature -LiteralPath $file
                if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ne $signer) {
                    throw "Lab signature mismatch: $file"
                }
            }
        }
        $cat = Join-Path $entry.Directory AudioCodec.cat
        foreach ($ext in 'sys','inf') {
            & $signtool verify /pa /c $cat (Join-Path $entry.Directory "AudioCodec.$ext") | Out-Host
            if ($LASTEXITCODE -ne 0) { throw 'Catalog membership verification failed' }
        }
    }
}

function Binding {
    $matches = @(Get-PnpDevice -PresentOnly -Class MEDIA | Where-Object {
        $ids = (Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data
        $ids -icontains $hardware
    })
    if ($matches.Count -ne 1 -or $matches[0].InstanceId -ne $device -or $matches[0].Status -ne 'OK') {
        throw 'The single approved AudioCodec adapter is unavailable'
    }
    $inf = (Get-PnpDeviceProperty -InstanceId $device -KeyName DEVPKEY_Device_DriverInfPath).Data
    $image = (Get-ItemProperty HKLM:/SYSTEM/CurrentControlSet/Services/AudioCodec -Name ImagePath).ImagePath
    if ($inf -notmatch '^oem\d+\.inf$' -or !$image.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)) {
        throw 'Unexpected service path or published INF'
    }
    $sys = Join-Path $env:windir $image.Substring(12)
    $store = Split-Path $sys
    @{
        PublishedInf = $inf
        SYS = Hash $sys
        INF = Hash (Join-Path "$env:windir/INF" $inf)
        CAT = Hash (Join-Path $store AudioCodec.cat)
        DriverStore = $store
    }
}

function Matches($Binding, $Package) {
    $Binding.SYS -eq $Package.SYS -and $Binding.INF -eq $Package.INF -and $Binding.CAT -eq $Package.CAT
}

function Wait-Binding($Expected, [string]$File) {
    for ($attempt = 0; $attempt -lt 20; ++$attempt) {
        try {
            $current = Binding
            if ((Matches $current $Expected) -and (Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'").State -eq 'Running') {
                $current | ConvertTo-Json | Set-Content -LiteralPath $File -Encoding UTF8
                return $current
            }
        } catch { Write-Verbose $_ }
        Start-Sleep -Seconds 1
    }
    throw "AudioCodec binding could not be verified: $File"
}

function Snapshot([string]$Folder) {
    $code = Run $tester @($Folder,'--snapshot',$device) "$Folder.console.txt"
    if ($code -ne 0) { throw "Audio settings read failed: $Folder" }
    Get-Content (Join-Path $Folder AudioSettings.txt) -Raw | ConvertFrom-StringData
}

function Assert-Idle($Settings, [string]$Log) {
    $reservation = $null
    try {
        $reservation = [Threading.EventWaitHandle]::OpenExisting('Local\DSDPCM-ASIO-A02-81482BB3')
        throw 'Sound Device ASIO reservation remains open'
    } catch [Threading.WaitHandleCannotBeOpenedException] {
    } finally {
        if ($reservation) { $reservation.Dispose() }
    }
    $state = [SdD3Query]::Read()
    $state | ConvertTo-Json | Set-Content -LiteralPath "$Log.D3.json" -Encoding UTF8
    if ($state.Devices -ne 1 -or $state.Active -or $state.Running -or $state.Revoked) {
        throw 'Sound Device owns an active stream'
    }
    $code = Run $observer @('--routes') $Log
    if ($code -ne 0) { throw 'Cannot verify current WASAPI sessions' }
    $endpoint = ''
    $found = $false
    foreach ($line in Get-Content -LiteralPath $Log) {
        $cols = $line -split "`t"
        if ($cols[0] -eq 'endpoint') {
            $endpoint = $cols[1]
            if ($endpoint -eq $Settings.sound_device_id) { $found = $true }
        }
        if ($endpoint -ne $Settings.sound_device_id) { continue }
        if ($cols[0] -in 'session_enum_unavailable','session_unavailable' -or
            ($cols[0] -eq 'session' -and $cols[2] -eq '1')) {
            throw 'Sound Device session is active or unavailable for inspection'
        }
    }
    if (!$found) { throw 'Sound Device endpoint was absent from the session snapshot' }
}

function Saved-SettingsMatch($Before, $After) {
    foreach ($role in 'console','multimedia','communications') {
        $key = "default_${role}_id"
        $expected = $Before[$key]
        if ($expected -eq $Before.sound_device_id) { $expected = $After.sound_device_id }
        if ($After[$key] -ne $expected -or
            $After["default_${role}_device_format_hex"] -ne $Before["default_${role}_device_format_hex"] -or
            $After["default_${role}_rate"] -ne $Before["default_${role}_rate"]) { return $false }
    }
    return $Before.sound_device_device_format_hex -eq $After.sound_device_device_format_hex -and
           $Before.sound_device_rate -eq $After.sound_device_rate
}

function Restore([string]$RunDirectory) {
    $before = Get-Content (Join-Path $RunDirectory Before/AudioSettings.txt) -Raw | ConvertFrom-StringData
    $restoreId = Get-Date -Format yyyyMMdd-HHmmss-fff
    $now = Binding
    if (!(Matches $now $rc1)) {
        if (!(Matches $now $candidate)) { throw 'RECOVERY HOLD: installed package is neither recorded candidate nor RC1' }
        $settings = Snapshot (Join-Path $RunDirectory "BeforeRestore-$restoreId")
        Assert-Idle $settings (Join-Path $RunDirectory "RestoreRoutes-$restoreId.txt")
        $code = Run $devcon @('update',(Join-Path $restoreDir AudioCodec.inf),$hardware) (Join-Path $RunDirectory "RestoreUpdate-$restoreId.log")
        if ($code -ne 0) { throw 'RECOVERY HOLD: devcon restore failed or requested restart' }
    }
    $restored = Wait-Binding $rc1 (Join-Path $RunDirectory "RestoredBinding-$restoreId.json")
    if ($restored.PublishedInf -ne 'oem133.inf') { throw 'RECOVERY HOLD: original oem133.inf binding was not restored' }
    $after = Snapshot (Join-Path $RunDirectory "AfterRestore-$restoreId")
    if (!(Saved-SettingsMatch $before $after)) {
        Write-Host 'Restore the three default output roles and the Sound Device format using mmsys.cpl.'
        Write-Host "Original settings: $(Join-Path $RunDirectory Before/AudioSettings.txt)"
        Read-Host 'Press Enter after restoring the settings' | Out-Null
        $after = Snapshot (Join-Path $RunDirectory "AfterManualSettings-$restoreId")
        if (!(Saved-SettingsMatch $before $after)) { throw 'RECOVERY HOLD: original default output or format differs' }
    }
    Assert-Idle $after (Join-Path $RunDirectory "RestoredIdle-$restoreId.txt")
    $rc = Run $recoveryCheck @($after.sound_device_id,'44100') (Join-Path $RunDirectory "RC1-Recovery-44100-$restoreId.log")
    if ($rc -ne 0) { throw 'RECOVERY HOLD: RC1 exclusive PCM smoke check failed' }
    Assert-Idle $after (Join-Path $RunDirectory "AfterRecoveryPCM-$restoreId.txt")
    $null = Wait-Binding $rc1 (Join-Path $RunDirectory "FinalBinding-$restoreId.json")
    'RESTORED: oem133.inf, original output roles and formats, RC1 PCM PASS' |
        Set-Content -LiteralPath (Join-Path $RunDirectory RecoveryStatus.txt)
}

if ($env:COMPUTERNAME -ne 'I9-10900K') { throw 'Use only the authorized I9-10900K test host' }
if ($CheckOnly) {
    Check-Inputs
    if (!('SdD3Query' -as [type])) { Add-Type -Path (Join-Path $kit D3Query.cs) }
    $location = Join-Path (Split-Path $kit) ('ReadOnlyCheck-' + (Get-Date -Format yyyyMMdd-HHmmss-fff))
    $action = Snapshot $location
    $baseline = Get-Content (Join-Path $kit Baseline-Audio/AudioSettings.txt) -Raw | ConvertFrom-StringData
    if (!(Saved-SettingsMatch $baseline $action)) { throw 'Current audio settings differ from RC1 baseline' }
    $baselineInf = Join-Path "$env:windir/INF" 'oem133.inf'
    $image = (Get-ItemProperty HKLM:/SYSTEM/CurrentControlSet/Services/AudioCodec -Name ImagePath).ImagePath
    if (!$image.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)) {
        throw 'Unexpected AudioCodec service path'
    }
    $sys = Join-Path $env:windir $image.Substring(12)
    $cat = Join-Path (Split-Path $sys) 'AudioCodec.cat'
    if ((Hash $baselineInf) -ne $rc1.INF -or (Hash $sys) -ne $rc1.SYS -or (Hash $cat) -ne $rc1.CAT) {
        throw 'RC1 installed file hashes differ'
    }
    Write-Output "READ_ONLY_PASS: signed packages, catalog membership, tools, RC1 files and endpoint settings"
    return
}
$principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run the local test from an Administrator PowerShell window'
}
Check-Inputs
if (!('SdD3Query' -as [type])) { Add-Type -Path (Join-Path $kit D3Query.cs) }
$lockPath = Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\AudioCodecFieldUpdate.lock'
$guard = [IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
    if ($RestoreRun) {
        $run = (Resolve-Path -LiteralPath $RestoreRun).Path
        if (!(Test-Path -LiteralPath (Join-Path $run Before/AudioSettings.txt))) { throw 'Original settings snapshot missing' }
        Restore $run
        return
    }

    $run = Join-Path (Split-Path $kit) ('Run-' + (Get-Date -Format yyyyMMdd-HHmmss))
    New-Item -ItemType Directory -Path $run | Out-Null
    $initial = Wait-Binding $rc1 (Join-Path $run InitialBinding.json)
    if ($initial.PublishedInf -ne 'oem133.inf') { throw 'Expected current RC1 binding oem133.inf' }
    $before = Snapshot (Join-Path $run Before)
    $known = Get-Content (Join-Path $kit Baseline-Audio/AudioSettings.txt) -Raw | ConvertFrom-StringData
    if (!(Saved-SettingsMatch $known $before)) { throw 'Current default output or format differs from the captured RC1 baseline' }
    Assert-Idle $before (Join-Path $run InitialRoutes.txt)
    Write-Host "Evidence: $run"

    $updateStarted = $false
    $conditions = @()
    try {
        $updateStarted = $true
        $code = Run $devcon @('update',(Join-Path $candidateDir AudioCodec.inf),$hardware) (Join-Path $run CandidateUpdate.log)
        if ($code -ne 0) { throw 'Candidate update failed or requested restart' }
        $null = Wait-Binding $candidate (Join-Path $run CandidateBinding.json)
        foreach ($rate in '705600','768000') {
            $condition = "exclusive-$rate"
            $rc = Run $tester @((Join-Path $run $condition),'exclusive',$device,$rate,'--capture-synthetic') (Join-Path $run "$condition.log")
            $conditions += [pscustomobject]@{ Route='exclusive'; Rate=$rate; ExitCode=$rc }
        }
        foreach ($rate in '705600','768000') {
            Write-Host "In mmsys.cpl set the Sound Device Advanced format to $rate Hz if it is offered."
            Write-Host 'For the app-shared trial, leave the original Windows default output selected.'
            Read-Host 'Press Enter when ready. An unavailable high rate will be recorded from the actual mix' | Out-Null
            $condition = "app-shared-$rate"
            $rc = Run $tester @((Join-Path $run $condition),'app-shared',$device,$rate,'--capture-synthetic') (Join-Path $run "$condition.log")
            $conditions += [pscustomobject]@{ Route='app-shared'; Rate=$rate; ExitCode=$rc }

            Write-Host 'In mmsys.cpl set Sound Device as the default playback device. Keep the tested format.'
            Read-Host 'Press Enter to test the Windows default multimedia output' | Out-Null
            $condition = "default-shared-$rate"
            $rc = Run $tester @((Join-Path $run $condition),'default-shared',$device,$rate,'--capture-synthetic') (Join-Path $run "$condition.log")
            $conditions += [pscustomobject]@{ Route='default-shared'; Rate=$rate; ExitCode=$rc }
            $conditions | Export-Csv -LiteralPath (Join-Path $run Trials.csv) -NoTypeInformation
            Write-Host 'Set the original default playback device again before the next condition.'
            Read-Host 'Press Enter to continue' | Out-Null
        }
    } finally {
        if ($conditions.Count) { $conditions | Export-Csv -LiteralPath (Join-Path $run Trials.csv) -NoTypeInformation }
        if ($updateStarted) { Restore $run }
    }
    if ($conditions.Count -ne 6 -or @($conditions | Where-Object ExitCode -ne 0).Count) { exit 1 }
} finally {
    $guard.Dispose()
}
