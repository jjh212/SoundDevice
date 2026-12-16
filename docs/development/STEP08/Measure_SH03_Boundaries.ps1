[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Epoch)

$ErrorActionPreference = 'Stop'
$markersPath = Join-Path $Epoch 'SH03Completion.csv'
$observationsPath = Join-Path $Epoch 'P2_observations.csv'
$healthPath = Join-Path $Epoch 'SH03CompletionHealth.txt'
$contextPath = Join-Path $Epoch 'Context.txt'
$resultPath = Join-Path $Epoch 'Results.txt'

function Read-Fields([string]$Path) {
    $fields = @{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^([^=]+)=(.*)$') { $fields[$Matches[1]] = $Matches[2] }
    }
    return $fields
}

function Distribution($Values, [long]$Frequency) {
    if ($Values.Count -eq 0) { return @{ records = 0 } }
    $sorted = $Values.ToArray()
    [Array]::Sort($sorted)
    $units = 1000.0 / $Frequency
    return @{
        records = $sorted.Length
        p50_ms = $sorted[[int][Math]::Ceiling(0.50 * $sorted.Length) - 1] * $units
        p95_ms = $sorted[[int][Math]::Ceiling(0.95 * $sorted.Length) - 1] * $units
        p99_ms = $sorted[[int][Math]::Ceiling(0.99 * $sorted.Length) - 1] * $units
        max_ms = $sorted[-1] * $units
    }
}

$summary = [ordered]@{ status = 'NOT_MEASURED'; T01 = 'NOT_MEASURED'; T02 = 'NOT_MEASURED' }
$summaryPath = Join-Path $Epoch 'SH03BoundarySummary.json'
foreach ($path in @($markersPath, $observationsPath, $healthPath, $contextPath, $resultPath)) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $summary.missing_input = Split-Path -Leaf $path
        $summary | ConvertTo-Json | Set-Content -LiteralPath $summaryPath -Encoding UTF8
        return
    }
}

$context = Read-Fields $contextPath
$health = Read-Fields $healthPath
$result = Read-Fields $resultPath
$session = [long]$context.session_id
$frequency = [long]$context.qpc_frequency
if ($session -le 0 -or $frequency -le 0) { throw 'Invalid session or QPC frequency' }

$markers = @{}
$bad = 0
foreach ($marker in Import-Csv -LiteralPath $markersPath) {
    $seq = [long]$marker.record_seq
    if ([long]$marker.session_id -ne $session -or $markers.ContainsKey($seq)) {
        ++$bad
        continue
    }
    $markers[$seq] = $marker
}

$before = [Collections.Generic.List[long]]::new()
$after = [Collections.Generic.List[long]]::new()
$t12 = [Collections.Generic.List[long]]::new()
$cost = [Collections.Generic.List[long]]::new()
$seen = [Collections.Generic.HashSet[long]]::new()
$rows = [Collections.Generic.List[object]]::new()
$pairs = $p1Long = $wdfLong = $p2Long = $p2Only = 0
$p1Short = $wdfShort = $p2Short = $p2OnlyShort = 0
$beforeCrossings = $afterCrossings = $combinedCrossings = 0
$missing = $invalid = $eligible = 0
$previous = $null

