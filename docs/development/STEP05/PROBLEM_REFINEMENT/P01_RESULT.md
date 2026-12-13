# P01 — Supply interruption test result and verification request
[한국어](P01_RESULT_KO.md) | English

**Status: NOT RUN / blank form.** Complete after actual test. [Directive](P01_DIRECTIVE.md). Full 30s TURN, cumulative P01.

## Actual change and test identity
Turn number / date / inherited SHA / candidate SHA / change and hypothesis / runner, tester, SYS/INF/CAT hashes / load, format, environment / raw location and hash: pending.

## 32 combinations
| Mode | kHz | frames | Actual s | PCM | Cumulative P verdict | Evidence/notes |
|---|---:|---:|---:|---|---|---|
| U | 44.1 | 48 | — | — | — | — |
| U | 48 | 52 | — | — | — | — |
| U | 88.2 | 96 | — | — | — | — |
| U | 96 | 104 | — | — | — | — |
| U | 176.4 | 191 | — | — | — | — |
| U | 192 | 208 | — | — | — | — |
| U | 352.8 | 382 | — | — | — | — |
| U | 384 | 416 | — | — | — | — |
| L | 44.1 | 66 | — | — | — | — |
| L | 48 | 72 | — | — | — | — |
| L | 88.2 | 132 | — | — | — | — |
| L | 96 | 144 | — | — | — | — |
| L | 176.4 | 265 | — | — | — | — |
| L | 192 | 288 | — | — | — | — |
| L | 352.8 | 529 | — | — | — | — |
| L | 384 | 576 | — | — | — | — |
| M | 44.1 | 441 | — | — | — | — |
| M | 48 | 480 | — | — | — | — |
| M | 88.2 | 882 | — | — | — | — |
| M | 96 | 960 | — | — | — | — |
| M | 176.4 | 1764 | — | — | — | — |
| M | 192 | 1920 | — | — | — | — |
| M | 352.8 | 3528 | — | — | — | — |
| M | 384 | 3840 | — | — | — | — |
| HQ | 44.1 | 4410 | — | — | — | — |
| HQ | 48 | 4800 | — | — | — | — |
| HQ | 88.2 | 8820 | — | — | — | — |
| HQ | 96 | 9600 | — | — | — | — |
| HQ | 176.4 | 17640 | — | — | — | — |
| HQ | 192 | 19200 | — | — | — | — |
| HQ | 352.8 | 35280 | — | — | — | — |
| HQ | 384 | 38400 | — | — | — | — |

## Cumulative decision and submission
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination — not judged
PCM/termination/recovery, 32/32, actual duration, later P metrics, failure/interruption/unexecuted, preservation of earlier methods, raw links, implementer conclusion and verification request: pending. Append turn records or preserve original links; never overwrite original observations.

## Verifier decision and follow-up directive
Not received/not judged. Record on request using actual evidence and link resulting directive.

## P01-D01 fault-boundary observation preparation (2026-12-12)

- Baseline 1cc792f2; reuse [Stage 3 causal evidence](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_SUPPLY_ROOT_CAUSE.md) and [C-S3-01 counterexample](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY.md). Original ZIP not directly accessible; no new raw verification claimed.
- B31 generation 158770 has an invalid slot and no B01/02 or successful producer submission record. B01 follows gLock and synthetic observation; producer CSV follows successful return, so absent callback cannot be distinguished from delayed registration. Do not apply C-S3-02 before evidence.
- P01-D01 is **diagnostic-build only**, not a product fix. Add two aligned atomic stamps per PcmSource at SetRenderPacket entry and immediately after PcmSubmit acquires gLock; reset with slots. Existing 26-word B59/B60 events immediately before B31 carry last raw entry/lock generation in flags and observation presence in eos_bytes (0/1). Reuse B31 flush. No changes to normal P1/P2, ABI, frames, timer, EOS, fault verdict or tester EXE. Excluded in non-diagnostic builds.
- Within the same source/epoch fault snapshot, B59 matching failed generation and B60 previous supports a race between callback entry and gLock; both matching calls for registration/observation analysis; both previous supports no observed callback entry but cannot establish producer wake/ReleaseBuffer/ACX delivery from existing records. Last snapshots alone have concurrency, reset, wrap and instrumentation overhead limitations. Diagnostic evidence only; no reproduction means unresolved.
- [Incremental build runner](Build_P01_Diagnostic.ps1) reuses B01 build flow and 44-source map, replaces only 3 blobs and preserves tester. No signing or installation. Windows build/sign/field test not performed. Diagnostic does not substitute for the 32×30s P01 acceptance turn; no added 180s gate. Never freeze diagnostic candidate as an accepted product.

