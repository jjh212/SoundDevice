# ASIO A04 — R5.2/R3 adaptive supply four-condition field results and independent review request
[한국어](A04_SH_ADAPTIVE30_RESULT_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE.md) · [Implementation and hypothesis](A04_SH_ADAPTIVE30_PREPARATION.md) · [C03 baseline](A04_SH30_RESULT.md) · [Later H64 reference](A04_SH_FINAL_REVIEW_REQUEST.md).

**All four H32/64/128/256 P01 PASS.** H32 recovers normal realtime cadence, final debt zero all four, normal delivery preserved at H64/128/256; metric regressions remain. Request independent adoption decision, no automatic retry or further refinement.
Both archives independently SHA256 verified and fully extracted via libarchive: full79/108899516B, review72/16707395B. Manifest 78/78 size/digest, 70/70 common entries and manifest byte-identical. All 17 actual local candidate source digests match field records; runner and actual submitted diff digests match. Diff covers reservation loop/new stats, MeasureHost instrumentation and test build changes (3 changed/2 added) as prepared. R3Schedule.h, direct H=S, schema2/control3 and WASAPI unchanged. Binary identities field-reported, not independently rehashed binary files; baseline and candidate pre/post identity and cleanup reported. Windows10.0.26300.0, i9-10900K/20 logical, Balanced, 14:55:07.5851982–14:57:29.9903194 KST, no imposed load, uncontrolled background. Configure/build and three unit tests exit0, existing padding/strcpy/export warnings. R3 40, DirectSupply 80, AdaptiveWake 40 synthetic conditions PASS.
Actual 48k stereo PCM32LE type18 H=S, unchanged getter. Total120.0323377s, 5762016 frames, 84407 records/spans. Eight raw files independently byte-compared in 500000-frame chunks against deterministic NumPy token uint32(frame*2654435761) XOR channel constants. No missing/altered/duplicated/reordered PCM; P0 deterministic reference and generation metadata, no separate raw. Exhaustive metadata correspondence, one span offset0 flags0, normal terminal, stop0/child0/fault0, write mapping denied reported. Separate generated PCM exact and actual realtime assessment: steady rates and phase/debt support P01 PASS all four. Not long-duration or general application assurance.

Same metric definitions: steady excludes prefill, all-gap >2T/max, absolute jitter, QPC least squares/phase, equal frame-weighted latency, CPU QPC delta/20 logical (32 valid samples/process), sampled memory, QPF10MHz. T02 is measured delivery, not physical output latency. Compare previously verified C03 records, H-specific T.
| Metric | H32 | H64 | H128 | H256 |
|---|---:|---:|---:|---:|
| Actual s |30.0147184|30.0016656|30.0101117|30.0058420|
| Exact P0=P1=P2 frames |1440736|1440128|1440640|1440512|
| Blocks/records/spans each |45023|22502|11255|5627|
| P1/P2 observed Hz |47999.923076/47999.929153|48000.000800/48000.004640|47999.613066/47999.597071|47999.772481/47999.780161|
| P1/P2 fitted Hz |47999.976243/47999.972588|47999.996522/47999.995712|48000.042966/48000.030570|47999.990692/47999.985836|
| P01 realtime+exact+normal terminal |PASS|PASS|PASS|PASS|
| P1/P2 >2T |109/131|0/0|0/0|0/0|
| P1/P2 sum excess >2T ms |10.349367/11.738933|0/0|0/0|0/0|
| P1/P2 steady gap <T/2 |0/397|0/10|0/0|0/0|
| P1 gap p50/p95/p99/max ms |.6200/1.0024/1.164720/2.2197|1.3332/1.597605/1.725803/2.3216|2.6629/3.0296/3.131848/3.6515|5.3351/5.73956/5.967028/6.3728|
| P2 gap p50/p95/p99/max ms |.6202/1.0090/1.1854/2.2214|1.3337/1.603105/1.726408/2.3922|2.6593/3.03272/3.141844/3.7581|5.3335/5.74568/5.986876/6.3943|
| P1 abs jitter p50/p95/p99/max ms |.1459667/.3357333/.4980533/1.5530333|.1816667/.2950333/.4584737/.9882667|.0918667/.3971333/.5497947/.9848333|.1914333/.476/.6934013/1.1128333|
| P2 abs jitter p50/p95/p99/max ms |.1526667/.3470333/.5198133/1.5547333|.1818333/.2993333/.4688693/1.0588667|.0950667/.4041333/.5676827/1.0914333|.1921667/.4909667/.7096613/1.1139333|
| P1/P2 end phase ms |.0481/.0443|-.0005/-.0029|.2419/.2519|.1422/.1374|
| P1/P2 max abs phase ms |2.541367/2.613767|1.165533/1.161433|1.2438/1.2534|1.311133/1.354533|
| T01 p50/p95/p99/max ms |.0001/.0005/.0006/.0802|.0001/.0002/.0005/.0217|.0001/.0005/.0008/.0194|.0001/.0006/.0009/.0180|
| T12 p50/p95/p99/max ms |.0071/.0376/.062779/.3779|.0090/.0266/.0452/.4191|.0094/.03967/.079894/.4760|.0101/.049775/.1032/.3872|
| T02 p50/p95/p99/max ms |.0072/.0380/.063279/.3787|.0091/.0268/.0454/.4195|.0095/.040235/.0807/.4767|.0102/.0505/.10395/.3878|
| Reblock residence proxy ms |0|0|0|0|
| Host/consumer CPU s |1.984375/.109375|2.234375/.125|.453125/.046875|.078125/0|
| Host/consumer CPU % all20 |.330567/.018220|.372375/.020832|.075495/.007810|.013018/0|
| Combined CPU % |.348787|.393207|.083305|.013018|
| Host sampled WS/private max MiB |32.47656/22.41797|31.81250/22.37891|31.81250/22.37500|31.80469/22.37109|
| Consumer sampled WS/private max MiB |25.86328/21.16016|22.58594/18.34766|21.23828/16.97656|20.58984/16.26563|

