# R12 — E02 68-frame stability baseline trial (2026-12-10 KST)
English | [한국어](R12_BASELINE_68_KO.md) | [R11 result](R11_RESULT.md)

Designer approved proceeding: establish a stable starting point after R11 67-frame 60s PCM failure. Test only 68 frames in R12. Exclude 69 or higher, 66/65, E01, new scheduler and driver changes.

Fixed conditions: R11 tester, existing R05 E02 ACX 1ms package, P0→P1, 48kHz PCM16 stereo exclusive event-driven, deterministic synthetic PCM. Nominal 68/48000=1.416667ms. Same procedure: 10s×3 then one 60s trial if all pass; stop on first nonpass. Maximum nominal stimulus 90s, tester build/analysis/hashing separate. Keep PCM 100% and existing provisional R11 clock screen (absolute drift ≤2T and no supply gaps >2T); final numerical acceptance limits unapproved. Record actual acquisition jitter, T01 and effective rate. Success identifies a stable candidate under tested conditions, not global minimum/product approval.

[Execution script](scripts/Run_E02_R12_68.ps1). Relative to R11, restrict to one 68-frame condition and change record identifiers; compare SHA-256 of baseline package and service file (stop on mismatch, mark UNVERIFIED if path unavailable), add output file hash register. File hash match does not prove loaded memory image identity. Preserve generated code, build, console, ETL, event/submission/results/clock CSV and hashes. Windows compilation/runtime pending. Register actual raw material after public-suitability review; continue tracking outstanding R11 raw evidence.