### P01-D01 incremental build result
- Submitted ZIP `SoundDevice_P01Diag_20261212-211707_398f627f_UnsignedBuild.zip`, 32334 bytes, SHA256 4D037B3BEC4876D0DBC52FEE2CA61CE6248173555AF5FDE3DDF9926CF0299321. Direct CRC 4/4, SYS/INF hashes match BuildIdentity; 44 unique source-map rows with 3 changed blobs matching the candidate. AMD64 PE32+ security directory (0,0), unsigned.
- Candidate c5da72b452fe0cfa792645ae4c311753dcb1cdac, SYS 57856 bytes 7B344AB0F0C2632B30C58D988D23A76A5B04914B74DDDC402FFE8195C58FA761, INF 4273 bytes 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3. BuildIdentity SHA256 76E184C871AAD3AF123D5501F56455ECC874506651046324C866B3B83A6483E6, SourceBlobs SHA256 E64AFB5DB8F95D566A7AE8938933D79A65BD5C3D42C91D86DB2F35E07029FF54.
- Submitted console shows successful x64 MSBuild compile/link without displayed errors or warnings. Detailed log/binlog absent from ZIP (retained on host, hashes in identity), not directly independently inspected. Initial duplicated runner generation corrected in c5da72b452fe0cfa792645ae4c311753dcb1cdac before successful actual build.
- [Signing runner](Sign_P01_Diagnostic.ps1) reuses B01 signing flow and existing certificate 0E68E3B06A37FF62454387597B7BB463242015CB. Retain 4-file pins, normalized SYS equivalence, CAT membership and trust checks. Signing/install/field not performed; 32-case P01 acceptance unresolved.

### P01-D01 signing result and fault-reproduction preparation
- Submitted `SoundDevice_P01Diag_20261212-212108_f6de49d4_LabSigned.zip`, 40463 bytes, SHA256 EB5158CEAFA9488D83F47DF094A97F3361135530422E7418BA4ECF77F0CCEF93, CRC 13/13. SYS 59704B 190F84D225CC4435040FF1A44686D07308F0C197CD9C68B5DA821EEBD011731D, INF 4273B 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3, CAT 2841B 8877A3B5F2D9E2913EC0AFFBE83FC2B3356ADEEEB0B1718243BA5FEF40C0ED31. Direct unsigned/signed prefix comparison excluding PE checksum/security directory matches; certificate table offset 57856/length 1848, normalized SHA256 7842AD79A0FC6F6AC8D1B1A5C61F80B963615739228F953C742EC11A91E83D76. SigningIdentity SHA256 04366F9E4DCF8DE436B454386962530F39DDBDBE41CC01CB0C2A99E5EC350976. Console SYS/CAT and catalog membership checks report zero errors/warnings; existing certificate expires 2026-12-19 01:43:22 KST. No independent Windows trust re-verification.
- [Runner](Run_P01_Diagnostic.ps1) reuses existing B01 field/recovery flow, identical EXE and rollback. Since the B31 incident occurred about 172s into the run, reproduce only A52 48k/16-bit stereo exclusive/event **one 180s run** under existing high load (DSD512 to separate physical DAC, browsing). Diagnostic only, not P01 acceptance or formal Stage3 entry; no new stage approval claimed. No extra confirmation, re-signing or one-use lock. Preserve B59/60/31 in existing Boundary.csv and derived P01FaultBoundary.csv, record other performance values only. Actual external load limited to operator declaration and process observations. Keep recovery, concurrent execution prevention and valid signing/install safety conditions. No reproduction means unresolved, not P01 PASS. Windows execution pending.

