# No product process, driver or playback is started by this test.
$ErrorActionPreference='Stop'
$tokens=$parseErrors=$null
$source=Join-Path $PSScriptRoot 'Invoke_STEP08_A0603LiveCapture.ps1'
$ast=[Management.Automation.Language.Parser]::ParseFile($source,[ref]$tokens,[ref]$parseErrors)
if($parseErrors.Count){throw ($parseErrors|Out-String)}
foreach($name in 'Read-A0603ParentMap','Read-A0603CaptureProcess','Select-A0603CaptureProducer'){
 $fn=$ast.Find({param($a) $a -is [Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -ceq $name},$true)
 . ([scriptblock]::Create($fn.Extent.Text))
}
$parents=Read-A0603ParentMap
$self=Get-Process -Id $PID
$observed=Read-A0603CaptureProcess $self $parents
if($observed.ParentPid -le 0 -or $observed.ModuleRead -cne 'OK' -or $observed.Image -ine $self.Path){
 throw 'Live toolhelp/module smoke check failed for the PowerShell test process'
}
[pscustomobject]@{Case='WINDOWS_PROCESS_QUERY';Result='PASS';ConfiguredAppStarted=$false}

$playerPath='D:\fixture\foobar2000.exe'
$helperPath='D:\fixture\ASIOhost64.exe'
$dll='D:\fixture\SoundDeviceAsio.dll'
$start=[DateTime]'2026-01-01T00:00:00Z'
function New-Player {
 [pscustomobject]@{Pid=400;ParentPid=40;Image=$playerPath;Session=7;StartUtc=$start;ModuleRead='OK';DriverModules=@();
  ImageSHA256='C9B869BF1855D0D2D996307FBA1BE307A5571A9C8522B6C212547C3B42BADB56'}
}
function New-Helper {
 [pscustomobject]@{Pid=401;ParentPid=400;Image=$helperPath;Session=7;StartUtc=$start.AddSeconds(1);
  ModuleRead='OK';DriverModules=@($dll);ImageSHA256='FF6693AA03F59914EB260F871C44E13CD0326572CA32DFDC9E96644F2A7A6793'}
}
foreach($case in 'IN_PROCESS','DEDICATED_HOST','NO_MODULE','WRONG_DLL','AMBIGUOUS','FOREIGN_PARENT','OLDER_HOST','OTHER_SESSION','WRONG_IMAGE','WRONG_HASH','UNREADABLE_MODULES','WRONG_PLAYER'){
 $player=New-Player
 $helper=New-Helper
 $expected='CAPTURE_CAPABLE_ASIO_MODULE_NOT_LOADED'
 switch($case){
  'IN_PROCESS'{$player.DriverModules=@($dll);$helper.DriverModules=@();$expected='400'}
  'DEDICATED_HOST'{$expected='401'}
  'NO_MODULE'{$helper.DriverModules=@()}
  'WRONG_DLL'{$helper.DriverModules=@('D:\different\SoundDeviceAsio.dll');$expected='ASIO_MODULE_PATH_UNVERIFIED'}
  'AMBIGUOUS'{$player.DriverModules=@($dll);$expected='MULTIPLE_ASIO_MODULE_OWNERS'}
  'FOREIGN_PARENT'{$helper.ParentPid=42}
  'OLDER_HOST'{$helper.StartUtc=$start.AddSeconds(-1)}
  'OTHER_SESSION'{$helper.Session=9}
  'WRONG_IMAGE'{$helper.Image='D:\different\ASIOhost64.exe'}
  'WRONG_HASH'{$helper.ImageSHA256='BAD'}
  'UNREADABLE_MODULES'{$helper.ModuleRead='ERROR';$expected='CAPTURE_MODULE_INSPECTION_FAILED'}
  'WRONG_PLAYER'{$player.ImageSHA256='BAD';$expected='DESIGNATED_FOOBAR2000_UNVERIFIED'}
 }
 try{$actual=[string](Select-A0603CaptureProducer $player @($helper) 7 $playerPath $helperPath $dll).Pid}
 catch{$actual=$_.Exception.Message}
 if($actual -cne $expected){throw "$case expected $expected but got $actual"}
 [pscustomobject]@{Case=$case;Result=$actual}
}
