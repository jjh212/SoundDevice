# Ordinary A06-03 app-wait and playback admission procedure

English | [한국어](STEP08_A06_03_APP_WAIT_PROCEDURE_KO.md)

Recovery is `RECOVERED/PASS`. The original binding, default roles and format were restored, 144,072 synthetic recovery PCM frames matched and the journal cleared. Candidate ASIO 30-second delivery and actual H/S remain unmeasured. Actual app routing and exclusive priority remain pending. [Independent recovery decision](https://github.com/jjh212/SoundDevice/blob/a5ae480f37bfafcdba5e95a90fb0286d8abbda40/docs/development/STEP08/STEP08_A06_03_ORDINARY_RECOVERY_PASS_KO.md)

The retry passed the installed endpoint period and sole-online D3 gates. After temporary ASIO registration, the common `Sample → Query-D3` path rejected online admission during the app wait. The rejecting snapshot fields were not preserved. The observer had zero sessions and frames. The causal relationship between the reported 1,536,000 Hz request error and the D3 rejection is unresolved. The current runner calls strict `Query-D3` both while waiting and during the 30-second window. The function rejects an offline value before returning it. [Independent field decision](https://github.com/jjh212/SoundDevice/blob/8574a5c1b68da240fa6522a1cfd4930446881c5e/docs/development/STEP08/STEP08_A06_03_ENDPOINT_PERIOD_FIELD_RECOVERY_HOLD_KO.md) · [D3 gate](https://github.com/jjh212/SoundDevice/blob/4fe392751cb6fd1273f277ca855cc3ee7584b921/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L86) · [Wait sample and start gate](https://github.com/jjh212/SoundDevice/blob/4fe392751cb6fd1273f277ca855cc3ee7584b921/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L183)

## Proposed admission rules

| Phase | Evidence and decision |
| --- | --- |
| After installation, before registration | Read the verified endpoint period once and release it. Preserve the strict sole-online, idle, ownership and revocation gates and the package identity, signing and journal checks. Register only after admission. |
| App selection wait | Give ordinary A06-03 a wait-only raw read. Log UTC/QPC, all D3 fields, target routes, reservation, observer state, ASIO frame freshness and disposition. Continue with `WAIT_IDLE_OFFLINE` only for a successful single-device snapshot with `Online=0, Active=Running=Revoked=0` and no reservation, frames or active target session. Online idle can also wait. |
| App startup | While the single device is online, record an ASIO reservation or generation observed before fresh P2 as startup. If an observed generation ends or changes before admission, record the reason and stop. Do not restart the attempt automatically. Reject and retain evidence on a D3 call error, ambiguous device count, revocation, competing WASAPI, offline state with contradictory ownership or frames, or an identified wrong app, DLL or format. |
| Admit the 30-second window | Record `GateQpc` once after verifying the sole online device, a non-revoked ASIO generation, no running WASAPI, the expected x64 foobar2000-DarkOne PID and actually loaded pinned DLL, fresh P2 from the same epoch/session and a reported 48 kHz. Request 32f if the host exposes it. Mark the request unobserved when there is no evidence and record actual H/S. |
| Observe and finish | Apply the strict D3 check and the existing generation, PID, epoch/session and PCM continuity requirements throughout. Stop on evidence loss. Verify continuity, sequence, the completion marker, normal terminal and recovery. With no complete host P0 reference, record candidate full PCM equality as unmeasured. |
| Recover | Preserve the install journal, ownership, reservation and route-idle guards. If ordinary recovery holds, publish the current Full for a recovery-only decision. The prior run-specific approval command belongs to its original run ID. |

## Operator procedure

1. After independent approval, launch the pinned command once. The runner prints the verified 48 kHz stereo PCM WAV path and hash. Use the existing Downloads copy when its hash matches. Keep the elevated install runner separate from the user-level player.
2. When the runner announces the app wait, select `ASIO+DSD : DSDPCM (Sound-Device)` and that WAV in the designated x64 foobar2000-DarkOne, then play. Keep upsampling and conversion DSP disabled so the player delivers 48 kHz PCM. With the output and WAV already selected, the only action at this stage is Play. Admission and timing are automatic.
3. At completion or abort, stop playback normally and close foobar2000 normally if requested. The runner handles evidence checks, rollback and Full publication. Resume publication for the same ID if publication alone fails.

This is a procedure review. No runner or app settings were changed and no new playback took place. After independent design review, the implementation should cover offline idle followed by one valid admission, zero admissions on conflicting states, call errors or wrong format, and abort with rollback on ownership loss during the window in a no-install fixture.
