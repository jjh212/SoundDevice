# A06-02 — WASAPI exclusive 32-condition field results and independent review request
[한국어](A06_02_MATRIX_FIELD_REVIEW_REQUEST_KO.md) · [Authority](A06_01_INDEPENDENT_REVIEW_A06_02_DIRECTIVE.md) · [Implementation](A06_02_MATRIX_IMPLEMENTATION.md)
2026-12-15 KST · Implementer · Run 20261215-181932_ec2f6426 · implementation ad4b36868d2ceb379fd9f4f69fb79f2ae6fe9fd3.

## Disposition
**32/32 finalized: H64/128/256 each 8/8 TARGET_PASS; H32 8/8 NEGOTIATION_REJECTED.** Reported P01 and actual H=S 24/24. H32 is an actual below-minimum-period negotiation rejection, not PCM delivery failure. Lowest successful tested candidate is 64f/48k; not a proven absolute minimum. Implementer field phase complete, independent review requested. No additional candidates, retest or product change. A06-03 onward awaits approval.

## Evidence and self-review
Extracted all 765 Review files (16263784B) with libarchive. All 64 Row/manifest hashes from 32 Complete.json matched, all 608/608 present manifest entries matched size and SHA256; 72/680 excluded P0.bin/P1.etl/P2.bin (24 each). Full eight volumes 3021736157B: console 7z test OK and supplied Full hash list only; Full bytes and sender Review hash list not supplied. Computed Review hash below. No independent raw PCM/ETW decoding or binary rehash. Recomputed all three source Git blobs: 8f5afa16e2630cd2cc05d9620ec4ae36b19a9c74, 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed, 4635c4f17110a094595bc2a0a93dab2aa759f5d4. MSVC 14.51.36231 build succeeded, existing signed D3 package verified and installed once, restored once, no product build/signing. i9-10900K, 20 logical, OS26300, Balanced; background uncontrolled, no artificial load.

Checked 32 mappings and rows, 8/8 rejection HRESULTs, all submissions/P2 observations of 24 successes: QPC 10MHz, continuous seq/frame, actual H, successful GetBuffer/ReleaseBuffer and return QPC, normal terminal, fixed 30s cutoff and subsequent drain. Recalculated all 48 P1/P2 clock files' >2T/abs jitter higher P99/phase pp, matched; 72 delay P99 values within .0003ms of CSV. Resource figures are tester measurements (host+consumer+trace/raw recording, not driver-only). Each 30s window, first-to-last P2 30.0041089–30.0171386s sum720.24142s; 314880 window records, 314974 total. Reported P01: P1=P2=124389143f, modification/missing/extra/duplicate/out-of-order/metadata/sequence/trace loss and P0 comparison errors zero. All terminal state5 reason3, pending/inflight0, producer/receiver/drain error NONE. P0 submitted124402037f, valid signal124376249f, two explicit zero drain blocks per case, first observed P1/P2, final one unobserved per case totaling12894f. Verified submission metadata for every case. Full P0 submission exact remains NOT_FULLY_OBSERVED_OR_MISMATCH, distinct from valid signal and observed P1/P2 exact. Physical consumption of final unobserved zero block not proven. No claim of independent raw-byte comparison.

## H32 rejection
All eight extensible IsFormatSupported S_OK, exclusive/event Initialize 0x88890020 (AUDCLNT_E_INVALID_DEVICE_PERIOD). Actual GetDevicePeriod min10204×100ns=1.0204ms, default100000×100ns=10ms; requested .6576–.6689ms. 1ms declaration unchanged. P01–06 unmeasured.
|Hz|Target H32|Requested 100ns|Minimum 100ns|Initialize HRESULT|
|---:|---:|---:|---:|---|
|44100|29|6576|10204|0x88890020|
|48000|32|6667|10204|0x88890020|
|88200|59|6689|10204|0x88890020|
|96000|64|6667|10204|0x88890020|
|176400|118|6689|10204|0x88890020|
|192000|128|6667|10204|0x88890020|
|352800|235|6661|10204|0x88890020|
|384000|256|6667|10204|0x88890020|

