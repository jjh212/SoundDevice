# R16 original contract negotiation and conditional R17 reference / 원래 계약 확인 및 조건부 기준 측정.
# Reuses R15-C transaction and R15 measurement without changing the driver source.
$ErrorActionPreference = 'Stop'
$root = "$env:USERPROFILE\Downloads\SoundDeviceLab"
$lab = (Get-Content "$root\E01_E02_Latest.txt" -Raw).Trim()
if (-not (Test-Path "$lab\E02\AudioCodec.sys")) { throw 'E02 instrumented package not found' }
$drv = Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'"
if (-not $drv -or $drv.State -ne 'Running') { throw 'Expected E02 service running; no changes made' }
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run from administrator PowerShell' }
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
if (-not $vs) { throw 'Visual C++ installation not found' }
$devcmd = Join-Path $vs 'Common7\Tools\VsDevCmd.bat'
if (-not (Test-Path $devcmd)) { throw 'VsDevCmd not found' }
if ((Split-Path $lab -Leaf) -ne "E01_E02_1ms_20261210-035959") { throw "Expected installed 1ms experiment package pointer; no changes made" }
$run = Join-Path $lab ("PCM_R16_3ms_contract_" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $run | Out-Null
Write-Host "RESULT_FOLDER=$run"
$packageHash = (Get-FileHash -Algorithm SHA256 -LiteralPath "$lab\E02\AudioCodec.sys").Hash
$driverPath = $drv.PathName.Trim('"')
if ($driverPath -match '^\\SystemRoot\\') { $driverPath = Join-Path $env:SystemRoot $driverPath.Substring(12) }
elseif ($driverPath -match '^\\\?\?\\') { $driverPath = $driverPath.Substring(4) }
elseif ($driverPath -match '^system32\\') { $driverPath = Join-Path $env:SystemRoot $driverPath }
$installedHash = $null
if (Test-Path -LiteralPath $driverPath -PathType Leaf) { $installedHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $driverPath).Hash }
$identity = if (-not $installedHash) { 'UNVERIFIED' } elseif ($installedHash -eq $packageHash) { 'FILE_HASH_MATCH' } else { 'FILE_HASH_MISMATCH' }
[pscustomobject]@{PackageSHA256=$packageHash; InstalledFileSHA256=$installedHash; Identity=$identity; ServiceState=$drv.State} | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $run 'DriverIdentity.csv')
Write-Host "DRIVER_FILE_IDENTITY=$identity PACKAGE_SHA256=$packageHash INSTALLED_FILE_SHA256=$installedHash"
if ($identity -ne 'FILE_HASH_MATCH' -or $packageHash -ne 'E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C') { throw 'R14 baseline file identity not confirmed; no test or driver changes made' }
$original = "$root\E01_E02_Acquisition_20261210-032631\E02"
$current = "$lab\E02"
$devcon = "${env:ProgramFiles(x86)}\Windows Kits\10\Tools\10.0.28000.0\x64\devcon.exe"
if (-not (Test-Path -LiteralPath $devcon -PathType Leaf)) { throw 'DevCon unavailable' }
foreach ($dir in @($original,$current)) { foreach ($ext in @('inf','sys','cat')) { if (-not (Test-Path -LiteralPath (Join-Path $dir "AudioCodec.$ext") -PathType Leaf)) { throw "Existing signed package incomplete: $ext" } } }
$instance = 'ROOT\MEDIA\0002'
$device = Get-PnpDevice -InstanceId $instance -PresentOnly
$ids = (Get-PnpDeviceProperty -InstanceId $instance -KeyName 'DEVPKEY_Device_HardwareIds').Data
if ($device.Status -ne 'OK' -or $ids -notcontains 'ROOT\AudioCodec') { throw 'E02 device identity/status mismatch' }
$matchingDevices = @(Get-PnpDevice -PresentOnly -Class MEDIA | Where-Object { try { (Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction Stop).Data -contains 'ROOT\AudioCodec' } catch { $false } })
if ($matchingDevices.Count -ne 1 -or $matchingDevices[0].InstanceId -ne $instance) { throw 'E02 package update target is not unique' }
$originalHash = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $original 'AudioCodec.sys')).Hash
if ($originalHash -ne 'A99BCFAD733ECA9FEFA7CD7A1DBC5E1BBCF72FE2EFF0A6E3B7E11E802FC308B9') { throw 'Original R03 package SHA differs; no changes made' }
function Confirm-E02File([string]$expected,[string]$phase) {
    $d = Get-CimInstance Win32_SystemDriver -Filter "Name='AudioCodec'"
    if (-not $d -or $d.State -ne 'Running') { throw "E02 service not running: $phase" }
    $p = $d.PathName.Trim('"')
    if ($p -match '^\\SystemRoot\\') { $p = Join-Path $env:SystemRoot $p.Substring(12) }
    elseif ($p -match '^\\\?\?\\') { $p = $p.Substring(4) }
    elseif ($p -match '^system32\\') { $p = Join-Path $env:SystemRoot $p }
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash
    [pscustomobject]@{Phase=$phase;ExpectedSHA256=$expected;InstalledFileSHA256=$actual;Match=($actual -eq $expected)} | Export-Csv -NoTypeInformation -Append -LiteralPath (Join-Path $run 'PackageSwitch.csv')
    Write-Host "R15_PACKAGE_PHASE=$phase EXPECTED=$expected ACTUAL=$actual"
    if ($actual -ne $expected) { throw "E02 installed file mismatch: $phase" }
}
function Switch-E02([string]$dir) {
    & $devcon update (Join-Path $dir 'AudioCodec.inf') 'ROOT\AudioCodec' | Tee-Object -FilePath (Join-Path $run 'PackageSwitch.log') -Append | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "E02 update failed or restart required: $LASTEXITCODE" }
    & $devcon status 'ROOT\AudioCodec' | Tee-Object -FilePath (Join-Path $run 'PackageSwitch.log') -Append | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'E02 status failed' }
    Start-Sleep -Seconds 3
}
foreach ($entry in @(@{Name='Original3ms';Dir=$original},@{Name='Current1ms';Dir=$current})) {
    foreach ($ext in @('inf','sys','cat')) {
        $p = Join-Path $entry.Dir "AudioCodec.$ext"
        [pscustomobject]@{Package=$entry.Name;Name="AudioCodec.$ext";Bytes=(Get-Item -LiteralPath $p).Length;SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash} | Export-Csv -NoTypeInformation -Append -LiteralPath (Join-Path $run 'PackageHashes.csv')
    }
}
# Read-only power-plan evidence; active scheme does not identify the Windows power-mode overlay.
$powerPlan = & powercfg.exe /getactivescheme
$powerExit = $LASTEXITCODE
@("DESIGNER_REPORTED_POWER_MODE=Optimal (not high performance)", "ACTIVE_SCHEME_QUERY_EXIT=$powerExit", $powerPlan) | Set-Content -LiteralPath (Join-Path $run 'PowerCondition.txt') -Encoding UTF8
Get-Content -LiteralPath (Join-Path $run 'PowerCondition.txt')
if ($powerExit -ne 0 -or ($powerPlan -join ' ') -notmatch '381b4222-f694-41f0-9685-ff5bb260df2e') { throw 'Balanced power plan not confirmed; no changes made' }
# Use only the exact property and interface identified in R15-B.
$interface = '\\?\ROOT#MEDIA#0002#{6994ad04-93ef-11d0-a3cc-00a0c9223196}\Speaker0'
$propertySource = @'
using System;
using System.Runtime.InteropServices;
public static class SdR15C {
    [StructLayout(LayoutKind.Sequential)]
    public struct Key { public Guid fmtid; public uint pid; }
    static Key Target(){Key k=new Key();k.fmtid=new Guid("9404f781-7191-409b-8b0b-80bf6ec229ae");k.pid=2;return k;}
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Get_Device_Interface_PropertyW(string link, ref Key key, out uint type, [Out] byte[] buf, ref uint len, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    static extern uint CM_Set_Device_Interface_PropertyW(string link, ref Key key, uint type, byte[] buf, uint len, uint flags);
    public static byte[] Read(string link){
        Key k=Target();uint size=0,type=0;
        uint rc=CM_Get_Device_Interface_PropertyW(link,ref k,out type,null,ref size,0);
        if(rc==0x25)return null;
        if(rc!=0x1A||size==0||size>4096)throw new Exception("Property size query CR=0x"+rc.ToString("X")+" size="+size);
        byte[] b=new byte[size];uint expected=size;
        rc=CM_Get_Device_Interface_PropertyW(link,ref k,out type,b,ref size,0);
        if(rc!=0||type!=0x1003||size!=expected)throw new Exception("Property read invalid CR=0x"+rc.ToString("X")+" type="+type);
        return b;
    }
    public static void Delete(string link){
        Key k=Target();uint rc=CM_Set_Device_Interface_PropertyW(link,ref k,0,null,0,0);
        if(rc!=0)throw new Exception("Property delete CR=0x"+rc.ToString("X"));
        if(Read(link)!=null)throw new Exception("Property still present after delete");
    }
    public static void Restore(string link,byte[] b){
        Key k=Target();uint rc=CM_Set_Device_Interface_PropertyW(link,ref k,0x1003,b,(uint)b.Length,0);
        if(rc!=0)throw new Exception("Property restore CR=0x"+rc.ToString("X"));
        if(!Equal(Read(link),b))throw new Exception("Restored property differs");
    }
    public static bool Equal(byte[] a,byte[] b){
        if(a==null||b==null)return a==b;
        if(a.Length!=b.Length)return false;
        for(int i=0;i<a.Length;i++)if(a[i]!=b[i])return false;
        return true;
    }
    public static bool IsR04(byte[] b){
        if(b==null||b.Length!=64)return false;
        if(BitConverter.ToUInt32(b,0)!=10000||BitConverter.ToUInt32(b,4)!=0||BitConverter.ToUInt32(b,8)!=0||BitConverter.ToUInt32(b,12)!=2)return false;
        byte[] raw=new Guid("9e90ea20-b493-4fd1-a1a8-7e1361a956cf").ToByteArray();
        byte[] def=new Guid("c18e2f7e-933d-4965-b7d1-1eef228d2af3").ToByteArray();
        for(int i=0;i<16;i++)if(b[16+i]!=raw[i]||b[40+i]!=def[i])return false;
        return BitConverter.ToUInt32(b,32)==0&&BitConverter.ToUInt32(b,36)==10000&&BitConverter.ToUInt32(b,56)==0&&BitConverter.ToUInt32(b,60)==10000;
    }
}
'@
$propertySource | Set-Content -LiteralPath (Join-Path $run 'PropertyTransaction.cs') -Encoding UTF8
Add-Type -TypeDefinition $propertySource -Language CSharp
[byte[]]$backup = [SdR15C]::Read($interface)
if (-not $backup) { throw 'Exact R04 property not found; no changes made' }
[IO.File]::WriteAllBytes((Join-Path $run 'R04_Property_Backup.bin'),$backup)
$backupHex = [BitConverter]::ToString($backup).Replace('-','')
Write-Host "R15C_PROPERTY_BACKUP_HEX=$backupHex"
"BACKUP_HEX=$backupHex" | Set-Content -LiteralPath (Join-Path $run 'PropertyTransaction.log') -Encoding UTF8
if (-not [SdR15C]::IsR04($backup)) { throw 'Property bytes differ from exact expected R04 structure; no changes made' }
function Restart-E02 {
    & $devcon restart '@ROOT\MEDIA\0002' | Tee-Object -FilePath (Join-Path $run 'PackageSwitch.log') -Append | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "E02 restart failed or reboot required: $LASTEXITCODE" }
    Start-Sleep -Seconds 3
}
$source = @'
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <initguid.h>
#include <functiondiscoverykeys_devpkey.h>
#include <wrl/client.h>
#include <mmreg.h>
#include <ks.h>
#include <ksmedia.h>
#include <evntrace.h>
#include <evntcons.h>
#include <avrt.h>
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include <stdexcept>
#include <cmath>
#include <cstdio>
#include <cwctype>
using Microsoft::WRL::ComPtr;
namespace fs = std::filesystem;
constexpr UINT32 FS=48000, ALIGN=4;
const GUID G1={0xd5014711,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x01}};
const GUID G2={0xd5014712,0x83f2,0x4c61,{0x92,0xa4,0x26,0x11,0x55,0x7a,0x10,0x02}};
const GUID PCM_GUID={1,0,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
static LONGLONG freq;
static LONGLONG qpc(){LARGE_INTEGER q; QueryPerformanceCounter(&q); return q.QuadPart;}
static double ms(LONGLONG t){return 1000.0*double(t)/double(freq);}
static void hr(HRESULT r,const char* op){if(FAILED(r)){char s[128];sprintf_s(s,"%s HRESULT=0x%08lX",op,(unsigned long)r);throw std::runtime_error(s);}}
static void win(ULONG r,const char* op){if(r!=ERROR_SUCCESS){char s[128];sprintf_s(s,"%s Win32=%lu",op,r);throw std::runtime_error(s);}}
struct Handle{HANDLE h=nullptr;~Handle(){if(h)CloseHandle(h);}};
struct Submit{UINT32 first,count;LONGLONG t;};
struct Head{uint64_t seq;int64_t qpc;uint32_t total,offset,bytes,flags;};
static_assert(sizeof(Head)==32,"header layout");
struct Native{Head h{};std::map<uint32_t,std::vector<BYTE>> chunks;std::vector<BYTE> bytes;};
struct Capture{GUID guid{};std::map<uint64_t,Native> ev;uint64_t malformed=0;};
static Capture* cap=nullptr;
static VOID WINAPI callback(PEVENT_RECORD e){
    if(!cap||!IsEqualGUID(e->EventHeader.ProviderId,cap->guid)||e->EventHeader.EventDescriptor.Id!=1)return;
    try {
        if(e->UserDataLength<sizeof(Head)){++cap->malformed;return;}
        Head h;memcpy(&h,e->UserData,sizeof(h));
        if(!h.seq||!h.total||!h.bytes||h.total>16*1024*1024u||h.offset>h.total||h.bytes>h.total-h.offset||e->UserDataLength!=sizeof(Head)+h.bytes){++cap->malformed;return;}
        auto& n=cap->ev[h.seq];
        if(n.h.seq && (n.h.qpc!=h.qpc||n.h.total!=h.total||n.h.flags!=h.flags)){++cap->malformed;return;}
        n.h=h;
        auto p=static_cast<const BYTE*>(e->UserData)+sizeof(Head);
        if(!n.chunks.emplace(h.offset,std::vector<BYTE>(p,p+h.bytes)).second)++cap->malformed;
    }catch(...){++cap->malformed;}
}
struct Trace{
    std::vector<BYTE> store;EVENT_TRACE_PROPERTIES* p;TRACEHANDLE h=0;std::wstring name,file;uint64_t lost=0;
    Trace(const GUID& guid,const fs::path& path):store(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t)),name(L"SoundDeviceLab_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(qpc())),file(path.wstring()){
        p=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(store.data());
        if(name.size()>=256||file.size()>=1792)throw std::runtime_error("trace path too long");
        p->Wnode.BufferSize=(ULONG)store.size();p->Wnode.Flags=WNODE_FLAG_TRACED_GUID;p->Wnode.ClientContext=1;
        p->BufferSize=256;p->MinimumBuffers=32;p->MaximumBuffers=128;p->FlushTimer=1;p->LogFileMode=EVENT_TRACE_FILE_MODE_SEQUENTIAL;
        p->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
        memcpy(store.data()+p->LogFileNameOffset,file.c_str(),(file.size()+1)*sizeof(wchar_t));
        win(StartTraceW(&h,name.c_str(),p),"StartTrace");
        ULONG rc=EnableTraceEx2(h,&guid,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr);
        if(rc){stop();win(rc,"EnableTraceEx2");}
    }
    void stop(){if(h){ULONG r=ControlTraceW(h,name.c_str(),p,EVENT_TRACE_CONTROL_STOP);h=0;lost=uint64_t(p->EventsLost)+p->LogBuffersLost+p->RealTimeBuffersLost;if(r!=ERROR_SUCCESS)lost+=1;}}
    ~Trace(){stop();}
};
static Capture readTrace(const GUID& guid,const fs::path& file){
    Capture c;c.guid=guid;EVENT_TRACE_LOGFILEW l{};std::wstring path=file.wstring();l.LogFileName=path.data();l.ProcessTraceMode=PROCESS_TRACE_MODE_EVENT_RECORD;l.EventRecordCallback=callback;
    TRACEHANDLE t=OpenTraceW(&l);if(t==INVALID_PROCESSTRACE_HANDLE)win(GetLastError(),"OpenTrace");
    cap=&c;ULONG r=ProcessTrace(&t,1,nullptr,nullptr);cap=nullptr;CloseTrace(t);win(r,"ProcessTrace");return c;
}
struct Stats{double min=0,p50=0,p95=0,p99=0,max=0;};
static Stats stats(std::vector<double> v){if(v.empty())return {};std::sort(v.begin(),v.end());auto p=[&](double x){return v[(size_t)std::ceil(x*double(v.size()-1))];};return {v.front(),p(.5),p(.95),p(.99),v.back()};}
static std::vector<uint32_t> toneData;
static uint32_t rawToken(UINT32 i,uint32_t seed){return ((i+1u)*0x9e3779b1u)^seed;}
static uint32_t token(UINT32 i,uint32_t seed){return toneData.empty()?rawToken(i,seed):toneData.at(i);}
static void makeTone(UINT32 count,uint32_t seed){
    toneData.assign(count,0);
    for(UINT32 i=0;i<8;++i)toneData[i]=rawToken(i,seed);
    // First 144 frames are synchronization preamble, not part of residual/pop metrics.
    // Two distinct smooth channels, 10ms raised-cosine start/end ramps.
    constexpr double pi=3.14159265358979323846;
    for(UINT32 i=144;i<count;++i){
        double t=double(i-144)/FS;
        double u=std::min(1.0,std::min(double(i-144),double(count-1-i))/480.0);
        double gain=0.5-0.5*std::cos(pi*u);
        int16_t l=(int16_t)std::lround(16384.0*gain*std::sin(2*pi*997.0*t));
        int16_t r=(int16_t)std::lround(16384.0*gain*std::sin(2*pi*1301.0*t));
        toneData[i]=uint32_t(uint16_t(l))|(uint32_t(uint16_t(r))<<16);
    }
}
static int channel(uint32_t x,int ch){uint32_t v=(x>>(ch*16))&0xffffu;return v>=32768?int(v)-65536:int(v);}
struct Result{
    bool pass=false;uint64_t expected=0,matched=0,missing=0,bad=0,outside=0,seqgaps=0,malformed=0,lost=0,flagged=0,events=0;double initial=0,actualPeriod=0;UINT32 buffer=0;Stats block,interval,latency,jitter;double intervalMean=0,intervalSD=0;uint64_t gapOver2Periods=0; uint64_t clockFrames=0; double clockElapsed=0,clockNominal=0,clockDrift=0,clockRate=0; uint64_t toneFrames=0,residualFrames=0,residualStepFrames=0,residualRuns=0; int residualPeak=0,residualStepPeak=0; std::string reason;
};
static Result analyze(Capture& c,const std::vector<Submit>& subs,UINT32 count,uint32_t seed,uint64_t lost,const fs::path& csv,double nominalMs){
    Result r;r.expected=count;r.lost=lost;r.malformed=c.malformed;
    struct Span{Native* n;uint64_t first,last;};std::vector<Span> spans;std::vector<uint32_t> data;data.reserve(count+FS*2);
    uint64_t lastSeq=0;for(auto& kv:c.ev){auto& n=kv.second;
        if(lastSeq&&kv.first!=lastSeq+1)r.seqgaps+=kv.first-lastSeq-1;lastSeq=kv.first;
        if(n.h.flags)++r.flagged;
        uint32_t off=0;bool good=true;n.bytes.reserve(n.h.total);
        for(auto& ck:n.chunks){if(ck.first!=off){good=false;break;}n.bytes.insert(n.bytes.end(),ck.second.begin(),ck.second.end());off+=(uint32_t)ck.second.size();}
        if(!good||off!=n.h.total||off%ALIGN){++r.malformed;continue;}
        uint64_t first=data.size();for(size_t j=0;j<n.bytes.size();j+=4){uint32_t x;memcpy(&x,n.bytes.data()+j,4);data.push_back(x);}
        spans.push_back({&n,first,data.size()});
    }
    r.events=spans.size();
    // Exact start marker is a sequence of eight full stereo frames; no internal trimming.
    size_t start=data.size();for(size_t i=0;i+8<=data.size();++i){bool same=true;for(UINT32 j=0;j<8;++j)if(data[i+j]!=token(j,seed)){same=false;break;}if(same){start=i;break;}}
    size_t end=start;uint64_t available=0;
    if(start<data.size()){
        available=std::min<uint64_t>(count,data.size()-start);end=start+available;
        for(uint64_t j=0;j<available;++j){if(data[start+j]==token((UINT32)j,seed))++r.matched;else ++r.bad;}
        if(!toneData.empty() && available>144){
            int prior[2]={0,0}; bool inRun=false;
            for(uint64_t j=144;j<available;++j){
                int err[2]={channel(data[start+j],0)-channel(toneData[j],0),channel(data[start+j],1)-channel(toneData[j],1)};
                bool nonzero=err[0]||err[1];
                ++r.toneFrames;
                if(nonzero){++r.residualFrames;if(!inRun)++r.residualRuns;}
                inRun=nonzero;
                for(int ch=0;ch<2;++ch)r.residualPeak=std::max(r.residualPeak,std::abs(err[ch]));
                if(j>144){
                    int step=std::max(std::abs(err[0]-prior[0]),std::abs(err[1]-prior[1]));
                    if(step)++r.residualStepFrames;
                    r.residualStepPeak=std::max(r.residualStepPeak,step);
                }
                prior[0]=err[0];prior[1]=err[1];
            }
        }
        r.missing=count-available;
        for(size_t j=0;j<start;++j)if(data[j])++r.outside;
        for(size_t j=end;j<data.size();++j)if(data[j])++r.outside;
    }else{r.missing=count;}
    std::vector<double> blocks,intervals,latencies;LONGLONG prev=0;size_t si=0;bool first=true;uint64_t unmatchedTiming=0; LONGLONG clockFirst=0,clockLast=0; UINT32 clockFirstFrame=0,clockLastFrame=0;
    std::ofstream f(csv);if(!f)throw std::runtime_error("cannot write event CSV");
    f<<"seq,qpc,native_frames,signal_frames,first_signal_frame,interval_ms,first_frame_submit_to_acquire_ms,flags\n"<<std::fixed<<std::setprecision(6);
    if(start<data.size())for(auto& s:spans){auto& n=*s.n;uint64_t a=std::max<uint64_t>(s.first,start),b=std::min<uint64_t>(s.last,end);if(a>=b)continue;
        UINT32 idx=(UINT32)(a-start);while(si<subs.size()&&uint64_t(subs[si].first)+subs[si].count<=idx)++si;
        double d=0,dt=0;bool valid=si<subs.size()&&subs[si].first<=idx&&n.h.qpc>=subs[si].t;
        if(valid){d=ms(n.h.qpc-subs[si].t);if(first){r.initial=d;first=false;}
            // Full matched-frame weighted T01, even if event crosses multiple submit packets.
            size_t k=si;uint64_t x=a-start,stop=b-start;
            while(x<stop&&k<subs.size()){
                auto& u=subs[k];if(x<u.first||n.h.qpc<u.t){++unmatchedTiming;break;}
                uint64_t next=std::min<uint64_t>(stop,uint64_t(u.first)+u.count);
                if(next<=x){++k;continue;}latencies.insert(latencies.end(),(size_t)(next-x),ms(n.h.qpc-u.t));x=next;++k;
            }
            if(x!=stop)++unmatchedTiming;
        }else ++unmatchedTiming;
        bool fullyInside=(a==s.first&&b==s.last);
        if(fullyInside){if(!clockFirst){clockFirst=n.h.qpc;clockFirstFrame=idx;}clockLast=n.h.qpc;clockLastFrame=idx;blocks.push_back(double(n.h.total/ALIGN));if(prev){dt=ms(n.h.qpc-prev);if(dt<=0)++unmatchedTiming;else intervals.push_back(dt);}prev=n.h.qpc;}
        f<<n.h.seq<<','<<n.h.qpc<<','<<n.h.total/ALIGN<<','<<b-a<<','<<idx<<','<<dt<<','<<d<<','<<n.h.flags<<'\n';
    }
    // Timing jitter is scheduling variation, not DAC clock jitter. Retain every interval.
    if(!intervals.empty()){
        double sum=0,ss=0;std::vector<double> absJitter;absJitter.reserve(intervals.size());
        for(double x:intervals){sum+=x;absJitter.push_back(std::abs(x-nominalMs));if(x>2*nominalMs)++r.gapOver2Periods;}
        r.intervalMean=sum/intervals.size();for(double x:intervals){double d=x-r.intervalMean;ss+=d*d;}
        r.intervalSD=std::sqrt(ss/intervals.size());r.jitter=stats(std::move(absJitter));
    }
    if(clockFirst && clockLast>clockFirst && clockLastFrame>clockFirstFrame){r.clockFrames=clockLastFrame-clockFirstFrame;r.clockElapsed=ms(clockLast-clockFirst);r.clockNominal=1000.0*r.clockFrames/FS;r.clockDrift=r.clockElapsed-r.clockNominal;r.clockRate=1000.0*r.clockFrames/r.clockElapsed;}
    r.block=stats(std::move(blocks));r.interval=stats(std::move(intervals));r.latency=stats(std::move(latencies));
    r.pass=r.matched==count&&!r.bad&&!r.missing&&!r.outside&&!r.seqgaps&&!r.malformed&&!r.lost&&!r.flagged&&!unmatchedTiming&&r.block.min>0&&r.interval.min>0;
    if(!r.pass)r.reason="exactness/trace/continuity gate failed or no native event evidence";
    return r;
}
static WAVEFORMATEXTENSIBLE fmt(){WAVEFORMATEXTENSIBLE w{};w.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;w.Format.nChannels=2;w.Format.nSamplesPerSec=FS;w.Format.wBitsPerSample=16;w.Format.nBlockAlign=ALIGN;w.Format.nAvgBytesPerSec=FS*ALIGN;w.Format.cbSize=22;w.Samples.wValidBitsPerSample=16;w.dwChannelMask=3;w.SubFormat=PCM_GUID;return w;}
static ComPtr<IAudioClient> activate(IMMDevice* dev){ComPtr<IAudioClient> c;hr(dev->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient");return c;}
struct Opened{ComPtr<IAudioClient> c;UINT32 n;double period;};
static Opened open(IMMDevice* dev,REFERENCE_TIME requested){
    auto w=fmt();WAVEFORMATEX plain=w.Format;plain.wFormatTag=WAVE_FORMAT_PCM;plain.cbSize=0;
    auto c=activate(dev);WAVEFORMATEX* use=&w.Format;HRESULT h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);
    if(h!=S_OK){use=&plain;h=c->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE,use,nullptr);if(h!=S_OK)throw std::runtime_error("48 kHz PCM16 stereo exclusive unsupported");}
    h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);
    if(h==AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED){UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize alignment");requested=(REFERENCE_TIME)llround(10000000.0*n/FS);c=activate(dev);h=c->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,AUDCLNT_STREAMFLAGS_EVENTCALLBACK,requested,requested,use,nullptr);}
    hr(h,"Initialize exclusive/event");UINT32 n=0;hr(c->GetBufferSize(&n),"GetBufferSize");if(!n||n>FS)throw std::runtime_error("unexpected buffer size");return {c,n,1000.0*n/FS};
}
static Result run(IMMDevice* dev,const GUID& guid,REFERENCE_TIME requested,UINT32 seconds,uint32_t seed,const fs::path& path){
    Result r;r.expected=uint64_t(FS)*seconds;try{
        auto o=open(dev,requested);r.buffer=o.n;r.actualPeriod=o.period;
        std::cout<<"  negotiated frames="<<o.n<<" nominal buffer ms="<<o.period<<std::endl;
        Handle e;e.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!e.h)win(GetLastError(),"CreateEvent");
        hr(o.c->SetEventHandle(e.h),"SetEventHandle");ComPtr<IAudioRenderClient> render;hr(o.c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf())),"GetService render");
        fs::path etl=path;etl+=L".etl";fs::path csv=path;csv+=L"_events.csv";
        Trace trace(guid,etl);std::vector<Submit> subs;const UINT32 total=FS*seconds;subs.reserve(total/o.n+3);UINT32 sent=0;
        auto packet=[&](bool tail){BYTE* p=nullptr;hr(render->GetBuffer(o.n,&p),"GetBuffer");UINT32 n=tail?0:std::min(o.n,total-sent);for(UINT32 j=0;j<n;++j){uint32_t v=token(sent+j,seed);memcpy(p+4ull*j,&v,4);}if(n<o.n)memset(p+4ull*n,0,4ull*(o.n-n));LONGLONG t=qpc();hr(render->ReleaseBuffer(o.n,0),"ReleaseBuffer");if(n)subs.push_back({sent,n,t});sent+=n;};
        auto wait=[&](){DWORD w=WaitForSingleObject(e.h,3000);if(w!=WAIT_OBJECT_0)throw std::runtime_error("render event timeout/failure");};
        bool started=false;DWORD task=0;HANDLE mm=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        try{packet(false);hr(o.c->Start(),"Start");started=true;UINT32 nextProgress=FS*10u;while(sent<total){wait();packet(false);if(seconds>=60&&sent>=nextProgress){std::cout<<"  PCM_SUBMITTED "<<sent/FS<<" / "<<seconds<<" seconds"<<std::endl;nextProgress+=FS*10u;}}for(int k=0;k<2;++k){wait();packet(true);}wait();hr(o.c->Stop(),"Stop");started=false;}
        catch(...){if(started)o.c->Stop();if(mm)AvRevertMmThreadCharacteristics(mm);throw;}
        if(mm)AvRevertMmThreadCharacteristics(mm);o.c->Reset();render.Reset();o.c.Reset();trace.stop();
        std::ofstream sf(fs::path(path.wstring()+L"_submissions.csv"));sf<<"seed,qpc_frequency,first_frame,frame_count,submit_qpc\n";for(const auto& sub:subs)sf<<seed<<','<<freq<<','<<sub.first<<','<<sub.count<<','<<sub.t<<'\n';sf.close();
        std::cout<<"  Submission finished; reading ETL and checking exact PCM..."<<std::endl;auto captured=readTrace(guid,etl);r=analyze(captured,subs,total,seed,trace.lost,csv,o.period);r.buffer=o.n;r.actualPeriod=o.period;
    }catch(const std::exception& e){r.reason=e.what();}
    return r;
}
static void row(std::ofstream& f,const char* id,const char* stage,int request,UINT32 seconds,const Result& r){
    f<<id<<','<<stage<<','<<request<<','<<seconds<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<r.buffer<<','<<r.actualPeriod<<','<<r.expected<<','<<r.matched<<','<<r.missing<<','<<r.bad<<','<<r.outside<<','<<r.seqgaps<<','<<r.malformed<<','<<r.lost<<','<<r.flagged<<','<<r.events<<','<<r.initial<<','<<r.block.min<<','<<r.block.p50<<','<<r.block.max<<','<<r.interval.min<<','<<r.interval.p50<<','<<r.interval.p95<<','<<r.interval.p99<<','<<r.interval.max<<','<<r.latency.min<<','<<r.latency.p50<<','<<r.latency.p95<<','<<r.latency.p99<<','<<r.latency.max<<','<<r.intervalMean<<','<<r.intervalSD<<','<<r.jitter.p95<<','<<r.jitter.p99<<','<<r.jitter.max<<','<<r.gapOver2Periods<<",\""<<r.reason<<"\"\n";f.flush();
    std::cout<<id<<' '<<stage<<" requested_100ns="<<request<<" status="<<(r.pass?"PASS":"HOLD_OR_FAIL")<<" expected="<<r.expected<<" matched="<<r.matched<<" native_min_frames="<<r.block.min<<" initial_ms="<<r.initial<<" T01_min_ms="<<r.latency.min<<" recurring_p50_ms="<<r.interval.p50<<" max_gap_ms="<<r.interval.max<<" jitter_p99_ms="<<r.jitter.p99<<" T01_p99_ms="<<r.latency.p99<<" gaps_over_2_periods="<<r.gapOver2Periods<<" trace_lost="<<r.lost<<" reason="<<r.reason<<std::endl;
}
static std::string utf8(const std::wstring& v){if(v.empty())return {};int n=WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0,nullptr,nullptr);if(n<=0)return {};std::string s(n,0);WideCharToMultiByte(CP_UTF8,0,v.data(),(int)v.size(),s.data(),n,nullptr,nullptr);return s;}
static std::wstring lower(std::wstring v){for(auto& c:v)c=(wchar_t)towlower(c);return v;}
int wmain(int argc,wchar_t** argv){
    if(argc!=2){std::cerr<<"usage: SdLabTest.exe output_folder\n";return 2;}
    HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(com))return 2;
    int result=0;try{
        LARGE_INTEGER q;QueryPerformanceFrequency(&q);freq=q.QuadPart;fs::path dir=argv[1];fs::create_directories(dir);
        ComPtr<IMMDeviceEnumerator> en;hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"MMDeviceEnumerator");
        ComPtr<IMMDeviceCollection> coll;hr(en->EnumAudioEndpoints(eRender,DEVICE_STATEMASK_ALL,coll.GetAddressOf()),"enumerate render endpoints");UINT n=0;hr(coll->GetCount(&n),"GetCount");
        std::vector<ComPtr<IMMDevice>> devs[2];std::ofstream endpointFile(dir/L"Endpoints.txt");
        for(UINT i=0;i<n;++i){ComPtr<IMMDevice> d;hr(coll->Item(i,d.GetAddressOf()),"endpoint item");DWORD state=0;d->GetState(&state);ComPtr<IPropertyStore> props;PROPVARIANT v;PropVariantInit(&v);std::wstring name;
            if(SUCCEEDED(d->OpenPropertyStore(STGM_READ,props.GetAddressOf()))&&SUCCEEDED(props->GetValue(PKEY_Device_FriendlyName,&v))&&v.vt==VT_LPWSTR&&v.pwszVal)name=v.pwszVal;PropVariantClear(&v);
            LPWSTR pid=nullptr;d->GetId(&pid);std::wstring eid=pid?pid:L"";CoTaskMemFree(pid);
            endpointFile<<state<<" "<<utf8(name)<<" "<<utf8(eid)<<"\n";
            auto l=lower(name);if(state==DEVICE_STATE_ACTIVE){if(l.find(L"simple audio sample")!=std::wstring::npos)devs[0].push_back(d);if(l.find(L"audiocodec")!=std::wstring::npos)devs[1].push_back(d);}
        }
        std::ofstream report(dir/L"Results.csv");if(!report)throw std::runtime_error("cannot create results CSV");
        report<<"candidate,stage,requested_period_100ns,seconds,status,allocated_frames,allocated_buffer_ms,expected_frames,matched_frames,missing_tail_frames,wrong_position_frames,nonzero_outside_frames,sequence_gaps,malformed_events,trace_loss,flagged_events,native_events,initial_acquisition_ms,native_block_min_frames,native_block_p50_frames,native_block_max_frames,recurring_min_ms,recurring_p50_ms,recurring_p95_ms,recurring_p99_ms,recurring_max_ms,T01_min_ms,T01_p50_ms,T01_p95_ms,T01_p99_ms,T01_max_ms,recurring_mean_ms,recurring_sd_ms,abs_nominal_jitter_p95_ms,abs_nominal_jitter_p99_ms,abs_nominal_jitter_max_ms,gaps_over_2_nominal_periods,reason\n"<<std::fixed<<std::setprecision(6);
        const int k=1; const char* id="E02"; const GUID& g=G2;
        if(devs[k].size()!=1)throw std::runtime_error("expected exactly one active AudioCodec endpoint");
        auto d=devs[k][0];
        REFERENCE_TIME def=0,mn=0;
        {auto c=activate(d.Get());hr(c->GetDevicePeriod(&def,&mn),"GetDevicePeriod");}
        std::cout<<"R16_REPORTED_MIN_PERIOD_100NS="<<mn<<" DEFAULT_100NS="<<def<<std::endl;
        std::ofstream contract(dir/L"Contract.csv");
        if(!contract)throw std::runtime_error("cannot create Contract.csv");
        contract<<"reported_min_100ns,reported_default_100ns,requested_frames,allocated_frames,result,expected_match,detail\n";
        bool negotiation=true;
        // Same exclusive/event open path as R03; do not Start or submit PCM.
        for(int frames: {48,67,96,144}){
            bool matched=false; UINT32 allocated=0; std::string detail; const char* status="OPEN_FAILED";
            try{
                auto o=open(d.Get(),(REFERENCE_TIME)llround(10000000.0*frames/FS));
                allocated=o.n;status="OPENED";matched=(frames==144&&allocated==144);
            }catch(const std::exception& e){
                detail=e.what();
                matched=(frames<144&&detail.find("Initialize exclusive/event HRESULT=0x88890020")!=std::string::npos);
            }
            std::cout<<"R16_NEGOTIATION frames="<<frames<<" allocated="<<allocated<<" result="<<status<<" expected_match="<<matched<<" detail="<<detail<<std::endl;
            contract<<mn<<','<<def<<','<<frames<<','<<allocated<<','<<status<<','<<matched<<",\""<<detail<<"\"\n";contract.flush();
            negotiation=negotiation&&matched;
        }
        const bool reported=(mn>=29999&&mn<=30001);
        std::cout<<"R16_CONTRACT reported_3ms="<<reported<<" negotiation_original="<<negotiation<<std::endl;
        if(!reported||!negotiation)throw std::runtime_error("original 3ms contract not restored; no stimulus");
        std::cout<<"R16_CONTRACT_RESTORED_SCREEN_PASS; begin R17 reference"<<std::endl;
        std::ofstream pops(dir/L"PopResidual.csv");
        if(!pops)throw std::runtime_error("cannot write PopResidual.csv");
        pops<<"tone_frames_expected,tone_frames_observed,pcm_gate,residual_nonzero_frames,residual_runs,residual_step_frames,peak_residual_lsb,peak_residual_step_lsb,peak_residual_fs,peak_residual_step_fs,coverage_status\n";
        std::ofstream clocks(dir/L"Clock.csv");
        if(!clocks)throw std::runtime_error("cannot write Clock.csv");
        clocks<<"frames,stage,trial,pcm_gate,clock_screen,span_frames,elapsed_ms,nominal_ms,drift_ms,effective_rate_hz,rate_error_ppm,jitter_p99_ms,max_gap_ms,gaps_over_2T\n"<<std::fixed<<std::setprecision(6);
        auto period=[](int frames){return (REFERENCE_TIME)llround(10000000.0*frames/FS);};
        int safe=0; bool hold=false;
        for(int frames: {144}){
            bool all=true;
            for(int trial=1;trial<=5;++trial){
                UINT32 sec=trial>=4?60:10;
                const char* stage=trial==5?"tone":trial==4?"final":"probe";
                std::cout<<"R15 E02 frames="<<frames<<" trial="<<trial<<"/5 seconds="<<sec<<" stage="<<stage<<std::endl;
                uint32_t seed=0xa5a5a5a5u^(uint32_t)(10000+frames*10+trial)*0x01020305u;
                if(trial==5)makeTone(FS*sec,seed);
                auto r=run(d.Get(),g,period(frames),sec,seed,dir/(L"E02_f"+std::to_wstring(frames)+L"_r"+std::to_wstring(trial)));
                if(r.buffer!=(UINT32)frames){r.pass=false;r.reason+="; actual buffer differs from requested";}
                row(report,id,stage,(int)period(frames),sec,r);
                if(trial==5){
                    bool coverage=r.toneFrames==uint64_t(FS)*sec-144&&!r.lost&&!r.malformed&&!r.seqgaps&&!r.flagged;
                    pops<<uint64_t(FS)*sec-144<<','<<r.toneFrames<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<r.residualFrames<<','<<r.residualRuns<<','<<r.residualStepFrames<<','<<r.residualPeak<<','<<r.residualStepPeak<<','<<double(r.residualPeak)/32768.0<<','<<double(r.residualStepPeak)/32768.0<<','<<(coverage?"COMPLETE":"HOLD")<<'\n';pops.flush();
                    std::cout<<"R15_POP_DIGITAL coverage="<<(coverage?"COMPLETE":"HOLD")<<" tone_frames="<<r.toneFrames<<" residual_frames="<<r.residualFrames<<" residual_runs="<<r.residualRuns<<" residual_step_frames="<<r.residualStepFrames<<" peak_residual_lsb="<<r.residualPeak<<" peak_residual_step_lsb="<<r.residualStepPeak<<std::endl;
                    if(!coverage||r.residualFrames||r.residualStepFrames)r.pass=false;
                    toneData.clear();
                }
                bool valid=r.pass&&r.clockFrames>0&&r.clockElapsed>0;
                // Provisional screen only: no gaps >2T; absolute span drift <=2T.
                bool screen=valid&&r.gapOver2Periods==0&&std::abs(r.clockDrift)<=2*r.actualPeriod;
                clocks<<frames<<','<<stage<<','<<trial<<','<<(r.pass?"PASS":"HOLD_OR_FAIL")<<','<<(screen?"SCREEN_PASS":valid?"CLOCK_REVIEW":"HOLD")<<','<<r.clockFrames<<','<<r.clockElapsed<<','<<r.clockNominal<<','<<r.clockDrift<<','<<r.clockRate<<','<<(r.clockRate>0?(r.clockRate/FS-1)*1e6:0)<<','<<r.jitter.p99<<','<<r.interval.max<<','<<r.gapOver2Periods<<'\n';clocks.flush();
                std::cout<<"R15_CLOCK frames="<<frames<<" trial="<<trial<<" span_frames="<<r.clockFrames<<" elapsed_ms="<<r.clockElapsed<<" nominal_ms="<<r.clockNominal<<" drift_ms="<<r.clockDrift<<" effective_rate_hz="<<r.clockRate<<" clock_screen="<<(screen?"PASS":valid?"REVIEW":"HOLD")<<std::endl;
                if(!screen){all=false;hold=true;break;}
            }
            if(!all)break;
            safe=frames;
            std::cout<<"R15_FRAME_SCREEN_PASS="<<safe<<std::endl;
        }
        std::cout<<"R15_SCREENED_FRAMES="<<safe<<" STOPPED_ON_NONPASS="<<(hold?1:0)<<" NOT_PRODUCT_APPROVAL"<<std::endl;
        if(hold)result=1;
        std::cout<<"RESULT_FOLDER="<<utf8(dir.wstring())<<std::endl;
    }catch(const std::exception& e){std::cerr<<"FATAL: "<<e.what()<<std::endl;result=2;}
    CoUninitialize();return result;
}

