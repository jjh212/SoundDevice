# ASIO A04 — C05 eight-rate PCM32LE 180-second field result
[한국어](A04_C05_RATE_MATRIX_RESULT_KO.md)

2026-12-14 KST · Implementer · [Preparation](A04_C05_RATE_MATRIX_PREPARATION.md) · [48k C04](A04_C04_FINAL_COMPARISON_RESULT.md). Baseline f4b8ecaf06a380abd744a5bee6a657210165bf19. **8/8 P01 PASS including existing 48k result.** No product/instrumentation change or build. Preserve frozen C03. Not overall A04 or general-host compatibility approval.

## Actual evidence
ASIO_A04_C05_20261214-182913_7a8f1694 full 58 volumes 3862142573B; all 58 hashes directly match manifest, concatenated archive SHA256 a50ca1229f857327bd957c9bbe4f35bf30a269c737e7afda0d728d4a29b1736c; Review one volume20980333B SHA256 f790834c408997727e11b1378c8b12d6aefe813746deaa07a0f4330d0c901b30 directly matches. libarchive full extraction93files/7dirs/4024775144B and Review80files/7dirs/184089439B. FileHashes.csv all92 actual lengths/hashes match, all78 common Review entries match, 14 raw files3840685840B. Full/Review FileHashes.csv byte-identical. Keep raw evidence private; no public SDK/binaries. Recorded six C03/five measurement source identities and DLL/host/consumer hashes match freeze; binary originals not submitted/directly rehashed. Runner recorded 0519e659503b39b880eeb17b74e508a5101f90713cbea631401c3fdd5792fb1b. Context BuildPerformed=False/Result=True/temporary registration cleanup reported, no direct registry inspection. 18:29:13.6729116–18:50:46.5074630 KST, Windows10.0.26300.0, 20 logical CPUs, no imposed load/uncontrolled background. All seven exit0, actual rate/H=S/PCM32LE stereo sample type18, same explicit synchronous reference host, QPF10MHz. Reuse 48k.

## P01–06
Checked P0/P1 generation/half/position/frame/seq/epoch/proof/QPC and P2/span actual correspondence/continuity/time order. Seven rates240042865f, 248683285f including 48k. Actual full P1/P2 raw SHA256 for each equals independently generated full token reference digest (500000-frame chunks, uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741), also matches manifest. Full-byte digest comparison, no separate byte-by-byte mismatch-location search needed. Existing tester exact/normal terminal plus metadata recheck, seven of seven exact normal supply, zero missing/modified/duplicate/reordered frames or abnormal stops. H=S one-span/no short tail, reblock residence0. Same prior P01–06 definitions: steady excludes prefill, all-gap >2T/max, abs(gap-T), QPC least-squares cadence/phase, frame-weighted latency (linear percentile with cumulative weight order statistics), CPU QPC difference /20 logical, sampled memory maxima. All R3 final debt0, new seven peak1.3990–2.5493ms. Preserve observed384k planned127066/entries127067 discrepancy, exact internal counter cause unconfirmed; PCM/terminal normal. QPF10MHz. P1 steady gaps <T/2 zero; P2 >2T remains, 352.8k largest15.2572ms and T02 max13.4817ms, downstream/OS cause not isolated. P2 jitter p99 .543871–.661863ms, T02 p99 .0801–.1051ms, total CPU .067705–.131933%. Includes measurement processes, not physical output latency. At384k large memory (host775.64/consumer643.71MiB) includes evidence buffers. Single trials/background variability, sample type32 only, separate actual 16/24bit negotiation/format/lifecycle/load and A05/A06/other-user remote ACL/licensing remain OPEN. P01 sole performance gate. Remaining scope before integrated A04 review.

## Designer instruction
2026-12-14 after upload: future split volumes 400 megabytes. Native 7-Zip -t7z -v400m (419430400B) for all splits including raw/Review/recovery. Amend both constitutions in same commit. Preserve current 64MiB archive, no repackaging/resubmission.

## Metrics and raw identities
| Rate Hz | H=S | Actual s | Frames P0=P1=P2 | Records/spans each | P1/P2 >2T | P1/P2 jitter P99 ms | P1/P2 max gap ms | P1/P2 fitted ppm |
|---:|---:|---:|---:|---:|---|---|---|---|
|44100|62|180.0152711|7938728|128044|0/8|.650004/.661863|2.8054/8.6987|.176477/.184329|
|48000 (C04)|68|180.0077401|8640420|127065|6/29|.535892/.543871|3.7342/10.5689|-.528118/-.620151|
|88200|125|180.0121429|15877125|127017|3/23|.626066/.648166|2.9220/10.2153|-1.413825/-1.538641|
|96000|136|180.0049145|17280568|127063|2/7|.609793/.623533|3.1000/8.3957|-1.361797/-1.494612|
|176400|250|180.0077266|31753500|127014|2/29|.594655/.617955|2.8963/11.0560|-1.329792/-1.452059|
|192000|272|180.0091851|34561952|127066|1/14|.615370/.631844|2.9042/10.1977|-1.136004/-1.257362|
|352800|500|180.0035903|63506000|127012|1/43|.577766/.604648|2.8973/15.2572|-.991720/-1.088163|
|384000|544|180.0106527|69124992|127068|1/10|.592633/.611868|2.9584/7.4798|-.870718/-.974266|

