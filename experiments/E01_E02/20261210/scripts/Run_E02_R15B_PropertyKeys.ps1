# R15-B: read-only E02 interface property inspection. No driver or registry changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$lab = (Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim()
if ((Split-Path $lab -Leaf) -ne 'E01_E02_1ms_20261210-035959') { throw 'Unexpected package pointer' }
$instance = 'ROOT\MEDIA\0002'
$device = Get-PnpDevice -InstanceId $instance -PresentOnly
$ids = (Get-PnpDeviceProperty -InstanceId $instance -KeyName 'DEVPKEY_Device_HardwareIds').Data
if ($device.Status -ne 'OK' -or $ids -notcontains 'ROOT\AudioCodec') { throw 'E02 device not confirmed' }
$run = Join-Path $lab ("PCM_R15B_PropertyKeys_" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run | Out-Null
Write-Host "RESULT_FOLDER=$run"
$drv = Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'"
if (-not $drv -or $drv.State -ne 'Running') { throw 'E02 service not running' }
$p = $drv.PathName.Trim('"')
if ($p -match '^\\SystemRoot\\') { $p = Join-Path $env:SystemRoot $p.Substring(12) }
elseif ($p -match '^\\\?\?\\') { $p = $p.Substring(4) }
elseif ($p -match '^system32\\') { $p = Join-Path $env:SystemRoot $p }
$hash = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
Write-Host "INSTALLED_SHA256=$hash"
if ($hash -ne 'E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C') { throw 'Unexpected installed driver file' }
$sdk = "${env:ProgramFiles(x86)}\Windows Kits\10\Include\10.0.28000.0"
$header = Join-Path $sdk 'shared\ksmedia.h'
if (Test-Path -LiteralPath $header) {
    Select-String -LiteralPath $header -Pattern 'DEVPKEY_KsAudio_PacketSize_Constraints|typedef struct _KSAUDIO_PACKETSIZE_CONSTRAINTS|typedef struct _KSAUDIO_PACKETSIZE_SIGNALPROCESSINGMODE_CONSTRAINT' -Context 0,9 | ForEach-Object {
        "LINE=$($_.LineNumber) $($_.Line)"
        $_.Context.PostContext
    } | Set-Content -LiteralPath (Join-Path $run 'SdkDefinitions.txt') -Encoding UTF8
} else { 'WDK_HEADER_NOT_FOUND' | Set-Content -LiteralPath (Join-Path $run 'SdkDefinitions.txt') -Encoding UTF8 }
Get-Content -LiteralPath (Join-Path $run 'SdkDefinitions.txt')
$source = @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class SdR15B {
    [StructLayout(LayoutKind.Sequential)]
    public struct Key { public Guid fmtid; public uint pid; }
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_List_SizeW(out uint len, ref Guid cls, string id, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_ListW(ref Guid cls, string id, [Out] char[] buf, uint len, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_Property_KeysW(string link, [Out] Key[] keys, ref uint count, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_PropertyW(string link, ref Key key, out uint type, [Out] byte[] buf, ref uint len, uint flags);
    static string[] Links(Guid cls,string id,uint flags) {
        for(int attempt=0;attempt<3;attempt++){
            uint len,rc=CM_Get_Device_Interface_List_SizeW(out len,ref cls,id,flags);
            if(rc!=0)throw new Exception("LIST_SIZE_CR=0x"+rc.ToString("X"));
            if(len==0||len>1048576)throw new Exception("Invalid interface list length");
            char[] chars=new char[len];
            rc=CM_Get_Device_Interface_ListW(ref cls,id,chars,len,flags);
            if(rc==0)return new string(chars).Split(new char[]{'\0'},StringSplitOptions.RemoveEmptyEntries);
            if(rc!=0x1A)throw new Exception("LIST_CR=0x"+rc.ToString("X"));
        }
        throw new Exception("Interface list changed repeatedly");
    }
    static string KeyText(Key k){return k.fmtid.ToString("B")+","+k.pid;}
    static void ReadValue(List<string> o,string link,Key k,bool v2){
        uint size=0,type=0;
        uint rc=CM_Get_Device_Interface_PropertyW(link,ref k,out type,null,ref size,0);
        o.Add("TARGET_KEY="+KeyText(k)+" SIZE_CR=0x"+rc.ToString("X")+" SIZE="+size);
        if(size==0||size>65536)return;
        byte[] data=new byte[size];
        rc=CM_Get_Device_Interface_PropertyW(link,ref k,out type,data,ref size,0);
        o.Add("VALUE_CR=0x"+rc.ToString("X")+" TYPE=0x"+type.ToString("X")+" BYTES="+size);
        if(rc!=0||size>data.Length)return;
        o.Add("RAW_HEX="+BitConverter.ToString(data,0,(int)size).Replace("-",""));
        if(type==0x1003 && size>=16){
            o.Add("MIN_PACKET_PERIOD_100NS="+BitConverter.ToUInt32(data,0));
            o.Add("FILE_ALIGNMENT="+BitConverter.ToUInt32(data,4));
            o.Add((v2?"MAX_PACKET_BYTES=":"RESERVED=")+BitConverter.ToUInt32(data,8));
            o.Add("MODE_CONSTRAINT_COUNT="+BitConverter.ToUInt32(data,12));
        }else o.Add("STRUCTURE_DECODE=HOLD");
    }
    public static string[] Read(string id){
        List<string> o=new List<string>();
        Guid[] classes={new Guid("6994ad04-93ef-11d0-a3cc-00a0c9223196"),new Guid("65e8773e-8f56-11d0-a3b9-00a0c9223196"),new Guid("65e8773d-8f56-11d0-a3b9-00a0c9223196")};
        string[] names={"AUDIO","RENDER","CAPTURE"};
        Key legacy=new Key();legacy.fmtid=new Guid("13e004d6-b066-43bd-913b-a415cd13da87");legacy.pid=2;
        Key v2=new Key();v2.fmtid=new Guid("9404f781-7191-409b-8b0b-80bf0c22629a");v2.pid=2;
        for(int i=0;i<classes.Length;i++){
            string[] links=Links(classes[i],id,1);
            HashSet<string> active=new HashSet<string>(Links(classes[i],id,0),StringComparer.OrdinalIgnoreCase);
            o.Add("CATEGORY="+names[i]+" ALL="+links.Length+" PRESENT="+active.Count);
            foreach(string link in links){
                o.Add("INTERFACE="+link+" PRESENT="+active.Contains(link));
                uint count=0,rc=CM_Get_Device_Interface_Property_KeysW(link,null,ref count,0);
                o.Add("KEY_COUNT_CR=0x"+rc.ToString("X")+" COUNT="+count);
                if(count>0 && count<=4096){
                    Key[] keys=new Key[count];
                    rc=CM_Get_Device_Interface_Property_KeysW(link,keys,ref count,0);
                    o.Add("KEY_LIST_CR=0x"+rc.ToString("X")+" COUNT="+count);
                    if(rc==0 && count<=keys.Length)for(int j=0;j<count;j++)o.Add("KEY="+KeyText(keys[j]));
                }
                ReadValue(o,link,legacy,false);
                ReadValue(o,link,v2,true);
            }
        }
        return o.ToArray();
    }
}
'@
$source | Set-Content -LiteralPath (Join-Path $run 'PropertyReader.cs') -Encoding UTF8
Add-Type -TypeDefinition $source -Language CSharp
@("INSTANCE=$instance","INSTALLED_SHA256=$hash") + [SdR15B]::Read($instance) | Tee-Object -FilePath (Join-Path $run 'PropertyKeys.txt')
Write-Host "RESULT_FOLDER=$run"
Write-Host 'R15B: CURRENT_1MS_READ_ONLY. No installation, restart, registry edits or audio test.'
Get-ChildItem -LiteralPath $run -File | ForEach-Object {
    [pscustomobject]@{Name=$_.Name;Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
} | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $run 'FileHashes.csv')
Get-Content -LiteralPath (Join-Path $run 'FileHashes.csv')
