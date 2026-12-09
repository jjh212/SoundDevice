# R15-A: read-only E02 interface property inspection. No driver or registry changes.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$lab = (Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim()
if ((Split-Path $lab -Leaf) -ne 'E01_E02_1ms_20261210-035959') { throw 'Unexpected package pointer' }
$instance = 'ROOT\MEDIA\0002'
$device = Get-PnpDevice -InstanceId $instance -PresentOnly
$ids = (Get-PnpDeviceProperty -InstanceId $instance -KeyName 'DEVPKEY_Device_HardwareIds').Data
if ($device.Status -ne 'OK' -or $ids -notcontains 'ROOT\AudioCodec') { throw 'E02 device not confirmed' }
$run = Join-Path $lab ("PCM_R15A_PropertyRead_" + (Get-Date -Format yyyyMMdd-HHmmss))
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
$source = @'
using System;
using System.Text;
using System.Runtime.InteropServices;
using System.Collections.Generic;
public static class SdR15A {
    [StructLayout(LayoutKind.Sequential)]
    public struct Key { public Guid fmtid; public uint pid; }
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_List_SizeW(out uint len, ref Guid cls, string id, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_ListW(ref Guid cls, string id, [Out] char[] buf, uint len, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_PropertyW(string link, ref Key key, out uint type, [Out] byte[] buf, ref uint len, uint flags);
    public static string[] Read(string id) {
        Guid cls = new Guid("6994ad04-93ef-11d0-a3cc-00a0c9223196");
        List<string> output = new List<string>();
        uint len, rc; char[] chars = null;
        for(int n=0;n<3;n++){
            rc=CM_Get_Device_Interface_List_SizeW(out len,ref cls,id,0);
            if(rc!=0)throw new Exception("LIST_SIZE_CR=0x"+rc.ToString("X"));
            chars=new char[len];
            rc=CM_Get_Device_Interface_ListW(ref cls,id,chars,len,0);
            if(rc==0)break;
            chars=null;
            if(n==2)throw new Exception("LIST_CR=0x"+rc.ToString("X"));
        }
        if(chars==null)throw new Exception("Interface enumeration failed");
        string[] links=new string(chars).Split(new char[]{'\0'},StringSplitOptions.RemoveEmptyEntries);
        output.Add("KSCATEGORY_AUDIO_PRESENT_COUNT="+links.Length);
        Key key=new Key();key.fmtid=new Guid("9404f781-7191-409b-8b0b-80bf0c22629a");key.pid=2;
        for(int i=0;i<links.Length;i++){
            output.Add("INTERFACE["+i+"]="+links[i]);
            uint size=0,type=0;
            rc=CM_Get_Device_Interface_PropertyW(links[i],ref key,out type,null,ref size,0);
            output.Add("SIZE_QUERY_CR=0x"+rc.ToString("X")+" SIZE="+size);
            if(size==0||size>65536){output.Add("PROPERTY_READ=NO_DATA_OR_UNAVAILABLE");continue;}
            byte[] data=new byte[size];
            rc=CM_Get_Device_Interface_PropertyW(links[i],ref key,out type,data,ref size,0);
            output.Add("PROPERTY_READ_CR=0x"+rc.ToString("X")+" TYPE=0x"+type.ToString("X")+" BYTES="+size);
            if(rc!=0||size>data.Length)continue;
            output.Add("RAW_HEX="+BitConverter.ToString(data,0,(int)size).Replace("-",""));
            if(type==0x1003 && size>=16){
                output.Add("MIN_PACKET_PERIOD_100NS="+BitConverter.ToUInt32(data,0));
                output.Add("FILE_ALIGNMENT="+BitConverter.ToUInt32(data,4));
                output.Add("MAX_PACKET_BYTES="+BitConverter.ToUInt32(data,8));
                output.Add("MODE_CONSTRAINT_COUNT="+BitConverter.ToUInt32(data,12));
            }else output.Add("STRUCTURE_DECODE=HOLD");
        }
        return output.ToArray();
    }
}
'@
$source | Set-Content -LiteralPath (Join-Path $run 'PropertyReader.cs') -Encoding UTF8
Add-Type -TypeDefinition $source -Language CSharp
@("INSTANCE=$instance","INSTALLED_SHA256=$hash","PROPERTY_KEY={9404f781-7191-409b-8b0b-80bf0c22629a},2") + [SdR15A]::Read($instance) | Tee-Object -FilePath (Join-Path $run 'PropertyRead.txt')
Write-Host "RESULT_FOLDER=$run"
Write-Host 'R15A: CURRENT_1MS_READ_ONLY. No installation, restart, registry edits or audio test.'
