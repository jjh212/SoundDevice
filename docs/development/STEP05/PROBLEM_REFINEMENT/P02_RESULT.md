# P02 — Clock and phase test result and verification request
[한국어](P02_RESULT_KO.md) | English

**Status: NOT RUN / blank form.** Complete after actual test. [Directive](P02_DIRECTIVE.md). Full 30s TURN, cumulative P01 + P02.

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
- P02: abs ppm/phase P-P: U ≤9.25/4.02ms, L ≤20/6ms, M/HQ ≤5/2ms — not judged
PCM/termination/recovery, 32/32, actual duration, later P metrics, failure/interruption/unexecuted, preservation of earlier methods, raw links, implementer conclusion and verification request: pending. Append turn records or preserve original links; never overwrite original observations.

## Verifier decision and follow-up directive
Not received/not judged. Record on request using actual evidence and link resulting directive.

### P02-C01 hypothesis, source and regular turn preparation (2026-12-12)

- Authority 677d758e23261fa9932337f871a1db0ff1bec729, accepted baseline 1cc792f2, frozen dedicated tester SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Reanalyzed actual P01 ZIP 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD: 32 P2_observations/Boundary/Clock files. [Derived baseline timeline/debt](P02_BASELINE_CLOCK_DEBT.csv). Full signal records only; QPC 10MHz; original ppm/phase formula reproduced. Regression slope is elapsed-sign observational ppm, not acceptance. Debt B53 adds overdue+floor(T HNS), B56 adds, B55 repays, B54 excluded as one-shot extension. B58 current-to-acx_packet join; P1-B58 QPC-remaining is post-floor delay proxy including log/copy overhead, not direct OS timer latency.
- Baseline P02 19/32: U3/8 L8/8 M5/8 HQ3/8. U44.1 peak debt4.149ms/phase4.8439ms; U88.2/176.4 debt .8957/.8638ms before last full P1, .8032/.7732ms at trace end, drift 1.0482/1.0334ms. U88.2 B54 dominates current27513~27554 after B56, repayment delayed. Eight U B58 median remaining .2368~.2413ms, approximate floor-to-P1 median .2729~.28695ms. B54 not debt. All M/HQ B53~56 zero; eight ppm misses mainly endpoint differences versus regression. B20 to first P1 minus T .0961~.6659ms proxy includes start/processing; OS/load causation not established.
- Hypothesis: extend existing WDF high-resolution wake compensation to guarded deadlines, reduce repetitive guard re-arm lag and long-mode endpoint phase variation. [Candidate](https://github.com/jjh212/SoundDevice/commit/0a4ff09c3cf83ff344c5674b9e3d600e86fad37a) changes only StreamEngine.cpp/.h relative to accepted driver (+49/-2); restores earlier diagnostic PcmDelivery.cpp/.h to frozen baseline blobs, keeps dedicated tester clone. Mapped PCM16 Ultra only: one compensation of blocked short guard re-arm (remaining<=400us), existing EWMA lead, minimum positive 1 HNS; if still early next callback uses original exact re-arm and same floor. Guard re-arms do not train EWMA. Original Ultra first/normal arm, cap400us, 1/8 EWMA, T/8 repayment, B53/54/56 and 750us floor preserved. LowLatency and non-target formats/frames unchanged. Mapped PCM16 M/HQ use full computed clock/debt target as actual processing floor with same EWMA lead/fresh arm; 250us start seed is a candidate based on wake proxies, not confirmed long-mode calibration. Never process before target. No WDF lifetime, ACX notify, slot/ABI, priority, resolution or measurement changes. No D01 worker/spin, B01 extra advance or failed clamp. Additional callbacks, CPU and phase regression possible; no improvement claim before field evidence.
- [Runner](Run_P02_Turn01.ps1) invokes [incremental helper](Build_P02_Clock.ps1), exact 44-row map with two replacements, cached WDK x64 Release, compile/link evidence, unsigned/signed hashes. Reuse existing signer; normalized core equivalent, lab INF DriverVer only, catalog membership and installed DriverStore identities. Frozen P01 PcmPSeriesTest.exe and receipts, no rebuild. Existing rollback/function check. One high-load 32×30s turn, cumulative P01 safety and P02 abs ppm/phase U9.25/4.02 L20/6 M/HQ5/2; stop/rollback on P01 regression; collect whole turn on P02-only miss; later P record-only. Preserve exit/Clock, no extra 180s. Raw ZIP/manifest plus review ZIP including P2_observations. Actual Windows build/sign/test pending.

### P02-C01 first invocation — disk-space preflight hold (NOT RUN)
- Operator console: STEP07_P02_Turn01_20261212-230324_74875ebe. PREFLIGHT: At least 12 GiB free required for raw trace evidence (conservative proposal, not measured bound). EXIT2, HOLD, P01=0/32, P01_P02=0/32, RECOVERY=NOT_NEEDED. Stopped before build/sign/install/measurement; not a P02 performance failure.
- Console-reported full ZIP SHA256 B810CF80F24310BCC2F9401566A7D7866200C6897D61CBF38B7E3084BBC8637F, review SHA256 3738311AEBDE4D14EF00E1AB723CC5973E3643A526E39F72D1A99704B94FCBE3. Files not received, hashes/free space not independently verified. Preserve existing 12 GiB preflight, evidence, caches and rollback; free space by moving redundant archives to another storage location, then rerun same script. No product/tester/gate change. NOT RUN.

### P Series environment correction
Per updated designer directive b353d3373b3192858274674f92d8624488736a31, no separate unloaded/low/high load or external application/playback/browsing requirement. Earlier high-load wording remains historical, not applicable. Runner changes directive SHA, environment description, default usage note and status only; preserve actual snapshots, resource measurement, cumulative P01/P02 gates, candidate, frozen tester, 32×30s, build/sign/recovery. Prior invocation stopped in preflight; no performance trial.

### P02-C01 regular turn — not adopted
Run 20261212-231825_83d8fc47, runner 05120aa627fee05f447d2f8fb868b5f616a49b51, source 0a4ff09c3cf83ff344c5674b9e3d600e86fad37a, amended directive b353d3373b3192858274674f92d8624488736a31. No external load requirement. All 32×30s collected; EXIT0 means collection only. PCM/P01 32/32; P02 13/32 (U2 L6 M2 HQ3). B11/13/31 zero; four >2T gaps U44.1k two, 48k one, 96k one, record for later P. Baseline 19/32 vs 13/32, environment not controlled identically. Candidate rejected. [32-case metrics](P02_TURN01_METRICS.csv) extracted from Trials.csv, nine significant digits, original gates preserved. M/HQ phase passes all but 11 ppm failures; unchanged L has two ppm misses. Reassess causal evidence before next candidate. No later P started.
Build/sign succeeded; unsigned SYS CA0833306FFF2F8D67C097BE3275A5CA4F48D56F0429F13B5161220C6C1B1E17, signed SYS 4D9088108CA985D3B9194865D849907091EE4FAC4AB8327580489D2A40CA3E95, INF 202E1CC9BF4AEFB28052AE80346755EDF165AAEFFDC19B49ED52C37D5EBCF1A1, CAT 7AE7EC2DA45EF6EECE956A20A3EA2170EE5A81CAF83FEC2694389CA39B195AC0. Frozen tester 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Rollback PCM 144072/144072 PASS per console; route priority unverified.
Raw ZIP 1387420042 bytes, SHA256 8848E1A9D712CBA50A9265D2B6F554D932C04F9E2BAF0F2B2B729AC7F8ABC2CA restored from four stored 7z volumes (419430400×3 +129129044 bytes), matched console. Verified all 734/734 manifest sizes and hashes, 735 ZIP entries. No independent full PCM re-decode or ETL decoding; tester metrics used. Raw retained on test host, Git contains results, hashes and metrics.
Designer instruction 2026-12-12: include automatic splitting in future test invocation, >400MiB use 7-Zip -t7z -mx=0 -v400m, preserve original, skip smaller ZIP; split new run archive without overwriting previous volumes, independent of test verdict. Current archive already split.

### Independent decision
P01 32/32 preserved, P02 13/32 FAIL, C01 not adopted. Review ZIP 603 shared manifest entries matched; incomplete full-volume access prevents independent full hash verification. [Independent review and C02 directive](P02_C01_INDEPENDENT_REVIEW_C02_DIRECTIVE.md).

### P02-C02 pre-candidate learning and narrowed scope
- Apply amended overall plan §0.1 4be9a9de337c3e66368464648119e204ec158506. Preserve P01 frozen 1cc792f2 and failed C01 0a4ff09c. C01 13/32 vs P01 19/32, PCM/P01 32/32; external environments not identically controlled.
- Prior clamp 53215489 drift1162.3496ms, five >2T: reject interference with debt recovery. MappedArm e2a0cb67 non-Ultra fresh-arm mixed improvement/regression: insufficient grounds for reuse. B01 6453b2a1 extra advance phase5.1173→5.4094ms, three >2T unchanged: reject extra advance. D01 worker BugCheck0x20: no reinstall. Preserve R5.2 successful path. See overall plan §2 and prior independent reviews.
- Reanalyzed 32 C01 restored ZIP P2_observations/Boundary pairs, complete signal records. Phase proxy from B20=(P1_QPC−B20_QPC)/freq−(first_frame+frame_count)/rate; B20 not exact m_StartTime, absolute offset approximate; gates unchanged. U zero repeated B58 for same current across eight cases; median remaining .2343–.2393ms, approximate floor-to-P1 .2814–.2998ms (P01 .2729–.28695ms). M/HQ also zero repeated B58 for same current. No evidence that additional C01 guard call produced repeated B58, no causal attribution of phase deterioration to guard re-arm. Seven U regression slopes 22.44–26.35ppm, U44.1 -0.33ppm/phase5.3034ms. M48k first/last .8639/.0369ms, lag1 autocorr .0768; HQ48k .1925/.4632ms, lag1 .0128. All M/HQ abs regression slopes within 5ppm, endpoint misses separate; weak evidence for prediction by previous phase alone. L96k first/last .0725/.8250ms; L unmodified in C01, causality unresolved.
- Considered all-mode safety-floor-bounded EWMA arm differs from C01 in arm limit but lacks new evidence for reducing M/HQ endpoint scatter; risks repeating MappedArm/B01 direction. Do not adopt, distribute or field-run that draft. No arbitrary correction constant. Narrow remaining research to separating U nominal deadline/debt/actual wake and M/HQ endpoint wake scatter. No new product candidate or field result issued. Next valid candidate retains 32×30s and automatic 400MiB splitting contract; no additional approval/test gate.

### P02-C02 narrowed search — idealized substitution of actual guard timing
- Rehashed restored C01 ZIP: 1387420042 bytes SHA256 8848E1A9D712CBA50A9265D2B6F554D932C04F9E2BAF0F2B2B729AC7F8ABC2CA. 32 P2_observations/Boundary pairs; complete signal records only (first_frame+frame_count<=rate*30). B58 current joins acx_packet 1:1, no repeated current. QPC 10MHz; floor proxy = B58 qpc_lo+qpc_hi*2^32 + (flags+eos_bytes*2^32) HNS. Independent offline substitutions min(actual P1 QPC,floor proxy), A) remaining<=50us, B) all B58; other timestamps unchanged. Recompute existing nominal/elapsed-1 ppm and phase p-p. Counterfactual screening, not replay of subsequent notify/debt/wake/refill dynamics, product prediction, bound or qualification. Raw data unchanged. [32-case derived table](P02_C01_GUARD_SCREEN.csv).
- Actual→A→B pass U 2→2→2, L 6→6→6, M 2→2→6, HQ 3→3→5, total 13→13→19. A coverage U1220/221304, M1996/24000, HQ195/2400, L0/160066; B58 matches U31317, M11431, HQ1147. U misses remain after B58-only substitution. M/HQ unguarded phase P95-P05 .309935–.524570ms vs ~.15ms endpoint difference for 5ppm at 30s (different metrics). Insufficient new evidence for whole-problem guard elimination/earlier re-arm/short stall. Reviewed WDF high-resolution timer resolution and callback dispatch variation: https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers and https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimer (2026-12-13). Periodic timer callback delay may vary as well. Reject simple API substitution, retry of D01, arbitrary lead changes and system timer-resolution changes. [R6.4 evidence](../U01_R2_R64_TIMER_DISPATCH_EVIDENCE_KO.md) correlates resolution requests with some gaps, not per-timer arm→callback measurement.
- Remaining boundary: actual WDF one-shot expiration/dispatch→P1 scatter and interaction of U guard/debt. No per-packet arm/expiry/entry timestamps to establish cause and select a new minimal product change. C02 performance candidate not selected. Preserve C01 frozen revision/results and restore two driver blobs on working branch to P01. Tester/gates/environment/recovery unchanged. No request to field-build/retest the reverted baseline. P02 NOT COMPLETE; no new approval or qualification gate.

