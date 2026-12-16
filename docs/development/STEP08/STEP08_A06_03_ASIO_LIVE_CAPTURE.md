# STEP 08 A06-03 ASIO capture during playback

Stage 1 passed and the capture DLL update receipt for `A06-03_20261216-212517_dc0bd594` remains valid. The first stage 2 attempt ended at zero frames before the receiver ran. The command checked only the designated foobar2000 PID and saved no module list. The actual DLL owner during that attempt remains undetermined. [Independent HOLD verdict](https://github.com/jjh212/SoundDevice/blob/97cf8fb34b6f80dc42f4dd7a247c747b8cbf217a/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

The installed ASIO+DSD 0.4.3.0 component includes an amd64 `ASIOhost64.exe`. This submission pins its path and SHA-256. A later read-only check showed only the designated player, with no matching DLL loaded. That observation cannot establish the original owner. The component documentation describes a dedicated driver host option. [Component documentation](https://www.foobar2000.org/components/view/foo_out_asio-dsd) · [No-install evidence](STEP08_A06_03_ASIO_LIVE_CAPTURE_PRODUCER_OFFLINE.json)

## Stage 2 command after approval

Select **ASIO+DSD : DSDPCM (Sound-Device)** in the designated player and play the 60-second WAV from Downloads once from the beginning. While playback is underway, paste the **single block** into 64-bit PowerShell in the same Windows session. It uses the existing installation and capture DLL. [Single stage 2 command](STEP08_A06_03_ASIO_LIVE_CAPTURE_COMMAND.md)

The command checks the designated player and its pinned `ASIOhost64.exe` child in the same Windows session for the registered DLL. It checks the executable path and digest, parent PID, creation time and module path to identify a unique DLL owner. It rechecks the PID and module before invoking the pinned receiver, which checks the actual pipe server PID, user, Windows session and PCM epoch. An absent or ambiguous DLL owner or an unexpected module path fails the command. [Windows process queries](https://learn.microsoft.com/en-us/windows/win32/toolhelp/taking-a-snapshot-and-viewing-processes) · [Pinned receiver source](https://github.com/jjh212/SoundDevice-Evidence/blob/a05192a37960883f0504f0b3661bce3aa234b553/step08/asio-v110-d3/source/WinTransport.h)

The command prints `CAPTURE=PASS/FAIL`, actual `FRAMES`, a `FILE` path or `NONE`, and `RESULT_DIR` once an attempt directory exists. An earlier normal end reports `COMPLETE_AT_STREAM_END` with the actual frame count. `ProducerIdentity.json` records candidate PIDs, parents, images, module paths and whether the receiver ran, including on rejection. The command exits without stopping playback, changing output or reinstalling anything.

Verification covered Windows process inspection and no-install PID selection. Live capture from the designated player with the corrected command awaits independent approval.
