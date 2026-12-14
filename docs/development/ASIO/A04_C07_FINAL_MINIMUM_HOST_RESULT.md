# ASIO A04 — C07 final candidate screen result and exploration closure
[한국어](A04_C07_FINAL_MINIMUM_HOST_RESULT_KO.md)

2026-12-15 KST · Implementer · baseline c5bfb433e319c3e02a672f73abba26aff45ebcb6. [Preparation](A04_C07_FINAL_MINIMUM_HOST_PREPARATION.md), [Prior 180s comparison](A04_C04_FINAL_COMPARISON_RESULT.md), [Eight-rate results](A04_C05_RATE_MATRIX_RESULT.md). Preserve C03; end candidate exploration per designer. No renewed C02 competition or new H candidates. No product/source/DLL/S policy/advertised min32 change.

## Evidence
Full single volume297692449B SHA256 bf0ab1108a45135327f5d27bf98afbef6f4635728c454242b436ef6952914b64, Review29798164B SHA256 4a6ae50a4f971be6f3842f6c51fb9243a351a3f1c2db6da646750d35cd4ada0a, both directly verified. Full401files/32dirs/1519622394B, internal400/400 sizes and hashes match, Review336/336 common files match, same manifest. All32 actual P1/P2 raw SHA256 match independent token reference (500000-frame chunks, uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741),78463764f. Checked P0/P1 generation/half/position/QPC, P1/P2 first-frame continuity/seq/epoch, span generation/offset/frames/proof/QPC correspondence, all normal terminal, child/stop0, fault0, mapping denied1. Actual stereo PCM32LE enum18, H/S negotiation, QPF10MHz. Context 2026-12-14 23:54:28.8429536–2026-12-15 00:11:00.4165449 KST, Windows10.0.26300.0,20 logical CPUs, no imposed load/uncontrolled background. No product build, two instrumentation EXEs build exit0/14 C4324 warnings,400MiB policy. No direct rehash of binary/previous source originals; compare reported identities with freeze. Raw evidence private.

## Interpretation
Tester P01=PASS indicates exact supply of generated PCM and normal termination, not independent proof of real-time requested-rate throughput. All32 exact normal terminal, but exclude severe throughput deficits/debt accumulation from real-time performance selection; no new numeric P02–06 gate. Actual/nominal=total supplied frames / elapsed HostMeta QPC seconds / nominal rate; includes prefill boundary, so slightly above100% possible. Fitted ppm uses steady frame-index/QPC least squares; all gaps >2T, steady jitter excludes prefill/short tail, H and S periods distinct. T01 excludes prefill; T12/T02 and reblock residence P99 span-frame weighted excluding prefill generation. CPU all20 logical including instrumentation. Short single observations/background uncontrolled; no proof of real apps, load or physical latency.

## Selection and next
Exclude H32/H48 from current real-time minimum selection due to throughput deficits or, at88.2k H48, peak debt115.6752ms/end2.4255ms. Retain previous48k H32 failure after118.38s. 96k H64 near nominal total throughput but fitted -459.8ppm/peak86.5519ms/end1.9021ms, inferior to H68. Near-nominal rate and zero end debt at44.1/48k H64/H68,88.2k H64/H68 and96k H68. At44.1k H64 is smallest observed among four; already proven smaller H62/S62 at180s, retain representative62, confirm64 only if specifically needed for standard host buffer compatibility. At48k H64 smallest previously long-tested success, reuse180s; representative68 retained for stability. Select only88.2k H64 and96k H68 for new180s minimum confirmation (not yet established minimum supported H); 88.2k H68 also near nominal short term but larger H, no new competition. At176.4/192/352.8/384k all four fail real-time throughput, retain previously proven H=S250/272/500/544, true minimum unknown. Preserve H125/136 previous88.2/96k success, fall back to proven representative if confirmation fails, no further exploration. Advertised min32 and actual host negotiation remain distinct, no product change without designer approval. A04 real-use load/integrated independent review, A05/A06 and previous open scope remain.

