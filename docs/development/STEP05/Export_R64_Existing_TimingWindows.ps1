# Offline export from the original R6.4 trace. No WPR start, device change, or new test.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$etlHash = 'D003CB22628CEC5D05CFD6E63DAA49225DB6DDE0E6D38868FD0BBCFEFC46CAB7'
$zipHash = 'E4CA7B1B5D0B2F26C005BF5A6DC71B61A6DAE6339CEA1EB94C37C8ABE3719D68'
function Hash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
$etls = @(Get-ChildItem -LiteralPath $root -Directory -Filter 'STEP07_R64_Trace52_*_SystemTrace' |
    ForEach-Object { Join-Path $_.FullName 'CPU_Power.etl' } |
    Where-Object { (Test-Path -LiteralPath $_ -PathType Leaf) -and (Hash $_) -ceq $etlHash })
$zips = @(Get-ChildItem -LiteralPath $root -File -Filter 'STEP07_R64_Trace52_*.zip' |
    Where-Object { (Hash $_.FullName) -ceq $zipHash })
if ($etls.Count -ne 1 -or $zips.Count -ne 1) { throw 'Original R64 ETL/PCM ZIP identity not uniquely available. No new measurement.' }
$x = Get-Command xperf.exe -ErrorAction SilentlyContinue
$xperf = if ($x) { $x.Source } else { Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\Windows Performance Toolkit\xperf.exe' }
if (-not (Test-Path -LiteralPath $xperf -PathType Leaf)) { throw 'Existing xperf unavailable. No installation.' }
$out = Join-Path $root ('R64_Offline_Windows_'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $out | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem
$arc = [IO.Compression.ZipFile]::OpenRead($zips[0].FullName)
try {
    foreach ($name in @('P2_observations.csv','Submissions.csv','Boundary.csv','QpcBrackets.json','Clock.csv','FileHashes.csv')) {
        $e = @($arc.Entries | Where-Object { $_.Name -ceq $name })
        if ($e.Count -ne 1) { throw "Expected unique original entry: $name" }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($e[0], (Join-Path $out $name), $false)
    }
} finally { $arc.Dispose() }
$rows = @(Import-Csv -LiteralPath (Join-Path $out 'P2_observations.csv'))
$intervals = @(for ($i=1; $i -lt $rows.Count; $i++) {
    $a=$rows[$i-1]; $b=$rows[$i]
    if ([long]$a.qpc_frequency -ne 10000000 -or [long]$b.qpc_frequency -ne 10000000) { throw 'Unexpected QPC frequency' }
    if ([int]$a.frame_count -eq 52 -and [int]$b.frame_count -eq 52 -and [int]$a.flags -eq 0 -and [int]$b.flags -eq 0 -and ([long]$b.first_frame+52) -le 480000) {
        [pscustomobject]@{Seq=[long]$b.record_seq; PrevQpc=[long]$a.p1_qpc; Qpc=[long]$b.p1_qpc; GapHns=([long]$b.p1_qpc-[long]$a.p1_qpc)}
    }
})
if ($intervals.Count -lt 100) { throw 'Original full-signal intervals unavailable' }
# Existing R64 empirical origin, not an exact calibration. Wide local padding covers the stated alignment uncertainty.
$originUs=5381046945.8
$high=@($intervals | Sort-Object GapHns -Descending | Select-Object -First 4)
$normal=@($intervals | Where-Object { $_.Seq -gt 100 -and $_.Seq -lt 9000 } | Sort-Object @{Expression={[Math]::Abs($_.GapHns-10833.333333)}} | Select-Object -First 2)
$selected=@($high | ForEach-Object { $_ | Add-Member -NotePropertyName Group -NotePropertyValue 'HighGap' -PassThru }) + @($normal | ForEach-Object { $_ | Add-Member -NotePropertyName Group -NotePropertyValue 'NominalComparison' -PassThru })
$windows=@(foreach($r in $selected) {
    $lo=[long][Math]::Max(0,[Math]::Floor($r.PrevQpc/10.0-$originUs-5000))
    $hi=[long][Math]::Ceiling($r.Qpc/10.0-$originUs+5000)
    if($hi -le $lo -or $hi -gt 11000000){throw 'Unexpected R64 timeline range'}
    [pscustomobject]@{Group=$r.Group;Seq=$r.Seq;PrevQpc=$r.PrevQpc;Qpc=$r.Qpc;GapHns=$r.GapHns;StartUs=$lo;EndUs=$hi}
})
$windows | Export-Csv -LiteralPath (Join-Path $out 'SelectedWindows.csv') -NoTypeInformation -Encoding UTF8
@{OriginalTraceSHA256=$etlHash;OriginalPcmZipSHA256=$zipHash;OriginUs=$originUs;Alignment='Prior empirical R64 alignment, not exact';DiagnosticOnly=$true;NewMeasurement=$false;DeviceChange=$false} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'ExportIdentity.json') -Encoding UTF8
$stats=Join-Path (Split-Path -Parent $etls[0]) 'TraceStats.txt'
if(Test-Path -LiteralPath $stats -PathType Leaf){Copy-Item -LiteralPath $stats -Destination (Join-Path $out 'TraceStats.txt')}
else { & $xperf -i $etls[0] -o (Join-Path $out 'TraceStats.txt') -a tracestats; if($LASTEXITCODE -ne 0){throw 'tracestats failed'} }
foreach($w in $windows) {
    $file=Join-Path $out ('Window_'+$w.Group+'_'+$w.Seq+'.txt')
    & $xperf -i $etls[0] -o $file -a dumper -range $w.StartUs $w.EndUs
    if($LASTEXITCODE -ne 0 -or -not(Test-Path -LiteralPath $file -PathType Leaf) -or (Get-Item -LiteralPath $file).Length -eq 0){throw 'Offline dumper failed; partial files retained'}
}
$hashRows = @(Get-ChildItem -LiteralPath $out -File | Where-Object { $_.Name -ne 'ExportHashes.csv' } | ForEach-Object { [pscustomobject]@{File=$_.Name;Bytes=$_.Length;SHA256=(Hash $_.FullName)} })
$hashRows | Export-Csv -LiteralPath (Join-Path $out 'ExportHashes.csv') -NoTypeInformation -Encoding UTF8
$archive=$out+'.zip'
[IO.Compression.ZipFile]::CreateFromDirectory($out,$archive,[IO.Compression.CompressionLevel]::Optimal,$false)
Write-Host "OFFLINE_EXPORT_ZIP=$archive"
Write-Host "SHA256=$(Hash $archive)"
Write-Host 'System event exports may include process/path metadata. Review before sharing; do not upload raw host data to public Git.'