'@
[IO.File]::WriteAllText((Join-Path $run 'SdLabTest.cpp'), $source, (New-Object Text.UTF8Encoding($false)))
$batch = @"
@echo off
call "$devcmd" -arch=x64 -host_arch=x64
if errorlevel 1 exit /b 1
cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE SdLabTest.cpp /Fe:SdLabTest.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
exit /b %errorlevel%
"@
[IO.File]::WriteAllText((Join-Path $run 'build.cmd'), $batch, [Text.Encoding]::ASCII)
Push-Location $run
try {
    Write-Host "`n=== COMMON TEST TOOL BUILD ==="
    & $env:ComSpec /d /c build.cmd 2>&1 | Tee-Object -FilePath (Join-Path $run 'Build.log')
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path '.\SdLabTest.exe')) { throw 'Common test tool build failed' }
    Write-Host 'R16: original package, exact R04 property removal, actual 48/67/96/144 negotiation. Only if both original report and negotiation match: R17 reference, maximum nominal stimulus 150s. No driver rebuild or power/security changes.'
    $attempted = $false
    try {
        $attempted = $true
        Write-Host '=== APPLY ORIGINAL E02 3MS PACKAGE ==='
        Switch-E02 $original
        Confirm-E02File $originalHash 'ORIGINAL_3MS'
        [byte[]]$oldProperty = [SdR15C]::Read($interface)
        if ($oldProperty) {
            if (-not [SdR15C]::Equal($oldProperty,$backup)) { throw 'Original package property differs from backup; no deletion' }
            [SdR15C]::Delete($interface)
            'ORIGINAL_PACKAGE_PROPERTY_DELETED' | Tee-Object -FilePath (Join-Path $run 'PropertyTransaction.log') -Append
            Restart-E02
            Confirm-E02File $originalHash 'ORIGINAL_3MS_AFTER_RESTART'
        }
        if ([SdR15C]::Read($interface)) { throw 'R04 property still present; stop' }
        'ORIGINAL_PACKAGE_PROPERTY_ABSENT' | Tee-Object -FilePath (Join-Path $run 'PropertyTransaction.log') -Append
        $savedPreference = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            & .\SdLabTest.exe $run 2>&1 | Tee-Object -FilePath (Join-Path $run 'Console.txt')
            $code = $LASTEXITCODE
        } finally { $ErrorActionPreference = $savedPreference }
    } finally {
        if ($attempted) {
            Write-Host '=== RESTORE PRIOR E02 1MS PACKAGE ==='
            Switch-E02 $current
            Confirm-E02File $packageHash 'RESTORED_1MS'
            if (-not [SdR15C]::Equal([SdR15C]::Read($interface),$backup)) {
                [SdR15C]::Restore($interface,$backup)
                Restart-E02
                Confirm-E02File $packageHash 'RESTORED_1MS_AFTER_RESTART'
            }
            if (-not [SdR15C]::Equal([SdR15C]::Read($interface),$backup)) { throw 'RESTORE FAILED: original 1ms property not identical' }
            'RESTORED_1MS_PROPERTY_EXACT' | Tee-Object -FilePath (Join-Path $run 'PropertyTransaction.log') -Append
            Write-Host 'R15C_RESTORE=FILE_HASH_AND_PROPERTY_MATCH; baseline pointer unchanged. No post-restore runtime test.'
        }
    }
    Write-Host "`n=== CONTRACT CSV ==="
    if (Test-Path '.\Contract.csv') { Get-Content '.\Contract.csv' }
    Write-Host "`n=== RESULTS CSV ==="
    if (Test-Path '.\Results.csv') { Get-Content '.\Results.csv' }
    Write-Host "`n=== CLOCK CSV ==="
    if (Test-Path '.\Clock.csv') { Get-Content '.\Clock.csv' }
    Write-Host "`n=== POP RESIDUAL CSV ==="
    if (Test-Path '.\PopResidual.csv') { Get-Content '.\PopResidual.csv' }
    Write-Host "`n=== PACKAGE HASHES CSV ==="
    Get-Content '.\PackageHashes.csv'
    Write-Host "`n=== PACKAGE SWITCH CSV ==="
    Get-Content '.\PackageSwitch.csv'
    Write-Host "TEST_EXIT=$code"
    Write-Host "RESULT_FOLDER=$run"
    Write-Host 'Preserve ETL, event/submission CSV, generated source, build output and console. No product approval.'
 } finally {
    Get-ChildItem -LiteralPath $run -File | Where-Object { $_.Name -ne 'FileHashes.csv' } | ForEach-Object {
        [pscustomobject]@{ Name=$_.Name; Bytes=$_.Length; SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash }
    } | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $run 'FileHashes.csv')
    Write-Host "`n=== FILE HASHES CSV ==="
    Get-Content -LiteralPath (Join-Path $run 'FileHashes.csv')
    Pop-Location
}
