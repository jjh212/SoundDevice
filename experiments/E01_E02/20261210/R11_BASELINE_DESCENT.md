# R11 — E02 baseline descending search (2026-12-10 KST)
English | [한국어](R11_BASELINE_DESCENT_KO.md)

Designer-approved direction: preserve the E02 ACX 1ms package preceding R09/R10 changes, find the smallest safe acquisition frame count and descend further in later research. Order 67 → 66 → 65 frames. Exclude 64 in this run because R05 failed at 60s. Retest 67 because only its R05 PCM gate passed. Exclude E01/WaveRT, shared path, P1→P2, physical output, 49-frame clock changes and system configuration changes.

Fixed conditions: original R05 tester and ETW P0→P1 boundary, 48kHz PCM16 stereo exclusive event-driven, original sender method, deterministic synthetic PCM. Check existing 1ms package pointer and running service; installed binary identity hashes still require separate confirmation. For each size 10s × 3, followed by one 60s trial if all pass; stop at first nonpass. Maximum nominal stimulus 270s, preparation/analysis separate. Recompile user-mode tester only. Preserve original package/settings.

PCM gate: existing full-sequence exactness, zero missing/wrong-position/out-of-range nonzero/ETW loss and errors, requested frame count matched. Compute effective rate and accumulated drift from QPC and signal frame index of first/last complete signal block. Provisional search screen (not final specification; numerical designer approval pending): |drift| ≤ 2T, no supply interval >2T. Report jitter P99/T01 separately; numerical limits unset. Stop at first failure or unavailable measurement, retain previous screened size. Even if 65 passes, do not claim global minimum.

[Execution script](scripts/Run_E02_R11_Descending.ps1). Based on original R05. Preserve ETL, event/submission CSV, Results.csv, Clock.csv, console, generated source/build log. Windows compilation/runtime not performed; no independent approval.
