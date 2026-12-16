# Program 1 installs only the pinned user-mode measurement binaries.
[CmdletBinding()]
param([switch]$CheckOnly,[switch]$StopEvidence)
$ErrorActionPreference='Stop'
if($StopEvidence){. (Join-Path $PSScriptRoot 'A0603StopEvidenceKit.ps1')}
$MeterInput=[ordered]@{
 Revision='9750747baf9c866dee7a196616f30f9f59de7eb4'
 Source='69986038c10e650b687e7f1f7deb63a7a7fddb2e'
 ManifestBlob='824aac1e4ff0cf3ffb934742e94c0660ee70d2ee'
 Dll='3D14BE801635A21D0269E57FD3DC8AD846AE20DC1BCD09F54E07E842302EE44B'
 BaselineDll='C8D21F03033558619D9CE0A6A8E7CBB40B3364D8346470489D2C44D338B576C2'
 Collector='8FBF7A3EF32177F502A4769A877881BFBE109F365E5953CCA63B5245CAC7E04C'
 Decoder='852BC5D288658BA40E5E97714CD7169464C002A556014AF1E9EEECB2FF00C950'
}

function Invoke-MeterGit {
 & git.exe @args
 if($LASTEXITCODE){throw "Git operation failed (exit $LASTEXITCODE)"}
}

function Get-MeterItem([string]$path,[switch]$Directory) {
 $item=Get-Item -LiteralPath $path -Force -ErrorAction Stop
 if($item.PSIsContainer -ne [bool]$Directory -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){
  throw "INVALID_INSTALL_PATH $path"
 }
 return $item
}