### P01-D01 field result and independent review request (2026-12-12)

**Single diagnostic trial: interruption not reproduced; P01 resolution/freeze not established.**

- Actual submitted ZIP `STEP07_P01Diag_A52_20261212-212514_3dbbae46.zip`, 90,078,585 bytes, SHA256 E333A187B4ED5E14B2C28C7D2FD0A6585A5EA57BF33F1E1832E8A4127D800533, direct CRC 106/106 and manifest length/hash 105/105. [Key evidence hashes](P01_D01_FIELD_HASHES.csv), [P01 observation summary](P01_D01_FIELD_OBSERVATION.csv). Large raw ZIP retained in submission and on host; derived table and identity hashes committed.
- Diagnostic source c5da72b452fe0cfa792645ae4c311753dcb1cdac, runner a26599962db27a97b6d080d4d0f0e875c3d701df SHA256 C5A9838B4DCE279CA030E3BF023DC2D04CEA364048FC71A860830809C931C5B2. Frozen EXE f9db0a61 / SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 48k16 stereo exclusive/event 52 frames, 180s, NORMAL/Pro Audio/7 credits, internal load0; external high load operator-declared, app routing not independently observed. No rebuild/re-sign.
- Interruption0, B31=0, B11=0, B13=0. ExecutionErrors producer/receiver/stop_and_drain all NONE; no observed timeout or unexpected FAULT. P1/P2 each 166155 records/8640060 frames (8640000 signal + 60 tail), tester exact PASS, modification/loss/duplicate/reorder/trace loss0. Direct P2.bin record sequence/first frame/format and all 8640060 payload frames verified against synthetic tokens and zero tail, errors0. P1 ETL not independently redecoded; P1 equality from frozen tester. Terminal state5/reason3, accepted=published, pending/inflight0, missing0.
- Boundary.csv 51305 rows, malformed/trace lost0, B59/B60=0. New observations emit only immediately before B31, so this no-interruption run does not distinguish the cause boundary. C-S3-02 prerequisites not demonstrated. Diagnostic stamp effect on performance/races unknown; do not adopt diagnostic build as a product fix.
- Frozen tester exit1 and Trials NormalScreenPass=False are not interruption failure. The fixed tester [L1166/L1179](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L1166-L1179) combines PCM and clock gates in exit code. Clock.csv gaps_over_2T=5, bad=0, MEASURED. **For P01, 2T/clock/jitter/delay are record-only.** Implementer error: runner retained rc=0 as a P01 diagnostic screen condition. Preserve raw outputs and separately classify P01. Future cumulative runner must distinguish exit1 via PCM/terminal/execution/branch/clock evidence without changing the frozen EXE; never accept unexplained exit. No P03 analysis/change.
- Automatic recovery complete. Recovery 3s, direct P2 2001 records/144072 frames token/metadata errors0, tester exact PASS, terminal5/3. Existing SYS/INF file identity and live endpoint/function confirmed; default roles match. App routing/exclusive priority/loaded-memory not verified. EXIT0 is collection/recovery only, not product PASS.

**Independent review request:** review P01-D01 no-reproduction evidence and correction of P01 gate separation; keep prohibition on speculative timer changes, late acceptance and unconditional wait. Determine next minimal P01 resolution action without automatic extra 180s repeats. Product fix and formal 32×30s turn not executed; retain NOT RUN matrix. Do not start P02 or later work.

### P01-D01 independent decision (2026-12-12)
Diagnostic observation accepted, P01 not judged. [Independent review and regular TURN directive](P01_D01_INDEPENDENT_REVIEW_DIRECTIVE.md). Regular 32×30s on non-diagnostic baseline; no automatic extra 180s repeat or P02 start. Raw evidence access limitation recorded in directive.

