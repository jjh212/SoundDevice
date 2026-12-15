# A06-02-R2 — H32 adaptive field results and independent review request
[한국어](A06_02_R2_H32_FIELD_REVIEW_REQUEST_KO.md) · [Directive](A06_02_R2_H32_ADAPTIVE_DIRECTIVE.md) · [Implementation](A06_02_R2_H32_IMPLEMENTATION.md)
2026-12-15 KST · Implementer · Run 20261215-190605_02b2be12 · e471fb33d4cd9d77b51be678df707304a250c2db.

**8/8 negotiated and H=S; P01 3/8 PASS, 5/8 FAIL. Hold R2 adoption.** R1 0/8→3/8, first-last P2 total3.1844803→182.6119764s of target240s. But P2 rate64.0422–65.1837%; final debt10.53–10.56s even in three completed 30s cases. Normal cadence recovery objective not met. Preserve approved P01 gate: three TARGET_PASS are gate results, not normal clock or product approval. Hold final 0.5ms contract. Preserve prior 24 successes and R1/R2 candidates. No further implementation/retest without independent direction. A06-03 waits.

## Evidence
Review11414342B computed SHA256 matches supplied. libarchive extracted293 files/60655550B. All eight Complete Row/manifest/contract hashes match;187/187 present of211 manifest entries match size/SHA;24 excluded P0.bin/P1.etl/P2.bin. Full568910192B two volumes console test OK/supplied hash list only, no Full bytes or binary bytes for independent raw PCM/ETL decode/binary hash. Recomputed three tester source blobs match 964d19d903e4b4ba963e350ed67ee227b150d7df, 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed, 4635c4f17110a094595bc2a0a93dab2aa759f5d4. MSBuild/MSVC14.51.36231 success, existing signer, one install/restore, dependent TU rebuild and INF stamping. Distinguish Authenticode digest from whole-file SHA. Verified all eight P2 seq/first_frame/H and successful submission length/HRESULT/first_signal_frame; recomputed16 P1/P2 clock files' >2T, higher P99 jitter, phase pp. P05 uses tester reports for three successes, failures OPEN; P06 process bracket includes host/consumer/instrumentation.

## Contract and P01–06
Minimum10204→5215→10204hns, default100000. AUDIO/RENDER raw property QueryCR37 bytes0 OPEN. All actual target H. Reported P1=P2 exact22694801f; P0 valid signal22694978f, total successful submission22696088f. Five failures unobserved valid signal732f (2H each); three successes full valid signal and last explicit zero-drain555f unobserved (physical consumption not proven). Reported zero observed PCM/metadata/sequence/raw P0 comparison errors not equivalent to zero missing valid signal across failed cases. R1 exception accounting correction confirmed. Three normal terminals, five state6/reason6/render event timeout or abort. 30s successes generated fewer signal frames due to low actual rate; do not interpret P01 PASS as full nominal signal quantity.
|Hz|H=S|P01|P2 first-last s|P1=P2 exact frames|P0 signal unobserved|P2 rate %|P1/P2 >2T|P1/P2 jitter P99 ms|P2 phase pp ms|Fault|
|---:|---:|---|---:|---:|---:|---:|---|---|---:|---|
|44100|29|FAIL|21.001493|593166|58|64.042202|47/1725|.489204/.743204|7552.318502|B13|
|48000|32|FAIL|15.763195|490880|64|64.872636|37/737|.490933/.726533|5537.454267|B11|
|88200|59|FAIL|22.444879|1288796|118|65.099618|55/1038|.491866/.723566|7834.004622|B13|
|96000|64|PASS|30.003597|1869568|0|64.905722|77/1814|.488533/.734033|10528.076267|none|
|176400|118|FAIL|4.174702|480142|236|65.183682|7/223|.511566/.728566|1454.133144|B13|
|192000|128|FAIL|29.217018|3642112|256|64.923350|78/1885|.489733/.740533|10248.992200|B11|
|352800|235|PASS|30.003870|6860825|0|64.812173|72/1993|.490600/.727900|10556.246519|none|
|384000|256|PASS|30.003223|7469312|0|64.827866|84/2157|.497033/.725333|10551.444800|none|
P1/P2 >2T totals457/11572; unequal duration vs R1. R1 approximately nominal rate and early failures; R2 longer survival at severe rate/phase regression. P1 median1.0236–1.0268ms, P2 median1.0196–1.0252ms vs nominal~.667ms. Separate ordinary T02 delivery delay from accumulated virtual clock debt.
|Hz|T01/T12/T02 P99 ms|T02 max ms|CPU one-core %|Peak WS MiB|
|---:|---|---:|---:|---:|
|44100|OPEN|—|7.885|24.43|
|48000|OPEN|—|6.933|22.27|
|88200|OPEN|—|8.975|35.17|
|96000|2.1546/.5244/2.4575|3.0612|8.039|44.99|
|176400|OPEN|—|5.609|20.69|
|192000|OPEN|—|9.037|71.92|
|352800|2.1487/.4448/2.4483|2.8469|8.820|121.04|
|384000|2.1493/.4409/2.4464|2.9810|8.822|130.40|