| R3 / wake counters (QPF=10MHz) | H32 | H64 | H128 | H256 |
|---|---:|---:|---:|---:|
| planned/entries |45022/45022|22501/22501|11254/11254|5626/5626|
| overdue |322|0|0|0|
| extensions |3357|24|0|0|
| repayments |2117|0|0|0|
| repaid ticks |1574350|0|0|0|
| peak/end debt ticks |21902/0|0/0|0/0|0/0|
| max wake late ticks |15521|11658|12435|13114|
| cap/on/off threshold ticks |3333/833/416|5000/1666/833|5000/3333/1666|5000/6666/3333|
| estimate/peak estimate ticks |2612/3321|3616/4420|3967/4633|3136/4316|
| lead/peak lead ticks |2612/3321|3616/4420|3967/4633|0/0|
| first/compensated arms |45021/45017|22501/22496|11254/6754|5626/0|
| samples/clipped |45020/20977|22501/5868|11253/1219|5626/742|
| early signals/guard rearms |0/0|0/0|0/0|0/0|
| max excess ticks |17904|15075|13215|13104|
| tail waits |16421|11397|3630|0|
| tail ticks/max tail ticks |16675617/3162|15449282/3788|4239783/4217|0/0|

| C03 direct baseline → adaptive | H32 | H64 | H128 | H256 |
|---|---:|---:|---:|---:|
| P01 |FAIL→PASS|PASS→PASS|PASS→PASS|PASS→PASS|
| P1 observed Hz |46481.799→47999.923|47999.401→48000.001|47999.660→47999.613|47998.898→47999.772|
| P1/P2 >2T |500/498→109/131|1/1→0/0|0/0→0/0|0/0→0/0|
| P1/P2 max gap ms |2.6505/2.6855→2.2197/2.2214|2.7262/2.7079→2.3216/2.3922|3.5945/3.5931→3.6515/3.7581|6.2849/6.3023→6.3728/6.3943|
| P1/P2 jitter P99 ms |.687750/.693311→.498053/.519813|.690161/.698565→.458474/.468869|.489573/.494029→.549795/.567683|.703475/.697321→.693401/.709661|
| T02 P99/max ms |.068012/.4779→.063279/.3787|.102197/.6693→.0454/.4195|.069647/.1433→.0807/.4767|.08925/.4386→.10395/.3878|
| peak/end debt ms |950.0624/948.9614→2.1902/0|1.6156/0→0/0|0/0→0/0|0/0→0/0|
| combined CPU % |.119756→.348787|.169236→.393207|.020827→.083305|.054680→.013018|