### P01 regular turn preparation
- Independent directive f5ca69eee731117dd95cc32afd2b0b34cda0b34f. Reuse pre-D01 baseline 1cc792f2, exact R2 SYS/INF/CAT, 44-row map and frozen tester f9db0a61; never D01/B01. Reuse valid signing; if unusable re-sign identical PE core with existing certificate and regenerate CAT, preserving original/actual hashes, core equivalence and signer. No source/build/tester change.
- [Runner](Run_P01_Turn01.ps1): U/L/M/HQ × 8 rates, PCM16 stereo exclusive/event, 30s each, 32/960s, separate DAC DSD512 and browsing. Preserve composite NormalScreenPass, exit, Clock and later-P metrics. Independent P01 gate uses PCM, terminal, execution, branches 11/13/31 and required measurement evidence; exit1 accepted only with proven clock-gap-only failure. Stop on unsafe cleanup and reuse rollback. Windows execution pending.
- Full raw ZIP and manifest retained on host; review ZIP includes all summaries/boundaries/receipts and original SHA. Large P1/P2/observation files remain in complete archive for submission. Actual 32 results NOT RUN.

### P01 regular turn first invocation — install identity mismatch (NOT RUN)
- Submitted full ZIP `STEP07_P01_Turn01_20261212-214539_ff43b1aa.zip`, 1812251B, SHA256 990C97812A6AA4BBA067B5D92902646E8C2021608308E092659DE5128F70A745; review ZIP 501335B SHA256 1E51303650E57D488008721523ED50E96568E824DA434B630B9711CC221C56BD. CRC 78/78 and 75/75, full manifest77/77 verified. Manifest SHA256 F546D0D6EFBE2AFD0FBFDB3CBE96EEDE78759BE51E1305AB4CEB0DCAA235FB7E.
- Re-signed baseline normalized core equal 30D6EDE86DFA683E1144401B55ABC96C71AC90C496E43A8728B68F22839B7D6A (57856B). Expected SYS 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450; installed old SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E with oem102.inf, same INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304. Inference: identical INF caused old store package reuse; detailed SetupAPI cause uncollected. Identity gate prevented all 32 trials, NOT_RUN_HOLD, not a supply failure. Runner d897c2c4c34101030e9b7db50cb643b118c5b38b; RunStatus SHA256 A0B57E44C7D36153A6FD1571AEF69DC8A77CDDD6A0357A8769474DF6138115D9. [Install identity](P01_TURN01_INSTALL_IDENTITY.json), [baseline receipt](P01_TURN01_BASELINE_REUSE.json), [recovery identity](P01_TURN01_RECOVERY_IDENTITY.json), [not-run cases](P01_TURN01_NOT_RUN.csv).
- Restored oem104.inf; recovery PCM 144072/144072 exact tester PASS, roles match. App routing/loaded-memory not verified.
- Correction: [runner](Run_P01_Turn01.ps1) reuses already re-signed exact SYS; **only lab INF DriverVer** changes to current date/version, regenerate CAT and sign with existing certificate; reverse replacement checks all other INF bytes unchanged. Pin core and signed SYS hash. No driver-store deletion or forced removal. Keep installed SYS/INF and verify actual DriverStore SYS/INF/CAT. No product/tester/matrix/P01 gate change. Windows execution pending. Acknowledge initial runner packaging deficiency; resume the same regular test without extra experiment or approval.

### P01 regular turn retry — frozen tester admission conflict, NOT RUN (2026-12-12)

**Installation identity resolved; P01 unresolved. One invocation rejected before ARM, zero actual PCM trials out of 32.**

