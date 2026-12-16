# Prepare only the user-mode candidate on the existing A06-03 installation.
[CmdletBinding()]
param([switch]$CheckOnly)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'A0603Preferred32.ps1')

function Invoke-Git {
 & git.exe @args
 if($LASTEXITCODE){throw "Git failed: $($args -join ' ')"}
}
function Get-PinnedFiles([string]$label,[string]$revision,[string]$root,[string[]]$names) {
 $checkout=Join-Path $scratch $label
 Invoke-Git init --quiet $checkout
 Invoke-Git -C $checkout fetch --quiet --no-tags --depth=1 $remote $revision
 if((Invoke-Git -C $checkout rev-parse FETCH_HEAD) -cne $revision){throw "Revision mismatch: $label"}
 $paths=@($names | ForEach-Object {"$root/$_"})
 Invoke-Git -C $checkout -c core.autocrlf=false -c core.eol=lf checkout --quiet $revision -- @paths
 foreach($path in $paths){
  $blob=Invoke-Git -C $checkout rev-parse "$($revision):$path"
  if((Invoke-Git hash-object --no-filters -- (Join-Path $checkout $path)) -cne $blob){throw "Blob mismatch: $path"}
 }
 return (Join-Path $checkout $root)
}

if(!$CheckOnly){
 $principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
 if(![Environment]::Is64BitProcess -or !$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
  throw 'Run candidate preparation in 64-bit administrator Windows PowerShell'
 }
 if(Get-Process -Name foobar2000,ASIOhost64,ASIOhost32 -ErrorAction SilentlyContinue){throw 'Close the player and its ASIO host before replacement'}
}
$wav=Join-Path $env:USERPROFILE 'Downloads\Stage4-48k-stereo.wav'
if((Get-FileHash -LiteralPath $wav).Hash -cne 'EF00C741E5F70F6C59422CADDD885BECEB588D8892B6C1CF359BBAE5A2789CAA'){
 throw 'The existing 60-second test WAV does not match'
}
$remote='https://github.com/jjh212/SoundDevice-Evidence.git'
$scratch=Join-Path $env:TEMP ('SDA0603Preferred32-'+[guid]::NewGuid().ToString('N'))
$null=New-Item -ItemType Directory -Path $scratch
$hashes=@{
 'SoundDeviceAsio.dll'=$A0603Preferred32Input.Dll
 'A0603Capture.exe'=$A0603Preferred32Input.Collector
 'Read_A0603StartupTrace.exe'=$A0603Preferred32Input.Decoder
}
$inputs=Get-PinnedFiles 'candidate' $A0603Preferred32Input.Revision 'step08/a06-03/preferred32/input' (@('Manifest.json')+@($hashes.Keys))
$manifestPath=Join-Path $inputs 'Manifest.json'
if((Invoke-Git hash-object --no-filters -- $manifestPath) -cne $A0603Preferred32Input.ManifestBlob){throw 'Candidate manifest blob mismatch'}
$manifest=Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
if($manifest.Schema -ne 1 -or $manifest.Source -cne $A0603Preferred32Input.Source -or
   $manifest.Files.Count -ne $hashes.Count -or @(Compare-Object @($hashes.Keys) @($manifest.Files.Name) -CaseSensitive).Count){
 throw 'Candidate manifest identity mismatch'
}
foreach($item in $manifest.Files){
 $file=Get-Item -LiteralPath (Join-Path $inputs $item.Name)
 if($file.Length -ne $item.Bytes -or $item.SHA256 -cne $hashes[$item.Name] -or
    (Get-FileHash -LiteralPath $file.FullName).Hash -cne $item.SHA256){throw "Candidate byte mismatch: $($item.Name)"}
}
$helpers=Get-PinnedFiles 'helpers' 'ff70b7f54fbea642a0aa137177ff65d5227bc1b9' 'step08/a06-03/inputs' @(
 'PcmA06Natural30Test.exe','AppObserver.exe','RecoveryStep04Test.exe'
)

$run=Join-Path 'D:\SoundDeviceLab\STEP08_A06_Field\Runs' 'A06-03_20261216-212517_dc0bd594'
$support=Join-Path $run 'Preferred32Support'
$logman=Join-Path $env:windir 'System32\logman.exe'
if(!$CheckOnly -and (Test-Path -LiteralPath (Join-Path $support 'TraceSession.json'))){
 $prior=Read-A0603Preferred32Trace $support
 & $logman query $prior.Name -ets | Out-Null
 if($LASTEXITCODE -eq 0){throw "An existing trace is active: $($prior.Name)"}
}
$fieldArgs=@{Case='A06-03-CaptureDll';A0603Preferred32=$true;OrdinaryA0603Tree=$helpers;
 A0603CaptureSupportTree=$inputs;AdaptiveCheckOnly=$CheckOnly}
& (Join-Path $PSScriptRoot 'Invoke_STEP08_A06_Field.ps1') @fieldArgs
if($CheckOnly){
 Write-Host "PREFERRED32_INPUTS=PASS SOURCE=$($manifest.Source) BINARY=$($A0603Preferred32Input.Dll)"
 return
}

$name='SDA0603Preferred32-'+[guid]::NewGuid().ToString('N')
$receiptPath=Join-Path $support 'TraceSession.json'
$temporary=Join-Path $support ($name+'.json')
$receipt=[ordered]@{Name=$name;Dll=$A0603Preferred32Input.Dll;Utc=[DateTime]::UtcNow.ToString('o')}
$receipt | ConvertTo-Json | Set-Content -LiteralPath $temporary -Encoding UTF8
$etl=Join-Path $support ($name+'.etl')
$traceArgs=@('create','trace',$name,'-p','{6c29ae5c-903f-40ca-9875-46f5381419d3}','0xffffffffffffffff',
 '4','-o',$etl,'-f','bincirc','-max','8','-ct','perf','-ets')
& $logman @traceArgs | Out-Host
if($LASTEXITCODE){throw 'Could not start candidate negotiation trace'}
try{Move-Item -LiteralPath $temporary -Destination $receiptPath -Force}
catch{& $logman stop $name -ets | Out-Host;throw}
Write-Host "PREFERRED32=READY DLL=$($A0603Preferred32Input.Dll) TRACE=$name WAV=$wav"