foreach ($observation in Import-Csv -LiteralPath $observationsPath) {
    $seq = [long]$observation.record_seq
    $p1 = [long]$observation.p1_qpc
    $p2 = [long]$observation.p2_qpc
    $frame = [long]$observation.first_frame
    if (-not $seen.Add($seq) -or [long]$observation.qpc_frequency -ne $frequency -or
        [int]$observation.frames -ne 32 -or $p1 -le 0 -or $p2 -lt $p1) {
        ++$invalid
        $previous = $null
        continue
    }
    ++$eligible
    $row = [pscustomobject][ordered]@{
        session_id = $session; record_seq = $seq; first_frame = $frame;
        qpc_frequency = $frequency; p1_qpc = $p1; pre_wdf_qpc = $null;
        iocp_return_qpc = $p2; p2_qpc = $p2; marker_write_ticks = $null;
        match_status = 'MISSING'
    }
    $rows.Add($row)
    if (-not $markers.ContainsKey($seq)) {
        ++$missing
        $previous = $null
        continue
    }
    $marker = $markers[$seq]
    $wdf = [long]$marker.pre_wdf_qpc
    if ($wdf -lt $p1 -or $wdf -gt $p2) {
        ++$invalid
        $row.pre_wdf_qpc = $wdf
        $row.match_status = 'INVALID_QPC_ORDER'
        $previous = $null
        continue
    }
    $row.pre_wdf_qpc = $wdf
    $row.match_status = 'MATCHED'
    $before.Add($wdf - $p1)
    $after.Add($p2 - $wdf)
    $t12.Add($p2 - $p1)
    if ($marker.marker_write_ticks -ne '') {
        $row.marker_write_ticks = [long]$marker.marker_write_ticks
        $cost.Add($row.marker_write_ticks)
    }
    if ($null -ne $previous -and $seq -eq $previous.record_seq + 1 -and
        $frame -eq $previous.first_frame + 32) {
        ++$pairs
        $g1 = ($p1 - $previous.p1_qpc) * 48000
        $gw = ($wdf - $previous.pre_wdf_qpc) * 48000
        $g2 = ($p2 - $previous.p2_qpc) * 48000
        $long = 64 * $frequency
        $short = 16 * $frequency
        if ($g1 -gt $long) { ++$p1Long }
        if ($gw -gt $long) { ++$wdfLong }
        if ($g2 -gt $long) { ++$p2Long }
        if ($g1 -lt $short) { ++$p1Short }
        if ($gw -lt $short) { ++$wdfShort }
        if ($g2 -lt $short) { ++$p2Short }
        if ($g2 -lt $short -and $g1 -ge $short) { ++$p2OnlyShort }
        if ($g2 -gt $long -and $g1 -le $long) {
            ++$p2Only
            if ($gw -gt $long) { ++$beforeCrossings }
            elseif ($g1 + ($g2 - $gw) -gt $long) { ++$afterCrossings }
            else { ++$combinedCrossings }
        }
    }
    $previous = $row
}

$rows | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $Epoch 'SH03MatchedBoundaries.csv')
$summary.status = if ($before.Count -eq 0) { 'NOT_MEASURED' }
    elseif ($missing -or $invalid -or $bad -or $health.malformed_or_duplicate -cne '0' -or
        $result.ETW_lost -cne '0') { 'PARTIAL' }
    else { 'MEASURED' }
$summary.session_id = $session
$summary.qpc_frequency = $frequency
$summary.eligible_records = $eligible
$summary.matched_records = $before.Count
$summary.match_fraction = if ($eligible) { $before.Count / [double]$eligible }
$summary.missing_markers = $missing
$summary.invalid_observations_or_order = $invalid
$summary.invalid_marker_rows = $bad
$summary.malformed_or_duplicate_events = $health.malformed_or_duplicate
$summary.etw_lost = $result.ETW_lost
$summary.p1_to_pre_wdf = Distribution $before $frequency
$summary.pre_wdf_to_iocp_return = Distribution $after $frequency
$summary.T12 = Distribution $t12 $frequency
$summary.iocp_return_to_p2 = 'SAME_OBSERVATION_QPC'
$summary.sampled_marker_write = Distribution $cost $frequency
$summary.matched_adjacent_pairs = $pairs
$summary.long_gaps = @{
    p1 = $p1Long; pre_wdf = $wdfLong; p2 = $p2Long; p2_only = $p2Only;
    p2_only_already_long_at_pre_wdf = $beforeCrossings;
    p2_only_post_wdf_delta_sufficient = $afterCrossings;
    p2_only_combined_change = $combinedCrossings
}
$summary.short_gaps = @{ p1 = $p1Short; pre_wdf = $wdfShort; p2 = $p2Short; p2_only = $p2OnlyShort }
$summary | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $summaryPath -Encoding UTF8
