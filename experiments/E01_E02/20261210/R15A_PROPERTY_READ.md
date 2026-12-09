# R15-A — Read-only E02 packet constraint diagnosis
English | [한국어](R15A_PROPERTY_READ_KO.md) | [R15](R15_RESULT.md)

Identify exact target and value of R04 interface property under the restored current 1ms E02 package. R15 stopped at GetDevicePeriod 10204 despite original 3ms file match. Current 1ms property presence alone does not prove persistence under original package; comparison is separate.

Verify ROOT MEDIA 0002 / ROOT AudioCodec and current driver file SHA. Enumerate only present E02 KSCATEGORY_AUDIO interfaces using CM_Get_Device_Interface_ListW; read {9404f781-7191-409b-8b0b-80bf0c22629a},2 with CM_Get_Device_Interface_PropertyW. Record return codes/type/raw bytes/minimum period/base header. Record all links without assuming render/capture identity. No device/registry/power changes, reinstall/restart or PCM stimulus. Original contract recovery and jitter reference measurement not performed. Windows runtime unverified.

[Script](scripts/Run_E02_R15A_PropertyRead.ps1). Microsoft API: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_listw ; https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_propertyw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2 .