H32 cadence 96.8371%→99.99984%, P2 >2T -73.7%, P1 -78.2%, P2 jitter P99 -25.0%, max T02 -20.8%, overdue3817→322, extensions15385→3357, peak debt950.0624→2.1902ms, end debt0. P2 short gaps64→397 worsen, CPU2.91x. H64 P2 >2T zero, jitter P99 -32.9%, T02 P99 -55.6%/max -37.3%, debt0, CPU2.32x. H128 no >2T/debt, P2 jitter P99 +14.9%, T02 P99 +15.9%, max .1433→.4767ms, CPU4.00x, lead60.01% of arms. H256 no compensation as designed, >2T/debt0, jitter P99 +1.77%, T02 P99 +16.47%, CPU falls (short single observation, zero consumer CPU is observed accounting resolution). Later H64 reference separately: P2 >2T0 unchanged, jitter .655035→.468869ms, T02 P99 .081191→.0454ms, max .5109→.4195ms, CPU .132757→.393207%; not matched load.
Observed compensation 99.991/99.978/60.014/0% of arms. Tail-wait elapsed1.6675617/1.5449282/.4239783/0 seconds, wall time not direct CPU attribution. H32 clipped20977/45020 samples, peak lead332.1us near cap; compatible with added CPU cost. Deadline/R3/ownership unchanged. Single observation, no OS causal proof, optimal constant claim, or across-all-metric superiority.
Preserve C03 successful binary. H32 realtime recovery and H64 delivery improvements justify independent adoption consideration, with H128 regression and CPU costs explicit. No additional P02–06 gates. Single-candidate/four-condition scope completed; no further test or edits. Existing actual apps/general host/cross-API OPEN remain. A05 held pending independent decision. Raw/restricted sources private.
| Artifact | SHA256 |
|---|---|
| Full .7z.001 (13423000 B) |74fadf3bce1dfbf24506e284c154aecf11bc1c2b1f45dcfd8648d96d27e99256|
| Review .7z.001 (1862528 B) |92637329ebc7e3b5fab9d9369e2f1a251968d0598fa3e116639198da575c605c|
| H32 P1=P2=reference |c4d0cf5540d558f27557729bc7246931d1bc64c4fc5521bc4ee3053600aaa7de|
| H64 P1=P2=reference |98297eb5e8f8ca9d32cd6f0ac80b153e695ebfb72fae24d2d0329a7d3c74ba26|
| H128 P1=P2=reference |be66d7341949d418775268c128da56eb69e070728add9d35c0f656cccddce34e|
| H256 P1=P2=reference |6583c82451c49792a4d5f34c38236cc6bcc382ddf0e934ad8a4016fdfdb6f41f|
| Candidate DLL (field reported) |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| MeasureHost.exe (field reported) |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| MeasureConsumer.exe (field reported) |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
| Original C03 direct DLL (field before/after) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
| Runner |917ed1b14f9c3e6af028827404d4eb3192cfa2e5ccc8941c5c72e833a49602ad|
| CandidateDiff.txt |d44da2e62af00be97b5069a16c288de48477dfa922e8151073c3c26353d8c076|
| AdaptiveWake.h |1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e|
| AdaptiveWakeTest.cpp |0a02218d3e506247c512b0e74636524805f416895430fc6f96007b5b9f9f2332|
| NativeDriver.cpp |f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a|
| measure/MeasureHost.cpp |c7553945caa28a1ab4ded9a0cf3fae2e737de8fb26cfb85caa7b5ee0048c6f61|
| CMakeLists.txt |f4c3aeab42b4da7e1d3061298e8374582ac9a5410274c7e9b5395addea961e2c|
| R3Schedule.h (unchanged) |a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b|
| measure/MeasureConsumer.cpp (unchanged) |b98592d812e0bab16ca1cd380ca4ad482702b7553d712262d5ae5fa7e22c648b|
