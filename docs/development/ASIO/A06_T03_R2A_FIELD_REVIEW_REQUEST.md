# ASIO A06 — T03 R2A 30-second field result and independent review request
[한국어](A06_T03_R2A_FIELD_REVIEW_REQUEST_KO.md) · [T03-only directive](A06_ONE_CONDITION_T03_DIRECTIVE.md) · [R2A correction](A06_T03_R2A_PATCH_SCOPE_CORRECTION.md) · [Handover](A06_T03_R2A_IMPLEMENTER_HANDOVER.md)

2026-12-15 KST. Implementation evidence, not final acceptance or authorization of the next condition.

## 1. Identities and evidence
Run ASIO_A06_T03_R2A_30_20261215-172754_2f43e200, 17:27:54.3658625–17:31:28.8988893 KST. Adapter SHA256 ED3FAF07075D543581EC1FA3E6DA1952300FF1FBE6583B833187B5A6E4466734; actual console AST gate replay PASS (real R1 routes/D3 with synthetic fresh-PCM control only); derived runner A0105156054537E350ED9D9986C299D0BFF62996B8681400CF897542E4F43049.
Driver 05fd22f02a3ed4922431f785ab950bbd4ac005dc; signed SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8; INF A3684C425EEFEAB8913213ABF488DCFD72D692FFFF41B88141F0D472130E5A1B; CAT 9CFADEFE45AE058F72FB034DF7A0006377E7A2B5F4D99E1E8419D62C0AA3E54A. Public observer 859296f7fe7920b045a071c5c1707b0d9912a12d. Reused signed package and binaries, no product change or ASIO registration.
Full ASIO_A06_T03_R2A_30_20261215-172754_2f43e200_20261215-173130_ed188ed4.7z.001: 21098604 bytes SHA256 71aad903c054cb74489f12d6a7808afdab94ee628a08feba66c81c04c7f6ed69. Corresponding _Review.7z.001: 117263 bytes SHA256 f126dec2a372dcbab93a5eb92c01c716a5e52430d4217ab936df0494a4cafee6. Native7z tests succeeded. Direct libarchive extraction, 547/547 Full manifest sizes and hashes match; 540 shared files byte-identical (539 Review manifest matches, eight P1.etl/P2.bin files excluded; added ReviewScope). External digest lists not submitted this time, digests independently computed. Evidence retained in designer submission and locally. No music/raw PCM or user paths added to public repository.
## 2. Actual route and observation
Windows default roles 0/1 Acer X34 P, role2 DualSense. TIDALPlayer PID2000, app-2.48.0 installation path, executable ProductVersion 3.1.5.0. Active direct Sound Device session verified; inherited designer Exclusive ON/Max setting; IAudioClient Initialize share mode not directly observed (OPEN); RAW mode GUID is not exclusive-open proof. Final mixer identity/independent app raw/P0 OPEN. D3 WASAPI RUN/STOP only; of 72 snapshots, 55 running1/online1/active0, 13 online idle, 4 offline idle. No later ASIO request; cross-API ownership OPEN. Start QPC 219902800091, cutoff 220202800091, freq 10000000, wall 30000ms, observer exit0, failed_attempts=0, cleanup_unconfirmed=0.
## 3. P01 and transition
Observer P1 publication-to-P2 comparison (reviewed Windows analyzer Results.txt; did not independently decode ETL payload on Linux). Epoch1 57/57 records and 116736/116736 exact frames; epoch2 777/777 records and 1591296/1591296 exact. Each has zero modified/missing/extra/metadata/sequence errors, ETW loss/malformed/B11/B13/B31; terminal_reason3. Combined 1708032/1708032 exact including preparation/drain; observation P2 57344+1249280=1306624 frames/638 records; preparation59392, drain342016. Epoch3 empty post-cutoff cleanup epoch, 0frames, NO_PCM_UNPROVEN, terminal_reason2, analysis_exit3. Overall P01=PASS_EPOCHS_PENDING_TRANSITION_REVIEW, not final acceptance.
Within observation source5 STOP QPC219915518539 → source6 RUN219916017996 (49.9457ms); first new P1 219919738156 (372.016ms after RUN). Same 44100/24bit/stereo/2048f, zero format notices. Last-old to first-new P1 440.122ms and P2 440.106ms; ARM-to-P2 34.8444ms. Source6 packet0 initial unsubmitted, packet1–3 submissions observed, packet7 first new P1/P2; uncaptured interval before reconnection. Intentional app transition not directly evidenced. Normal terminal and new RUN evidenced, but abnormal interruption and attribution of uncaptured interval require review. Boundary P1/P2 absolute delta identical ch0 0.783223/ch1 0.0559042, P1-existing signal; no continuous-waveform/analog proof. Last P2 to cutoff 24.5223ms, END_TAIL_REVIEW_REQUIRED.
## 4. Actual negotiation and P02–06
44100Hz, signed PCM encoding1, container/valid24, stereo, block_align6, mask3. Mapped 48k 68f target 62f (1.405896ms), actual all P2 2048f (46.439909ms), 638 observation records mismatch. KS 1ms property decode OK but topology alias exact match0 (UNRESOLVED_DO_NOT_ATTRIBUTE); actual negotiation cause unresolved. Mapping contract mismatch observed, no new numerical performance gate. Metrics refer to 2048f, not 62f or low-latency success.
| Metric (P2) | epoch1 | epoch2 |
|---|---:|---:|
| P02 rate error ppm | +102.134454 | +9.983936 |
| P02 drift ms | -0.128051 | -0.282362 |
| P02 phase P-P ms | 0.910572 | 0.936858 |
| P03 intervals | 27 | 609 |
| P03 min/mean/max ms | 45.6177/46.435167/47.1431 | 45.6681/46.439446/47.2231 |
| P03 >2T actual 2048f | 0 | 0 |
| P04 jitter P99/MAX ms | 0.822209/0.822209 | 0.720609/0.783191 |
| P05 T12 P50/P99/MAX ms | 0.0452/0.1535/0.1535 (28) | 0.051/0.1809/0.4978 (610) |
| P06 observer CPU ms / one-core % | 31.25/1.14454 | 390.625/1.07853 |
| P06 peak WS/private bytes | 13545472/4169728 | 13717504/4317184 |
T01/T02 not measured (no P0). Separate P1/P2 time-axis evidence retained. No direct ranking against prior 68f test because actual format/frame/window differ. 2T excludes inter-epoch transition.
## 5. Restoration and request
Original SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, CAT 159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428 exact final binding; topology/default roles restored, prior approved 3-second recovery 144072/144072 exact PASS, journal false, loaded-memory attestation OPEN. Restore app settings if changed.
R2A runner completed, active epochs report lossless; separate 2048f mismatch, 440.106ms transition attribution, actual exclusive OPEN. Independent reviewer decides full P01 continuity/transition and contract compatibility and subsequent directive. No final product PASS, extra rerun, change or next condition initiated.
