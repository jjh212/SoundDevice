# STEP05·06·07 — U01-R2 Stage2 low-load result and independent review request
[한국어](STAGE2_U01_R2_LOW_LOAD_RESULT_KO.md)

2026-12-11 KST. [Final directive](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE.md). **Collection complete; PCM45/45, normal screen44/45, controls3/3, one continuity violation, overall HOLD.** Designer-provided low load; no separate monitoring or proof. Single rerun approval consumed.

## Identity and evidence
- Approval 981dbab53649867c9c0d4118741f11cdbd95356c; runner 17591b0ae626293ce76407cc4d3f7ba65cca7f82, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93.
- ZIP STEP07_Integrated_U01_R2_Long_S2_20261211-233251_564ce6da.zip, 589779284 bytes, SHA256 47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534; 7z stored volumes 314572800 + 275206710 bytes.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677; tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
Restored the stored ZIP payload from both volumes; exact console SHA match. All 991/991 manifest file lengths and SHA256 matched, no extra entry except manifest itself. Four binaries and runner actual SHA256 matched. PS5.1 parser0, build/sign false, reuse true; prior60s manifest994 and source map44+3 verification are field records. Original file/live endpoint recovery recorded successful; Before/Restored endpoint GUID differs, no claim of routing/GUID restoration or loaded-memory attestation. Low load is supported by designer-provided screen and record, not quantitative or causal proof.

## Normal and controls
All A4×180s, B39×3s, C01×2×3s executed; planned signal843s, screen-pass signal663s, supplement140.6532394/180s (Stage1 145.6422622s). Normal45 Results aggregate358971 records/55641739 frames P1=P2=matched; zero reported modified/missing/duplicate/order/metadata/P0 signal or tail/ETW lost/pending/inflight errors. B11/B13=0, cleanup45/45. A52 P2.bin 51840360B, 166155×312; direct full comparison of 8640000 signal uint32 tokens using seed2762450592 and60 zero tail: zero mismatches. Remaining44 payloads and P1 ETL not independently decoded. C05/C06_IDLE/C07, NO_CREDIT and ACTIVE_QUEUED_CANCEL result files PASS; in-flight/EOS separate HOLD. Only A52 continuity/screen false; remaining44 true; collection Exit0 is not product PASS. Existing 11 Ultra Trials ValidBits=1 reporting defect reproduced; interpret by Context per directive.

## Stage1 long → Stage2 low load (180s each)
Baseline: [Stage1 result](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md).
| Frames | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms | Jitter P99/max ms | abs ppm | Phase P-P ms | >2T |
|---:|---|---|---|---|---|---|---|
|52|1.9962/2.6753/3.442 → 2.0021/2.6252/3.4631|.0651/.4648/.7863 → .0471/.4607/.7737|2.1101/2.8426/3.79 → 2.0946/2.7982/3.9179|.483867/1.202967 → .480067/1.109167|1.522792→1.812801|5.994467→4.4598|2→1|
|72|2.9971/3.2853/4.1 → 3.0058/3.274/3.9893|.0395/.1452/.544 → .0391/.1757/.6611|3.0328/3.3613/4.1714 → 3.0338/3.3716/4.0699|.5009/1.0039 → .5011/.9531|1.002785→.717783|1.9321→1.2802|0→0|
|480|19.9337/20.4733/21.0779 → 19.9484/20.447/20.9097|.0444/.2311/.5953 → .0422/.4452/.9215|19.9917/20.5549/21.3536 → 19.9972/20.549/21.1227|.5989/.9661 → .5929/1.0427|.460581→1.157285|1.2738→1.11|0→0|
|4800|199.8448/200.4161/200.7045 → 199.893/200.4163/200.7895|.0796/.2984/.4764 → .053/.4663/.6731|199.946/200.5258/200.9723 → 199.9683/200.5658/201.002|.6749/.9382 → .6299/1.1022|.751528→1.269040|.9579→1.1466|0→0|
Long performance proposal within1/4 (72). A52 R2 max jitter and continuity exceeded; 480 max jitter1.0427ms; 4800 P99 .6299ms and max1.1022ms, T02 max201.002ms observed. Of10 short Ultra cases, one within R2 (B06), nine exceeded; no long approval. Small T02 P50/P99 changes. A52 P1 seq110268→110269 gap2.1925ms directly recomputed (2T=2.1666667ms, +25.833us,119.4585344s after first P1, corresponding P1→P2 .0554ms); total3→1 vs Stage1's two A52 and one B05 gaps. A52 B54 60941→47115, B55 21468→15754, B56 1621→1172, correction1418.213→1034.1431ms, B58 39175→30391. Tester single-core CPU A52 7.7211→6.77547%, A72 2.2294→2.26421%, Stage2 A480 .74604%, A4800 .15606%. A52 peak WS67776512B/private58736640B. Continuity improvement observed, not causal attribution to low load; no direct PCM-loss or analog-pop evidence.

Overall HOLD; C02/03/04 EOS, C06 in-flight, C08/C09, historical raw and existing independent review limitations remain. Stage3 locked. No product/tester/runner changes or further field runs. Raw evidence retained in user-provided files; Git result report only. Independent review requested.
