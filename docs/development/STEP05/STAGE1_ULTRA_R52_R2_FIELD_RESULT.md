# STEP05·06·07 — U01-R2 first integrated field result and independent review request
[한국어](STAGE1_ULTRA_R52_R2_FIELD_RESULT_KO.md)

2026-12-11 KST. [Approval](https://github.com/jjh212/SoundDevice/blob/20fe91aa554c7564d757d2dc39cc5b0525cef2e5/docs/development/STEP05/STAGE1_ULTRA_R52_R2_REVIEW.md), [implementation](STAGE1_ULTRA_R52_R2_IMPLEMENTATION.md). **Normal integrity/continuity screen45/45, controls3/3, R6.2 goals missed, overall HOLD.** Single approval consumed.

## 1. Identity and evidence checks
- Approval: 20fe91aa554c7564d757d2dc39cc5b0525cef2e5; driver source: 1cc792f2c234e2e0985143571127f1b17b3d6677; tester source: f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- Runner: 8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd, Run_Integrated_U01_R2.ps1 blob 3e30cde755f2ba042be1cce9540fad08fd8e0e32; SHA256 B9171347E610436640CE7E6CB04B52444836F32F1585FE15404219A5A315E9A6.
- ZIP: STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip, 380663693B, SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB.
- Unsigned SYS (field report): 10062BC63D953FF050AF50E95B25E6AC366FC2D8279CBE64996AE5F760E782FA; signed SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

Direct submitted ZIP SHA256 and 994/994 manifest lengths/hashes match; only manifest itself extra. Actual SYS/INF/CAT/tester/runner5/5 match; runner Git blob recomputed. SourceBlobs44/44 match pinned runner Base/Diagnostic, previously checked runner map against candidate tree44/44. Three tester source entries and original provenance, five copied original manifest/build/status/product-map/tester-map hashes match. Original failed U01 ZIP verification and manifest83/83 are field records, not separate direct analysis of original ZIP. Windows parser0(5.1.26100.10248), field build/sign/install success, tester build=false/reuse=true, driver reuse=false. Unsigned SYS reported in build identity; unsigned bytes not archived. Signer thumb4FBA74B65B856551C8AB7639AA7AD75AADAE7360, expiry2026-12-12 03:20:06 KST, field signature/catalog verification. Free26019356672B, single-use marker present. Restored original installed file/live endpoint recorded, not loaded-memory attestation. Raw user ZIP retained, not published to Git.

## 2. Normal and control results
A52 first, A4×60s, B01–B39×3s, C01_RESTART_1/2×3s, three controls all executed. 363s signal, supplement141.1709203s/240s, Exit0=COLLECTED_REVIEW_PENDING. Trials45/45 integrity/continuity/cleanup/raw/session/normal screen true, tester exit0, B11/B13/B53=0, >2T=0, field P1/P2/synthetic exact100%. Normal155002 records,32601751 frames, P2.bin total205232988B. Direct decode45/45 TerminalStatus104B: state5/reason2 or3, accepted=published=result counts, pending/inflight/missing0, first_missing Unknown,45 unique sessions. Results error/ETW lost/malformed0. A52 P2 independent full signal2880000+72 zero tail frames exact(55386 records,2880072 frames, seed2762450592). Other44 verified result/terminal/manifest, not independent regenerated payload comparison; no independent P1 ETL decode.
- C05_C06_IDLE_C07: ControlChecks15 PASS, IDLE_PUBLIC_CONTROL_GATE PASS.
- C06_NO_CREDIT: intentional state6/reason4, accepted3/1440, published2/960, first_missing960/missing480, pending/inflight0; exact-prefix gate PASS.
- C06_ACTIVE_CANCEL: actual_running_queued_cancel=1,error995/bytes0, RUN state2, pending2→1/inflight0, accepted/published1/4800 preserved. Deliberate subsequent no-credit terminal6/4 accepted3/14400,published2/9600,first_missing9600/missing4800,pending/inflight0. ACTIVE_QUEUED_CANCEL_EXACT_PREFIX_GATE and NO_CREDIT gate PASS. Intentional control state6 distinct from normal failure. Does not cover actual in-flight cancellation/EOS/power-release. Control payload not separately decoded.

## 3. Long-run performance(48k16,NORMAL7 credits)
| Mode (frames) | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms | Jitter P99/max ms | abs ppm | Phase P-P ms | R2 proposal |
|---|---|---|---|---|---:|---:|---|
|52|1.9827/2.6743/3.3207|.0958/.4645/.7614|2.1221/2.8407/3.5628|.476167/.945567|2.181726|4.099633|WITHIN|
|72|2.9902/3.3353/3.9122|.0398/.1697/.7712|3.0317/3.4209/3.9804|.5013/.8988|3.786747|1.2469|WITHIN|
|480|19.9344/20.4357/20.9125|.0455/.3283/.5789|19.9928/20.515/21.0121|.5682/1.3674|7.639665|1.431|EXCEEDED|
|4800|199.8645/200.5073/200.6775|.0665/.4472/.6749|199.9519/200.5529/200.7437|.756/.8686|2.447418|.9498|EXCEEDED|

A52 exceeds eight of 13 R6.2 metrics: T01 P99,T12 P50/P99/max,T02 P50/P99/max,PhasePP; jitter P99/max, abs ppm,T01 P50/max within, continuity0. All R2 A52 criteria within. A72 R2 within; A480 max jitter1.3674>1.0ms and abs ppm7.6397>5; A4800 T01 P99 200.5073>200.5ms and jitter P99 .756>.6ms. A480/4800 miss performance, pass integrity/continuity; safe misses allowed continued collection. B39+C01 2=41 SHORT_SCREEN_OK_LONG_RUN_NOT_APPROVED. Ultra B01/05/06/12/16/20/24/28/32/35 all exceed R6.2 and R2 short observations(all abs ppm, B05 additional R2 max jitter); 3s does not establish long-run performance. Not all160 format/mode combinations field tested.

## 4. Prior comparison and margin
| A52 metric | R6.2 success | U01 failure | U01 retest | Prior driver comparison | U01-R2 |
|---|---:|---:|---:|---:|---:|
|60s complete|yes|no|no|yes|yes|
|B11 late|0|1|1|0|0|
|>2T|0|0 prefix|1 prefix|2|0|
|Jitter P99 ms|.485867|.476367|.463667|.475667|.476167|
|Jitter max ms|.952867|1.020667|1.248767|1.268467|.945567|
|abs ppm|9.243688|24.130361|19.979866|3.423422|2.181726|
|Phase P-P ms|4.019267|3.590367|6.195867|4.236833|4.099633|
|Min pre-release margin ms|not available|not available|.0471|.2325|.2083|
|Median margin ms|not available|not available|.7554|.9387|.9235|

Prior values from fixed reports, current directly submitted ZIP. A52 signal span2879916 frames/59998.3809ms, drift+.1309ms, Hz47999.8952772,55383 intervals,min/max .757/2.0289ms. Pre-release→previous P1 sequence-aligned margin55382 observations(excluding two prerolls/zero tail), min .2083/median .9235ms,10MHz QPC; not actual callback or ReleaseBuffer return latency. B54=22263,B55=8277/549.1552ms repaid,B56=629/549.1552ms added,B57=54/last lead .2916ms,B58=14336. Reconstructed debt max3.1836/final0ms,45582 boundary rows,B50 only3; not full notification-return guard measurement. Across normal sessions B54=34705,B55=12061/801.7665ms,B56=920/805.7566ms,B57=74,B58=21110; do not interpret aggregate difference as internal debt. A52 process CPU one-core8.39535%, peak WS31502336B,max private22335488B(whole tester, not kernel-only).
No supply interruption in this U01-R2 trial, R6.2 max jitter target restored, within R2. Prior driver comparison >2T2→0. Single uncontrolled run cannot establish complete regression closure or specific line causation. Five usage snapshots Chrome18/WebView2 6/audiodg1/Explorer1, playback/route not reported; no unloaded/controlled-load claim.

## 5. Status
45/45 screens,3/3 controls,2/4 long-run R2 within,A52 R6.2 missed. Six NOT_RUN_HOLD: C02_FULL_EOS,C03_PARTIAL_EOS,C04_ZERO_EOS,C06_INFLIGHT_CANCEL_RACE,C08_POWER_RELEASE,C09_PRIOR_DEFECTS. Historical raw and Stage2/3 locked, overall HOLD/IntegratedApproval=false. Original restoration confirmed. No additional run/source/runner edits. Request independent review and next decision; no additional designer field action.