### P02-C02D — direct timing diagnosis prepared (NOT RUN)
Existing P01/C01 and R6.4 data lack same-packet timer arm/entry observations. Rather than repeat failed lead or guard-only hypotheses, isolate deadline delivery, first callback delay, guard rearm and final callback→P1 delay. C02D is a diagnostic-only build from P01, not a qualification candidate. Source a944dae812b524eca099824dfffb34f2dd90978b changes synthetic traces only in StreamEngine.cpp/.h and PcmDelivery.cpp. Preserve R5.2 EWMA, 750us, T/8, WDF arguments/lifecycle, PCM/ABI and frozen tester. B59 nominal deadline, B60 selected debt/protection-adjusted deadline, B61 first arm due proxy, B62 first callback entry, B63 final arm due proxy, B64 final entry; detail=flags+eos_bytes*2^32, QPC-converted HNS. B61/63 approximate requested due just before WdfTimerStart, not internal expiration; B62/64 after callback context retrieval. packet=current=completed packet. All periods >=10ms, every 128th shorter-period packet, independent of results or end. Emit after P1 and notify return; ETW/lock overhead may affect next packet, so not qualification evidence. Keep 32×30s matrix, no external load/180s/additional approval, stop/restore on P01 safety failure. Record unchanged thresholds only, no P02 adoption/P03 authorization. [Runner](Run_P02_C02D.ps1), [build helper](Build_P02_C02D_Clock.ps1), reuse signer/tester/recovery. Raw ZIP >400MiB auto 7-Zip store split, retain original, no overwrite, transfer failure separate. Windows build/measurement not performed; instrumentation effect and compilation unverified.