- Submitted full ZIP `STEP07_P01_Turn01_20261212-215209_a0ea0d36.zip` 1847470B, SHA256 4ADF178990F7F9431B93D96BE72CC196C6CBB51DC839C9E16AF16D614B425135; review ZIP 511331B SHA256 ADDC03718DD7AD6F208E948DDBA1939BEF43217C326BBE7D7E1A5C30442F8BC0. CRC 88/88 and 85/85; direct manifest verification full87/87, review83/83; four omitted large recovery files retained in full ZIP. [Evidence hashes](P01_TURN01_CONFIG_REJECT_HASHES.csv), [derived 32-case table](P01_TURN01_CONFIG_REJECT_CASES.csv). Raw archive retained on host and in submission.
- Runner bb5424cf5f730986d0dc2b2574ed0c1b30d3a679, SHA256 0421319C81432045E7B2C12C8372777F1B8866D13545C0312512F766DBBDBC3E; baseline 1cc792f2, frozen EXE directly hash-matched FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. Reuse signed SYS 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450; INF 0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B, CAT 30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E. Installed and DriverStore oem110.inf identities match receipts. Core equivalence from runner receipt; no product/tester rebuild, no loaded-memory attestation.
- First U 44100/16bit/48f/30s invocation exit2, Failure.txt "HOLD_OR_FAIL: unsupported synthetic test configuration"; only Failure.txt in trial directory, no negotiation/endpoint/caps/trace/PCM/terminal. Trials session0, negotiated0, no PCM measurement. Direct source [configure L64–96](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L64-L96) and [call order L880–933](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L880-L933): L72 admits only 3/10/60/180 seconds; L91–94 admits 3s mapped across rates or historical 48k16 research cases. No 30s admission; merely adding 30 to first condition insufficient. configure precedes endpoint selection, trace and ARM. Not a measured PCM or supply failure. Preserve original FAIL_OR_HOLD_P01 and 31 NOT_RUN_HOLD; acknowledge implementer missed admission audit.
- Automatic recovery successful, oem104.inf file identity, recovery tester exact PCM 144072/144072, terminal5/3, role match receipts. No independent full P1/P2 re-decode; app routing and loaded-memory unverified.
- **Independent review request:** frozen EXE requirement conflicts with 32×30s contract. Request narrow exception to extend only configure duration admissions in existing tester f9db0a61 for 30s, PCM16 stereo, all eight rates, four fixed mapped modes, internal load0; preserve verification, measurements, PCM, terminal, exit and all previously admitted configurations. No product/target/duration change. Final 60/180s multi-rate plan has same restriction; reviewer to determine scope needed for final contract. No unauthorized tester edits, 3s substitution, repeated product installation, or P02 work. Regular matrix remains unmeasured.

### Independent admission-conflict decision
0/32 unmeasured; original tester remains frozen. Designer-directed [P Series dedicated tester duplication and P01 continuation](P_SERIES_TESTER_DIRECTIVE.md) issued.