function Confirm-MeterHash([string]$path,[string]$expected) {
 $file=Get-MeterItem $path
 if((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -cne $expected){
  throw "SHA256_MISMATCH $path"
 }
}

function Get-MeterRun {
 if(![Environment]::Is64BitProcess){throw '64_BIT_POWERSHELL_REQUIRED'}
 $lab='D:\SoundDeviceLab\STEP08_A06_Field'
 $runId='A06-03_20261216-212517_dc0bd594'
 $runs=Join-Path $lab 'Runs'
 $run=Join-Path $runs $runId
 foreach($directory in @((Split-Path -Parent $lab),$lab,$runs,$run)){
  $null=Get-MeterItem $directory -Directory
 }
 $journal=Join-Path $lab 'ActiveRecovery.json'
 Confirm-MeterHash $journal 'DD0D19E51E0B68427B75F38516F118D4CA63D8FDA0E44BF93A28DDDC144F0A15'
 $dll=Join-Path $run 'SoundDeviceAsio.dll'
 $current=(Get-FileHash -LiteralPath (Get-MeterItem $dll).FullName).Hash
 if($current -cne $MeterInput.Dll -and (!$StopEvidence -or $current -cne $A0603StopKit.Dll)){
  throw "REGISTERED_DLL_SHA256_MISMATCH $dll"
 }
 Confirm-MeterHash (Join-Path $run 'SoundDeviceAsio.Capture128.dll') $MeterInput.BaselineDll
 Confirm-MeterHash (Join-Path $run 'SoundDeviceAsio.PlaybackOnly.dll') 'BE9E4C79EF35BE33B32BA37EB7736F44F93C02B64D00254291BF68C1719EC8CA'
 $clsid='{81482BB3-3A83-46DF-92E9-39D0526A6FA1}'
 $asio=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\ASIO\DSDPCM (Sound-Device)'
 $inproc=Get-Item -LiteralPath "HKLM:\SOFTWARE\Classes\CLSID\$clsid\InprocServer32"
 if($asio.CLSID -ine $clsid -or $inproc.GetValue('') -ine $dll){throw 'ASIO_REGISTRATION_MISMATCH'}
 return $run
}

function Get-MeterInputs([string]$checkout,$kit=$MeterInput) {
 $revision=$kit.Revision
 $remote='https://github.com/jjh212/SoundDevice-Evidence.git'
 $root=if($kit.Root){$kit.Root}else{'step08/a06-03/preferred32/input'}
 $collector=if($kit.Root){'A0603StopCapture.exe'}else{'A0603Capture.exe'}
 $names=@('Manifest.json','SoundDeviceAsio.dll',$collector,'Read_A0603StartupTrace.exe')
 $paths=@($names|ForEach-Object{"$root/$_"})
 Invoke-MeterGit init --quiet $checkout
 Invoke-MeterGit -C $checkout fetch --quiet --no-tags --depth=1 $remote $revision
 if((Invoke-MeterGit -C $checkout rev-parse FETCH_HEAD) -cne $revision){throw 'CANDIDATE_INPUT_REVISION_MISMATCH'}
 Invoke-MeterGit -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
 foreach($path in $paths){
  $blob=Invoke-MeterGit -C $checkout rev-parse "$($revision):$path"
  if((Invoke-MeterGit hash-object --no-filters -- (Join-Path $checkout $path)) -cne $blob){
   throw "CANDIDATE_INPUT_BLOB_MISMATCH $path"
  }
 }
 $inputs=Join-Path $checkout $root
 if((Invoke-MeterGit hash-object --no-filters -- (Join-Path $inputs 'Manifest.json')) -cne $kit.ManifestBlob){
  throw 'CANDIDATE_MANIFEST_MISMATCH'
 }
 return $inputs
}

function Confirm-MeterInputs([string]$inputs,$files,$kit=$MeterInput) {
 $manifestPath=Get-MeterItem (Join-Path $inputs 'Manifest.json')
 $manifest=Get-Content -Raw -LiteralPath $manifestPath.FullName | ConvertFrom-Json
 $hashes=@{'SoundDeviceAsio.dll'=$kit.Dll}
 foreach($name in $files.Keys){$hashes[$name]=$files[$name]}
 if($manifest.Schema -ne 1 -or $manifest.Source -cne $kit.Source -or
    $manifest.Files.Count -ne $hashes.Count -or @(Compare-Object @($hashes.Keys) @($manifest.Files.Name) -CaseSensitive).Count){
  throw 'CANDIDATE_MANIFEST_INVALID'
 }
 foreach($row in $manifest.Files){
  $path=Join-Path $inputs $row.Name
  if($row.SHA256 -cne $hashes[$row.Name] -or (Get-MeterItem $path).Length -ne $row.Bytes){
   throw "CANDIDATE_MANIFEST_FILE_MISMATCH $($row.Name)"
  }
  Confirm-MeterHash $path $hashes[$row.Name]
 }
}

function Get-StopEvidenceDllAction([string]$run,$kit) {
 $dll=Join-Path $run 'SoundDeviceAsio.dll'
 $backup=Join-Path $run 'SoundDeviceAsio.PreStopEvidence.dll'
 $current=(Get-FileHash -LiteralPath (Get-MeterItem $dll).FullName).Hash
 if($current -ceq $kit.Dll){Confirm-MeterHash $backup $MeterInput.Dll;return 'REUSE'}
 if($current -cne $MeterInput.Dll -or (Test-Path -LiteralPath $backup)){
  throw 'STOP_EVIDENCE_DLL_OR_BACKUP_MISMATCH'
 }
 return 'REPLACE'
}

function Enter-StopEvidenceColdInstall {
 $lockPath=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\AudioCodecFieldUpdate.lock'
 $null=Get-MeterItem (Split-Path -Parent $lockPath) -Directory
 if(Test-Path -LiteralPath $lockPath){$null=Get-MeterItem $lockPath}
 $lock=[IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
 $reservation=$null
 try{
  $created=$false
  $reservation=[Threading.EventWaitHandle]::new($false,[Threading.EventResetMode]::ManualReset,
   'Local\DSDPCM-ASIO-A02-81482BB3',[ref]$created)
  if(!$created -or (Get-Process -Name foobar2000,ASIOhost64,ASIOhost32 -ErrorAction SilentlyContinue)){
   throw 'CLOSE_FOOBAR_AND_ASIO_HOST_BEFORE_INSTALL'
  }
  return [ordered]@{Lock=$lock;Reservation=$reservation}
 }catch{
  if($reservation){$reservation.Dispose()}
  $lock.Dispose()
  throw
 }
}

function Install-StopEvidenceDll([string]$run,[string]$inputs,$kit) {
 $stage=Join-Path $run ('.StopEvidenceDll-'+[guid]::NewGuid().ToString('N')+'.tmp')
 $dll=Join-Path $run 'SoundDeviceAsio.dll'
 $backup=Join-Path $run 'SoundDeviceAsio.PreStopEvidence.dll'
 try{
  Copy-Item -LiteralPath (Join-Path $inputs 'SoundDeviceAsio.dll') -Destination $stage
  Confirm-MeterHash $stage $kit.Dll
  [IO.File]::Replace($stage,$dll,$backup)
  Confirm-MeterHash $dll $kit.Dll
  Confirm-MeterHash $backup $MeterInput.Dll
 }finally{
  if(Test-Path -LiteralPath $stage){Remove-Item -LiteralPath $stage -Force}
 }
}

function Install-MeterFiles([string]$support,[string]$inputs,$files,[switch]$CheckOnly) {
 $present=Test-Path -LiteralPath $support
 if($present){$null=Get-MeterItem $support -Directory}
 $missing=@(foreach($name in $files.Keys){
  $destination=Join-Path $support $name
  if(Test-Path -LiteralPath $destination){Confirm-MeterHash $destination $files[$name]}
  else{$name}
 })
 if($CheckOnly -or !$missing.Count){return $missing.Count}
 if(!$present){$null=New-Item -ItemType Directory -Path $support -ErrorAction Stop}
 $null=Get-MeterItem $support -Directory
 $pending=[ordered]@{}
 try{
  foreach($name in $missing){
   $stage=Join-Path $support ('.MeterInstall-'+[guid]::NewGuid().ToString('N')+'.tmp')
   $pending[$name]=$stage
   Copy-Item -LiteralPath (Join-Path $inputs $name) -Destination $stage -ErrorAction Stop
   Confirm-MeterHash $stage $files[$name]
  }
  foreach($name in $missing){
   $destination=Join-Path $support $name
   try{[IO.File]::Move($pending[$name],$destination)}
   catch{
    if(!(Test-Path -LiteralPath $destination)){throw}
    Confirm-MeterHash $destination $files[$name]
   }
  }
 }finally{
  foreach($stage in $pending.Values){
   if(Test-Path -LiteralPath $stage){Remove-Item -LiteralPath $stage -Force}
  }
 }
 foreach($name in $files.Keys){Confirm-MeterHash (Join-Path $support $name) $files[$name]}
 return $missing.Count
}

function Install-StopEvidenceKit([string]$run,[string]$inputs,$files,$kit,[switch]$CheckOnly) {
 $support=Join-Path $run 'StopEvidenceSupport'
 $action=Get-StopEvidenceDllAction $run $kit
 $guard=$null
 try{
  if(!$CheckOnly -and $action -ceq 'REPLACE'){
   # Reserve the cold path before creating or staging any support file.
   $guard=Enter-StopEvidenceColdInstall
   $action=Get-StopEvidenceDllAction $run $kit
  }
  $count=Install-MeterFiles $support $inputs $files -CheckOnly:$CheckOnly
  if(!$CheckOnly -and $action -ceq 'REPLACE'){Install-StopEvidenceDll $run $inputs $kit}
  return [ordered]@{Missing=$count;DllAction=$action;Support=$support}
 }finally{
  if($guard){
   try{$guard.Reservation.Dispose()}
   finally{$guard.Lock.Dispose()}
  }
 }
}

function Invoke-MeterProgram([switch]$CheckOnly) {
 $env:GIT_TERMINAL_PROMPT='0'
 $env:GCM_INTERACTIVE='never'
 $temp=[IO.Path]::GetFullPath($env:TEMP)
 $checkout=Join-Path $temp ('SDA0603Meter-'+[guid]::NewGuid().ToString('N'))
 $status=1
 try{
  $run=Get-MeterRun
  if($StopEvidence){
   $inputs=Get-MeterInputs $checkout $A0603StopKit
   $files=[ordered]@{'A0603StopCapture.exe'=$A0603StopKit.Collector;'Read_A0603StartupTrace.exe'=$A0603StopKit.Decoder}
   Confirm-MeterInputs $inputs $files $A0603StopKit
   $result=Install-StopEvidenceKit $run $inputs $files $A0603StopKit -CheckOnly:$CheckOnly
   $support=$result.Support
   $count=$result.Missing
   $dllAction=$result.DllAction
  }else{
   $inputs=Get-MeterInputs $checkout
   $files=[ordered]@{'A0603Capture.exe'=$MeterInput.Collector;'Read_A0603StartupTrace.exe'=$MeterInput.Decoder}
   Confirm-MeterInputs $inputs $files
   $support=Join-Path $run 'Preferred32Support'
   $count=Install-MeterFiles $support $inputs $files -CheckOnly:$CheckOnly
  }
  $status=0
 }catch{
  Write-Host "PROGRAM1_INSTALL=FAIL REASON=$($_.Exception.Message)"
 }finally{
  $resolved=[IO.Path]::GetFullPath($checkout)
  if([IO.Path]::GetDirectoryName($resolved) -ieq $temp.TrimEnd('\','/') -and
     [IO.Path]::GetFileName($resolved) -cmatch '^SDA0603Meter-[a-f0-9]{32}$' -and
     (Test-Path -LiteralPath $resolved -PathType Container)){
   $item=Get-Item -LiteralPath $resolved -Force -ErrorAction SilentlyContinue
   if($item -and !($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){
    Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction SilentlyContinue
   }
  }
 }
 if(!$status){
  if($CheckOnly){
   $detail=if($StopEvidence){" DLL_ACTION=$dllAction"}else{''}
   Write-Host "PROGRAM1_CHECK=PASS MISSING=$count METER_DIR=$support$detail"
  }
  else{Write-Host "PROGRAM1_INSTALL=PASS METER_DIR=$support"}
 }
 return $status
}

exit (Invoke-MeterProgram -CheckOnly:$CheckOnly)
