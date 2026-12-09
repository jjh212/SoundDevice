# R15-C — reverse exact R04 property and measure 3ms reference
English | [한국어](R15C_RESTORE_REFERENCE_KO.md)

R15-B found official and actual Speaker0 property {9404f781-7191-409b-8b0b-80bf6ec229ae},2. R15-A/B query GUID typo (80bf0c22629a) caused CR_NO_SUCH_VALUE; R04 byte initializer was correct. Property location established, value and persistence under original package unverified. Hash register self-read failed; enumeration valid. Original artifacts not received.

Reuse R15 original package and tester. Read only exact E02 Speaker0 KSCATEGORY_AUDIO property, save raw bytes, check exact R04 layout (64 bytes, 10000hns, alignment/max=0, two RAW/DEFAULT 10000hns modes); stop without changes on mismatch. Temporarily install original 3ms package, delete property with CM_Set_Device_Interface_PropertyW DEVPROP_TYPE_EMPTY only if identical backup remains, restart E02 only. Require absence and GetDevicePeriod 3ms before 144-frame token 10s×3+60s and tone 60s. Max nominal 150s, package/build/analysis/restoration overhead separate. Stop first nonpass. Finally reinstall prior 1ms package, restore original property bytes if necessary, restart E02 if necessary and verify exact match. Pointer unchanged. No E01/D2R/power/security/boot change, system reboot, service shutdown or broad registry deletion. Restoration not guaranteed on system failure. Windows compile/runtime unverified. Digital discontinuity, not analog pop measurement.

References: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_set_device_interface_propertyw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/install/devprop-type-empty .
[Script](scripts/Run_E02_R15C_3ms_Reference.ps1)