### P Series dedicated tester clone and P01 resumption preparation
- Directive 09f0d68f60f7b5c481aa3aef4692c805db44e097. Frozen original f9db0a61 PcmStep04Test.cpp blob 39020080957d44d3c49fd900e399be376ce4ba6b and EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 unchanged. [Clone](https://github.com/jjh212/SoundDevice/blob/637af9e72fbe23c1374cc9c8f3d969055d920351/product/e02/tools/PcmPSeriesTest.cpp) blob a8923a17a68449ced2aad3f538230d22200de9da. Only configure changes: admit 30s, require explicit frames for 30s, add mapped PCM16 integer/load0 30/60/180s. Reverse three edits reproduces entire original; all measurement/verification/exit code after configure identical. Preserve prior admissions and caps. [Static 96-case admission table](P_SERIES_ADMISSION_STATIC.csv) checks source mapping/payload and fixed matrix; Windows execution/negotiation pending, no extra 60/180s field trials.
- [Runner](Run_P01_Turn01.ps1) uses existing MSVC x64 C++17/O2 flags in separate BuildPSeries.cmd/Source and PcmPSeriesTest.exe. Verify frozen EXE, clone and two frozen dependency blobs, AMD64 PE and compiler/linker/EXE/log SHA256 in PSeriesTesterBuildIdentity.json, then run 32×30s in same invocation. No intermediate approval. New EXE hash pending actual Windows build.
- Reuse exact three-file package previously installed and verified in 215209_a0ea0d36. No driver rebuild/re-sign/INF change. Preserve rollback and cumulative P01 gate; no P02 work. Actual turn NOT RUN.

### P01 regular turn completed; independent review requested (2026-12-12)

**Implementer self-check P01 32/32 PASS. Request independent P01 freeze and P02 decision.**

- Full ZIP `STEP07_P01_Turn01_20261212-220440_5b0671f5.zip`, 1,386,562,201 bytes, SHA256 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD. Initial parts 002/003 incomplete, replacement parts each 419430400B. Reconstructed stored 7z inner ZIP stream; original hash exact. 733 entries, all 732 manifest-listed files directly verified for size/SHA256 and ZIP CRC; zero missing/extra/errors. [Evidence hashes](P01_TURN01_FINAL_HASHES.csv), [32 actual results](P01_TURN01_FINAL_CASES.csv), [later-P recorded metrics](P01_TURN01_FINAL_METRICS.csv). Large full ZIP and splits retained on host/in submission; derived tables and original identity hashes in Git, not the large raw ZIP itself.
- Runner db1485071b602995fa521fdb2f96a47b0d7f7a8a SHA256 FC12CCA31B147192899C21D9DA3F46C1176A8A895D71647691BD8C7BFF5CE1C4. Product 1cc792f2c234e2e0985143571127f1b17b3d6677, actual reused SYS/INF/CAT hashes match. No driver rebuild or re-sign. P Series tester source 637af9e72fbe23c1374cc9c8f3d969055d920351, blob a8923a17a68449ced2aad3f538230d22200de9da; actual EXE 412160B SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1, all three archived source/dependency Git blobs directly matched. VC14.51.36231. Only dedicated EXE built, original EXE preservation from host receipt. 60/180s static admission only; no field measurement. Recommend reuse of identical P Series EXE; freeze decision delegated to verifier.
- Four modes × eight rates ×30s, PCM16 stereo exclusive/event, 960s, internal load0, high external load operator-declared (separate DAC DSD512 and browsing; actual routing/playback not independently confirmed). Context rate/format/negotiated frames/duration match 32/32, unique sessions32. P1/P2 407814 records and 165936647 exact matched frames including normal tails. P1 ETL decoding/comparison from dedicated tester; implementer directly verified all 32 P2.bin files, raw record sequence/first frame/session/format and all 165936647 uint32 stereo PCM tokens/zero tails, zero errors. Directly checked Results/ExecutionErrors/raw Boundary.csv/TerminalStatus.bin across 32: zero PCM errors, B11/B13/B31, producer/receiver/stop_drain errors, trace loss/malformed, missing, pending/inflight; terminal state5/reason3 all32. Normal end and P01 PASS32/32. Not proof of historical B31 root cause or long-term resolution.
- Original exit0/NormalScreenPass true29; exit1/false3 (U96k one, U192k two, L352.8k one gap >2T). Clock.csv all32 MEASURED/PCM PASS/bad0 consistent with original exit. Four gaps are P03 record-only, not P01 failure. No later-P performance evaluation, analysis or change. All clock/phase/jitter/delay/resources retained in full ZIP. Keep historical long B31 vulnerability for FINAL focused 180s, no extra gate.
- Recovery: oem104.inf restored, 144072/144072 exact tester PASS, terminal5/3; default roles match and exclusive operation receipts. App routing, exclusive priority and loaded-memory not independently verified; recovery P1 ETL not independently decoded.

**Independent review request:** adjudicate P01 regular 32/32, freeze baseline 1cc792f2 and dedicated tester 43D8EC3D… and issue next P02 directive if approved. No P02 work before approval.

### Independent regular P01 TURN review — PASS (2026-12-12)
**32/32 PASS; individual P01 gate passed; P02 authorized.** Freeze product 1cc792f2c234e2e0985143571127f1b17b3d6677 and dedicated tester 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Directly read stored inner ZIP stream from four volumes; SHA256 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD matches; 733 entries, manifest 732/732 length/SHA256 and read CRC match. Checked all 32 Results/Context/ExecutionErrors/BoundaryStatus/Boundary.csv/Clock/TerminalStatus: 32 unique sessions, fixed 32 mappings PCM16 stereo 30s each, 407814 records/165936647 matched frames, B11/B13/B31 and errors/missing/duplicate/trace loss/pending/inflight zero, terminal5/3. Did not independently redecode P1 ETL or all P2 payload; exactness based on tester verdict. Exit0 29, exit1 3 (>2T U96k 1, U192k 2, L352.8k 1), consistent with P01 pass. Dedicated EXE hash directly matched; Git original and clone identical after configure. Original EXE preservation/installation/recovery based on field receipts, recovery Results PCM PASS checked; actual app routing/load and loaded memory not independently confirmed. Historical B31 long vulnerability remains FINAL focused target; no additional P01 test. [Issued P02 directive](P02_DIRECTIVE.md).

## 2026-12-13 — 52/56/60/64/68f 30-second selection preparation (not measured)

Designer authority `c6c07014ac363cbf5925f08646a5df40542e2cf2`. Reuse P01 product `1cc792f2c234e2e0985143571127f1b17b3d6677` and existing signed package; C01/C02/C03 not applied, no product code change, rebuild or re-signing. [Runner](Run_P01_PeriodSelect30.ps1) revision `c7ecdfd0c15938800dccd9df5d35381448801293`, blob `4c231766c3eb1466aeffcf3eec10402eb3d7660e`. Tester copy `product/e02/tools/PcmPeriodSelect30Test.cpp` revision `66cda367e8d3f67fa57ce90ba0306ece7a6c4c12`, blob `b4be65cde3f8f0e602864361b7b3a35709c37298`. Only add the five mapped PCM16 stereo/load0/30s admissions to original PcmPSeriesTest.cpp configure; self-check confirms exact text after configure and all 40 round-half-up mappings against directive. P01 8/8 alone qualifies candidates; preserve clock-only exit distinction and required evidence, compare P02–P06 descriptively; R52 observation itself is not failure. GapDetail.json and applicable GapEvents.csv derive >2T excess, total excess and pre-gap phase recovery from original exact-matched P1 QPC in DelayObservations.csv (original Clock.csv and verdict unchanged; explicitly mark unavailable derivation unverified). Separate D:/SoundDeviceLab/P01_PeriodSelect30; retain durable save/resume, self-recovery and automatic split. Windows parser/tester build, EXE hash, actual install/measurement/recovery remain unverified before field execution. Preparation record only, not a pass, adoption or verification request.

### 2026-12-13 — First field run interrupted (console evidence, 10/40)

Run `20261213-153612_e9a431a8`. Tester build, existing P01/rollback signature verification and installation succeeded. 52f P01 8/8; 56f/44100 P01 pass (two >2T gaps). At 52f, 44100/48000 each had one >2T gap and the other six had zero. 56f/48000 had 400344 exactly matched frames but overall PCM gate HOLD_OR_FAIL, render event timeout or abort, P01_FAILURE_RECORDED. Finalized 10/40, P01 9/10, remaining 30. Detailed cause unconfirmed. Rollback installation succeeded but recovery verification halted on default communications output (eCommunications, index 2) mismatch; PCM recovery check not completed, ActiveRecovery.json retained, exit2/RECOVERY=HOLD/ARCHIVE=NOT_STARTED. Preserve mandatory recovery conditions: identify original communications output via journal BeforeSettingsPath and hash, restore default communications playback device via Windows UI and resume same command. No automatic policy changes, journal deletion or repetition of finalized cases. Console only received; full raw evidence, EXE hash, final performance and recovery completion unverified. Not a final verification request.

### 2026-12-13 — Designer-authorized continuation runner correction (not field tested)
Preserve P01_FAILURE_RECORDED and valid completion markers. Continue without reinstall after confirmed STOP/drain, candidate binding and endpoint; if cleanup is uncertain, check PCM using the existing three-second recovery tester on the same installed candidate, and only if health cannot be confirmed use existing rollback/reinstall. Normal final restoration remains. Communications role mismatch/unavailable becomes advisory only, no Windows setting changes; console/multimedia, device format, signatures, identity and PCM recovery checks retained. Record actual CommunicationsRoleMatch/DefaultRolesMatch. Static comparison confirms unchanged experiment contract, P01 verdict, tester and product. Reuse ten finalized cases and active journal; archive journal and clear only after actual recovery confirmation. Revised runner blob `1cd3f239cdf1e431ccf7120d3575bfa8ac905445`. Windows execution unverified. Supersedes prior manual communications-device restoration instruction.
