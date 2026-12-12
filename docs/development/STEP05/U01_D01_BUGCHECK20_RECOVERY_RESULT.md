# STEP05–07 — D01 BugCheck 0x20 confirmed and prior driver restored
[한국어](U01_D01_BUGCHECK20_RECOVERY_RESULT_KO.md)

2026-12-12 KST. [Stop record](U01_D01_UNEXPECTED_RESTART_HOLD.md) @ 81bd9f4320b020d5e96b4e6ad7f329567dc1569b. Designer supplied emergency recovery console. D01 product 8e067ed7f3dce4b82b91557686fde1c46fcb7b15, Test2 runner 34896d08d76d0fb0fc17d1212aab980060598c60. Interrupted folder STEP07_D01_Stability_S2_20261212-194043_a8c8d43e. Raw measurements and dump not received; report limited to actual console evidence.

## Failure
- Unexpected shutdown 19:44:28 (EventLog 6008); Kernel-Power 41 at 19:44:58; WER 1001 at 19:45:06.
- BugCheck 0x00000020 (0,1,0,1). Minidump 121226-11078-01.dmp, 1,884,146 bytes, 19:45:02 (host inventory). Dump hash/stack/!analyze unverified.
- [Microsoft 0x20](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/bug-check-0x20--kernel-apc-pending-during-exit): KERNEL_APC_PENDING_DURING_EXIT. Arg2=+1 indicates excess APC re-enabling; Arg3=0 is PASSIVE_LEVEL. Arg1=0; Arg4 reserved. Specific unbalanced path and exiting thread unconfirmed.
- D01 introduces KeLeaveCriticalRegion() and PsTerminateSystemThread() in DeadlineThreadStart. [PsCreateSystemThread](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-pscreatesystemthread) documents initial execution in a critical region, so that call alone does not establish a defect. Review APC balance and exit paths first; no arbitrary removal/addition. D01 was installed during the incident, but causation by D01's thread and precise failing phase remain unverified without dump.

## Recovery
|Item|Before|After|
|---|---|---|
|Instance|ROOT/MEDIA/0002|same|
|PnP|OK|OK|
|Service|Running|Running|
|Published INF|oem107.inf|oem104.inf|
|SYS SHA256|728EED2A1E6D9D859DF261CC1EE4AA6B739DEE979E1DE57BA10559D2E196FDCE|423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB|
|INF SHA256|5260B006A1D9C8421A48844AD0BAC2559AA70BC86E28BCF18576929F08295AA7|F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED|

Existing staged rollback devcon update succeeded, RESTORE_EXIT=0, RECOVERY=ROLLBACK_FILE_AND_BINDING_OK. Post-restore PCM/routing/loaded-memory not separately verified. Distinguish file/binding success from functional verification. No new certificate, reboot or repeated test.

## Decision
D01 safety failure; freeze research candidate, no rerun. Product baseline unchanged. No relaxation of performance criteria. Pre-crash measurements and dump not received; no performance or root-cause conclusion. Preserve original host folder and dump. If necessary, prioritize offline review of existing dump/interrupted evidence only; no additional field tracing, repeat build/install. No further designer task requested here. Independent review requested for safety failure, recovery files/binding and technical direction. Test2 FAIL, Test3/STEP08 prohibited.
