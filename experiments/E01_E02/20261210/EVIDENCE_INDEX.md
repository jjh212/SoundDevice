# E01/E02 evidence register — R01–R15 (2026-12-10 KST)
English | [한국어](EVIDENCE_INDEX_KO.md)

Preserve all successes, failures, holds and unsuccessful attempts. Separate individual gate outcomes from overall acceptance. Retain R09 49-frame PCM exactness PASS and overall real-time clock FAIL simultaneously. Do not overwrite earlier observations.

| Run | Report / data | Status | Raw evidence still pending |
|---|---|---|---|
| R01 | [3 ms CSV](3ms_results.csv), [report](REPORT.md) | E01 measurement HOLD; E02 PASS | original results, ETL, submission/event CSV, build logs, patch, hashes |
| R01-A | [report](R01A_OFFLINE_REFERENCE.md), [summary](R01A_reference.csv), [input hashes](R01A_input_hashes.csv) | 180s original 3ms jitter reference recovered offline | two CSV originals received and analyzed, ETL remains local |
| R02 | [3 ms CSV](3ms_results.csv) | E01 3 ms PASS | original results, ETL, submission/event CSV, registry backup (private) |
| R03 | [report](REPORT.md) | sub-3 ms negotiation FAIL | original capability log |
| R04 | [report](REPORT.md) | 1 ms constraint negotiation PASS | original capability/build logs, patch, package hashes |
| R05 | [console](1ms_search_console.txt), [CSV](1ms_search_results.csv) | mixed; 67-frame PASS | native ETL/event/submission CSV, original file hashes |
| R06 | [console](49frame_tuned_console.txt), [CSV](49frame_tuned_results.csv), [sender stats](49frame_sender_stats.txt) | 49-frame FAIL 6/6 | original ETLs, submissions, event/stats CSV |
| R07 | [summary](R07_DiagnosisSummary.csv), [report](R07_OFFLINE_DIAGNOSIS.md) | stale packets 186/186 | six per-packet diagnosis CSVs |
| R07-A | [offset CSV](R07_A_delta_frames.csv) | -98 frames 186/186 | same per-packet originals |
| R08 | [result](R08_RESULT.md), [CSV](R08_results.csv), [observations](R08_observations.txt) | dual-observation FAIL | ETL, patch, full build log, package hashes |
| R08-A | [report](R08_A_TIMING_ANALYSIS.md), [summary](R08_A_timing_summary.csv) | timing correlation | R08_Detail.zip received and hashed, not yet transferred to Git |
| R09 | [report](R09_RESULT.md), [console](R09_console.txt), [CSV](R09_results.csv) | PCM PASS; overall real-time clock FAIL | original ETL, event/submission/dual/clock CSV, patch, full build log, package hashes |
| R10 | [report](R10_RESULT.md), [observations](R10_observations.txt), [CSV](R10_results.csv) | PCM PASS; overall real-time clock FAIL | full console, ETL, completion/clock/dual/submission/event CSV, patch, build log, package hashes |
| R11 | [plan](R11_BASELINE_DESCENT.md), [result](R11_RESULT.md), [CSV](R11_results.csv), [clock](R11_clock.csv), [console](R11_console.txt) | 67-frame 10s 3/3 PASS; 60s PCM FAIL; 66/65 not run | original ETLs, event/submission CSVs, original results/clock CSVs, build log, generated source/EXE, hashes |
| R12 | [plan](R12_BASELINE_68.md), [result](R12_RESULT.md), [CSV](R12_results.csv), [clock](R12_clock.csv), [console](R12_console.txt), [driver hash](R12_driver_identity.csv) | 68-frame first 10s PCM FAIL; driver file hash match; stopped | original ETL, event/submission CSVs, original results/clock/identity/hash CSVs, console/build log, generated source/EXE |
| R13 | [plan](R13_BASELINE_96.md), [result](R13_RESULT.md), [CSV](R13_results.csv), [clock](R13_clock.csv), [console](R13_console.txt), [driver hash](R13_driver_identity.csv), [file hashes](R13_file_hashes.csv) | 96-frame 4/4 PCM and provisional clock PASS | 22 local artifacts listed by hash; original bytes not received |
| R14 | [plan](R14_DESCENT_88.md), [result](R14_RESULT.md), [CSV](R14_results.csv), [clock](R14_clock.csv), [console](R14_console.txt), [power](R14_power.txt), [hashes](R14_file_hashes.csv) | 88-frame 4/4 PCM and provisional clock PASS; new jitter criteria pending | 23 local artifacts listed by hash; originals not received |
| R15 | [plan](R15_3MS_REFERENCE.md), [result](R15_RESULT.md), [console](R15_console.txt), [hashes](R15_file_hashes.csv) | HOLD: original 3ms package file matched; reported min 1.0204ms; no measurement; 1ms file restored | 14 local artifacts listed by hash; originals not received |
| R15-A | [plan](R15A_PROPERTY_READ.md), [result](R15A_RESULT.md), [console](R15A_console.txt) | read-only: two interfaces found, specified property not found (0x25) | PropertyRead.txt, PropertyReader.cs originals and hashes |
| R15-B | [result](R15B_RESULT.md) | actual extended key on Speaker0; prior query GUID typo; no changes | original console/property/SDK files and complete hashes outstanding |
| R15-C | [plan](R15C_RESTORE_REFERENCE.md), [result](R15C_RESULT.md), [console](R15C_console.txt), [hashes](R15C_file_hashes.csv), [property hex](R15C_property_backup_hex.txt) | original package and property deletion PASS, minimum still 1.0204ms HOLD, 1ms package and property restored | 16 original local files outstanding |
| R16 | [plan](R16_R17_CONTRACT_REFERENCE.md), [result](R16_RESULT.md), [contract](R16_contract.csv), [hashes](R16_file_hashes.csv) | FAIL: reported 1.0204ms and actual 67/96 open after original package and property deletion; 1ms files/property restored; zero PCM trials | 17 original local files outstanding |
| R19 | [plan](R19_DESCENT_80.md), [result](R19_RESULT.md), [results](R19_results.csv), [clock](R19_clock.csv), [console](R19_console.txt), [hashes](R19_file_hashes.csv), [comparison](E02_FRAME_COMPARISON.csv) | 80 frames PCM/temporary clock 4/4 PASS; jitter P99 increased | 23 original files outstanding |
| R20 | [plan](R20_DESCENT_72.md), [result](R20_RESULT.md), [results](R20_results.csv), [clock](R20_clock.csv), [console](R20_console.txt), [hashes](R20_file_hashes.csv), [comparison](E02_FRAME_COMPARISON.csv) | 72 frames PCM/temporary clock 4/4 PASS; P99 jitter 0.5522ms | 23 original files outstanding |
| R21 | [plan](R21_DESCENT_64.md), [result](R21_RESULT.md), [results](R21_results.csv), [clock](R21_clock.csv), [console](R21_console.txt), [hashes](R21_file_hashes.csv), [comparison](E02_FRAME_COMPARISON.csv) | FAIL on third 10s trial; 64 wrong-position frames; min interval 2.6us; 60s not run | 20 original files outstanding |
| Day close | [handover](DAY_CLOSE_R21.md) | designer stop at R21; preserve 72-frame provisional candidate | no new tests authorized |


## Original scripts
All 11 available original scripts registered under [scripts/](scripts/). All 11 Git blob SHA-1 values match those calculated from the current conversation's local originals. [SHA-256 and size register](EVIDENCE_HASHES.csv). The earlier R08/R09 plan limitation about unregistered scripts is now resolved. Do not assume that separately delivered versions with the same filename are identical to the current originals.

## Raw evidence incomplete
R08_Detail.zip 629986 bytes, SHA-256 f4ea1df52d3aef1e298af14c2694d4e024527c9c732ca480c913937510a2f017, Git blob SHA-1 66c5e23da8ec56cb9daf7636022f8fdabee1c5bb. Actual archive and its two CSV members verified in the conversation environment. The binary cannot be passed directly to the connected GitHub write tool and is not yet registered as a Git object. Preserve archive and register after verifying byte identity. Other local raw evidence must be obtained from the Windows lab. This register does not claim that all raw evidence is already registered.

Only synthetic PCM and materials free of private information, protected media and signing secrets belong in the public repository. Review ETL, device lists, paths, certificates and binaries for publication; preserve private materials safely and record publishable hashes/summaries and retrieval procedures. Do not distribute test-signed packages as production drivers. This is experimental history based on user reports and supplied evidence, not independent approval.
