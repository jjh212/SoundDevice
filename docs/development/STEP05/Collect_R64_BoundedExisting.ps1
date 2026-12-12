# Existing evidence only: no installation, measurement or trace start.
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$approval='cff1527b7b2dd31c3384f073bcd17c41aa2673c8'
$marker=Join-Path $root ('R64_BoundedCause_'+$approval+'.used')
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
$m=Get-Content -LiteralPath $marker -Raw|ConvertFrom-Json
if($m.TraceApproval -cne $approval){throw 'Unexpected marker identity'}
$source=Get-Item -LiteralPath $m.ResultFolder
$lab=Get-Item -LiteralPath $root
if(-not $source.PSIsContainer -or $source.Parent.FullName -ine $lab.FullName -or
 $source.Name -notmatch '^STEP07_R64_BoundedCause_\d{8}-\d{6}_[0-9a-f]{8}$'){throw 'Unexpected original result folder'}
$work=$source.FullName
Write-Host "ORIGINAL_RESULT=$work"
$active=@(Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='pwsh.exe'"|Where-Object {
 $_.ProcessId -ne $PID -and $_.CommandLine -match '(?i)-File\s+.*Run_R2_BoundedCausalTrace\.ps1'
})
if($active.Count){throw 'Original runner is still active; no live evidence copy or new test performed.'}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$delivery=$null
$originalZip=$work+'.zip'
if(Test-Path -LiteralPath $originalZip -PathType Leaf){
 $zip=[IO.Compression.ZipFile]::OpenRead($originalZip)
 try{
  if($zip.GetEntry('RunStatus.json') -and $zip.GetEntry('FileHashes.csv')){$delivery=$originalZip}
 }finally{$zip.Dispose()}
}
if(-not $delivery){
 # Preserve original files, including any incomplete recovery status.
 $out=Join-Path $root ('R64_ExistingEvidence_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))
 $null=New-Item -ItemType Directory -Path $out
 Get-ChildItem -LiteralPath $work -Force|Copy-Item -Destination $out -Recurse -Force
 Copy-Item -LiteralPath $marker -Destination (Join-Path $out 'OriginalSessionMarker.json')
 $identityPath=Join-Path $out 'DiagnosticIdentity.json'
 $exporter=Join-Path $out 'Export_R64_BoundedTiming.exe'
 $identity=$null
 if(Test-Path -LiteralPath $identityPath -PathType Leaf){$identity=Get-Content -LiteralPath $identityPath -Raw|ConvertFrom-Json}
 $exportOK=$identity -and (Test-Path -LiteralPath $exporter -PathType Leaf) -and (Hash $exporter) -ieq $identity.OfflineExporterSHA256
 $x=Get-Command xperf.exe -ErrorAction SilentlyContinue
 $xperf=if($x){$x.Source}else{Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10\Windows Performance Toolkit\xperf.exe'}
 $traceDir=$work+'_SystemTrace'
 $rows=@(foreach($f in @(52,72,480,4800)){
  $label='A_'+$f
  $raw=Join-Path $traceDir ($label+'_CPU_Power.etl')
  $bracket=Join-Path $out ($label+'_QpcBrackets.json')
  $event=Join-Path $out ($label+'_TimingEvents.csv')
  $state='NO_SAVED_ETL';$traceHash=$null;$bytes=0;$testPid=$null;$rc=$null
  if(Test-Path -LiteralPath $raw -PathType Leaf){
   $traceHash=Hash $raw;$bytes=(Get-Item -LiteralPath $raw).Length
   $state='SAVED_ETL_UNEXPORTED'
   if(Test-Path -LiteralPath $bracket -PathType Leaf){
    $q=Get-Content -LiteralPath $bracket -Raw|ConvertFrom-Json
    $testPid=$q.TesterPID
   }
   if((Test-Path -LiteralPath $event -PathType Leaf) -and (Get-Item -LiteralPath $event).Length -gt 0){$state='EXISTING_EXPORT_UNVERIFIED'}
   elseif($exportOK -and $testPid -gt 0){
    $saved=$ErrorActionPreference
    try{
     $ErrorActionPreference='Continue'
     & $exporter $raw ([string]$testPid) $event 2>&1|Out-File -LiteralPath (Join-Path $out ($label+'_RecoveredTimingExport.log'))
     $rc=$LASTEXITCODE
    }finally{$ErrorActionPreference=$saved}
    $state=if($rc -eq 0){'OFFLINE_EXPORT_COLLECTED'}else{'OFFLINE_EXPORT_HOLD'}
   }
   $stats=Join-Path $out ($label+'_TraceStats.txt')
   if(-not(Test-Path -LiteralPath $stats -PathType Leaf) -and (Test-Path -LiteralPath $xperf -PathType Leaf)){
    $saved=$ErrorActionPreference
    try{
     $ErrorActionPreference='Continue'
     & $xperf -i $raw -o $stats -a tracestats 2>&1|Out-File -LiteralPath (Join-Path $out ($label+'_RecoveredTraceStats.log'))
    }finally{$ErrorActionPreference=$saved}
   }
  }
  [pscustomobject]@{Mode=$label;TraceState=$state;TraceBytes=$bytes;TraceSHA256=$traceHash;TesterPID=$testPid;ExportExit=$rc}
 })
 $rows|Export-Csv -LiteralPath (Join-Path $out 'ExistingTraceInventory.csv') -NoTypeInformation -Encoding UTF8
 @{OriginalFolder=$source.Name;OriginalMarkerSHA256=(Hash $marker);OriginalRunnerSHA256=$m.RunnerSHA256;OfflineOnly=$true;NewMeasurement=$false;DeviceChange=$false;OriginalStatusPreserved=$true;RecoveryNotReexecuted=$true;ExportsRequireReview=$true;TraceInventory=$rows}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $out 'CollectionIdentity.json') -Encoding UTF8
 $manifest=Join-Path $out 'CollectionHashes.csv'
 Get-ChildItem -LiteralPath $out -Recurse -File|Where-Object {$_.FullName -ne $manifest}|Sort-Object FullName|ForEach-Object {
  [pscustomobject]@{RelativePath=$_.FullName.Substring($out.Length+1);Bytes=$_.Length;SHA256=(Hash $_.FullName)}
 }|Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8
 $delivery=$out+'.zip'
 [IO.Compression.ZipFile]::CreateFromDirectory($out,$delivery,[IO.Compression.CompressionLevel]::Optimal,$false)
}
Write-Host "EVIDENCE_ZIP=$delivery"
Write-Host "EVIDENCE_ZIP_SHA256=$(Hash $delivery)"
if((Get-Item -LiteralPath $delivery).Length -gt 450000000){
 $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
 if(-not(Test-Path -LiteralPath $seven -PathType Leaf)){throw 'Original ZIP retained; 7-Zip unavailable.'}
 $volume=Join-Path $root ('R64_ExistingDelivery_'+(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)+'.7z')
 & $seven a -t7z -mx=0 -v300m $volume $delivery
 if($LASTEXITCODE -ne 0){throw 'Split failed; original retained.'}
 & $seven t ($volume+'.001')
 if($LASTEXITCODE -ne 0){throw 'Split verification failed; original retained.'}
 Get-ChildItem -LiteralPath $root -File -Filter ((Split-Path -Leaf $volume)+'.*')|Sort-Object Name|ForEach-Object {Write-Host "SEND=$($_.FullName) SHA256=$(Hash $_.FullName)"}
}else{Write-Host "SEND=$delivery"}
