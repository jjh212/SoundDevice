# SH02-R2 — Selective lead field results and independent review request
[Korean](SH02_R2_SELECTIVE_LEAD_RESULT_KO.md)
Product ce4635901ed3ca9a9a0f64b36d9e86b8909491a3; runner ff22696a608cc3c1f4ef6860029c5f4bf878adc8; field 20261216-135534_7c704305; recovery/archive 20261216-140443_b21c9799.
[SH02 baseline](https://github.com/jjh212/SoundDevice/blob/ae9503f97374d790cf2d3b0d32aedf0e0cf5d604/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_RESULT_KO.md)
[Preparation](SH02_R2_SELECTIVE_LEAD_PREPARATION_KO.md)

2026-12-16 KST. Direct inspection of eight Review Row.json files: exact PCM and normal terminal 8/8, B70=0; recommend P01 6 PASS/2 HOLD based on actual B67/B68 internal debt.
| Fs/H | Peak debt ms | Final debt ms | P1 >2T | P2 >2T SH01/SH02/R2 | P2 short R2 | CPU R2 % | P01 |
|---|---:|---:|---:|---|---:|---:|---|
|44100/29|214.2339|0|1035|930/2151/1837|1340|4.92011|PASS|
|48000/32|24.3629|0|550|1365/2258/1653|1717|7.46613|PASS|
|88200/59|63.2725|0|742|809/1545/1581|1447|5.33848|PASS|
|96000/64|89.4527|0|758|1303/1000/1702|1579|5.28574|PASS|
|176400/118|158.6445|51.6416|751|1120/876/2932|3634|7.36035|HOLD|
|192000/128|84.2880|0|722|1229/867/2389|2588|7.56828|PASS|
|352800/235|350.2057|0.7146|1810|1373/1211/4293|4740|7.15696|HOLD|
|384000/256|342.3939|0|899|1339/886/3579|4181|8.45003|PASS|

P1 >2T totals 4325→5585→7267; P2 >2T 9468→10794→19966; P2 short 8951→7870→21226; P2 excess 988.829838→1225.424932→2311.467956 ms; mean receiver CPU 9.266065→7.68625→6.69326%. At 384kHz versus SH02, P2 >2T 886→3579, short 146→4181, peak debt 2.6279→342.3939ms, CPU 5.49587→8.45003%. All seven other conditions regress versus SH01 on P2 >2T. Recommend holding adoption; single observations do not establish causality. Golden unchanged.

## Evidence and limitations
Field ordinary/instrumented builds, signing and installation succeeded. Initial recovery terminal unavailable; same runner resumed without remeasurement, recovery PCM 144072/144072 PASS, min10204hns restored, exit0, archives complete. Route priority unverified. Review 10891683B SHA256 independently matches 9350b48e127940a6a9f15114cbdefc8498cf8574d538ff510fb63764d00bc8c3; 1330 entries read using libarchive. Full field 405387634B SHA256 2a588d121fb298ecaf6d4856cc5ca41cae8aec47145071f5d3226ebdc3ab94f1; received 156745728B SHA256 f575a2e5c08ab63ea7c1716fa8d368a47edf4a9b85d7108598d2b3521b2d06dd does not match. Correct earlier Full match claim. Raw PCM/ETL cross-check and full manifest recomputation incomplete. T01/T02 not measured. Request independent raw verification using intact Full, B67/B68 and continuous supply verification, full P02–P06 comparison and adoption decision. No additional product experiment requested.
