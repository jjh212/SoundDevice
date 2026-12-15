# A06-02-R3: R1/P01-based H32 clock/refill recovery, eight rates, existing rollback.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-f]{40}$')][string]$Revision,
 [Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-f]{40}$')][string]$ExpectedRunnerBlob,
 [string]$ExperimentRoot='D:\SoundDeviceLab\A06_02_R3_H32_Recovery30'
)
$ErrorActionPreference='Stop'
$git=(Get-Command git.exe -CommandType Application).Source
if((& $git hash-object --no-filters $PSCommandPath).Trim() -cne $ExpectedRunnerBlob -or $LASTEXITCODE -ne 0){throw 'Runner blob mismatch'}
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator PowerShell required'}
$root=Join-Path $env:USERPROFILE 'Downloads\SoundDeviceLab'
$experiment=[IO.Path]::GetFullPath($ExperimentRoot).TrimEnd('\')
$archiveParent=Split-Path -Parent $experiment
$null=New-Item -ItemType Directory -Force -Path $experiment
$runLock=[IO.File]::Open((Join-Path $root 'AudioCodecFieldUpdate.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
$stamp=(Get-Date -Format yyyyMMdd-HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
$work=Join-Path $experiment ('Runs\'+$stamp)
$null=New-Item -ItemType Directory -Force -Path $work
$journal=Join-Path $experiment 'ActiveRecovery.json'
$contractFile=Join-Path $experiment 'ExperimentContract.json'
$testerReceipt=Join-Path $experiment 'TesterContract.json'
$authority='0d61da2d62d0beaba025bfd9b625eef9a59a1144'
$sourceSha=$Revision
$oldD3Sys='95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8'
$buildBlob='7d8a2f2591939609f201f6a54747d9097c0329a2'
$oldR1Sys='9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9'
$oldR2Sys='32C489CEB632C940C585A9E00EC3F2B8F66DA3BCDC95511019B6C5412294C9FB'
$driverBuildPerformed=$false;$driverSigningPerformed=$false
$testerBlob='964d19d903e4b4ba963e350ed67ee227b150d7df'
$hardware='ROOT\AudioCodec'
$newSys=$null;$newInfHash=$null;$newCatHash=$null
$restoreSys='423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB'
$restoreInf='F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED'
$restoreCat='159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428'
$thumb='0E68E3B06A37FF62454387597B7BB463242015CB'
$recoveryTesterHash='0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1'
$priorRun=Join-Path $root 'STEP07_R64_BoundedCause_20261212-180656_51504125'
$candidateOrigin=Join-Path $experiment 'CandidateSignedRecovery'
$priorMatrix='D:\SoundDeviceLab\A06_02_R2_H32_Adaptive30'
$rollbackOrigin=Join-Path $root 'ASIO_A06_T03_R2A_30_20261215-172754_2f43e200\Rollback'
$rates=@(44100,48000,88200,96000,176400,192000,352800,384000)
$refs=@(32)
$matrix=@(foreach($f in $refs){foreach($r in $rates){
 [pscustomobject]@{ID=('F{0:D3}_{1}' -f $f,$r);RefFrames=$f;Rate=$r;Frames=[int][math]::Floor(($f*1.0*$r+24000)/48000);Seconds=30}
}})
$done=@{};$phase='PREFLIGHT';$code=2;$recovery='NOT_NEEDED';$ready=$false;$epoch=0;$archiveState='NOT_STARTED';$testerHash=$null;$contractHash=$null;$err=$null;$recoveryInProgress=$false
$Stage=2;$UsageNote='No artificial load. Automatic independent exclusive/event host.'
$oldPriority=[Environment]::GetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','Process')
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
function Logged([string]$exe,[string[]]$argsList,[string]$log){
 $saved=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  & $exe @argsList 2>&1 | Tee-Object -FilePath $log | Out-Host
  $rc=$LASTEXITCODE
 }finally{$ErrorActionPreference=$saved}
 return [int]$rc
}
function Checked([string]$exe,[string[]]$argsList,[string]$log){
 $rc=Logged $exe $argsList $log
 if($rc -ne 0){throw "$exe exit=$rc; see $log"}
}
function Prop([string]$id,[string]$key){(Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction Stop).Data}
function OneAdapter {
 $devices=@(Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction Stop | Where-Object {
  $ids=@((Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_HardwareIds -ErrorAction SilentlyContinue).Data)
  $ids -icontains $hardware
 })
 if($devices.Count -ne 1){throw "Expected exactly one existing AudioCodec hardware instance; actual=$($devices.Count). No new device installation."}
 return $devices[0].InstanceId
}
function ServicePath([string]$p){
 $p=$p.Trim('"')
 if($p.StartsWith('\SystemRoot\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p.Substring(12)}
 elseif($p.StartsWith('\??\')){$p=$p.Substring(4)}
 elseif($p.StartsWith('System32\',[StringComparison]::OrdinalIgnoreCase)){$p=Join-Path $env:windir $p}
 return $p
}
function AssertIdentity([string]$expectedSys,[string]$expectedInf,[string]$label){
 $actual=OneAdapter
 if($actual -ine $instance){throw 'AudioCodec instance changed'}
 $d=Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop
 $svc=@(Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'")
 $infName=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 if($d.Status -ne 'OK' -or $svc.Count -ne 1 -or $svc[0].State -ne 'Running' -or
    (Prop $instance 'DEVPKEY_Device_Service') -ine 'AudioCodec' -or $infName -notmatch '^oem[0-9]+\.inf$'){
  throw 'AudioCodec PnP binding/service not ready'
 }
 $binary=ServicePath ([string]$svc[0].PathName)
 $sysHash=Hash $binary
 $infHash=Hash (Join-Path "$env:windir\INF" $infName)
 @{Label=$label;AdapterInstance=$instance;Hardware=$hardware;Service='AudioCodec';ServiceState=$svc[0].State;
   PublishedInf=$infName;PnpFriendlyName=[string]$d.FriendlyName;ServiceDisplayName=[string]$svc[0].DisplayName;
   InstalledSysSHA256=$sysHash;InstalledInfSHA256=$infHash;
   ExpectedSysSHA256=$expectedSys;ExpectedInfSHA256=$expectedInf;Evidence='Installed file identity, not loaded-memory attestation'} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_Identity.json')) -Encoding UTF8
 if($sysHash -ne $expectedSys -or $infHash -ne $expectedInf){throw 'Installed file identity mismatch'}
}
function GetMatchedEndpoint([string]$dir){
 $file=Join-Path $dir 'EndpointIdentity.txt'
 $rows=@(Get-Content -LiteralPath $file -Encoding UTF8 | Where-Object {
  $cols=$_ -split '\|',6
  $cols.Count -eq 6 -and $cols[4] -ceq '1' -and $cols[2] -ieq $instance -and $cols[3] -ceq '0'
 })
 if($rows.Count -ne 1){throw 'Unique topology-verified endpoint unavailable'}
 $cols=$rows[0] -split '\|',6
 if($cols[0] -notmatch '^\{0\.0\.0\.00000000\}\.(\{[0-9a-fA-F-]{36}\})$'){throw 'Unexpected render endpoint identifier'}
 [pscustomobject]@{EndpointId=$cols[0];Guid=$Matches[1];FriendlyName=$cols[5]}
}

function WaitIdentity([string]$sysHash,[string]$infHash,[string]$label){
 $last=''
 for($i=0;$i -lt 15;$i++){
  try{AssertIdentity $sysHash $infHash $label;return}catch{$last=$_.Exception.Message;Start-Sleep -Seconds 1}
 }
 throw "Identity not confirmed: $last"
}
function PackageVerify([string]$package,[string]$label){
 foreach($ext in @('sys','inf','cat')){
  if(-not (Test-Path -LiteralPath (Join-Path $package ("AudioCodec."+$ext)) -PathType Leaf)){throw "Missing $label $ext"}
 }
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.sys')) (Join-Path $work ($label+'_VerifySys.log'))
 Checked $sign @('verify','/pa','/v',(Join-Path $package 'AudioCodec.cat')) (Join-Path $work ($label+'_VerifyCat.log'))
 foreach($ext in @('sys','inf')){
  Checked $sign @('verify','/pa','/v','/c',(Join-Path $package 'AudioCodec.cat'),(Join-Path $package ("AudioCodec."+$ext))) (Join-Path $work ($label+"_Catalog_$ext.log"))
 }
}


function AssertSysVersion([string]$sys,[string]$label){
 if(-not(Test-Path -LiteralPath $sys -PathType Leaf)){throw "Missing SYS: $sys"}
 $rva=0;$size=0
 $stream=[IO.File]::OpenRead($sys)
 $reader=New-Object IO.BinaryReader($stream)
 try{
  if($reader.ReadUInt16() -ne 0x5a4d){throw 'Invalid DOS header'}
  $stream.Position=0x3c
  $pe=[long]$reader.ReadUInt32()
  if($pe -lt 0x40 -or $pe+160 -gt $stream.Length){throw 'Invalid PE offset'}
  $stream.Position=$pe
  if($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664){throw 'Expected AMD64 PE'}
  $stream.Position=$pe+20
  $optionalSize=$reader.ReadUInt16()
  $optional=$pe+24
  if($optionalSize -lt 136 -or $optional+$optionalSize -gt $stream.Length){throw 'Truncated PE optional header'}
  $stream.Position=$optional
  if($reader.ReadUInt16() -ne 0x20b){throw 'Expected PE32+'}
  $stream.Position=$optional+108
  if($reader.ReadUInt32() -lt 3){throw 'Missing PE resource directory entry'}
  $stream.Position=$optional+128
  $rva=$reader.ReadUInt32();$size=$reader.ReadUInt32()
 }finally{$reader.Dispose()}
 $v=[Diagnostics.FileVersionInfo]::GetVersionInfo($sys)
 $ok=$rva -ne 0 -and $size -ne 0 -and
  $v.FileDescription -ceq 'Sound-Device' -and $v.CompanyName -ceq 'DSDPCM' -and
  $v.ProductName -ceq 'DSDPCM Sound Device' -and $v.InternalName -ceq 'AudioCodec.sys' -and
  $v.OriginalFilename -ceq 'AudioCodec.sys'
 @{Label=$label;Path=$sys;SHA256=(Hash $sys);ResourceRVA=$rva;ResourceSize=$size;
   FileDescription=$v.FileDescription;CompanyName=$v.CompanyName;ProductName=$v.ProductName;
   InternalName=$v.InternalName;OriginalFilename=$v.OriginalFilename;Match=[bool]$ok} |
  ConvertTo-Json | Set-Content -LiteralPath (Join-Path $work ($label+'_SysVersion.json')) -Encoding UTF8
 if(-not $ok){throw "SYS resource/version mismatch ($label); no device update"}
 Write-Host "SYS_VERSION_MATCH=$label"
}

function Probe([string]$label){
 $dir=Join-Path $work $label
 Checked $exe @($dir,'--identify-only',$instance) (Join-Path $work ($label+'.log'))
 $ep=GetMatchedEndpoint $dir
 if($ep.FriendlyName -cnotin @('DSDPCM(Sound-Device)','DSDPCM (Sound-Device)')){throw 'Live endpoint name mismatch'}
 $ep|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $ep
}
function CopyExactPackage([string]$src,[string]$dst,[string[]]$expected){
 New-Item -ItemType Directory -Path $dst|Out-Null
 $i=0
 foreach($ext in @('sys','inf','cat')){
  $name='AudioCodec.'+$ext
  Copy-Item -LiteralPath (Join-Path $src $name) -Destination $dst
  if((Hash (Join-Path $dst $name)) -ne $expected[$i]){throw "Package identity mismatch: $name"}
  ++$i
 }
}
# Read-only environment evidence, not a proof of silence/independent approval.
function Save-UsageContext([string]$label){
 $names=@('foobar2000','oxmuseEngine','msedge','chrome','firefox','brave','opera','vivaldi','msedgewebview2','vlc','Spotify','audiodg','explorer')
 $observed=@(Get-Process -ErrorAction Stop|Where-Object {$_.ProcessName -in $names}|Select-Object ProcessName,Id,CPU,WorkingSet64,PrivateMemorySize64)
 @{UTC=[DateTime]::UtcNow.ToString('o');Stage=$Stage;OperatorUsageNote=$UsageNote;RelevantProcessSnapshot=$observed;Evidence='Process snapshot and operator note; actual external playback/routing not independently observed; no unloaded or controlled load claim; Resources.csv tester counters'}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $work ($label+'_Usage.json')) -Encoding UTF8
}

# Read-only public Core Audio default endpoint query; no policy setter.
function Initialize-RoleQuery {
 Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class SdpcmDefaultRoles {
 [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
 private class EnumeratorCom {}
 [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface Enumerator {
  [PreserveSig] int EnumAudioEndpoints(int flow, uint state, out IntPtr collection);
  [PreserveSig] int GetDefaultAudioEndpoint(int flow, int role, out Device device);
  [PreserveSig] int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out Device device);
 }
 [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface Device {
  [PreserveSig] int Activate(ref Guid iid, uint ctx, IntPtr parameters, out IntPtr result);
  [PreserveSig] int OpenPropertyStore(uint access, out PropertyStore store);
  [PreserveSig] int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
  [PreserveSig] int GetState(out uint state);
 }
 [ComImport, Guid("1CB9AD4C-DBFA-4C32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface AudioClient {
  [PreserveSig] int Initialize(int share,uint flags,long duration,long periodicity,IntPtr format,IntPtr session);
  [PreserveSig] int GetBufferSize(out uint frames);
  [PreserveSig] int GetStreamLatency(out long latency);
  [PreserveSig] int GetCurrentPadding(out uint frames);
  [PreserveSig] int IsFormatSupported(int share,IntPtr format,IntPtr closest);
  [PreserveSig] int GetMixFormat(out IntPtr format);
  [PreserveSig] int GetDevicePeriod(out long def,out long min);
 }
 public static long[] ReadPeriod(string id) {
  var en=(Enumerator)new EnumeratorCom(); Device d=null; AudioClient c=null; IntPtr raw=IntPtr.Zero;
  try {
   Marshal.ThrowExceptionForHR(en.GetDevice(id,out d)); var iid=typeof(AudioClient).GUID;
   Marshal.ThrowExceptionForHR(d.Activate(ref iid,23,IntPtr.Zero,out raw));
   c=(AudioClient)Marshal.GetObjectForIUnknown(raw); long def,min;
   Marshal.ThrowExceptionForHR(c.GetDevicePeriod(out def,out min)); return new long[]{def,min};
  } finally {if(c!=null)Marshal.ReleaseComObject(c);if(raw!=IntPtr.Zero)Marshal.Release(raw);if(d!=null)Marshal.ReleaseComObject(d);Marshal.ReleaseComObject(en);}
 }
 [StructLayout(LayoutKind.Sequential)]
 private struct PropertyKey { public Guid fmtid; public uint pid; }
 [StructLayout(LayoutKind.Explicit, Size=24)]
 private struct PropVariant {
  [FieldOffset(0)] public ushort vt;
  [FieldOffset(8)] public uint blobSize;
  [FieldOffset(16)] public IntPtr blobData;
 }
 [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
 private interface PropertyStore {
  [PreserveSig] int GetCount(out uint count);
  [PreserveSig] int GetAt(uint index, out PropertyKey key);
  [PreserveSig] int GetValue(ref PropertyKey key, out PropVariant value);
 }
 [DllImport("ole32.dll")] private static extern int PropVariantClear(ref PropVariant value);
 public static string ReadDeviceFormat(string id) {
  if(IntPtr.Size!=8) throw new InvalidOperationException("Expected x64 host");
  var en=(Enumerator)new EnumeratorCom();
  Device d=null; PropertyStore store=null; PropVariant pv=new PropVariant();
  try {
   Marshal.ThrowExceptionForHR(en.GetDevice(id,out d));
   Marshal.ThrowExceptionForHR(d.OpenPropertyStore(0,out store));
   var key=new PropertyKey{fmtid=new Guid("F19F064D-082C-4E27-BC73-6882A1BB8E4C"),pid=0};
   Marshal.ThrowExceptionForHR(store.GetValue(ref key,out pv));
   if(pv.vt!=65 || pv.blobSize<18 || pv.blobSize>4096 || pv.blobData==IntPtr.Zero)
    throw new InvalidOperationException("DeviceFormat property unavailable");
   byte[] bytes=new byte[(int)pv.blobSize];
   Marshal.Copy(pv.blobData,bytes,0,bytes.Length);
   return Convert.ToBase64String(bytes);
  } finally {
   PropVariantClear(ref pv);
   if(store!=null) Marshal.ReleaseComObject(store);
   if(d!=null) Marshal.ReleaseComObject(d);
   Marshal.ReleaseComObject(en);
  }
 }
 public static string[] Read() {
  var en=(Enumerator)new EnumeratorCom();
  try {
   var ids=new string[3];
   for(int i=0;i<3;i++) {
    Device d=null;
    try {
     Marshal.ThrowExceptionForHR(en.GetDefaultAudioEndpoint(0,i,out d));
     Marshal.ThrowExceptionForHR(d.GetId(out ids[i]));
     uint state; Marshal.ThrowExceptionForHR(d.GetState(out state));
     if(state!=1 || String.IsNullOrEmpty(ids[i])) throw new InvalidOperationException("Inactive default endpoint");
    } finally { if(d!=null) Marshal.ReleaseComObject(d); }
   }
   return ids;
  } finally { Marshal.ReleaseComObject(en); }
 }
}
'@
}

# Read the exact active adapter's KSCATEGORY_AUDIO alias; read-only cfgmgr32, no registry writes.
function Initialize-PacketContractQuery {
 Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class A0602PacketContract {
 [StructLayout(LayoutKind.Sequential)] public struct Key { public Guid fmtid;public uint pid; }
 [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode,ExactSpelling=true)] static extern uint CM_Get_Device_Interface_List_SizeW(out uint len,ref Guid cls,string id,uint flags);
 [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode,ExactSpelling=true)] static extern uint CM_Get_Device_Interface_ListW(ref Guid cls,string id,[Out]char[] buf,uint len,uint flags);
 [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode,ExactSpelling=true)] static extern uint CM_Get_Device_Interface_PropertyW(string link,ref Key key,out uint type,[Out]byte[] data,ref uint len,uint flags);
 public class Row { public string Category{get;set;} public string Link{get;set;} public uint QueryCR{get;set;} public uint ReadCR{get;set;} public uint Type{get;set;} public uint Bytes{get;set;} public string Hex{get;set;} public uint? BaseHns{get;set;} public uint? ModeCount{get;set;} public string Mode0{get;set;} public string Mode1{get;set;} public uint? Mode0Hns{get;set;} public uint? Mode1Hns{get;set;} }
 public static Row[] Read(string id) {
  var result=new List<Row>();
  Guid[] cls={new Guid("6994ad04-93ef-11d0-a3cc-00a0c9223196"),new Guid("65e8773e-8f56-11d0-a3b9-00a0c9223196")};
  string[] names={"AUDIO","RENDER"};
  var key=new Key{fmtid=new Guid("9404f781-7191-409b-8b0b-80bf0c22629a"),pid=2};
  for(int k=0;k<cls.Length;k++){
   string[] links=null;
   for(int attempt=0;attempt<3;attempt++){
    uint len,rc=CM_Get_Device_Interface_List_SizeW(out len,ref cls[k],id,0);
    if(rc!=0||len==0||len>1048576)throw new Exception("Interface list size CR="+rc);
    var chars=new char[len];rc=CM_Get_Device_Interface_ListW(ref cls[k],id,chars,len,0);
    if(rc==0){links=new string(chars).Split(new char[]{'\0'},StringSplitOptions.RemoveEmptyEntries);break;}
    if(rc!=0x1A)throw new Exception("Interface list CR="+rc);
   }
   if(links==null)throw new Exception("Interface list changed");
   foreach(var link in links){
    uint len=0,type=0;var row=new Row{Category=names[k],Link=link};
    row.QueryCR=CM_Get_Device_Interface_PropertyW(link,ref key,out type,null,ref len,0);row.Type=type;row.Bytes=len;
    if(len>0&&len<=65536){
     var data=new byte[len];row.ReadCR=CM_Get_Device_Interface_PropertyW(link,ref key,out type,data,ref len,0);row.Type=type;row.Bytes=len;
     if(row.ReadCR==0&&len<=data.Length){
      row.Hex=BitConverter.ToString(data,0,(int)len).Replace("-","");
      if(type==0x1003&&len>=16){
       row.BaseHns=BitConverter.ToUInt32(data,0);row.ModeCount=BitConverter.ToUInt32(data,12);
       if(row.ModeCount==2&&len>=64){var g=new byte[16];Array.Copy(data,16,g,0,16);row.Mode0=new Guid(g).ToString();Array.Copy(data,40,g,0,16);row.Mode1=new Guid(g).ToString();row.Mode0Hns=BitConverter.ToUInt32(data,36);row.Mode1Hns=BitConverter.ToUInt32(data,60);}
      }
     }
    }
    result.Add(row);
   }
  }
  return result.ToArray();
 }
}
'@
}
function Read-PacketContract([string]$label,$endpoint,[int]$expected=0) {
 $rows=@();$period=$null;$propertyError=$null;$periodError=$null
 try{$rows=@([A0602PacketContract]::Read($instance))}catch{$propertyError=$_.Exception.Message}
 try{$period=[SdpcmDefaultRoles]::ReadPeriod($endpoint.EndpointId)}catch{$periodError=$_.Exception.Message}
 $audio=@($rows|Where-Object {$_.Category -eq 'AUDIO' -and $_.Hex})
 $match=@($audio|Where-Object {$_.BaseHns -eq $expected -and $_.ModeCount -eq 2 -and $_.Mode0Hns -eq $expected -and $_.Mode1Hns -eq $expected})
 $state=if($expected -eq 0){'BASELINE_OBSERVED'}elseif($match.Count -eq 1 -and $audio.Count -eq 1){'DECLARATION_MATCH'}elseif($audio.Count){'DECLARATION_DIFFERENT_OR_AMBIGUOUS'}else{'DECLARATION_OPEN'}
 $o=[pscustomobject]@{Label=$label;Adapter=$instance;Endpoint=$endpoint.EndpointId;ExpectedHns=$expected;State=$state;PropertyError=$propertyError;PeriodError=$periodError;DefaultHns=$(if($period){$period[0]});MinimumHns=$(if($period){$period[1]});AudioRaw=@($audio|ForEach-Object {$_.Hex}|Sort-Object);Rows=$rows}
 Atomic-Json (Join-Path $work ($label+'.json')) $o
 Write-Host ("PACKET_CONTRACT {0} state={1} actual_min_hns={2}" -f $label,$state,$o.MinimumHns)
 return $o
}

function Read-Roles([string]$endpointId) {
 $ids=[SdpcmDefaultRoles]::Read()
 if($ids.Count -ne 3){throw 'Default role query incomplete'}
 $normalized=@(foreach($id in $ids){if($id -ieq $endpointId){'SOUND_DEVICE_SAME_ADAPTER'}else{$id}})
 [pscustomobject]@{Console=$ids[0];Multimedia=$ids[1];Communications=$ids[2];Normalized=$normalized}
}
# Automatic baseline only. External playback is load, not captured PCM.
function Read-Settings([string]$label,$endpoint) {
 $roles=Read-Roles $endpoint.EndpointId
 $format=[SdpcmDefaultRoles]::ReadDeviceFormat($endpoint.EndpointId)
 $o=[pscustomobject]@{Label=$label;UTC=[DateTime]::UtcNow.ToString('o');EndpointId=$endpoint.EndpointId;DefaultRoles=$roles;DeviceFormatBase64=$format;ExternalLoad='No external load specified; actual routing not independently measured';AppRouteEvidence='NOT_INDEPENDENTLY_MEASURED';ExclusiveAllowEvidence='Actual exclusive stream negotiation/PCM result';ExclusivePriorityEvidence='NOT_MEASURED'}
 $contract=Read-PacketContract ($label+'_PacketContract') $endpoint
 $o|Add-Member -NotePropertyName PacketContract -NotePropertyValue $contract
 $o|ConvertTo-Json -Depth 10|Set-Content -LiteralPath (Join-Path $work ($label+'.json')) -Encoding UTF8
 return $o
}
function Assert-FunctionalSettings($before,$after) {
 if($before.DeviceFormatBase64 -cne $after.DeviceFormatBase64){throw 'HOLD: Sound Device shared default format differs'}
 $b=$before.PacketContract;$a=$after.PacketContract
 if($b.AudioRaw.Count -gt 0 -and -not $a.PropertyError -and (($b.AudioRaw -join '|') -cne ($a.AudioRaw -join '|'))){throw 'HOLD: actual restored packet contract differs from original'}
 if($null -ne $b.MinimumHns -and $null -ne $a.MinimumHns -and ($b.MinimumHns -ne $a.MinimumHns -or $b.DefaultHns -ne $a.DefaultHns)){throw 'HOLD: restored actual GetDevicePeriod differs from original'}
 if($b.PropertyError -or $a.PropertyError -or $b.PeriodError -or $a.PeriodError -or -not $b.AudioRaw.Count){Write-Warning 'Packet contract recovery comparison OPEN; see actual property and period receipts'}
 for($i=0;$i -lt 3;$i++){
  if($before.DefaultRoles.Normalized[$i] -ine $after.DefaultRoles.Normalized[$i]){throw "HOLD: default output role $i differs"}
 }
}

function Confirm-RecoveryPCM([string]$label='RecoveryPCM') {
 if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'STEP04 recovery tester identity lost'}
 $d=Join-Path $work $label
 Write-Host 'Checking restored Sound Device PCM (3 seconds).'
 Checked $recoveryExe @($d,'--confirm-isolated-synthetic',$instance) (Join-Path $work ($label+'_Console.log'))
 $ctx=Get-Content -LiteralPath (Join-Path $d 'Context.txt')
 foreach($line in @('sample_rate=48000','pcm=16bit_stereo','requested_100ns=15000','negotiated_frames=72')){
  if($ctx -cnotcontains $line){throw 'Recovery PCM context mismatch'}
 }
 if((Get-Content -LiteralPath (Join-Path $d 'Results.txt')) -cnotcontains 'P1_P2_AND_SYNTHETIC_SIGNAL=PASS'){throw 'Recovery PCM equality failed'}
 foreach($name in @('P1.etl','P2.bin','P2_observations.csv','Submissions.csv','TerminalStatus.bin','Boundary.csv','Results.txt')){
  $p=Join-Path $d $name
  if(-not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -le 0){throw "Recovery PCM evidence missing: $name"}
 }
 $br=@(Import-Csv -LiteralPath (Join-Path $d 'Boundary.csv'))
 if(@($br|Where-Object {$_.branch -in @('11','13','31')}).Count){throw 'Recovery PCM supply fault'}
 $sid=@($ctx|Where-Object {$_ -match '^session_id=[0-9]+$'})
 if($sid.Count -ne 1){throw 'Recovery session identity missing'}
 $session=[uint64]($sid[0].Split('=')[1])
 $tb=[IO.File]::ReadAllBytes((Join-Path $d 'TerminalStatus.bin'))
 if($tb.Length -ne 104 -or [BitConverter]::ToUInt32($tb,0) -ne 1 -or [BitConverter]::ToUInt32($tb,4) -ne 104 -or
    [BitConverter]::ToUInt32($tb,16) -ne 5 -or [BitConverter]::ToUInt32($tb,20) -notin @(2,3) -or
    $session -eq 0 -or [BitConverter]::ToUInt64($tb,8) -ne $session -or
    [BitConverter]::ToUInt64($tb,24) -ne [BitConverter]::ToUInt64($tb,40) -or
    [BitConverter]::ToUInt64($tb,32) -ne [BitConverter]::ToUInt64($tb,48) -or
    [BitConverter]::ToUInt64($tb,56) -ne [uint64]::MaxValue -or [BitConverter]::ToUInt64($tb,64) -ne 0 -or
    [BitConverter]::ToUInt32($tb,72) -ne 0 -or [BitConverter]::ToUInt32($tb,76) -ne 0 -or
    [BitConverter]::ToUInt64($tb,80) -eq 0 -or [BitConverter]::ToUInt32($tb,96) -ne 0 -or [BitConverter]::ToUInt32($tb,100) -ne 0){throw 'Recovery PCM normal termination not proven'}
}


function Atomic-Text([string]$path,[string]$value){
 $temp=$path+'.tmp.'+[guid]::NewGuid().ToString('N')
 $stream=[IO.File]::Open($temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{
  $bytes=[Text.UTF8Encoding]::new($false).GetBytes($value)
  $stream.Write($bytes,0,$bytes.Length);$stream.Flush($true)
 }finally{$stream.Dispose()}
 if(Test-Path -LiteralPath $path){
  # Windows PowerShell can marshal a null string as an empty path.
  # Use a unique, real backup path on the same volume for atomic replacement.
  $backup=$path+'.bak.'+[guid]::NewGuid().ToString('N')
  [IO.File]::Replace($temp,$path,$backup)
  # Replacement already committed. A backup cleanup error must not invalidate it.
  try{[IO.File]::Delete($backup)}catch{Write-Warning "Retained previous snapshot: $backup"}
 }else{[IO.File]::Move($temp,$path)}
}
function Atomic-Json([string]$path,$value){Atomic-Text $path ($value|ConvertTo-Json -Depth 12)}
function Atomic-Csv([string]$path,$values){
 $lines=@($values|ConvertTo-Csv -NoTypeInformation)
 Atomic-Text $path ($lines -join [Environment]::NewLine)
}
function Read-Json([string]$path){Get-Content -LiteralPath $path -Raw|ConvertFrom-Json}
function Rel([string]$basePath,[string]$path){$path.Substring($basePath.Length+1)}
function Safe-Join([string]$basePath,[string]$relPath){
 if(-not $relPath -or [IO.Path]::IsPathRooted($relPath)){throw 'Invalid relative evidence path'}
 $p=[IO.Path]::GetFullPath((Join-Path $basePath $relPath))
 if(-not $p.StartsWith($basePath.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Evidence path escaped root'}
 return $p
}
function New-Manifest([string]$dir,[string]$manifest,[string[]]$exclude){
 $files=@(Get-ChildItem -LiteralPath $dir -File -Recurse|Where-Object {$_.FullName -notin $exclude}|Sort-Object FullName)
 $rows=@(foreach($f in $files){[pscustomobject]@{RelativePath=(Rel $dir $f.FullName);Bytes=$f.Length;SHA256=(Hash $f.FullName)}})
 Atomic-Csv $manifest $rows
}
function Check-Manifest([string]$dir,[string]$manifest){
 $rows=@(Import-Csv -LiteralPath $manifest)
 if(-not $rows.Count){throw 'Empty attempt manifest'}
 $seen=@{}
 foreach($r in $rows){
  $p=Safe-Join $dir $r.RelativePath
  if($seen.ContainsKey($p) -or -not(Test-Path -LiteralPath $p -PathType Leaf) -or (Get-Item -LiteralPath $p).Length -ne [long]$r.Bytes -or (Hash $p) -ine $r.SHA256){throw ('Invalid attempt evidence: '+$r.RelativePath)}
  $seen[$p]=$true
 }
 $actual=@(Get-ChildItem -LiteralPath $dir -Recurse -File|Where-Object {$_.FullName -notin @($manifest,(Join-Path $dir 'Complete.json'))})
 if($actual.Count -ne $seen.Count -or @($actual|Where-Object {-not $seen.ContainsKey($_.FullName)}).Count){throw 'Unlisted attempt files'}
}
function Assert-Binding([string]$sys,[string]$inf,[string]$cat,[string]$label){
 AssertIdentity $sys $inf $label
 $published=[string](Prop $instance 'DEVPKEY_Device_DriverInfPath')
 $store=@(Get-WindowsDriver -Online -All|Where-Object {$_.Driver -ieq $published})
 if($store.Count -ne 1 -or -not $store[0].OriginalFileName){throw 'Unique package store binding unavailable'}
 $sd=Split-Path -Parent $store[0].OriginalFileName
 if((Hash (Join-Path $sd 'AudioCodec.sys')) -cne $sys -or (Hash (Join-Path $sd 'AudioCodec.inf')) -cne $inf -or (Hash (Join-Path $sd 'AudioCodec.cat')) -cne $cat){throw 'DriverStore mismatch'}
 Atomic-Json (Join-Path $work ($label+'_Store.json')) @{PublishedInf=$published;StoreDirectory=$sd;SYS=$sys;INF=$inf;CAT=$cat}
}
function Assert-StagedRollback {
 if((OneAdapter) -ine $instance){throw 'Adapter ownership changed'}
 if((Hash (Join-Path $stagedDir 'AudioCodec.sys')) -cne $restoreSys -or (Hash (Join-Path $stagedDir 'AudioCodec.inf')) -cne $restoreInf -or (Hash (Join-Path $stagedDir 'AudioCodec.cat')) -cne $restoreCat -or (Hash (Join-Path "$env:windir\INF" $stagedInf)) -cne $restoreInf){throw 'Exact staged rollback identity lost'}
 if((Hash (Join-Path $rollbackCopy 'AudioCodec.sys')) -cne $restoreSys -or (Hash (Join-Path $rollbackCopy 'AudioCodec.inf')) -cne $restoreInf -or (Hash (Join-Path $rollbackCopy 'AudioCodec.cat')) -cne $restoreCat){throw 'Rollback package changed'}
}
function Assert-NoLiveTester {
 if(@(Get-Process -Name PcmA06ExclusiveMatrixTest,PcmA06Natural30Test,PcmPeriodCompare60Test,PcmPeriodExploreTest,PcmPSeriesTest,RecoveryStep04Test -ErrorAction SilentlyContinue).Count){throw 'A previous test process is still running; no driver update'}
}
function Recover-Active {
 if(-not(Test-Path -LiteralPath $journal)){return}
 $script:phase='SELF_RECOVERY'
 $script:recoveryInProgress=$true
 Assert-NoLiveTester
 $j=Read-Json $journal
 if($j.ContractSHA256 -cne $contractHash -or $j.Adapter -ine $instance -or $j.RollbackSYS -cne $restoreSys -or $j.RollbackINF -cne $restoreInf -or $j.RollbackCAT -cne $restoreCat -or $j.CandidateSYS -cne $newSys -or $j.CandidateINF -cne $newInfHash -or $j.CandidateCAT -cne $newCatHash){throw 'Recovery journal identity mismatch'}
 $beforePath=Safe-Join $experiment $j.BeforeSettingsPath
 if((Hash $beforePath) -cne $j.BeforeSettingsSHA256){throw 'Original recovery settings evidence changed'}
 $before=Read-Json $beforePath
 Assert-StagedRollback
 if((Get-Date) -ge $cert.NotAfter -or (Get-Date) -lt $cert.NotBefore -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing rollback signer/trust unavailable'}
 $tag='Recovery_'+[guid]::NewGuid().ToString('N').Substring(0,8)
 $already=$false
 try{Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_AlreadyRestored');$already=$true}catch{}
 if(-not $already){
  # Do not force an update through an observed competing activation.
  $snapshot=$null
  try{$snapshot=Get-D3Snapshot}catch{Atomic-Text (Join-Path $work ($tag+'_D3QueryUnavailable.txt')) $_.Exception.Message}
  if($snapshot){
   Atomic-Json (Join-Path $work ($tag+'_D3BeforeRestore.json')) $snapshot
   if($snapshot.Active -ne 0 -or ($snapshot.Running -ne 0 -and $snapshot.Running -ne [uint32]::MaxValue)){throw 'Actual active D3 owner/source remains; do not force driver update'}
  }
  Checked $devcon @('update',(Join-Path $rollbackCopy 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Restore.log'))
  WaitIdentity $restoreSys $restoreInf ($tag+'_Restored')
 }
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_BeforePCM')
 if((Prop $instance 'DEVPKEY_Device_DriverInfPath') -ine $stagedInf){throw 'Rollback published INF mismatch'}
 $ep=Probe ($tag+'_Endpoint')
 Assert-FunctionalSettings $before (Read-Settings ($tag+'_BeforeSettings') $ep)
 try{Confirm-RecoveryPCM ($tag+'_PCM')}catch{
  $firstError=$_.Exception.Message
  $log=Join-Path $work ($tag+'_PCM_Console.log')
  if(-not(Test-Path -LiteralPath $log -PathType Leaf) -or -not((Get-Content -LiteralPath $log -Raw) -match 'terminal state unavailable; raw evidence retained')){throw}
  Atomic-Text (Join-Path $work ($tag+'_FirstFailure.txt')) $firstError
  Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_RetryBinding')
  $retry=Probe ($tag+'_RetryEndpoint')
  if($retry.EndpointId -ine $ep.EndpointId){throw 'Recovery endpoint changed'}
  Assert-FunctionalSettings $before (Read-Settings ($tag+'_RetrySettings') $retry)
  Confirm-RecoveryPCM ($tag+'_PCM_Retry1')
 }
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_AfterPCM')
 $final=Probe ($tag+'_FinalEndpoint')
 if($final.EndpointId -ine $ep.EndpointId){throw 'Recovery endpoint changed during PCM check'}
 Assert-FunctionalSettings $before (Read-Settings ($tag+'_AfterSettings') $final)
 Atomic-Json (Join-Path $work ($tag+'_PASS.json')) @{Journal=$j;PCMExactAndClean=$true;DefaultRolesMatch=$true;DeviceFormatMatch=$true;ActualAppRouteVerified=$false;ExclusivePriorityVerified=$false;LoadedMemoryAttestation=$false}
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_Journal.json'))
 Remove-Item -LiteralPath $journal
 $script:recovery='FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING'
 $script:recoveryInProgress=$false
 Write-Host 'SELF_RECOVERY=PASS'
}
function Install-ForTrials {
 Assert-NoLiveTester
 if(Test-Path -LiteralPath $journal){throw 'Recovery journal still active'}
 $script:phase='INSTALL_05MS_CANDIDATE'
 ++$script:epoch
 $tag=('Install_{0:D3}' -f $script:epoch)
 Assert-Binding $restoreSys $restoreInf $restoreCat ($tag+'_Before')
 Assert-StagedRollback
 $ep=Probe ($tag+'_BeforeEndpoint')
 $before=Read-Settings ($tag+'_BeforeSettings') $ep
 $bp=Join-Path $work ($tag+'_BeforeSettings.json')
 if((Get-Date).AddMinutes(60) -ge $cert.NotAfter){throw 'Existing signer validity margin exhausted'}
 if((Hash $exe) -cne $testerHash -or (Hash (Join-Path $package 'AudioCodec.sys')) -cne $newSys -or (Hash (Join-Path $package 'AudioCodec.inf')) -cne $newInfHash -or (Hash (Join-Path $package 'AudioCodec.cat')) -cne $newCatHash){throw 'Candidate/tester identity lost'}
 $record=[ordered]@{ContractSHA256=$contractHash;Adapter=$instance;Run=$stamp;Epoch=$script:epoch;CandidateSYS=$newSys;CandidateINF=$newInfHash;CandidateCAT=$newCatHash;RollbackSYS=$restoreSys;RollbackINF=$restoreInf;RollbackCAT=$restoreCat;BeforeSettingsPath=(Rel $experiment $bp);BeforeSettingsSHA256=(Hash $bp);UTC=[DateTime]::UtcNow.ToString('o')}
 Atomic-Json $journal $record
 Copy-Item -LiteralPath $journal -Destination (Join-Path $work ($tag+'_RecoveryPlan.json'))
 $script:recovery='REQUIRED'
 Checked $devcon @('update',(Join-Path $package 'AudioCodec.inf'),$hardware) (Join-Path $work ($tag+'_Update.log'))
 WaitIdentity $newSys $newInfHash ($tag+'_Installed')
 Assert-Binding $newSys $newInfHash $newCatHash ($tag+'_Candidate')
 $candidateEndpoint=Probe ($tag+'_CandidateEndpoint')
 $null=Read-PacketContract ($tag+'_CandidateContract') $candidateEndpoint 5000
 $script:sessions=New-Object 'System.Collections.Generic.HashSet[uint64]'
 Save-UsageContext $tag
}

function Initialize-D3Query {
 Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class A0602D3 {
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern SafeFileHandle CreateFile(string name,uint access,uint share,IntPtr sec,uint mode,uint flags,IntPtr template);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool DeviceIoControl(SafeFileHandle h,uint code,IntPtr input,uint inputLen,byte[] output,uint outputLen,out uint returned,IntPtr ov);
 public static byte[] Read() {
  using(var h=CreateFile(@"\\.\Global\DSDPCM-SoundDevice-D3-v1",0x80000000,3,IntPtr.Zero,3,0,IntPtr.Zero)) {
   if(h.IsInvalid)throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
   var b=new byte[48];uint n;
   if(!DeviceIoControl(h,0x80016004,IntPtr.Zero,0,b,48,out n,IntPtr.Zero))throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
   if(n!=48||BitConverter.ToUInt32(b,0)!=1||BitConverter.ToUInt32(b,4)!=48)throw new Exception("D3 snapshot layout");
   return b;
  }
 }
}
'@
}
# Read-only snapshot. D0 online is informational, not an idle prerequisite.
function Get-D3Snapshot {
 $b=[A0602D3]::Read()
 [pscustomobject]@{Active=[BitConverter]::ToUInt64($b,8);Last=[BitConverter]::ToUInt64($b,16);QPC=[BitConverter]::ToUInt64($b,24);Running=[BitConverter]::ToUInt32($b,32);Online=[BitConverter]::ToUInt32($b,36);Devices=[BitConverter]::ToUInt32($b,40);Revoked=[BitConverter]::ToUInt32($b,44)}
}
function Wait-D3Idle([string]$label) {
 $last=$null
 for($i=0;$i -lt 30;$i++){
  try{
   $last=Get-D3Snapshot
   if($last.Active -eq 0 -and $last.Running -eq 0 -and $last.Devices -eq 1 -and $last.Revoked -eq 0){Atomic-Json (Join-Path $work ($label+'_D3Idle.json')) $last;return}
  }catch{$last=$_.Exception.Message}
  Start-Sleep -Milliseconds 200
 }
 Atomic-Json (Join-Path $work ($label+'_D3IdleFailure.json')) $last
 throw 'D3 idle not confirmed; no competing audio activity may be forced closed'
}
function Read-KV([string]$p) {
 $m=@{};if(Test-Path -LiteralPath $p -PathType Leaf){foreach($l in Get-Content -LiteralPath $p){if($l -match '^([^=]+)=(.*)$'){$m[$Matches[1]]=$Matches[2]}}};return $m
}
function Read-OneCSV([string]$p){if(Test-Path -LiteralPath $p -PathType Leaf){return Import-Csv -LiteralPath $p|Select-Object -First 1};return $null}
function Save-Matrix {
 $rows=@(foreach($c in $matrix){
  if($done.ContainsKey($c.ID)){$done[$c.ID]}
  else{[pscustomobject][ordered]@{ID=$c.ID;ReferenceFrames=$c.RefFrames;Rate=$c.Rate;TargetH=$c.Frames;Seconds=30;Disposition='NOT_EXECUTED'}}
 })
 # The first row may be pending; explicit column union retains all metrics.
 $columns=@($rows|ForEach-Object {$_.PSObject.Properties.Name}|Select-Object -Unique)
 Atomic-Csv (Join-Path $experiment 'Matrix8.csv') @($rows|Select-Object -Property $columns)
}
function Read-Completed {
 foreach($c in $matrix){
  $dir=Join-Path $experiment ('Cases\'+$c.ID)
  if(-not(Test-Path -LiteralPath $dir)){continue}
  foreach($a in @(Get-ChildItem -LiteralPath $dir -Directory|Sort-Object Name)){
   $mark=Join-Path $a.FullName 'Complete.json';$result=Join-Path $a.FullName 'Row.json';$manifest=Join-Path $a.FullName 'FileHashes.csv'
   if(-not(Test-Path -LiteralPath $mark)){continue}
   $m=Read-Json $mark
   if($m.ContractSHA256 -cne $contractHash -or $m.ID -cne $c.ID -or (Hash $result) -cne $m.ResultSHA256 -or (Hash $manifest) -cne $m.ManifestSHA256){throw 'Completed evidence identity mismatch; preserve original'}
   Check-Manifest $a.FullName $manifest
   $row=Read-Json $result
   if($row.TargetH -ne $c.Frames -or $row.Rate -ne $c.Rate -or $row.Seconds -ne 30){throw 'Completed matrix row mismatch'}
   $done[$c.ID]=$row;break
  }
 }
}
function Invoke-MatrixCase($case) {
 $base=Join-Path $experiment ('Cases\'+$case.ID)
 $null=New-Item -ItemType Directory -Path $base -Force
 $attempt=Join-Path $base ('attempt_'+$stamp+'_'+[guid]::NewGuid().ToString('N').Substring(0,6))
 $null=New-Item -ItemType Directory -Path $attempt
 $dir=Join-Path $attempt 'Measurement'
 $start=(Get-Date).ToUniversalTime().ToString('o')
 Atomic-Json (Join-Path $attempt 'Start.json') @{Case=$case;Run=$stamp;Source=$sourceSha;TesterSHA256=$testerHash;RunnerBlob=$ExpectedRunnerBlob;DriverSYS=$newSys;ContractMinimumHns=5000;StartUTC=$start}
 Write-Host ("[{0}/8] {1} Hz / target H={2} / PCM32 / 30 s" -f ($done.Count+1),$case.Rate,$case.Frames)
 if((Hash $exe) -cne $testerHash){throw 'Tester changed'}
 $rc=Logged $exe @($dir,'--confirm-isolated-synthetic',$instance,[string]$case.Rate,'32','32','1','30','0',[string]$case.Frames) (Join-Path $attempt 'Console.log')
 $neg=Read-KV (Join-Path $dir 'Negotiation.txt');$ctx=Read-KV (Join-Path $dir 'Context.txt');$res=Read-KV (Join-Path $dir 'Results.txt');$v=Read-KV (Join-Path $dir 'MatrixVerdict.txt');$api=Read-KV (Join-Path $dir 'RunApi.txt')
 $period=Read-KV (Join-Path $dir 'DevicePeriod.txt')
 $failureFile=Join-Path $dir 'Failure.txt';$failure=if(Test-Path -LiteralPath $failureFile){Get-Content -LiteralPath $failureFile -Raw}else{''}
 $clock=Read-OneCSV (Join-Path $dir 'Clock.csv');$clock1=Read-OneCSV (Join-Path $dir 'ClockP1.csv')
 $delay=@{};if(Test-Path -LiteralPath (Join-Path $dir 'DelayMetrics.csv')){foreach($d in Import-Csv -LiteralPath (Join-Path $dir 'DelayMetrics.csv')){$delay[$d.metric]=$d}}
 $cpu=$null;$cpuPct=$null;$ws=$null;$private=$null;$resourceSpan=$null
 if($ctx.resource_counters_valid -eq '1' -and $ctx.qpc_frequency -and (Test-Path -LiteralPath (Join-Path $dir 'Resources.csv'))){
  $rs=@(Import-Csv -LiteralPath (Join-Path $dir 'Resources.csv'))
  if($rs.Count -ge 2){
   $cpu=([double]$rs[-1].process_cpu_100ns-[double]$rs[0].process_cpu_100ns)/10000
   $resourceSpan=1000.0*([double]$rs[-1].qpc-[double]$rs[0].qpc)/[double]$ctx.qpc_frequency
   if($resourceSpan -gt 0){$cpuPct=100*$cpu/$resourceSpan}
   $ws=($rs|ForEach-Object {[long]$_.peak_working_set_bytes}|Measure-Object -Maximum).Maximum
   $private=($rs|ForEach-Object {[long]$_.private_bytes}|Measure-Object -Maximum).Maximum
  }
 }
 $actualH=$neg.negotiated_frames
 $smin=$null;$smax=$null
 $timingFile=Join-Path $dir 'P2_observations.csv'
 if(Test-Path -LiteralPath $timingFile){
  $sizes=Import-Csv -LiteralPath $timingFile|ForEach-Object {[int]$_.frame_count}|Measure-Object -Minimum -Maximum
  if($sizes.Count){$smin=$sizes.Minimum;$smax=$sizes.Maximum}
 }
 # Diagnostic events use the existing 26-word boundary schema. New 59..64 are sampled;
 # absence of a sample is OPEN, not a zero or a new PASS gate.
 $bd=@();$diagPath=Join-Path $dir 'Boundary.csv'
 if(Test-Path -LiteralPath $diagPath){$bd=@(Import-Csv -LiteralPath $diagPath)}
 $groups=@{};foreach($i in @(11,13,31,50,53,54,55,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74)){$groups[$i]=@($bd|Where-Object {[int]$_.branch -eq $i})}
 function DetailHns($rows){foreach($r in $rows){[uint64]$r.flags+([uint64]$r.eos_bytes*4294967296L)}}
 $lead=@(DetailHns $groups[62]);$estimate=@(DetailHns $groups[57]);$debt=@(DetailHns $groups[63]);$peak=@(DetailHns $groups[64]);$finalDebt=@(DetailHns $groups[67]);$finalPeak=@(DetailHns $groups[68])
 $periodHns=[math]::Floor(10000000.0*$case.Frames/$case.Rate)
 if($actualH){$periodHns=[math]::Floor(10000000.0*[double]$actualH/$case.Rate)}
 $overdueHns=(@(DetailHns $groups[53])|Measure-Object -Sum).Sum
 $repayHns=(@(DetailHns $groups[55])|Measure-Object -Sum).Sum
 $overdueDebtHns=[double]$overdueHns+$periodHns*$groups[53].Count
 $adaptive=[pscustomobject]@{Scope='Existing ETW boundary stream; B50 retained startup/failure window, B59-66/71-73 sampled first eight/every1024, B67/68 pause samples only when source active, B69/70 refill evidence, B74 rearm due sampled or refill; B54 is temporary, not debt';ActivationObserved=($groups[60].Count -gt 0);B11=$groups[11].Count;B13=$groups[13].Count;B31=$groups[31].Count;Overdue=$groups[53].Count;Extension=$groups[54].Count;ExtensionHns=(@(DetailHns $groups[54])|Measure-Object -Sum).Sum;Repayment=$groups[55].Count;RepaymentHns=(@(DetailHns $groups[55])|Measure-Object -Sum).Sum;GuardRearm=$groups[58].Count;RefillRearm=$groups[69].Count;UnresolvedRefill=$groups[70].Count;RefillSamples=$groups[71].Count;NominalSamples=$groups[72].Count;SafeFloorSamples=$groups[73].Count;RearmDueSamples=$groups[74].Count;OverdueDebtAddedHns=$overdueDebtHns;ReconstructedDebtHns=$(if($groups[60].Count){$overdueDebtHns-[double]$repayHns});ArmSamples=$groups[65].Count;NotifyReturnSamples=$groups[66].Count;DueSamples=$groups[59].Count;DeadlineSamples=$groups[60].Count;EntrySamples=$groups[61].Count;LeadSamples=$lead.Count;AppliedLeadMaxHns=$(if($lead.Count){($lead|Measure-Object -Maximum).Maximum});EstimatedLeadMaxHns=$(if($estimate.Count){($estimate|Measure-Object -Maximum).Maximum});DebtSamples=$debt.Count;LastObservedDebtHns=$(if($debt.Count){$debt[-1]});PeakObservedDebtHns=$(if($peak.Count){($peak|Measure-Object -Maximum).Maximum});FinalDebtHns=$(if($finalDebt.Count){$finalDebt[-1]});FinalPeakHns=$(if($finalPeak.Count){$finalPeak[-1]});EndDebtStatus=$(if($finalDebt.Count){'PAUSE_SAMPLE'}else{'OPEN; last observed sample is not terminal'})}
 Atomic-Json (Join-Path $attempt 'AdaptiveTiming.json') $adaptive
 $disposition=if($v.P01 -eq 'PASS' -and $v.target_match -eq '1' -and $rc -eq 0){'TARGET_PASS'}
 elseif($v.P01 -eq 'PASS' -and $v.target_match -eq '0'){'ACTUAL_H_PASS_TARGET_MISMATCH'}
 elseif($actualH){'MEASURED_FAIL_OR_OPEN'}
 elseif($failure -match 'Initialize exclusive/event|exact .*format unsupported|exact PCM format unsupported'){'NEGOTIATION_REJECTED'}
 else{'NOT_MEASURED_OR_OPEN'}
 $row=[pscustomobject][ordered]@{
 ID=$case.ID;ReferenceFrames=$case.RefFrames;Rate=$case.Rate;TargetH=$case.Frames;Seconds=30;Disposition=$disposition;ActualRate=$ctx.sample_rate;ActualH=$actualH;SMin=$smin;SMax=$smax;HS=$res.H_S;TargetMatch=$v.target_match;ActualFormat=$(if($ctx.sample_rate){'PCM'+$ctx.container_bits+'/'+$ctx.valid_bits+' stereo'});RequestedHns=$neg.requested_100ns;MinimumHns=$period.minimum_hns;ActualPeriodMs=$(if($actualH){1000.0*[double]$actualH/$case.Rate});ExclusiveInitialize=$neg.Initialize_exclusive_event;AlignmentRetry=$neg.Initialize_alignment_retry;AlignmentH=$neg.GetBufferSize_alignment;GetBufferSizeActual=$neg.GetBufferSize_actual;StartHR=$api.start_hr;StopHR=$api.stop_hr;WindowComplete=$v.window_complete;WindowStartQPC=$ctx.window_start_qpc;WindowCutoffQPC=$ctx.window_cutoff_qpc;LastP2QPC=$ctx.last_p2_qpc;P01=$v.P01;P1Frames=$res.P1_frames;P2Frames=$res.P2_frames;Exact=$res.matched_frames;Modified=$res.modified_frames;Missing=$res.missing_frames;Extra=$res.extra_frames;Sequence=$res.sequence_errors;P0P1Errors=$res.P0_P1_errors;P0P2Errors=$res.P0_P2_errors;P0Submitted=$res.P0_submitted_frames;P0Signal=$res.P0_signal_frames;Nominal30sFrames=([long]$case.Rate*30);P0SignalVsNominalPct=$(if($res.P0_signal_frames){100.0*[double]$res.P0_signal_frames/($case.Rate*30)});UnobservedSignal=$res.P0_unobserved_signal_frames;P0CompleteSubmissionMatch=$res.P0_complete_submission_match;ExplicitUnobservedTail=$res.P0_unobserved_terminal_tail_frames;TerminalState=$res.terminal_state;TerminalReason=$res.terminal_reason;AdaptiveObserved=$adaptive.ActivationObserved;B11=$adaptive.B11;B13=$adaptive.B13;B31=$adaptive.B31;OverdueCount=$adaptive.Overdue;ExtensionCount=$adaptive.Extension;ExtensionHns=$adaptive.ExtensionHns;RepaymentCount=$adaptive.Repayment;RepaymentHns=$adaptive.RepaymentHns;GuardRearmCount=$adaptive.GuardRearm;RefillRearmCount=$adaptive.RefillRearm;UnresolvedRefillCount=$adaptive.UnresolvedRefill;OverdueDebtAddedHns=$adaptive.OverdueDebtAddedHns;ReconstructedDebtHns=$adaptive.ReconstructedDebtHns;AppliedLeadMaxHns=$adaptive.AppliedLeadMaxHns;LastObservedDebtHns=$adaptive.LastObservedDebtHns;PeakObservedDebtHns=$adaptive.PeakObservedDebtHns;FinalDebtHns=$adaptive.FinalDebtHns;FinalPeakHns=$adaptive.FinalPeakHns;EndDebtStatus=$adaptive.EndDebtStatus;ClockStatus=$clock.measurement_status;P2EffectiveRateHz=$clock.effective_rate_hz;P2RatePercent=$(if($clock.effective_rate_hz){100.0*[double]$clock.effective_rate_hz/$case.Rate});P1EffectiveRateHz=$clock1.effective_rate_hz;P1RatePercent=$(if($clock1.effective_rate_hz){100.0*[double]$clock1.effective_rate_hz/$case.Rate});P2ClockElapsedMs=$clock.elapsed_ms;P2ClockSpanFrames=$clock.span_frames;RateErrorPPM=$clock.rate_error_ppm;DriftMs=$clock.drift_ms;PhasePPMs=$clock.phase_pp_ms;GapMinMs=$clock.min_gap_ms;GapMeanMs=$clock.mean_gap_ms;GapMaxMs=$clock.max_gap_ms;GapsOver2T=$clock.gaps_over_2T;JitterP99Ms=$clock.jitter_p99_ms;JitterMaxMs=$clock.jitter_max_ms;P1RateErrorPPM=$clock1.rate_error_ppm;P1GapsOver2T=$clock1.gaps_over_2T;P1JitterP99Ms=$clock1.jitter_p99_ms;P05=$v.P05;T01P50=$delay.T01.p50_ms;T01P99=$delay.T01.p99_ms;T01Max=$delay.T01.max_ms;T12P50=$delay.T12.p50_ms;T12P99=$delay.T12.p99_ms;T12Max=$delay.T12.max_ms;T02P50=$delay.T02.p50_ms;T02P99=$delay.T02.p99_ms;T02Max=$delay.T02.max_ms;P06=$v.P06;ProcessCPUMs=$cpu;CPUOneCorePct=$cpuPct;ResourceSpanMs=$resourceSpan;PeakWSBytes=$ws;PeakPrivateBytes=$private;ExitCode=$rc;Reason=$failure.Trim();StartUTC=$start;EndUTC=(Get-Date).ToUniversalTime().ToString('o');Attempt=(Rel $experiment $attempt)
 }
 Atomic-Json (Join-Path $attempt 'Row.json') $row
 $manifest=Join-Path $attempt 'FileHashes.csv';New-Manifest $attempt $manifest @($manifest)
 Atomic-Json (Join-Path $attempt 'Complete.json') @{ID=$case.ID;ContractSHA256=$contractHash;ResultSHA256=(Hash (Join-Path $attempt 'Row.json'));ManifestSHA256=(Hash $manifest)}
 $done[$case.ID]=$row;Save-Matrix
 Write-Host "$($case.ID): $disposition"
}
function Prepare-Candidate {
 if(-not(Test-Path -LiteralPath $candidateOrigin)){
  if(Test-Path -LiteralPath $journal){throw 'Active recovery requires retained candidate receipt; do not rebuild'}
  $builder=Join-Path $work 'Build_A06_02_R3_Recovery.ps1'
  Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$Revision+"/docs/development/ASIO/Build_A06_02_R3_Recovery.ps1") -OutFile $builder
  if((& $git hash-object --no-filters $builder).Trim() -cne $buildBlob -or $LASTEXITCODE -ne 0){throw 'Candidate builder blob mismatch'}
  Checked (Join-Path $PSHOME 'powershell.exe') @('-NoProfile','-ExecutionPolicy','Bypass','-File',$builder,'-OutputDirectory',$candidateOrigin,'-Revision',$Revision) (Join-Path $work 'CandidateBuildConsole.log')
  $script:driverBuildPerformed=$true;$script:driverSigningPerformed=$true
 }
 $r=Read-Json (Join-Path $candidateOrigin 'SigningIdentity.json')
 $b=Read-Json (Join-Path $candidateOrigin 'BuildEvidence\BuildIdentity.json')
 $map=Join-Path $candidateOrigin 'BuildEvidence\SourceBlobs.csv'
 if($r.CandidateDriver -cne $sourceSha -or $b.CandidateDriver -cne $sourceSha -or $r.BaseDriver -cne '6475d34a3c3593d9eb542b81e4524b871b5d2473' -or $b.TesterSourceBlob -cne $testerBlob -or $b.ContractMinimumHns -ne 5000 -or -not $r.SignedImageEquivalent -or $r.SignerThumbprint -ine $thumb -or $r.BuildIdentitySHA256 -cne (Hash (Join-Path $candidateOrigin 'BuildEvidence\BuildIdentity.json')) -or $r.SourceMapSHA256 -cne (Hash $map) -or $r.UnsignedSysSHA256 -cne $b.UnsignedSysSHA256){throw 'Candidate build/sign identity mismatch'}
 $rows=@(Import-Csv -LiteralPath $map)
 $changed=@($rows|Where-Object {$_.Frozen -cne $_.Candidate})
 if($rows.Count -ne 45 -or $changed.Count -ne 4){throw 'Candidate source map mismatch'}
 $expected=@{
  'product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp'=@('21a437454cc97bc8405aa6264059e49ddc1a4a39','67f67cb4dbde323d6c5c1be4756b08684fa4d185')
  'product/e02/audio/Acx/Samples/Common/StreamEngine.cpp'=@('bd72b9ebe0878fad370aeb93d49c878043ea219e','4e299573b4d3d236e6e4fb155d8b762bf5cf73c1')
  'product/e02/audio/Acx/Samples/Common/StreamEngine.h'=@('7f2660379b429da658ee73b9bce802a7f0b3b459','4227a93e7b68dfe1a148503f61336f2050895d2e')
  'product/e02/audio/Acx/Samples/Common/PcmDelivery.h'=@('5b81f8cafc02fbb7244aa1f33531b1072475bd03','42530d8ca067afc8ee1957d6b11897cc3098bc24')
 }
 foreach($row in $changed){if(-not $expected.ContainsKey($row.Path) -or $row.Frozen -cne $expected[$row.Path][0] -or $row.Candidate -cne $expected[$row.Path][1]){throw 'Candidate source map mismatch'}}
 $device=@($rows|Where-Object {$_.Path -ceq 'product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp'})
 if($device.Count -ne 1 -or $device[0].Candidate -cne '91a163c4d37f371c59577fb5e1cc4146e258f5e6' -or $device[0].Frozen -cne $device[0].Candidate){throw '0.5ms declaration changed'}
 $script:newSys=Hash (Join-Path $candidateOrigin 'AudioCodec.sys')
 $script:newInfHash=Hash (Join-Path $candidateOrigin 'AudioCodec.inf')
 $script:newCatHash=Hash (Join-Path $candidateOrigin 'AudioCodec.cat')
 if($newSys -ceq $oldD3Sys -or $newSys -ceq $oldR1Sys -or $newSys -ceq $oldR2Sys -or $newSys -cne $r.SignedSysSHA256 -or $newInfHash -cne $r.InfSHA256 -or $newCatHash -cne $r.CatSHA256){throw 'Candidate signed package hash mismatch'}
}
function Build-Tester {
 if(Test-Path -LiteralPath $testerReceipt){
  $rec=Read-Json $testerReceipt
  if($rec.SourceBlob -cne $testerBlob){throw 'Existing tester source differs'}
  $script:exe=Safe-Join $experiment $rec.ExePath
  $script:testerHash=Hash $exe
  if($testerHash -cne $rec.ExeSHA256){throw 'Existing tester identity mismatch'}
  return
 }
 $files=@(
  @{Path='product/e02/tools/PcmA06ExclusiveMatrixTest.cpp';Blob=$testerBlob;Revision=$Revision},
  @{Path='product/e02/consumer/PcmClient.h';Blob='8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed';Revision=$authority},
  @{Path='product/e02/audio/Acx/Samples/Shared/PcmContract.h';Blob='4635c4f17110a094595bc2a0a93dab2aa759f5d4';Revision=$authority}
 )
 foreach($f in $files){
  $dest=Join-Path (Join-Path $work 'Source') $f.Path
  $null=New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force
  Invoke-WebRequest -UseBasicParsing -Uri ("https://raw.githubusercontent.com/jjh212/SoundDevice/"+$f.Revision+"/"+$f.Path) -OutFile $dest
  if((& $git hash-object --no-filters $dest).Trim() -cne $f.Blob -or $LASTEXITCODE -ne 0){throw 'Tester source blob mismatch'}
 }
 Atomic-Csv (Join-Path $work 'TesterSourceBlobs.csv') @($files|ForEach-Object {[pscustomobject]$_})
 # R2 corrected tester source is byte-identical; reuse the actual verified EXE.
 $priorReceipt=Join-Path $priorMatrix 'TesterContract.json'
 if(Test-Path -LiteralPath $priorReceipt){
  $pr=Read-Json $priorReceipt
  $prev=Safe-Join $priorMatrix $pr.ExePath
  if($pr.SourceBlob -cne $testerBlob -or $pr.ExeSHA256 -cne '7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B' -or (Hash $prev) -cne $pr.ExeSHA256){throw 'Previous tester identity mismatch'}
  $script:exe=Join-Path $work 'PcmA06ExclusiveMatrixTest.exe'
  Copy-Item -LiteralPath $prev -Destination $exe
  $script:testerHash=Hash $exe
  if($testerHash -cne $pr.ExeSHA256){throw 'Copied tester identity mismatch'}
  Atomic-Json $testerReceipt @{Source=$pr.Source;SourceBlob=$testerBlob;ExePath=(Rel $experiment $exe);ExeSHA256=$testerHash;Reused=$true;PreviousReceiptSHA256=(Hash $priorReceipt)}
  return
 }
 $vswhere=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
 $vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath|Select-Object -First 1
 if(-not $vs){throw 'Existing VS x64 unavailable'}
 $devcmd=Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
 $vcVersion=(Get-Content -LiteralPath (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt') -Raw).Trim()
 $batch=@"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64 -vcvars_ver=$vcVersion
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE "Source\product\e02\tools\PcmA06ExclusiveMatrixTest.cpp" /Fe:PcmA06ExclusiveMatrixTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib psapi.lib
exit /b %errorlevel%
"@
 [IO.File]::WriteAllText((Join-Path $work 'BuildMatrix.cmd'),$batch,[Text.Encoding]::Default)
 Push-Location $work
 try{Checked $env:ComSpec @('/d','/c','BuildMatrix.cmd') (Join-Path $work 'BuildMatrix.log')}finally{Pop-Location}
 $script:exe=Join-Path $work 'PcmA06ExclusiveMatrixTest.exe'
 $script:testerHash=Hash $exe
 Atomic-Json $testerReceipt @{Source=$Revision;SourceBlob=$testerBlob;ExePath=(Rel $experiment $exe);ExeSHA256=$testerHash;BuildLogSHA256=(Hash (Join-Path $work 'BuildMatrix.log'));VCVersion=$vcVersion}
}
function Archive-Evidence {
 $seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe'
 if(-not(Test-Path -LiteralPath $seven)){throw 'Native 7-Zip unavailable; raw evidence retained'}
 $base=$experiment+'_'+$stamp
 foreach($kind in @('Full','Review')){
  $out=$base+'_'+$kind+'.7z'
  $args7=@('a','-t7z','-mx=1','-v400m')
  if($kind -eq 'Review'){$args7+=@('-xr!P0.bin','-xr!P2.bin','-xr!P1.etl','-xr!*.exe','-xr!*.obj','-xr!*.sys','-xr!*.cat','-xr!*.inf')}
  $args7+=@($out,$experiment)
  Checked $seven $args7 ($out+'.create.log')
  $first=$out+'.001'
  if(-not(Test-Path -LiteralPath $first)){throw 'Native split archive missing'}
  Checked $seven @('t',$first) ($out+'.test.log')
  $parts=@(Get-ChildItem -LiteralPath $archiveParent -File -Filter ((Split-Path -Leaf $out)+'.*')|Where-Object {$_.Name -match '\.7z\.\d{3,}$'}|Sort-Object Name)
  $lines=@(foreach($p in $parts){"$(Hash $p.FullName)  $($p.Name)"})
  Atomic-Text ($out+'.SHA256.txt') ($lines -join [Environment]::NewLine)
  foreach($p in $parts){Write-Host "SEND=$($p.FullName)"}
  Write-Host "SEND=$out.SHA256.txt"
 }
 $script:archiveState='COMPLETE'
}
try{
 if($matrix.Count -ne 8 -or @($matrix.ID|Sort-Object -Unique).Count -ne 8){throw 'Matrix invalid'}
 Atomic-Csv (Join-Path $work 'PlannedCases.csv') $matrix
 Atomic-Json (Join-Path $work 'Prior1msReference.json') @{Source='05fd22f02a3ed4922431f785ab950bbd4ac005dc';FieldReport='9043a2a867f8bdb7547b0c03b3f4c3d9795dba62';SignedSYS=$oldD3Sys;DeclaredBaseRawDefaultHns=10000;ObservedMinimumHns=10204;ObservedDefaultHns=100000;H32Rejected=8;SuccessfulOtherConditions=24;ReusedHistoricalEvidence=$true}
 Atomic-Json (Join-Path $work 'PriorR1Reference.json') @{Source='6475d34a3c3593d9eb542b81e4524b871b5d2473';FieldReport='5d6bce610859fcc827e75e32d6f4d90038fb7195';SignedSYS=$oldR1Sys;ObservedMinimumHns=5215;H32Negotiated=8;P01Pass=0;B13=7;B11=1;ObservedSeconds=3.1844803;ReusedHistoricalEvidence=$true}
 Atomic-Json (Join-Path $work 'PriorR2Reference.json') @{Source='e471fb33d4cd9d77b51be678df707304a250c2db';FieldReport='69fde9a6e4b222e53983cb356324f9bb220489c4';SignedSYS=$oldR2Sys;ObservedMinimumHns=5215;H32Negotiated=8;P01Pass=3;B13=3;B11=2;ObservedSeconds=182.6119764;P2RatePercentMin=64.0422;P2RatePercentMax=65.1837;ReusedHistoricalEvidence=$true}
 Prepare-Candidate
 if(Test-Path -LiteralPath $contractFile){
  $existing=Read-Json $contractFile
  if($existing.TesterBlob -cne $testerBlob -or $existing.DriverSYS -cne $newSys -or $existing.Authority -cne $authority -or $existing.DriverSource -cne $sourceSha -or $existing.ContractMinimumHns -ne 5000){throw 'Existing matrix contract differs'}
  $contractHash=Hash $contractFile
  Read-Completed;Save-Matrix
 }
 if($done.Count -lt 8 -or (Test-Path -LiteralPath $journal)){
  Build-Tester
  if(-not(Test-Path -LiteralPath $contractFile)){
   Atomic-Json $contractFile ([ordered]@{Authority=$authority;DriverSource=$sourceSha;ContractMinimumHns=5000;DriverSYS=$newSys;DriverINF=$newInfHash;DriverCAT=$newCatHash;TesterBlob=$testerBlob;TesterSHA256=$testerHash;Mode='exclusive/event';Format='PCM32 stereo integer';Seconds=30;LoadThreads=0;Matrix=$matrix})
   $contractHash=Hash $contractFile
  }elseif($existing.TesterSHA256 -cne $testerHash){throw 'Tester identity differs from matrix contract'}
  $kits=Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Windows Kits\10'
  $sign=Join-Path $kits 'bin\10.0.28000.0\x64\signtool.exe'
  $devcon=Join-Path $kits 'Tools\10.0.28000.0\x64\devcon.exe'
  foreach($p in @($sign,$devcon)){if(-not(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Existing WDK tool unavailable'}}
  $cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$thumb"
  if((Get-Date) -lt $cert.NotBefore -or (Get-Date) -ge $cert.NotAfter -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\Root\$thumb") -or -not(Test-Path -LiteralPath "Cert:\LocalMachine\TrustedPublisher\$thumb")){throw 'Existing lab signer/trust unavailable'}
  $boot=& bcdedit.exe /enum '{current}'
  if($LASTEXITCODE -ne 0 -or -not($boot|Select-String 'testsigning\s+Yes')){throw 'Existing test-signing not confirmed'}
  # Existing unfinished driver updates are actual safety blockers, not per-run approval locks.
  foreach($labRoot in @($root,'D:\SoundDeviceLab')){
   if(Test-Path -LiteralPath $labRoot){
    foreach($d in Get-ChildItem -LiteralPath $labRoot -Directory){
     $other=Join-Path $d.FullName 'ActiveRecovery.json'
     if($other -ine $journal -and (Test-Path -LiteralPath $other)){throw "Unrecovered driver-update journal: $other"}
    }
   }
  }
  $instance=OneAdapter
  $package=Join-Path $work 'D3Package';$rollbackCopy=Join-Path $work 'Rollback'
  CopyExactPackage $candidateOrigin $package @($newSys,$newInfHash,$newCatHash)
  CopyExactPackage $rollbackOrigin $rollbackCopy @($restoreSys,$restoreInf,$restoreCat)
  $recoveryExe=Join-Path $work 'RecoveryStep04Test.exe'
  Copy-Item -LiteralPath (Join-Path $priorRun 'RecoveryStep04Test.exe') -Destination $recoveryExe
  if((Hash $recoveryExe) -cne $recoveryTesterHash){throw 'Recovery tester identity mismatch'}
  foreach($pkg in @($package,$rollbackCopy)){
   $tag=if($pkg -eq $package){'D3'}else{'Rollback'}
   PackageVerify $pkg $tag
   foreach($ext in @('sys','cat')){
    $sig=Get-AuthenticodeSignature -LiteralPath (Join-Path $pkg ('AudioCodec.'+$ext))
    if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Thumbprint -ine $thumb -or (Get-Date) -ge $sig.SignerCertificate.NotAfter){throw "Package signer mismatch: $tag/$ext"}
   }
  }
  $staged=@(Get-WindowsDriver -Online -All|Where-Object {$_.Driver -match '^oem[0-9]+\.inf$' -and $_.OriginalFileName -and (Split-Path -Leaf $_.OriginalFileName) -ieq 'AudioCodec.inf' -and (Test-Path -LiteralPath $_.OriginalFileName -PathType Leaf) -and (Hash $_.OriginalFileName) -ieq $restoreInf})
  if($staged.Count -ne 1){throw 'Unique exact staged rollback not found'}
  $stagedInf=[string]$staged[0].Driver;$stagedDir=Split-Path -Parent $staged[0].OriginalFileName
  Initialize-RoleQuery;Initialize-D3Query;Initialize-PacketContractQuery;Assert-StagedRollback
  $ready=$true
  if(Test-Path -LiteralPath $journal){Recover-Active}
  Assert-Binding $restoreSys $restoreInf $restoreCat 'InitialRollback'
  Atomic-Json (Join-Path $work 'Environment.json') @{OSBuild=(Get-CimInstance Win32_OperatingSystem).BuildNumber;CPU=@(Get-CimInstance Win32_Processor|Select-Object Name,NumberOfCores,NumberOfLogicalProcessors);PowerPlan=(& powercfg.exe /getactivescheme|Out-String).Trim();ExternalLoad='record only';DriverBuild=$driverBuildPerformed;DriverSigning=$driverSigningPerformed;ContractMinimumHns=5000;RunnerBlob=$ExpectedRunnerBlob}
  [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY','NORMAL','Process')
  if($done.Count -lt 8){
   $drive=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($experiment))
   if($drive.AvailableFreeSpace -lt 4GB){throw '4 GiB evidence space required; prior completed cases retained'}
   Assert-NoLiveTester
   Install-ForTrials
   Wait-D3Idle 'BeforeMatrix'
   foreach($c in $matrix){
    if($done.ContainsKey($c.ID)){continue}
    Invoke-MatrixCase $c
    # Each host process has exited. Confirm no retained D3 activation before the next condition.
    try{Wait-D3Idle $c.ID}catch{
     Assert-NoLiveTester
     # Retain actual failure and restore original known package before attempting remaining conditions.
     Atomic-Text (Join-Path $work ($c.ID+'_RecoveryTrigger.txt')) $_.Exception.Message
     Recover-Active
     if($done.Count -lt 8){Install-ForTrials;Wait-D3Idle ($c.ID+'_Reinstalled')}
    }
   }
  }
 }
 $phase='MEASUREMENT_FINISHED';$code=0
}catch{$err=$_.Exception.Message;Write-Warning $err;$code=2}
finally{
 if($ready -and -not $recoveryInProgress -and (Test-Path -LiteralPath $journal)){
  try{Recover-Active}catch{$code=2;$recovery='HOLD';$err=$_.Exception.Message;Write-Warning "RECOVERY_HOLD: $err"}
 }
 if(Test-Path -LiteralPath $journal){$code=2;$recovery='HOLD'}
 [Environment]::SetEnvironmentVariable('SDPCM_R61_RECEIVER_PRIORITY',$oldPriority,'Process')
 try{
  if($contractHash -or -not(Test-Path -LiteralPath (Join-Path $experiment 'Matrix8.csv'))){Save-Matrix}
  Atomic-Json (Join-Path $work 'RunStatus.json') @{Authority=$authority;Phase=$phase;ExitCode=$code;Finalized=$done.Count;Planned=8;DriverSYS=$newSys;DriverSource=$sourceSha;TesterSHA256=$testerHash;RunnerBlob=$ExpectedRunnerBlob;DriverBuildPerformed=$driverBuildPerformed;DriverSigningPerformed=$driverSigningPerformed;ContractMinimumHns=5000;Recovery=$recovery;ActiveRecoveryJournal=(Test-Path -LiteralPath $journal);Error=$err}
  if(-not(Test-Path -LiteralPath $journal)){Archive-Evidence}else{Write-Warning "Raw evidence retained at $experiment; recover before archiving"}
 }catch{$archiveState='TRANSFER_HOLD';$code=2;Write-Warning $_.Exception.Message}
 $runLock.Dispose()
 Write-Host "A06_02_R3_EXIT=$code FINALIZED=$($done.Count)/8 RECOVERY=$recovery ARCHIVE=$archiveState ROOT=$experiment"
}
exit $code
