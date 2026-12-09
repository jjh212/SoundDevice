# R15-B — E02 interface property keys and WDK comparison
English | [한국어](R15B_PROPERTY_KEYS_KO.md) | [R15-A result](R15A_RESULT.md)

Designer requested continuation. Rechecked R04 script lines 132–184. Verify current 1ms file SHA-256 and ROOT MEDIA 0002. Enumerate present and nonpresent E02 KSCATEGORY_AUDIO/RENDER/CAPTURE interfaces, all DEVPROPKEYs, raw values/return codes of legacy and extended packet constraint keys. Read installed WDK 10.0.28000.0 ksmedia.h definitions and structures. Do not collect unrelated property values. Current state only, not causal proof under original 3ms package. No device changes/restart/reinstall/registry edit/PCM stimulus. Windows runtime unverified. Preserve output and hashes. [Script](scripts/Run_E02_R15B_PropertyKeys.ps1).

References: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_property_keysw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2 ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints .
