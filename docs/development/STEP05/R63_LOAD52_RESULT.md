# R6.3 result — Bit-perfect 3/3 PASS, added CPU load hypothesis screen HOLD
English | [한국어](R63_LOAD52_RESULT_KO.md)

2026-12-11 KST. 52 frames, 48k PCM16 stereo exclusive/event, NORMAL/Pro Audio, 7 credits, existing worker 0→1→0 for 10s each. Exact R5.2 signed driver reused; one user build, zero driver builds/signing. Separate YouTube output confirmed, external load control unconfirmed, concurrent DSD512 untested. Original file and live endpoint recovery reported (not loaded-memory attestation).
Runner c547d4e966fef7391a0e951d95458811418d4e3a; driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb; tester 517c6722aa15cd9c2731ca085bd98c90263e6b01.
ZIP STEP07_R63_Load52_20261211-135444_5ba3702b.zip; 14908489 bytes; SHA256 2DDDF899CC31A829084F3195389A840C1FCCDDBE6DF5D416CB52B16558E174DB.
Manifest 1BD9DFEF70B20FE4E01BDD066DA82969850CFE23CDB2D02EB23CA0B41A416089; BuildIdentity 647412ECFD5484D7763595E72CF0916F6E780D9253404DF67D0B72951B697461; RunStatus 583C1B30FD8C8B531C69B1481504528B3D2C4B66088A06929E6A525CCCFB99ED; SourceBlobs 9125F31D1C1CE783CBB1D3CC32889EF33C06F5B2566107001643C843ED1EBD53; Trials 5C536BD41075F211A6365376A7BF903B572E6E94D82C8B6CEA692D6FA0086A3E.
Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70; tester 35E525C96967A8636B6D7E326CF155637661C8FFEC776758AB1CDEDC8870976C.

|Metric|A1 load0|B load1|A2 load0|
|---|---:|---:|---:|
|Exact frames|480064|480064|480064|
|Effective Hz|48002.7498045|47999.3395625|47995.3014793|
|Drift ms|-.572733333334|.137566666666|.978766666665|
|Phase p2p ms|1.33673333333|6.84926666667|4.6324|
|Jitter P99/max ms|.491866666667/.917766666667|.450966666667/.935766666667|.493566666667/.914166666667|
|Gaps >2T|0|0|0|
|T01 P50/P99/max ms|2.0433/2.6499/3.0351|2.1103/2.6082/3.0091|2.006/2.7095/3.3435|
|T12 P25/P50/P75/P95/P99/max ms|.0051/.0058/.0069/.022/.0384/.5323|.0062/.0348/.0451/.0733/.0994/.1962|.0293/.0638/.3455/.4303/.466/.7351|
|T02 P50/P99/max ms|2.0516/2.6651/3.2169|2.1454/2.6308/3.0159|2.1169/2.8854/3.5442|
|T12 >.3ms count|16|0|2575|
|B54|337|3809|3316|
|B55/repaid ms|0/0|620/36.2229|1219/81.9908|
|B56/added ms|0/0|45/36.2229|93/82.7887|
|B58|337|2222|2265|
|Test process CPU one core %|1.855991547|101.368260874|7.420240870|
|System busy %|6.751218003|8.635485118|3.695971546|
|Peak WS bytes|14307328|14303232|14278656|
|Max private bytes|5091328|5079040|5046272|

Direct raw checks: ZIP SHA256 matches, all 95 manifest file sizes/SHA256 match (only manifest additional). Each P2.bin 9232 records ×52 frames, all 480000 synthetic tokens and 64 zero tail frames exact; record_seq/first_frame and P1/P2 QPC match observations. Total 1440192/1440192. Results.txt each P1/P2 and synthetic gate PASS; zero modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed, accepted=published=9232, terminal5/3, pending/inflight=0. Branch13/53=0. P1 ETL not independently decoded. T01/T02 signal-frame weighted, T12 all records, higher percentile; phase nominal-relative P1 signal records, clock 9229 complete intervals. CPU is first/last Resources delta; B includes worker, not kernel-only cost.

Screen HOLD: B T12 P99 and B58 improved vs A2 but worsened vs A1. B >.3ms fraction 0%, A1 .1733%, A2 27.8921%. Preregistered screen criterion (P99/late/B58 improvement vs both controls) unmet; A1 already fast, external-state confounding not isolated. Added CPU load not established as sufficient for improvement. C-state causality/core scheduling unconfirmed. Same-settings A1/A2 T12 P99 differs ~12.1x. A1 achieves T12 P50 5.8µs, P99 38.4µs without worker; single 10s result, no sustained performance guarantee. Retain R5.2+NORMAL; no artificial load adoption, power-setting changes or unsupported repeat runs. Further candidate limited to direct causal observation (existing evidence and, if warranted, scheduling/idle/timer trace) or actual integrated requirements validation. No product source changes; integrated approval and 60s load/format/lifecycle validation incomplete. Raw evidence/binaries retained on field host.