## H64/H128/H256 results
P02–06 not additional numerical gates. P1/P2 >2T totals5/6, all H64 (88.2/176.4/352.8/384k); H128/H256 0/0. Worst absolute P2 ppm20.548/15.701/13.873, peak-to-peak phase3.9200/1.7124/1.6647ms, worst P99 jitter .776068/.781233/.779167ms. Worst T02 P99 3.4197/6.0272/11.3481ms, max5.3812/6.9285/12.0076ms. Max one-core CPU6.9508/4.0458/2.2809%, peak WS191.41/190.04/189.41MiB. P02 endpoint rate/phase and P03–04 fixed P2 window with corresponding P1 timestamps; P05 full valid signal, T12 includes drain, P0 pre-ReleaseBuffer QPC→P1→P2. P06 observation bracket, sampled memory. H64 lower latency, H128/256 better >2T and phase, not all jitter metrics improved. Separate H=S from timing metrics.
|Ref H|Hz|Actual H=S|Exact P1/P2 frames|P1/P2 >2T|P2 ppm|P2 phase pp ms|P1/P2 jitter P99 ms|T01/T12/T02 P99 ms|T02 max ms|CPU one-core %|Peak WS MiB|
|---:|---:|---:|---:|---:|---:|---:|---|---|---:|---:|---:|
|64|44100|59|1323252|0/0|-12.579|2.4578|0.669032/0.776068|3.2699/0.4595/3.4069|4.5210|5.4985|35.71|
|64|48000|64|1440256|0/0|-12.718|2.4594|0.673467/0.745667|3.2509/0.4605/3.3691|4.4557|5.6022|37.50|
|64|88200|118|2646504|1/1|-8.035|2.7647|0.668432/0.743632|3.2701/0.4575/3.3947|4.7216|6.1741|55.89|
|64|96000|128|2880640|0/0|1.973|2.3709|0.670067/0.753567|3.2566/0.4599/3.3733|4.0155|4.6695|59.48|
|64|176400|235|5292905|2/2|-20.548|3.9200|0.669000/0.762300|3.2563/0.4592/3.3798|5.3812|6.9508|96.30|
|64|192000|256|5761024|0/0|-10.648|2.2994|0.668367/0.760533|3.2703/0.4581/3.3903|4.3989|5.9141|103.43|
|64|352800|470|10586280|1/1|-3.347|2.3218|0.678800/0.774400|3.2675/0.4580/3.3922|4.3208|6.2245|177.12|
|64|384000|512|11522560|1/2|5.027|2.5663|0.669767/0.775667|3.2803/0.4603/3.4197|4.1850|5.7576|191.41|
|128|44100|118|1323488|0/0|-2.354|1.5350|0.724437/0.759463|5.9189/0.4482/6.0272|6.4780|2.8538|34.43|
|128|48000|128|1440640|0/0|5.073|1.4155|0.675633/0.710033|5.8472/0.4542/5.9494|6.6096|2.8525|36.13|
|128|88200|235|2647040|0/0|-15.701|1.6808|0.700901/0.767901|5.8919/0.4558/5.9998|6.9285|3.3713|54.60|
|128|96000|256|2881024|0/0|9.019|1.7124|0.662033/0.709833|5.8245/0.4445/5.9506|6.7104|2.9566|58.19|
|128|176400|470|5294080|0/0|-1.987|1.4876|0.692701/0.738499|5.8855/0.4503/5.9802|6.5406|3.6840|94.98|
|128|192000|512|5762048|0/0|-8.913|1.3924|0.726567/0.759167|5.9194/0.4555/6.0237|6.5252|4.0439|102.11|
|128|352800|941|10588132|0/0|-2.348|1.4466|0.720134/0.744234|5.8894/0.4548/5.9789|6.5896|4.0458|175.82|
|128|384000|1024|11524096|0/0|13.122|1.4325|0.730467/0.781233|5.8926/0.4583/5.9825|6.6867|3.8886|190.04|
|256|44100|235|1323990|0/0|-6.338|1.4155|0.671898/0.722702|11.1865/0.4362/11.2762|11.8339|1.9184|33.71|
|256|48000|256|1441024|0/0|-3.945|1.2232|0.692367/0.745733|11.2387/0.4446/11.3159|11.7992|1.2443|35.46|
|256|88200|470|2647980|0/0|4.517|1.3941|0.701102/0.714598|11.1951/0.4378/11.3109|12.0076|1.4512|53.88|
|256|96000|512|2882048|0/0|1.740|1.3827|0.734167/0.779167|11.2572/0.4565/11.3481|11.7151|1.8145|57.41|
|256|176400|941|5295948|0/0|-13.024|1.6647|0.720033/0.762767|11.1876/0.4441/11.2764|11.9112|2.2809|94.30|
|256|192000|1024|5764096|0/0|-13.873|1.2962|0.668467/0.711733|11.2005/0.4492/11.3085|11.8708|2.0730|101.45|
|256|352800|1882|10591896|0/0|-0.366|1.5090|0.730233/0.763333|11.2067/0.4533/11.3026|11.8589|2.2294|175.17|
|256|384000|2048|11528192|0/0|4.707|1.4594|0.634733/0.651767|11.1347/0.4319/11.2226|11.8655|2.0746|189.41|

