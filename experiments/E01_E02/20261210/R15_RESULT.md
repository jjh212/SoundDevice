# R15 result — original 3ms contract not confirmed (HOLD)
English | [한국어](R15_RESULT_KO.md) | [Plan](R15_3MS_REFERENCE.md)

2026-12-10, run PCM_R15_3ms_reference_20261210-055149. E02-only existing package switch; Balanced plan retained. Tester compiled. Original 3ms package installation/running status reported, file SHA-256 matched A99BCFAD733ECA9FEFA7CD7A1DBC5E1BBCF72FE2EFF0A6E3B7E11E802FC308B9. However GetDevicePeriod minimum 10204 (100ns) = 1.0204ms, not expected 30000. Safety gate stopped test. Zero PCM/tone/jitter/pop-related trials; not a performance failure. Prior 1ms package restoration/running status and file SHA-256 match reported E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. No post-restoration streaming test or loaded memory image verification.

R04 Prepare_1ms.ps1 uses IoSetDeviceInterfacePropertyData to register KSAUDIO_PACKETSIZE_CONSTRAINTS2 on the E02 render KSCATEGORY_AUDIO alias ({9404f781-7191-409b-8b0b-80bf0c22629a}, PID 2). Reinstalling original binary does not establish property removal. Persisted interface property or cached value is a hypothesis; exact location and causality unverified. Next consider read-only target property inspection and proper original contract recovery; do not arbitrarily delete registry data. Distinguish requesting 144 frames on 1ms contract from original contract. Native stderr surfaced as PowerShell error, but finally restoration was reported successful.

Designer entered explanatory C++ call into PowerShell, causing parse errors; call did not execute, no additional system change indicated. Example was not an execution instruction. No further test or modification performed.

[Console transcription](R15_console.txt), [14 artifact hashes transcribed](R15_file_hashes.csv). Personal paths redacted. Original files not received, hashes not independently verified. 3ms quality reference remains unset.
