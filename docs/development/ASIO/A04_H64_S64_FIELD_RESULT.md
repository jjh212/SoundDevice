# ASIO A04 — H64/S64 48 kHz 180-second field result and seven-rate preparation
[한국어](A04_H64_S64_FIELD_RESULT_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_H64_S64_DIRECTIVE.md) · [Preparation](A04_H64_S64_FIELD_PREPARATION.md) · [C04 comparison](A04_C04_FINAL_COMPARISON_RESULT.md).

Both submitted archives independently SHA256 matched and extracted completely using libarchive. Full 31 files; manifest 30/30 size/digest verified; 28/28 common manifest files byte identical in Review. All 14 local candidate sources match field-reported hashes; binaries are identified by field manifest, not separately submitted/rehashed. Configure, BuildTests and scheduler test exit0; alignment/strcpy/export warnings, no build errors. Temporary registration cleanup reported. Windows 10.0.26300.0, Balanced, 20 logical CPUs, no imposed external load, background uncontrolled. Actual H=S64, 48 kHz stereo PCM32LE sample type18, getter unchanged, createBuffers0, QPF10MHz.

P01 PASS. Exhaustive generation/half/position/frame/proof/sequence/span/QPC metadata verification. 135011 blocks/records/spans, 64f each, single span offset0, no short tail. Both raw files 69125632B independently compared against generated deterministic token and each other, 8640704f exact, no alteration/missing/duplicate/reorder; stop0, child0, faults0, terminal1, normal1; read-only consumer data mapping reported. P0 is deterministic reference and generation metadata, no separate raw file. Acquisition 180.0126235s; steady observed P1 47999.859076f/s (99.999706%), P2 47999.863849f/s. Single-span residence proxy zero, not zero actual delivery latency.

C04 comparison uses existing reported metrics, not reanalysis of its raw evidence. Same explicit synchronous host source; new DLL and measurement build for S64. Steady jitter/phase/fit/latency exclude prefill, all-gap count/max; each H/S nominal period. CPU includes measurement, 182 valid samples per process. One observation, uncontrolled background.
| Metric | C04 H64/S68 | C04 H68/S68 | H64/S64 |
|---|---:|---:|---:|
| P01 | PASS | PASS | PASS |
| Acquisition s |180.0073601|180.0077401|180.0126235|
| P0/P1/P2 exact frames |8640448|8640420|8640704|
| P1/P2 blocks/records |135007/127066|127065/127065|135011/135011|
| P1 gaps >2T |13|6|3|
| P2 gaps >2T |1765|29|6|
| P1 max gap ms |2.8821|3.7342|2.8474|
| P2 max gap ms |10.2562|10.5689|3.9457|
| P1 abs jitter P99 ms |.536367|.535892|.658559|
| P2 abs jitter P99 ms |1.602033|.543871|.668267|
| P1 fitted Hz |47999.968989|47999.974650|47999.991026|
| P2 fitted Hz |47999.965167|47999.970233|47999.990566|
| P1 peak abs phase ms |3.225367|2.550267|3.296333|
| P2 peak abs phase ms |8.311500|9.242267|3.282433|
| T01 P99 ms |.0008|.0008|.0011|
| T12 P99 ms |1.8145|.0795|.0936|
| T02 P99 ms |1.8147|.0801|.0943|
| T02 max ms |10.2681|9.0705|2.8376|
| Reblock residence P99 ms |1.7856|0|0|
| Peak debt ms |2.5024|1.8456|2.4566|
| Final debt ms |0|0|0|
| Combined CPU % /20 logical |.072046|.067705|.138445|
| Host sampled WS/private max MiB |105.89453/98.33594|105.89063/98.30078|106.56641/98.36719|
| Consumer sampled WS/private max MiB |95.75781/91.62500|95.76172/91.63281|97.04297/92.43750|

P2 >2T count improves 29→6 (-79.3%), max gap 10.5689→3.9457ms (-62.7%), max T02 9.0705→2.8376ms. Reblock residence eliminated versus H64/S68. Versus H68/S68 jitter P99 increases 22.9%, T02 P99 increases 17.7%, CPU increases 104.5%; P1 jitter worsens. No overall superiority claim. P1/P2 steady gaps <T/2 0/58, excess sum over 2T .2451/3.7452ms; final phase .5285/.5106ms. R3 planned/entries135010/135010, overdue683, extensions23706, repayments4590, repaid5263448 ticks, peak24566/end0/max wake late19224 ticks. P01 sole performance gate satisfied, other metrics comparative; no ungrounded scheduler change.

Continue with seven remaining rates, H=S 59/118/128/235/256/470/512 each180s. Freeze successful S64 DLL and measurements; Run_ASIO_A04_S64_Rates.ps1 reuses existing build, checks 3 binaries and 14 sources, same registration/cleanup/failure preservation, native 400MiB full/review, no rebuild or repeated 48k. Runner statically adapted, not parsed/executed on Windows yet. Optional OutputRoot for another volume. Nominal two raw PCM streams total 3,840,480,000B; recommend 10GiB free for evidence and archives; prior free space reported 8,104,325,120B. No additional approval gate. Real-use load and necessary format/lifecycle/H!=S/tail/fault regression remain. Not A04 final approval. Preserve original C03 H68 and WASAPI. Raw evidence/restricted source/binaries private.

| Artifact | SHA256 |
|---|---|
| Full .7z.001 (141644433 B) |8d37d8252398e1ed99997253762ef0b0471ca1b80854a77eb303654860ab4f03|
| Review .7z.001 (3340256 B) |97e0a7a894cfbd60222871b49c195f4135447f3f72cf6d7c90fb4e5a6420b722|
| P1.pcm = P2.pcm |973a5dd3b2d3ca523ef75cc671a05b7c5ee93ff2e34af52eae3ecd74e7fc68ee|
| Candidate DLL |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
| MeasureHost.exe |4bea299aea9a1182b3175b63363acd4df8af37f49fbe811e414182df8484db91|
| MeasureConsumer.exe |733852058cff2fafb3968c66ca63bfa9130c16cb02ef743456c794cda4069335|
| First runner |15a6b45e682fd0dd50fcc59c54a29caf4e847f357f731da5b17b6aa6295120b5|
| Remaining-rate runner |7fe863a8f90e47aa43b5150eff0347237e8764e9f1030e4752a47eaec8b89a38|