## Comparison with prior ASIO
Reuse [approved adaptive 48k four conditions](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW.md) and [8-rate S64 180s](A04_S64_RATE_MATRIX_RESULT.md). Nominal H and 30s comparison at 48k, ASIO 32 PASS versus WASAPI 32 negotiation rejection; ASIO 64/128/256 P01 PASS. ASIO P0 completed callback/buffer boundary differs from WASAPI ReleaseBuffer submission, not equivalent physical latency or processing performance. Normalize WASAPI one-core CPU /20 to ASIO all20 reporting only; different processes/instrumentation. ASIO S64 eight-rate 180s P1/P2 >2T65/107, WASAPI30s 5/6; unequal durations and candidates prevent direct count ranking. ASIO fitted ppm and WASAPI endpoint ppm not identical. No existing ASIO full 8-rate×4 matrix.
|48k H|WASAPI P1/P2 >2T|ASIO P1/P2 >2T|WASAPI / ASIO P2 jitter P99 ms|WASAPI / ASIO T02 P99 ms|WASAPI / ASIO CPU % all20 (nominal normalization)|
|---:|---|---|---|---|---|
|32|Negotiation rejected|109/131|— / .519813|— / .063279|— / .348787|
|64|0/0|0/0|.745667 / .468869|3.3691 / .0454|.280109 / .393207|
|128|0/0|0/0|.710033 / .567683|5.9494 / .0807|.142623 / .083305|
|256|0/0|0/0|.745733 / .709661|11.3159 / .10395|.062213 / .013018|

## Recovery
Original SYS 423B... and store binding recorded before/after, default roles and device format match, 3s recovery144072/144072 exact, normal terminal, journal false, exit0. Actual app route/priority and loaded-memory attestation OPEN. No product change/build/signing. Native7z Full/Review test success in console. Request independent review of qualifying P01 conditions and A06-03 continuation; no extra experiment requested.
|Artifact|SHA256|
|---|---|
|Review .001 (16263784 B; computed)|895e01d68a86616158b0e2896f2218a5df83d79f2085cf67048224c5dab40589|
|Full .001 (declared)|AE1A9C4F0026E543D0C5E1984C7D84AF52A1EBA5F45BA848459258D0CE92F61A|
|Full .002 (declared)|EA93B0771D6979C89FEC78207F20E69F63C4E05726C753139C16ABDEB70C708E|
|Full .003 (declared)|4285E5872F491892504FEFC036186E9CD4B8AEBB15DB52C44EBEC50A3C24056F|
|Full .004 (declared)|B0AFD77121D14FB2640907F14E9E863EEEBA18BA7A3C18ABF27287AE0F80FA52|
|Full .005 (declared)|AEDF5D9A4906D36A3857C458B66297B35E690E496F63FC0A57DEDE60504A9F86|
|Full .006 (declared)|8A35C56B839579CE4B8F8D8F6D6D769F560B62D75C6A102FDD622FF31F8D9DE9|
|Full .007 (declared)|448E2C35D029C0A921F4E02B88C14A64BABF51F7862410D0D780D22D5EFC2ADE|
|Full .008 (declared)|8B2F5CBE8FD0A229F8A0D24D88513A37909ACB2DB58D48ABD3B557D61990C1FA|
|Tester EXE (field record)|8E690A1B68A62C1005E7CE1122E13CA1ACDA9EA7ABDDB973A2702695F6A446A7|
|D3 SYS (field record)|95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8|
|Rollback SYS (field record)|423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB|