## 32 combinations
| Rate | H | S | Actual s | Exact frames | Actual/nominal % | P1/P2 fitted ppm | Peak/end debt ms | P1/P2 >2T | P1/P2 jitter P99 ms | T01/T12/T02 P99 ms | Reblock residence P99 ms | Combined CPU % |
|---:|---:|---:|---:|---:|---:|---|---|---|---|---|---:|---:|
|44100|32|62|30.011786|1240096|93.6968|-62278.4/-62278.5|1894.9397/1892.6436|630/57|0.7754/1.1749|0.0010/2.3526/2.3528|2.3253|0.19524|
|44100|48|62|30.001592|1315632|99.4378|-1124.5/-1125.6|170.4364/170.2057|21/107|0.5228/1.2533|0.0008/2.1793/2.1794|2.1517|0.04948|
|44100|64|62|30.011192|1323520|100.0020|-6.9/-7.6|1.5788/0.0000|0/1|0.5839/1.4056|0.0010/1.9634/1.9635|1.9437|0.09892|
|44100|68|62|30.005726|1323348|100.0072|-6.6/-7.6|0.9640/0.0000|0/2|0.5628/1.4057|0.0011/2.0256/2.0257|2.0068|0.09373|
|48000|32|68|30.010447|1377504|95.6267|-51835.3/-51840.6|1401.5242/1312.6552|361/145|0.6367/1.2977|0.0009/2.0576/2.0587|2.0236|0.16140|
|48000|48|68|30.007467|1379136|95.7495|-39718.5/-39720.2|1275.3637/1275.3637|20/59|0.5377/1.1713|0.0007/2.1124/2.1126|2.0999|0.07811|
|48000|64|68|30.005984|1440320|100.0023|-11.2/-12.1|1.6913/0.0000|1/319|0.6233/1.5966|0.0011/1.8929/1.8934|1.8625|0.08852|
|48000|68|68|30.004714|1440308|100.0057|-8.2/-9.4|0.9968/0.0000|0/0|0.5834/0.5949|0.0011/0.0875/0.0880|0.0000|0.11457|
|88200|32|125|30.001489|1823104|68.8970|-310972.6/-310972.7|9331.7341/9331.7341|457/28|0.2583/1.1675|0.0002/2.1943/2.1944|2.1857|0.08593|
|88200|48|125|30.006096|2646384|99.9942|89.0/89.4|115.6752/2.4255|125/16|0.4691/0.6873|0.0003/1.7066/1.7067|1.6919|0.10415|
|88200|64|125|30.010238|2646912|100.0003|3.8/3.9|16.1367/0.0000|67/4|0.3637/0.9136|0.0003/1.6139/1.6139|1.5999|0.09372|
|88200|68|125|30.002785|2646356|100.0042|-9.1/-8.9|28.3032/0.0000|22/4|0.3624/0.9332|0.0004/2.0131/2.0132|2.0033|0.07031|
|96000|32|136|30.014526|1799584|62.4553|-376613.7/-376614.0|11268.7426/11268.7426|879/332|0.5929/1.7559|0.0003/2.3324/2.3325|2.3132|0.10672|
|96000|48|136|30.007310|2668944|92.6491|-73297.2/-73298.7|2206.2399/2206.2399|1086/39|0.5163/0.8959|0.0004/1.9313/1.9313|1.9071|0.10154|
|96000|64|136|30.001363|2879936|99.9932|-459.8/-459.9|86.5519/1.9021|135/21|0.4048/0.7490|0.0005/1.5981/1.5983|1.5844|0.10156|
|96000|68|136|30.008264|2880820|100.0009|-0.2/-0.2|1.7835/0.0000|150/10|0.3539/0.4549|0.0003/1.0600/1.0601|1.0458|0.08591|
|176400|32|250|30.013148|1806464|34.1208|-658425.4/-658423.6|19772.2643/19772.2643|56445/7225|0.7609/4.2701|0.0003/4.3774/4.3775|4.3667|0.05987|
|176400|48|250|30.006731|2705616|51.1151|-491114.7/-491114.2|14668.5923/14668.5923|10400/2827|0.5738/2.2955|0.0003/3.0579/3.0580|3.0496|0.07811|
|176400|64|250|30.001295|3527488|66.6541|-336674.8/-336676.1|10004.4416/10004.4416|2037/260|0.6559/1.6639|0.0007/2.5669/2.5671|2.5489|0.09114|
|176400|68|250|30.004986|3765772|71.1479|-289976.7/-289976.9|8657.4134/8657.4134|1821/172|0.6281/1.4870|0.0005/2.3786/2.3793|2.3474|0.11717|
|192000|32|272|30.005118|1822016|31.6268|-682972.1/-682971.7|20515.0461/20515.0461|56932/6698|0.7035/3.9431|0.0004/4.4194/4.4207|4.4064|0.08853|
|192000|48|272|30.006180|2688816|46.6712|-531127.5/-531129.9|16001.0980/16001.0980|55487/6935|0.7529/2.7040|0.0004/3.2481/3.2482|3.2375|0.09373|
|192000|64|272|30.002903|3616384|62.7784|-372436.3/-372435.0|11167.4368/11167.4368|974/389|0.6694/1.6896|0.0003/2.4707/2.4708|2.4589|0.11457|
|192000|68|272|30.013987|3807048|66.0638|-334886.0/-334883.5|10185.5185/10185.5185|887/166|0.5512/1.5015|0.0003/1.9198/1.9200|1.8856|0.13535|
|352800|32|500|30.002420|1830368|17.2923|-827077.7/-827077.1|24814.3301/24814.3301|57190/3660|0.5129/7.7832|0.0003/8.2527/8.2528|8.2416|0.09635|
|352800|48|500|30.002312|2713824|25.6388|-743046.6/-743045.2|22309.6548/22309.6548|56529/5426|0.7538/6.0032|0.0004/5.7449/5.7450|5.7287|0.09895|
|352800|64|500|30.013299|3592256|33.9254|-661198.1/-661196.6|19830.8261/19830.8261|56111/7183|0.8211/4.2041|0.0004/4.4836/4.4837|4.4690|0.09111|
|352800|68|500|30.000267|3804804|35.9483|-640673.2/-640672.5|19215.8569/19215.8569|55934/7608|0.8105/3.5329|0.0003/4.2436/4.2437|4.2317|0.09635|
|384000|32|544|30.008146|1807264|15.6838|-843626.7/-843626.0|25301.2335/25301.2335|56463/3321|0.8732/10.6924|0.0003/8.8778/8.8779|8.8661|0.08852|
|384000|48|544|30.010659|2705760|23.4792|-766099.1/-766099.3|22963.9898/22963.9898|56360/4973|0.8696/6.5132|0.0004/6.1816/6.1817|6.1684|0.07029|
|384000|64|544|30.009638|3591424|31.1655|-689441.5/-689442.1|20657.0867/20657.0867|56102/6601|0.8365/4.8265|0.0004/4.6668/4.6670|4.6532|0.08591|
|384000|68|544|30.003113|3846556|33.3868|-666684.2/-666684.7|19985.6960/19985.6960|56548/7070|0.8213/3.7340|0.0004/4.0890/4.0891|4.0788|0.08853|