# ASIO A05 — 30-second FIX and automatic measurement/operator guidance correction
[한국어](A05_30S_CORRECTED_PREPARATION_KO.md)

2026-12-15 KST · Implementer · [Correction directive](A05_30S_EXECUTION_CORRECTION.md) · base 65a095487a2641e37e8355e4c7c03b6866928881. [Previous preparation](A05_INTEGRATED_PREPARATION.md).

Verified prior runner and all six embedded source hashes; actual frozen MeasureHost source accepts 30/180. No product or existing measurement rebuild. Preserve C03/WASAPI and A04 evidence. New 74714-byte runner supersedes previous 180s runner. A-T01 48k H=S64 automatic 30s, A-T02 actual negotiated H=S/rate automatic 30s, total60s excluding preparation/cleanup. Only three test sources changed (AppObserver, WindowTracker, WindowTest); transport/queue/CMake unchanged. No additional observer/product/load trial.

A-T01 no manual default-output or Enter prompt. Actual 30s argument, start/process elapsed/finish messages and actual HostMeta begin/end QPC and measured duration after finish. Frozen host writes actual start QPC on completion, so live process elapsed includes preparation/termination and is not presented as exact measured elapsed. Proceed after safe release. A-T02 automatic endpoint/session queries, only ask default-output change if DSDPCM virtual device actually observed as default, print actual endpoints and mmsys.cpl Playback change/restore instructions, observe change rather than Enter. No automatic system configuration changes; unobserved route OPEN.

Select foobar2000 x64 as actual app; local version discovered from actual process path/FileVersionInfo, installed candidates separately, local UI/component not yet observed. General menu references: https://www.foobar2000.org/components/view/foo_out_asio and https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3APreferences%3AOutput and https://audioabsolute.md/en/good-to-know/setting-up-foobar2000-musicbee-and-roon/ . Console prints actual fixture path, File > Preferences > Playback > Output > Device ASIO: DSDPCM (Sound-Device), empty Active DSPs, ReplayGain None/preamp0, volume0dB, File > Add files, Play, Stop only after completion, File > Exit only if ownership retained, restore changed settings. Keep already correct settings, no forced H. Do not invent other-app menus. Automatic external app Stop not used because exact instance/other playback effects cannot be ensured; one normal manual Stop prompt if required, then normal exit only if necessary, no force kill.

Automatic arm QPC at observer preparation. Exclude startup prefill and leading all-zero records; start on first eligible nonzero record, include all records including silence thereafter, one epoch, actual P1 QPC span >=30s with block boundary excess recorded. No Enter/Read-Host/Arm.txt. Five-second QPC progress markers, distinct start/done, failure/early terminal indication, unlimited preparation and Q cancellation, no retry. Original 300s WAV retained as source, not measurement duration. Independent P1 raw and actual P0 timestamp OPEN; publication-to-P2 and media-to-P2 distinguished, no T01/T02 without actual P0. Safe release before registration cleanup, native 400MiB full/review, actual paths/volume/hash/console submission guidance. If ownership remains unrecovered, preserve registration and evidence, no external app termination.

Updated 30s WindowTracker tests GCC/Clang C++20 -DNDEBUG strict warnings and Clang ASan/UBSan PASS: five H boundaries, automatic startup exclusion, include silence after start, reject sequence/frequency/QPC/overflow errors. Prior assert-only Release test risk (removed checks and nonterminating loop) corrected with explicit CHECK. Reuse prior observer queue 80 cases/5555000f. All six embedded digests verified; static checks find no 180/Read-Host/Arm.txt execution references. Windows PowerShell parser and observer Windows build/field untested. Local app version/UI differences to be verified in field, missing-device/PCM guidance included. No product or measurement changes, no claim of A05 pass, A06 held.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A05_Integrated30.ps1 |e94145d5f582110a85df82dac40c71215db3dc9f670de3fe69a02485a50f393d|
| AppObserver.cpp |277ba42d6c2265049f23afb1409b9ee318ee0a5de20854796d04d6bf179ce7e6|
| WindowTracker.h |636635c3baa4d9210868b1b10ef4d51abbe589c64c97eca40e5bd00ebfc28e33|
| WindowTest.cpp |c6c6f48574e2c97e1cfe4eca38ca187ca16a162cc1326a26d647efbbe71c5527|
| ObserveTransport.h (unchanged) |e9589af43a7c96a8c51080d91819d08aab3c34d310e5583fb7403795cb3dc4a6|
| ObserveQueue.h (unchanged) |28c2c65acbca51c99a42deb1c37cb3839f7d689ae353c2db8a675c46a10640f4|
| Test-only CMakeLists.txt (unchanged) |a737e6d25680ecb8393f68c459063a3b883aa0d099028d296afba39a280a5c95|
| Adopted adaptive DLL |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| Frozen MeasureHost.exe |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| Frozen MeasureConsumer.exe |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
