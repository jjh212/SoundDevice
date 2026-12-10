# E03 — preparation execution observation and evidence packaging defect
[한국어](PREPARATION_RESULT_KO.md)

2026-12-10 KST. Run E03_Preparation_20261210-145026, approved execution 020a135f7fd7fac1d0fea9921e1fbb388dc0bc24. Based on designer-supplied console transcription; original ZIP/files not received.

## Results
Administrator True, OS build 26300 x64, HypervisorPresent False, Balanced 381b4222-f694-41f0-9685-ff5bb260df2e, testsigning Yes, zero existing E03 devices/services, one pinned source, VS/WDK28000 present, one previous lab signer and TrustedPublisher True, Cargo absent. Isolated host and recovery still require separate confirmation. Instrumented source preparation succeeded with original contract; driver/adapter/miniport/stream compilation and link succeeded, SYS/CAT signed, Inf2Cat zero errors/warnings, /pa SYS/CAT and catalog SYS/INF membership checks each one success/zero warnings/errors. Test signer expires 2026-12-12 03:20:06 (local console display), no timestamp. Not proof of production kernel signing, actual load, Windows minimum period or PCM measurement.

Whole-file Get-FileHash SHA256 transcription:
- cableloom.sys: 1BBC9A054D01DCE5C04172591AAFF9857F8291DFD8CCD18E97BC9E3FEEC2FD31
- cableloom.cat: 671E894868BEBED0F7303EE3FDE604FB6CD0E29963776BB1B146B02FF364546F

Do not equate SignTool signature digests with whole-file hashes. Whole-file INF/other hashes not received; originals not received or independently rehashed.

## D-E03-EVIDENCE-01
Original finally Get-ChildItem → Get-FileHash → Export-Csv pipeline enumerated FileHashes.csv while it was being written, causing a sharing violation. Build/signature PASS observed, evidence packaging FAIL, final PREP_EXIT and ZIP not emitted. Preserve original script at pinned commit. Fix only snapshot file enumeration and exclude manifest itself. Separate [recovery script](scripts/Recover_E03_Evidence.ps1) validates existing PreparationStatus.json and exact SYS/CAT whole-file hashes, preserves partial manifest under a new name, hashes existing files and creates a new ZIP. No rebuild, resign, install, PCM or system change. Recovery not yet executed on Windows. Frozen common tester unchanged.

Receive recovery results and ZIP, review suitability for publication, register in Git and request independent review. Installation and measurement HOLD. E01/E02 and E04–07 unchanged.

## Evidence recovery execution result (2026-12-10 14:52:10 KST, from filename)
Designer-supplied console shows successful execution of recovery script at 342fa0a19a867d2179770b1186e54cdd8170ca90. Existing whole-file SYS/CAT SHA256 matched, manifest 65 files, RECOVERY_EXIT=0, NO_REBUILD NO_RESIGN NO_DEVICE_INSTALL NO_PCM_PLAYBACK. Preserve original build/signature outcome and record recovery PASS after packaging failure. [Console transcription](EVIDENCE_RECOVERY_CONSOLE.txt), [evidence index](EVIDENCE_INDEX.md). Actual ZIP and original 65-file manifest not yet received; independent rehash and original artifact registration pending. Installation/measurement HOLD. Frozen common tester and existing E01/E02 preserved.