## Adaptive evidence and direct failure
B60 activation8/8. B59–66 sampled, B67/68 final pause only three successes; failures final OPEN, last sample not terminal. B50 retained startup/failure window, not exhaustive. B53–58 observed totals within capture scope:176982 extensions totaling64287.8663ms,762 repayments totaling22.4527ms,130082 guard rearms. Extension minus repayment matches final pause debt in three successes.
|Hz|B53 overdue|B54 extension count|Extension ms|B55 repayment count|Repayment ms|B58 guard rearm|Max sampled applied lead us|Last sampled debt ms|Final pause debt ms|
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|44100|78|20361|7554.5937|93|2.7082|15423|192.3|7181.7609|OPEN|
|48000|71|15267|5539.2956|73|1.8611|11201|164.7|5174.4079|OPEN|
|88200|105|21745|7836.7420|99|3.0801|15827|152.2|7711.7459|OPEN|
|96000|132|29107|10532.6263|104|2.8968|21363|180.2|10333.0202|10529.7295|
|176400|20|4046|1454.2248|23|.6929|2935|146.1|1098.9636|OPEN|
|192000|129|28327|10252.5834|127|4.2033|20802|145.5|9957.7792|OPEN|
|352800|125|29064|10561.5585|131|3.4970|21290|154.0|10369.3320|10558.0615|
|384000|142|29065|10556.2420|112|3.5133|21241|156.0|10366.5647|10552.7287|
Three B13 and two B11, zero B31. All five faults inside successful host ReleaseBuffer call/return. Last retained B50 gaps605.9–657.9us versus R1 357.7–550.7us, faults persist. Keep ownership protection.
|Hz|Fault|packet/current|last retained B50 gap us|last B50→fault us|Within successful ReleaseBuffer call|
|---:|---|---|---:|---:|---|
|44100|B13|20455/20454|638.0|73.8|yes|
|48000|B11|15340/15340|657.9|6.9|yes|
|88200|B13|21845/21844|637.8|30.0|yes|
|176400|B13|4070/4069|605.9|29.3|yes|
|192000|B11|28454/28454|606.2|6.1|yes|

## Implementer assessment and review request
Observed repeated extensions, tiny recovery and slower cadence are consistent with 7T/8 guard plus full-deadline rearm, repeated wake/rearm delays and accounting all deadline extensions as virtual debt while leaving little slack for T/8 repayment. Do not assert WDF rearm cost as sole cause. Fundamental causal link to host callback generation competition remains OPEN. Neither adopting R2 nor further increasing guard serves objective. Request next design review based on R1/R2 evidence separating absolute rational timeline, ownership-safe actual completion/notify return, wake-lead rearm cost and recoverable clock debt. Preserve protections/counter/epoch/ABI/S=H/prior R5.2/R3 successes. No unconditional duplicate ignore, invented completion, frame reinterpretation, additional load or rerun of prior24. No changes before direction.

## Recovery and identity
Restored minimum10204/default100000, 3s144072/144072 exact PASS, journal false, exit0 finalized8/8 means execution/recovery, not product PASS. Raw property/app route/priority OPEN.
|Artifact|SHA256|
|---|---|
|Review .001 computed, matches supplied|28494F1C1AA30D76F27A97601718795B3372C9B6AB04FFF15E6AFBCC0FF323FC|
|Full .001 declared|780204DD57EC85603EAF798A711917DF84AC72BDD8DBDA1A80440D2ED7BB52A5|
|Full .002 declared|CA05782C081A7E844C9A7AD81A6E8C79E0447552D03D66BA0857AD5963CE750D|
|Signed SYS receipt|32C489CEB632C940C585A9E00EC3F2B8F66DA3BCDC95511019B6C5412294C9FB|
|Unsigned SYS receipt|63CCBB6BB17B5A843475237857605B005DAC00B54911997A401C09BAC1B52F8D|
|INF receipt|101E0A932E7C9E76161F03A33604892FC9970ABB3DDA0B3D04029CB6373E6739|
|CAT receipt|281AC01A2E5F14429AE1287CF0F652759AC275C6C7505B5A1F14DE1148CD9542|
|Tester EXE receipt|7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B|
