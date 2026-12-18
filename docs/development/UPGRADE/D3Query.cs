using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class SdD3Query {
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern SafeFileHandle CreateFile(string n,uint access,uint share,IntPtr sa,uint disposition,uint flags,IntPtr tpl);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool DeviceIoControl(SafeFileHandle h,uint code,IntPtr input,uint inBytes,[Out] byte[] output,uint outBytes,out uint returned,IntPtr overlapped);
 public sealed class State { public ulong Active,Generation,Qpc; public uint Running,Online,Devices,Revoked; }
 static Exception AtOperation(Exception error,string operation) { error.Data["D3Operation"]=operation; return error; }
 public static State Read(){using(var h=CreateFile(@"\\.\DSDPCM-SoundDevice-D3-v1",0x80000000,3,IntPtr.Zero,3,128,IntPtr.Zero)){
  if(h.IsInvalid)throw AtOperation(new Win32Exception(Marshal.GetLastWin32Error()),"OPEN_CONTROL");byte[] b=new byte[48];uint n;
  if(!DeviceIoControl(h,0x80016004,IntPtr.Zero,0,b,48,out n,IntPtr.Zero))throw AtOperation(new Win32Exception(Marshal.GetLastWin32Error()),"DEVICE_IO_CONTROL");
  if(n!=48||BitConverter.ToUInt32(b,0)!=1||BitConverter.ToUInt32(b,4)!=48)throw AtOperation(new InvalidOperationException("D3 snapshot layout"),"RESPONSE_LAYOUT");
  return new State{Active=BitConverter.ToUInt64(b,8),Generation=BitConverter.ToUInt64(b,16),Qpc=BitConverter.ToUInt64(b,24),Running=BitConverter.ToUInt32(b,32),Online=BitConverter.ToUInt32(b,36),Devices=BitConverter.ToUInt32(b,40),Revoked=BitConverter.ToUInt32(b,44)};
 }}
}