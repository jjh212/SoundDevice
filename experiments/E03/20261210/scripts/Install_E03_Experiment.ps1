# E03 field preparation: stage/install only the existing verified package, verify device identity,
# compile and invoke frozen common tester in query mode. Reused by the E03 experiment controller.
[CmdletBinding(DefaultParameterSetName='Query')]
param(
 [Parameter(Mandatory=$true,ParameterSetName='Query')][switch]$ConfirmIsolatedTestHostAndRecovery,
 [Parameter(ParameterSetName='Query')][string]$Preparation=(Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab\E03_Preparation_20261210-145026'),
 [Parameter(ParameterSetName='Query')][string]$FieldWork='',
 [Parameter(ParameterSetName='Query')][string]$ContractBuildManifest='',
 [Parameter(Mandatory=$true,ParameterSetName='Cleanup')][switch]$Cleanup,
 [Parameter(Mandatory=$true,ParameterSetName='Cleanup')][string]$Session
)
$ErrorActionPreference='Stop'
$frozen='7747bda8dc5c2c42958f9a85456f3fd719532aed'
$instance='ROOT\CABLELOOM\0001'
$expected=@{
 'cableloom.sys'='1BBC9A054D01DCE5C04172591AAFF9857F8291DFD8CCD18E97BC9E3FEEC2FD31'
 'cableloom.cat'='671E894868BEBED0F7303EE3FDE604FB6CD0E29963776BB1B146B02FF364546F'
 'cableloom.inf'='423FB37779B3AC5BF0689D54A82BAABBF51F117F790314D87F881F8FA621F225'
}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
function PnpProp([string]$id,[string]$key){ (Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data }
function ExistingDevice {
 @(Get-PnpDevice -ErrorAction Stop | Where-Object {$_.InstanceId -ieq $instance})
}
function Save-State {
 $state | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $statePath -Encoding UTF8
}
function Remove-Owned {
 # Only a newly staged package / newly registered instance recorded by this session.
 if($state.InstanceId -ine $instance -or $state.FrozenCommonSha -ne $frozen -or -not $state.AbsenceConfirmed){throw 'Cleanup ownership evidence invalid'}
 if($state.AddAttempted){
  $d=@(ExistingDevice)
  if($d.Count -gt 1){throw 'Ambiguous E03 instance; cleanup HOLD'}
  if($d.Count -eq 1){
   $hardware=@(PnpProp $instance 'DEVPKEY_Device_HardwareIds')
   if($hardware -inotcontains 'ROOT\Cableloom'){throw 'Device hardware mismatch; cleanup refused'}
   & pnputil.exe /remove-device $instance
   if($LASTEXITCODE -ne 0){throw "E03 device removal exit=$LASTEXITCODE; no reboot"}
  }
  if(@(ExistingDevice).Count -ne 0){throw 'E03 devnode still present; cleanup HOLD'}
 }
 if($state.PublishedInf){
  if($state.PublishedInf -notmatch '^oem[0-9]+\.inf$'){throw 'Invalid owned INF name'}
  $infPath=Join-Path "$env:windir\INF" $state.PublishedInf
  if(Test-Path -LiteralPath $infPath){
   if((Get-FileHash -LiteralPath $infPath -Algorithm SHA256).Hash -ne $expected['cableloom.inf']){throw 'Published INF hash mismatch; deletion refused'}
   & pnputil.exe /delete-driver $state.PublishedInf
   if($LASTEXITCODE -ne 0){throw "Owned package removal exit=$LASTEXITCODE; no force or reboot"}
  }
  if(Test-Path -LiteralPath $infPath){throw 'Published INF remains; cleanup HOLD'}
 }
 $state.Cleanup='REMOVED_CHECKED'
 Save-State
 Write-Host 'E03_CLEANUP=REMOVED_CHECKED'
}
if($Cleanup){
 $Session=(Resolve-Path -LiteralPath $Session).Path
 $statePath=Join-Path $Session 'InstallationState.json'
 $state=Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
 Remove-Owned
 exit 0
}
if(-not $ConfirmIsolatedTestHostAndRecovery){throw 'Confirmed isolated test environment and recovery required'}
$prep=(Resolve-Path -LiteralPath $Preparation).Path
$package=Join-Path $prep 'Package'
# The alternate package is accepted only from the successful minimal-contract build.
if($ContractBuildManifest){
 $manifestPath=(Resolve-Path -LiteralPath $ContractBuildManifest).Path
 if($manifestPath -ine (Join-Path $prep 'FileHashes.csv')){throw 'Contract build manifest must belong to the selected preparation'}
 $buildState=Get-Content -LiteralPath (Join-Path $prep 'PreparationStatus.json') -Raw | ConvertFrom-Json
 if($buildState.ExitCode -ne 0 -or $buildState.Phase -ne 'READY_FOR_INSTALL_REVIEW' -or $buildState.Contract -ne 'experimental-1ms' -or $buildState.FrozenCommonSha -ne $frozen){throw 'Unsuccessful or mismatched contract build'}
 $rows=@(Import-Csv -LiteralPath $manifestPath)
 foreach($name in @('cableloom.sys','cableloom.cat','cableloom.inf')){
  $match=@($rows | Where-Object {$_.RelativePath -ieq ('Package\'+$name)})
  if($match.Count -ne 1 -or $match[0].SHA256 -notmatch '^[0-9A-Fa-f]{64}$'){throw "Missing contract build package hash: $name"}
  if($name -eq 'cableloom.inf' -and $match[0].SHA256 -ne $expected[$name]){throw 'INF unexpectedly changed'}
  $expected[$name]=$match[0].SHA256
 }
}
foreach($name in $expected.Keys){
 $hash=(Get-FileHash -LiteralPath (Join-Path $package $name) -Algorithm SHA256).Hash
 if($hash -ne $expected[$name]){throw "Artifact hash mismatch: $name"}
 Write-Host "PACKAGE_HASH_MATCH=$name $hash"
}
$power=& powercfg.exe /getactivescheme
if($LASTEXITCODE -ne 0 -or ($power -join ' ') -notmatch '381b4222-f694-41f0-9685-ff5bb260df2e'){throw 'Balanced not confirmed; no change'}
$boot=& bcdedit.exe /enum '{current}'
if($LASTEXITCODE -ne 0 -or -not ($boot | Select-String 'testsigning\s+Yes')){throw 'Existing test signing not confirmed; no change'}
$old=@(Get-PnpDevice -ErrorAction Stop | Where-Object {$_.InstanceId -like 'ROOT\CABLELOOM\*' -or $_.FriendlyName -like '*Cableloom*'})
if($old.Count -or @(Get-CimInstance Win32_SystemDriver -Filter "Name='Cableloom'").Count){throw 'Existing Cableloom device/service; do not alter'}
$staged=& pnputil.exe /enum-drivers
if($LASTEXITCODE -ne 0){throw 'Cannot inspect staged packages'}
if(($staged -join "`n") -match '(?i)\bcableloom\.inf\b'){throw 'Existing Cableloom staged package; do not alter'}
$before=@(Get-PnpDevice -PresentOnly -Class AudioEndpoint -ErrorAction Stop | ForEach-Object InstanceId)
$work=if($FieldWork){$FieldWork}else{Join-Path (Split-Path $prep -Parent) ('E03_FieldQuery_'+(Get-Date -Format yyyyMMdd-HHmmss))}
if(Test-Path -LiteralPath $work){throw 'Field directory already exists'}
New-Item -ItemType Directory -Path $work | Out-Null
$statePath=Join-Path $work 'InstallationState.json'
$state=[pscustomobject]@{FrozenCommonSha=$frozen;InstanceId=$instance;AbsenceConfirmed=$true;PublishedInf='';AddAttempted=$false;Cleanup='NOT_NEEDED';EndpointId='';Minimum100ns=$null;Default100ns=$null;PackageSysSHA256=$expected['cableloom.sys'];Phase='PREPARE'}
Save-State
Write-Host "FIELD_SESSION=$work"
$before | Set-Content -LiteralPath (Join-Path $work 'EndpointsBefore.txt') -Encoding UTF8
$power | Set-Content -LiteralPath (Join-Path $work 'PowerCondition.txt') -Encoding UTF8
Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $work (Split-Path $PSCommandPath -Leaf))
$code=2
try{
 # Reuse Cableloom src/win.rs add() sequence without building Rust GUI/manager.
 # Original: SetupDiCreateDeviceInfoW -> hardware/friendly/location -> DIF_REGISTERDEVICE -> DiInstallDevice.
 # SetupCopyOEMInfW with NOOVERWRITE provides exact newly staged published INF.
 Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
using System.ComponentModel;
public static class E03Setup {
 [StructLayout(LayoutKind.Sequential)]
 struct DevInfo { public uint cbSize; public Guid ClassGuid; public uint DevInst; public IntPtr Reserved; }
 [DllImport("setupapi.dll",CharSet=CharSet.Unicode,SetLastError=true,ExactSpelling=true)]
 static extern bool SetupCopyOEMInfW(string source,string media,uint mediaType,uint style,StringBuilder destination,uint capacity,out uint required,IntPtr component);
 [DllImport("setupapi.dll",SetLastError=true,ExactSpelling=true)]
 static extern IntPtr SetupDiCreateDeviceInfoList(ref Guid cls,IntPtr hwnd);
 [DllImport("setupapi.dll",CharSet=CharSet.Unicode,SetLastError=true,ExactSpelling=true)]
 static extern bool SetupDiCreateDeviceInfoW(IntPtr set,string name,ref Guid cls,string description,IntPtr hwnd,uint flags,ref DevInfo info);
 [DllImport("setupapi.dll",CharSet=CharSet.Unicode,SetLastError=true,ExactSpelling=true)]
 static extern bool SetupDiSetDeviceRegistryPropertyW(IntPtr set,ref DevInfo info,uint property,byte[] buffer,uint length);
 [DllImport("setupapi.dll",SetLastError=true,ExactSpelling=true)]
 static extern bool SetupDiCallClassInstaller(uint function,IntPtr set,ref DevInfo info);
 [DllImport("setupapi.dll",SetLastError=true,ExactSpelling=true)]
 static extern bool SetupDiDestroyDeviceInfoList(IntPtr set);
 [DllImport("newdev.dll",SetLastError=true,ExactSpelling=true)]
 static extern bool DiInstallDevice(IntPtr hwnd,IntPtr set,ref DevInfo info,IntPtr driver,uint flags,out bool reboot);
 static void Check(bool ok,string op){ if(!ok){int e=Marshal.GetLastWin32Error();throw new Win32Exception(e,op+" Win32="+e);} }
 static void Set(IntPtr set,ref DevInfo info,uint property,string value,bool multi){
  byte[] b=Encoding.Unicode.GetBytes(value+(multi?"\0\0":"\0"));
  Check(SetupDiSetDeviceRegistryPropertyW(set,ref info,property,b,(uint)b.Length),"SetupDiSetDeviceRegistryProperty "+property);
 }
 public static string Stage(string inf){
  StringBuilder dst=new StringBuilder(1024);uint required;
  Check(SetupCopyOEMInfW(inf,null,1,8,dst,(uint)dst.Capacity,out required,IntPtr.Zero),"SetupCopyOEMInfW NOOVERWRITE");
  return System.IO.Path.GetFileName(dst.ToString());
 }
 public static bool Add(){
  Guid cls=new Guid("4d36e96c-e325-11ce-bfc1-08002be10318");
  IntPtr set=SetupDiCreateDeviceInfoList(ref cls,IntPtr.Zero);
  Check(set!=new IntPtr(-1),"SetupDiCreateDeviceInfoList");
  try{
   DevInfo info=new DevInfo();info.cbSize=(uint)Marshal.SizeOf(typeof(DevInfo));
   Check(SetupDiCreateDeviceInfoW(set,@"ROOT\CABLELOOM\0001",ref cls,"Cableloom 1",IntPtr.Zero,0,ref info),"SetupDiCreateDeviceInfoW");
   Set(set,ref info,1,@"Root\Cableloom",true);
   Set(set,ref info,12,"Cableloom 1",false);
   Set(set,ref info,13,"1",false);
   Check(SetupDiCallClassInstaller(0x19,set,ref info),"DIF_REGISTERDEVICE");
   bool reboot;
   Check(DiInstallDevice(IntPtr.Zero,set,ref info,IntPtr.Zero,0,out reboot),"DiInstallDevice");
   return reboot;
  } finally { SetupDiDestroyDeviceInfoList(set); }
 }
}
'@
 $common=Join-Path $work 'Common'
 New-Item -ItemType Directory -Path $common | Out-Null
 $base="https://raw.githubusercontent.com/jjh212/SoundDevice/$frozen/experiments/common"
 $blobs=@{
 'Run_Common_Acquisition.ps1'='2a8e11ee75d1dfb626d7010ec2eedb8e30022603'
 'SdLabTest_Common.cpp'='8b4e559cacd12172f71c41e67040060ad2e89852'
 'candidates/E03.json'='0aa8eda990fa941cec515541926e834b9a8ec8eb'
 }
 foreach($name in $blobs.Keys){
  $dest=Join-Path $common (Split-Path $name -Leaf)
  Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $dest
  $blob=& git hash-object --no-filters $dest
  if($LASTEXITCODE -ne 0 -or "$blob".Trim() -ne $blobs[$name]){throw "Frozen common blob mismatch: $name"}
 }
 # Read-only MMDevice topology identity helper; never opens or plays a PCM stream.
 # Uses the same Windows SDK/VS toolchain as the frozen runner, not a new measurement tool.
 $identitySource=Join-Path $work 'ResolveEndpoint.cpp'
 $identityExe=Join-Path $work 'ResolveEndpoint.exe'
 $identityCpp=@'
#include <windows.h>
#include <mmdeviceapi.h>
#include <devicetopology.h>
#include <functiondiscoverykeys_devpkey.h>
#include <propsys.h>
#include <wrl/client.h>
#include <iostream>
#include <string>
using Microsoft::WRL::ComPtr;
static std::string utf8(const wchar_t* p){
 if(!p)return {};
 int n=WideCharToMultiByte(CP_UTF8,0,p,-1,nullptr,0,nullptr,nullptr);
 if(n<=1)return {};
 std::string s(n,'\0');WideCharToMultiByte(CP_UTF8,0,p,-1,&s[0],n,nullptr,nullptr);s.pop_back();return s;
}
int main(){
 HRESULT h=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(h))return 2;
 int rc=2;
 {
 ComPtr<IMMDeviceEnumerator> en;ComPtr<IMMDeviceCollection> col;
 h=CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf()));
 if(SUCCEEDED(h))h=en->EnumAudioEndpoints(eRender,DEVICE_STATEMASK_ALL,col.GetAddressOf());
 UINT n=0;if(SUCCEEDED(h))h=col->GetCount(&n);
 if(SUCCEEDED(h)){
 std::cout<<"EndpointId|State|FilterId|AdapterInstance|HRESULT\n";
 for(UINT i=0;i<n;++i){
 ComPtr<IMMDevice> ep,filter;ComPtr<IDeviceTopology> top;ComPtr<IConnector> conn;ComPtr<IPropertyStore> props;
 LPWSTR id=nullptr,link=nullptr;DWORD state=0;PROPVARIANT v;PropVariantInit(&v);
 h=col->Item(i,ep.GetAddressOf());
 if(SUCCEEDED(h))h=ep->GetId(&id);
 if(SUCCEEDED(h))h=ep->GetState(&state);
 if(SUCCEEDED(h))h=ep->Activate(__uuidof(IDeviceTopology),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(top.GetAddressOf()));
 UINT count=0;
 if(SUCCEEDED(h))h=top->GetConnectorCount(&count);
 if(SUCCEEDED(h)&&count!=1)h=E_UNEXPECTED;
 if(SUCCEEDED(h))h=top->GetConnector(0,conn.GetAddressOf());
 if(SUCCEEDED(h))h=conn->GetDeviceIdConnectedTo(&link);
 if(SUCCEEDED(h)&&!link)h=E_UNEXPECTED;
 if(SUCCEEDED(h))h=en->GetDevice(link,filter.GetAddressOf());
 if(SUCCEEDED(h))h=filter->OpenPropertyStore(STGM_READ,props.GetAddressOf());
 if(SUCCEEDED(h))h=props->GetValue(PKEY_Device_InstanceId,&v);
 if(SUCCEEDED(h)&&(v.vt!=VT_LPWSTR||!v.pwszVal))h=E_UNEXPECTED;
 std::cout<<utf8(id)<<'|'<<state<<'|'<<utf8(link)<<'|'<<(SUCCEEDED(h)?utf8(v.pwszVal):"")<<'|'<<std::hex<<static_cast<unsigned long>(h)<<std::dec<<'\n';
 PropVariantClear(&v);CoTaskMemFree(id);CoTaskMemFree(link);
 }
 rc=0;
 }
 }
 CoUninitialize();return rc;
}
'@
 [IO.File]::WriteAllText($identitySource,$identityCpp,[Text.Encoding]::ASCII)
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
 if(-not $vs){throw 'Visual C++ installation not found'}
 $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /DUNICODE /D_UNICODE ResolveEndpoint.cpp /Fe:ResolveEndpoint.exe /link ole32.lib uuid.lib propsys.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $work 'BuildIdentity.cmd'),$batch,[Text.Encoding]::ASCII)
 Push-Location $work
 try{
  & $env:ComSpec /d /c BuildIdentity.cmd 2>&1 | Tee-Object -FilePath (Join-Path $work 'BuildIdentity.log')
  if($LASTEXITCODE -ne 0 -or -not(Test-Path -LiteralPath $identityExe)){throw 'Endpoint identity helper build failed'}
 }finally{Pop-Location}
 $state.Phase='STAGING';Save-State
 $state.PublishedInf=[E03Setup]::Stage((Join-Path $package 'cableloom.inf'))
 $state.Cleanup='PENDING';Save-State
 if($state.PublishedInf -notmatch '^oem[0-9]+\.inf$'){throw 'Unexpected published INF name'}
 $published=Join-Path "$env:windir\INF" $state.PublishedInf
 if((Get-FileHash -LiteralPath $published -Algorithm SHA256).Hash -ne $expected['cableloom.inf']){throw 'Published INF hash mismatch'}
 $state.Phase='INSTALLING';$state.AddAttempted=$true;Save-State
 if([E03Setup]::Add()){throw 'Installation requires reboot; stop and remove only owned device/package'}
 $state.Phase='IDENTITY';Save-State
 $device=$null;$service=$null
 for($i=0;$i -lt 20;$i++){
  $device=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction SilentlyContinue
  $service=Get-CimInstance Win32_SystemDriver -Filter "Name='Cableloom'"
  if($device -and $device.Status -eq 'OK' -and $service -and $service.State -eq 'Running'){break}
  Start-Sleep -Seconds 1
 }
 if(-not $device -or $device.Status -ne 'OK' -or -not $service -or $service.State -ne 'Running'){throw 'E03 devnode/service not running'}
 $hardware=@(PnpProp $instance 'DEVPKEY_Device_HardwareIds')
 $svc=PnpProp $instance 'DEVPKEY_Device_Service'
 $inf=PnpProp $instance 'DEVPKEY_Device_DriverInfPath'
 $location=PnpProp $instance 'DEVPKEY_Device_LocationInfo'
 if($hardware -inotcontains 'ROOT\Cableloom' -or $svc -ine 'Cableloom' -or $inf -ine $state.PublishedInf -or "$location" -ne '1'){throw 'E03 PnP binding mismatch'}
 $loadedFile=([string]$service.PathName).Trim('"')
 if($loadedFile.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$loadedFile=Join-Path $env:windir $loadedFile.Substring(12)}
 elseif($loadedFile.StartsWith('\??\')){$loadedFile=$loadedFile.Substring(4)}
 elseif($loadedFile.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$loadedFile=Join-Path $env:windir $loadedFile}
 if(-not [IO.Path]::IsPathRooted($loadedFile) -or (Split-Path $loadedFile -Leaf) -ine 'cableloom.sys'){throw 'Unexpected service binary path'}
 $serviceHash=(Get-FileHash -LiteralPath $loadedFile -Algorithm SHA256).Hash
 if($serviceHash -ne $expected['cableloom.sys']){throw 'Installed service file hash mismatch'}
 Write-Host "DRIVER_FILE_IDENTITY=FILE_HASH_MATCH SERVICE=$svc INF=$inf INSTANCE=$instance"
 Write-Host "INSTALLED_FILE_SHA256=$serviceHash"
 # Resolve active render MMDevice -> connected KS filter -> exact adapter instance.
 # Endpoint IDs can be reused across installations; do not require a new ID or a PnP parent chain.
 $owned=@()
 for($i=0;$i -lt 20;$i++){
  $lines=@(& $identityExe)
  if($LASTEXITCODE -ne 0){throw 'MMDevice topology enumeration failed'}
  $lines | Set-Content -LiteralPath (Join-Path $work ('EndpointTopology_{0:D2}.txt' -f $i)) -Encoding UTF8
  $rows=@($lines | ConvertFrom-Csv -Delimiter '|')
  $owned=@($rows | Where-Object {$_.State -eq '1' -and $_.HRESULT -eq '0' -and $_.AdapterInstance -ieq $instance -and $_.EndpointId -match '^\{0\.0\.0\.00000000\}\.\{[0-9a-f-]{36}\}$'})
  if($owned.Count){break}
  Start-Sleep -Seconds 1
 }
 Get-PnpDevice -PresentOnly -Class AudioEndpoint -ErrorAction Stop | Select-Object Status,Class,FriendlyName,InstanceId | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $work 'EndpointsAfter.json') -Encoding UTF8
 if($owned.Count -ne 1){throw "Cannot prove unique active E03 render endpoint by connected topology; candidates=$($owned.Count)"}
 $ep=$owned[0]
 $state.EndpointId=$ep.EndpointId;Save-State
 @{Instance=$instance;HardwareIds=$hardware;Service=$svc;ServiceState=$service.State;PublishedInf=$inf;Location=$location;ServiceBinaryPath=$loadedFile;InstalledFileSHA256=$serviceHash;Endpoint=$ep;FileHashNotLoadedImageProof=$true} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $work 'EndpointIdentity.json') -Encoding UTF8
 Write-Host "ENDPOINT_ID=$($ep.EndpointId)"
 Write-Host "ENDPOINT_CONNECTED_FILTER=$($ep.FilterId) ADAPTER_INSTANCE=$($ep.AdapterInstance)"
 $state.Phase='QUERY';Save-State
 $saved=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $common 'Run_Common_Acquisition.ps1') -CandidateConfig (Join-Path $common 'E03.json') -EndpointId $ep.EndpointId -OutputRoot $work -Mode query 2>&1 | Tee-Object -FilePath (Join-Path $work 'QueryConsole.txt')
  $rc=$LASTEXITCODE
 }finally{$ErrorActionPreference=$saved}
 if($rc -ne 0){throw "Frozen common query exit=$rc"}
 $query=@(Get-ChildItem -LiteralPath $work -Directory -Filter 'PCM_E03_query_*')
 if($query.Count -ne 1){throw 'Missing/ambiguous query evidence'}
 $contract=@(Import-Csv -LiteralPath (Join-Path $query[0].FullName 'Contract.csv'))
 if($contract.Count -ne 1 -or [long]$contract[0].minimum_100ns -le 0){throw 'Invalid contract evidence'}
 $state.Minimum100ns=[long]$contract[0].minimum_100ns
 $state.Default100ns=[long]$contract[0].default_100ns
 $state.Phase='QUERY_COMPLETE';Save-State
 Write-Host "ORIGINAL_MINIMUM_100NS=$($state.Minimum100ns) DEFAULT_100NS=$($state.Default100ns)"
 if($state.Minimum100ns -le 10000){Write-Host 'CONTRACT=ORIGINAL_AT_OR_BELOW_1MS'}else{Write-Host 'CONTRACT=ABOVE_1MS_REVIEW_APPROVED_PATCH'}
 Write-Host 'E03_INSTALLED_FOR_EXPERIMENT_CONTROLLER'
 $code=0
}catch{
 Write-Warning $_.Exception.Message
 $_.Exception.Message | Set-Content -LiteralPath (Join-Path $work 'Failure.txt') -Encoding UTF8
 try { Remove-Owned } catch { Write-Warning "E03_CLEANUP=INCOMPLETE $($_.Exception.Message)";$state.Cleanup='INCOMPLETE';Save-State }
}finally{
 $manifest=Join-Path $work 'FieldHashes.csv'
 $files=@(Get-ChildItem -LiteralPath $work -Recurse -File | Where-Object {$_.FullName -ne $manifest})
 $files | ForEach-Object {[pscustomobject]@{RelativePath=$_.FullName.Substring($work.Length+1);Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}} | Export-Csv -NoTypeInformation -LiteralPath $manifest
 Write-Host "FIELD_EXIT=$code FIELD_SESSION=$work"
}
exit $code