| Hz | P1/P2 end phase ms | P1/P2 max abs phase ms | P1/P2 sum excess >2T ms | P1/P2 steady gap <T/2 | T01 p50/p95/p99/max ms | T12 p50/p95/p99/max ms | T02 p50/p95/p99/max ms |
|---:|---|---|---|---|---|---|---|
|44100|.460955/.457855|2.577821/7.509679|0/14.940269|0/62|.0002/.0008/.0011/.0779|.0146/.0739/.1043/7.1824|.0148/.0746/.1051/7.1832|
|48000 (C04)|.154533/.155733|2.550267/9.242267|1.454500/51.829633|0/80|.0001/.0006/.0008/.0416|.0099/.0545/.0795/9.0693|.0101/.0551/.0801/9.0705|
|88200|.679665/.681565|2.666635/8.952827|.197699/59.411656|0/119|.0001/.0007/.0010/.1256|.0104/.0650/.0968/8.4675|.0106/.0657/.0976/8.4678|
|96000|.182967/.182767|2.396400/7.223300|.324833/20.776067|0/46|.0001/.0007/.0010/.0366|.0105/.0641/.0870/6.8772|.0106/.0649/.0880/6.8779|
|176400|.428666/.431466|2.602793/9.844207|.113066/75.028354|0/115|.0001/.0008/.0010/.0275|.0104/.0618/.0865/9.5399|.0106/.0625/.0872/9.5407|
|192000|.239367/.220367|2.422900/8.792400|.070867/28.622533|0/63|.0001/.0007/.0010/.0419|.0105/.0616/.0873/8.6243|.0106/.0623/.0879/8.6248|
|352800|.155633/.127033|3.339013/14.188019|.062833/116.909814|0/155|.0001/.0007/.0010/.1341|.0106/.0575/.0807/13.4811|.0108/.0582/.0814/13.4817|
|384000|.400333/.441333|2.318433/6.839033|.125067/21.436267|0/60|.0001/.0007/.0009/.0724|.0108/.0636/.0881/6.3734|.0109/.0643/.0888/6.3738|

| Hz | Host/consumer CPU s | Host/consumer CPU % all20 | Total CPU % | Host WS/private max MiB | Consumer WS/private max MiB |
|---:|---|---|---:|---|---|
|44100|3.6875/1.0625|.102422/.029511|.131933|98.1094/90.5313|89.5117/85.3789|
|48000 (C04)|1.90625/.53125|.052949/.014756|.067705|105.8906/98.3008|95.7617/91.6328|
|88200|2.5625/.609375|.071176/.016926|.088102|186.0117/178.5977|161.3008/157.2969|
|96000|2.625/.65625|.072915/.018229|.091143|201.5977/194.2539|174.0352/170.0625|
|176400|2.5/.578125|.069441/.016058|.085500|361.8359/354.7969|305.1484/301.4336|
|192000|3/.703125|.083329/.019530|.102859|392.9375/385.9609|330.5898/326.9219|
|352800|2.125/.59375|.059027/.016493|.075519|713.4609/707.1016|592.8086/589.6602|
|384000|2.9375/.515625|.081592/.014322|.095914|775.6367/769.4102|643.7070/640.6563|

| Hz | Planned/entries | Overdue | Extensions | Repayments | Repaid ticks | Peak debt ticks | End debt ticks | Max wake late ticks |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
|44100|128043/128043|278|20011|1762|2324872|18786|0|19867|
|48000 (C04)|127064/127064|82|3793|481|727045|18456|0|24795|
|88200|127016/127016|202|10856|1204|1716707|19640|0|20754|
|96000|127062/127062|198|10677|1241|1685763|16169|0|21728|
|176400|127013/127013|151|7968|924|1294990|16447|0|19085|
|192000|127065/127065|139|8896|854|1172657|15900|0|19100|
|352800|127011/127011|97|5914|604|849560|25493|0|21033|
|384000|127066/127067|121|8313|756|1029891|13990|0|19828|

| Hz | Actual P1=P2 SHA256, also independently generated token reference |
|---:|---|
|44100|232cb9a28560cf920bd1803bb10324f34efa22fb29c42d6fa337a3c493e23fb3|
|48000 (C04)|bc76504ba7cc1a3ecedbb616e9d7c710d51ca47822a6a81062407b18d71f98e8|
|88200|ad1bfa0d1e958e5b603fb5c2fa7f745cdf0ecd28a100f7b974a4ac2a47c46f78|
|96000|dfc828c4c85016cc6a931bec2f534a9c4a5ac509e416a0b4d513c0a47ece88d8|
|176400|3452e6148d238e12a2aeb23fa8435fe5d51e49d260f16000c8b6f0c7faa637ce|
|192000|9337d2f3fdad2117c0f51e19c3db39b0cd04ee4f8e20695da63fb760f336ed5e|
|352800|b235133eaa6dd8ef246b1d03da220eeeb29326885b0673a0e3d7e63b530cc35e|
|384000|a20830fe8a90e66a860c51a66e8cfe65653c8968bce04ce98d62472129cd6136|
