# ASIO A04 — C04 final host-frame comparison and representative H68 selection
[한국어](A04_C04_FINAL_COMPARISON_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 63aa3a9cf73b3bfc49947da0870570eb342b3a71. [Preparation](A04_C04_FINAL_COMPARISON_PREPARATION.md) · [C03 freeze](A04_C03_RECOVERY_FIELD_RESULT.md). H32 FAIL, H64/H68 PASS. Select frozen C03 and representative H68 for remaining-rate verification. Not overall A04 approval. Preserve C05/C02/A02/A03-C03/WASAPI and prior results. No product/instrumentation changes or build.

## Evidence and environment
ASIO_A04_C04_20261214-175542_c1a81d01.7z.001–006, total376413373B, all six SHA256 directly match manifest. libarchive extracted all44files/3dirs/456257754B. Directly matched retained C03 six sources, five measurement source identities and runner SHA256 0ace46a9573944f6d398dbbb86f00fdfa1fc8543bc3b77ef245d008c1adbda64. Field BinaryHashes.txt C03 DLL 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8, C02 host dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97, C01 consumer 0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b match prior records, binary originals not submitted or directly rehashed here. Context BuildPerformed=False/Result=False (one failed candidate), temporary registration cleanup reported, no independent registry inspection. 17:55:42.7806445–18:03:54.0762749 KST, Windows10.0.26300.0, 20 logical processors, same conditions with no imposed external load/uncontrolled background. 48k stereo PCM32LE sample type18, min32/max4096/preferred128/granularity1, actual createBuffers0, H32/64/68, S68, logical latency=H, QPF10MHz. All consumers data write mapping denied1. SDK/restricted source/binary/raw evidence private.

## Full review
Reuse previous analysis, explicitly distinguish extra generated P0 block only for H32 (174571 vs174570 P1). Compare every observed P1/P2 raw byte against independent token reference uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741 in 500000-frame chunks; zero modified frames and zero differences in observed prefixes. Verify P1 generation/half/position/frame/proof, P2 seq/epoch/first_frame/flags, span correspondence to actual P1 generation/offset/frames/QPC/proof, continuity/time order. P0 generation metadata and deterministic signal, no separately saved raw P0 of unreceived last block. H32 P0-P1 32f, P1-P2 40f, total72f not supplied; terminal normal0, child1, callback_fault1/product_fault1, stop=-999. Two normal candidates exact all P0=P1=P2, stop0/child0/normal1/fault0, normal H64 final28f tail. Steady percentiles exclude prefill and short tails; all-gap >2T/max, abs(gap-T), QPC least squares cadence/phase, frame-weighted latency excluding prefill, CPU QPC difference /20 logical, valid samples120/182/182 per process. Reblock residence proxy=max contributing P1 QPC minus span P1. P01 sole performance gate, P02–06 comparisons; single trial and instrumentation overhead. H32 unequal duration. Not physical output latency.

## H32 failure and H68 selection
C01 H32 5.5417s vs C04 118.3826s (about21.4x), but fitted P1 rate about47282Hz, peak debt4500.397ms/end1992.3765ms, insufficient recovery. Last P0 generation174570 not accepted at P1 (last valid174569). Host switchBlock source sets callback_fault after fill if outputReady fails; last P0/P1 mismatch and flags consistent with this boundary. Possible internal cause includes CaptureCore 16-slot full, but no direct fault enum/queue occupancy evidence, exact cause unknown. Largest P2 gap18.7537ms followed by burst; corresponding last contributing P1 gap1.0351ms, prior/current P2-P1 .0145/17.7331ms. Downstream delay observation, not direct proof of ring full. Reject H32 for adoption; no further minimum-buffer contest.
H68 vs H64: P2 >2T1765→29(-98.36%), jitter p99 1.602033→.543871ms, T02 p99 1.8147→.0801ms(-95.6%), zero reblock residence, CPU .072046→.067705%. H68 max P2 gap10.5689ms slightly exceeds H64 10.2562ms. H68 max P2 gap corresponds to P1 gap1.5171ms and prior/current P2-P1 .0175/9.0693ms; no isolation of worker/consumer/OS. Prior C03 H68 180s P2 >2T16/max7.6209 vs current29/10.5689, background variation and no generalized superiority claim. End C03 scheduler optimization, select representative H68; preserve H64 as valid compatibility candidate. No change to S68 or forcing real apps H. Remaining seven rates representative H=S(rate) each180s, reuse valid48k. Format/lifecycle/load, A05/A06, access/licensing OPEN. Remaining scope required before integrated A04 approval request.
## Metrics and identities
| Metric | H32 | H64 | H68 |
|---|---:|---:|---:|
| Acquisition seconds |118.3825623|180.0073601|180.0077401|
| P0 generated frames |5586272|8640448|8640420|
| P1 frames |5586240|8640448|8640420|
| P2 frames |5586200|8640448|8640420|
| P1 blocks |174570|135007|127065|
| P2 records/spans |82150/246450|127066/254131|127065/127065|
| Final short record f |0 (abnormal)|28|0|
| P01 |FAIL|PASS|PASS|
| P1 all / steady gaps |174569/174568|135006/135005|127064/127063|
| P2 all / steady gaps |82149/82148|127065/127063|127064/127063|
| P1 >2T |1707|13|6|
| P2 >2T |677|1765|29|
| P1 excess sum ms |212.722300|1.982133|1.454500|
| P2 excess sum ms |286.443833|441.648267|51.829633|
| P1 steady gap <T/2 |0|0|0|
| P2 steady gap <T/2 |77|102|80|
| P1 steady gap p50/p95/p99/max ms |.5491/1.1272/1.3299/2.5482|1.5035/1.6654/1.8678/2.8821|1.5160/1.6647/1.9356/3.7342|
| P2 steady gap p50/p95/p99/max ms |1.4342/2.240765/2.756806/18.7537|1.5068/2.5152/3.0187/10.2562|1.5156/1.6664/1.935738/10.5689|
| P1 absolute jitter p50/p95/p99/max ms |.153867/.460533/.663233/1.881533|.250467/.361733/.536367/1.548767|.137833/.417667/.535892/2.317533|
| P2 absolute jitter p50/p95/p99/max ms |.318167/.833263/1.366533/17.337033|.245733/1.099633/1.602033/8.839533|.138833/.421067/.543871/9.152233|
| P1 fitted Hz/ppm |47282.067861/-14956.919566|47999.968989/-.646066|47999.974650/-.528118|
| P2 fitted Hz/ppm |47282.133463/-14955.552846|47999.965167/-.725685|47999.970233/-.620151|
| P1 end/max abs phase ms |1992.645133/4500.843500|.595433/3.225367|.154533/2.550267|
| P2 end/max abs phase ms |2001.101067/4499.791667|-.161367/8.311500|.155733/9.242267|
| T01 p50/p95/p99/max ms |.0001/.0007/.0008/.0404|.0001/.0006/.0008/.0280|.0001/.0006/.0008/.0416|
| T12 p50/p95/p99/max ms |.5692/1.5941/2.1297/18.7682|.8882/1.6237/1.8145/10.2680|.0099/.0545/.0795/9.0693|
| T02 p50/p95/p99/max ms |.5694/1.5943/2.1304/18.7683|.8883/1.6238/1.8147/10.2681|.0101/.0551/.0801/9.0705|
| Reblock residence p50/p95/p99/max ms |.5500/1.5687/2.0695/3.2581|.7290/1.6073/1.7856/2.8821|0/0/0/0|
| Host CPU s |2.859375|2.140625|1.906250|
| Consumer CPU s |.421875|.453125|.531250|
| Host/consumer CPU % all 20 logical |.120768/.017818|.059459/.012586|.052949/.014756|
| Combined CPU % |.138587|.072046|.067705|
| Host sampled WS/private max MiB |105.89453/98.30469|105.89453/98.33594|105.89063/98.30078|
| Consumer sampled WS/private max MiB |95.77734/91.65234|95.75781/91.62500|95.76172/91.63281|

| R3 counter | H32 | H64 | H68 |
|---|---:|---:|---:|
| planned/entries |174569/174570|135006/135006|127064/127064|
| overdue |17839|231|82|
| extensions |56867|5015|3793|
| repayments |99656|1325|481|
| repaid ticks |73153823|1810724|727045|
| peak debt ticks |45003970|25024|18456|
| end debt ticks |19923765|0|0|
| max wake late ticks |20339|19885|24795|
| QPF |10000000|10000000|10000000|

| Evidence | SHA256 |
|---|---|
| .001 |97fb1db9e77e66b0073ef2c75593df6a2e007fa61ea83990650641348f2f2c59|
| .002 |d8298b9a37209820b411887546faa5854972e8f1e923e0566b97deafe395c102|
| .003 |f782c6c07d49d1a866b1b489e4e656be1c3b8061b9e536dd7dcb4cbbd93c7fc5|
| .004 |71bd6e8df8687b4a4f5100ee6fe9d5fa2d63c33ea26e41dc0a1016f10a4a9c7c|
| .005 |af65d2e0e4c1ed7ba913dd9509d41e6c03457388b61b64461addceb3ff5b28b6|
| .006 |cf298dd74003017486e76f7a52ada276258ec4312e329c6c0f7b5e6c474d5b10|
| Concatenated archive |b5dee26c27e3807558a177c6b988eaa1df6b83b5c623ba6f39154118e767151d|
| Context.txt |956c035a9d9f875b5f5d3db3d8d41968eb8529e9333141a298c53de730cc8e1f|
| Matrix.csv |35ac6e755bf99d34933d7e1b875b8bac5637728dcc11b0544ae879f6987e5207|
| BinaryHashes.txt |59fe98e94c88987ce022178c014bcfb8384b6c7e60919092bf7523494c662d10|
| FrozenC03Sources.txt |d0cc5858eae1591b77cdb10837f39fb9fa1181c7ff7601d56e25bfa2a7f03bfd|
| MeasurementSources.txt |d4f0df97f69de7ada0b2ba021119b4c95aaccb96f509a9b1bd1bf911bb5e89f2|
| H32/R3Stats.txt |f27e1892d38d5b2f4c4a084b8519c5c06b6545d88b867f2206acd7aed1e8d3ee|
| H64/R3Stats.txt |5624350eae096c591569e4c663f5b1017950d3b06dd74aaa41088e11443fd603|
| H68/R3Stats.txt |f6ff377b57c2350d599356dee0729912cb1a07524457874806087b83cc6a1938|
| H32/P1.pcm |2074631acff2586dabd9e1d7e01ebd10468d09f55e5a9f993a577118e0d3a1f7|
| H32/P2.pcm |84dab310864d4fb92b877b5458dcdc1e142eed60c9d4c4c22ac79e9d1144ffdf|
| H64/P1.pcm and P2.pcm |1f5b131be38966f8a9d905e1738237f2995b1a70596bdb6b9008d34818fa5372|
| H68/P1.pcm and P2.pcm |bc76504ba7cc1a3ecedbb616e9d7c710d51ca47822a6a81062407b18d71f98e8|
