# STEP05–07 — B01 A52 180s field result and technical adoption hold

[한국어](U01_B01_A52_FIELD_RESULT_KO.md)

2026-12-12 KST. [Independent partial experiment directive](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW.md).

B01 product 6453b2a1876d1ed5f639b869f18f1edad36ec951; runner 35825dc1f25104baa7e315b33c68890c89c09565, runner SHA256 8C942F5E314AC2CAC9AE66F9B1E500656AC53E88221A90C629470DDDFAC586F7. ZIP STEP07_PhaseB01_A52_20261212-202217_d8066c29.zip, 94024726 bytes, SHA256 0BA371290D69E3449DA59CFF09053DCC8C8F18A50E176AC6F567E9828DE7B77F; manifest SHA256 3476B0F727BCD6F741745B2B2E9AC8C63630359F8BA213E46FB77BF060DCB429.

## Measurement and integrity
Actual ZIP106 members, manifest105/105 size and SHA256 match. A52 48k16 stereo exclusive/event 180s, negotiated52f, declared1ms, minimum HNS10204, requested10833, Pro Audio NORMAL/7 credits, internal load0. External low load designer-provided, not a controlled identical-load trial. 166155 P1/P2 records,8640060 frames (8640000 signal+60 zero tail); frozen tester P1/P2 exact PASS, no missing/duplicate/modified/order/trace loss, terminal5/3, accepted=published,pending/inflight0. Direct P2.bin parse matches all observation CSV QPC/sequence/frame metadata; every signal frame directly compared to token(i,seed)=((i+1)*0x9e3779b1)^seed 32bit and zero tail, zero errors. P1 ETL not independently redecoded, P1 equality relies on frozen tester. Recomputed166152 full-signal interval jitter P50/P95/P99/max and phase p-p match Clock.csv. Prior180s A52 Clock/Delay/Resources/Boundary read directly from original comparison ZIP (SHA F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061). Not full Test2.

|Metric|Target|Prior A52 180s|B01 A52 180s|B01 vs target|
|---|---:|---:|---:|---|
|PCM exact|100%|100%|100%|PASS|
|Gaps >2T|0|3|3|FAIL|
|T01 P50 ms|2.04|2.0172|2.0053|PASS|
|T01 P99 ms|2.66|2.6844|2.7103|FAIL|
|T01 max ms|3.48|3.3791|3.8326|FAIL|
|T12 P50 ms|.036|.0395|.0506|FAIL|
|T12 P99 ms|.451|.4649|.4797|FAIL|
|T12 max ms|.758|.8114|.8054|FAIL|
|T02 P50 ms|2.09|2.0897|2.1007|FAIL|
|T02 P99 ms|2.78|2.8251|2.8528|FAIL|
|T02 max ms|3.51|3.8120|3.8969|FAIL|
|Jitter P50 ms|—|.077833|.077933|Observation|
|Jitter P95 ms|—|.423267|.394767|Observation|
|Jitter P99 ms|.486|.486167|.488967|FAIL|
|Jitter max ms|.953|1.145767|1.219467|FAIL|
|Absolute ppm|9.25|.417227|1.081122|PASS|
|Phase p-p ms|4.02|5.1173|5.4094|FAIL|
|Drift ms (signed)|—|.0751|.1946|Observation|
|B54 spacing count|—|44275|53722|Observation|
|B55 repayment count|—|14579|21744|Observation|
|B56 overdue recovery count|—|1093|1665|Observation|
|B58 guard rearm count|—|29367|33974|Observation|
|Tester CPU % of one core|—|5.4481|6.9402|Observation|
|System CPU utilization %|—|8.0394|5.0267|Observation|
|Tester peak sampled working set MiB|—|64.6523|64.6641|Observation|
|Tester peak sampled private MiB|—|56.0039|56.0000|Observation|

T01 P50 and jitter P95 improved as observed; P99/max, phase, T02 and several delivery metrics deteriorated. Three >2T gaps unchanged; jitter max increased .0737ms, phase p-p .2921ms. B54/55/56/58 increased. Improvement not demonstrated. No dedicated B01 activation trace; causal attribution or activation count unknown. CPU computed from first/last Resources.csv counters, tester % of one core and total system CPU, not isolated driver CPU. External load differs and single-run limitation applies.

## Three long intervals
|Record sequence|P1 interval ms|T01 ms|T12 ms|T02 ms|P0 submit vs previous P1 ms|Debt prior/current ms|
|---:|---:|---:|---:|---:|---:|---|
|14658|2.2816|3.2166|.0471|3.2637|-.9350|0/0|
|126995|2.2190|3.2631|.0512|3.3143|-1.0441|0/0|
|137996|2.3028|3.8326|.0643|3.8969|-1.5298|0/.8591|

All P0 submissions precede previous P1. T12 .0471/.0512/.0643ms does not explain these P1 gaps. First two intervals no B53–58, B54 extensions immediately after .6458/.6769ms. Third B56 adds .8591ms after prior P1 and1.2129ms after current P1. B53=0; B55 repaid1468.8738ms, B56 added1469.0459ms; observed peak debt4.396ms, final .1721ms. Timer expiry/feedback not directly traced; B01 activation/count/causation unknown. No automatic repeat or extra tracing requested from existing evidence.

## Recovery and disposition
Install,180s collection and automatic rollback succeeded. Recovery2001 records/144072 frames (144000 signal+72 zero tail), tester P1/P2 exact PASS and independent P2 compare zero errors. AfterFunctionalPCM SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, ROOT/MEDIA/0002, oem104.inf, Running. Before/after DeviceFormatBase64 and default roles match; functional recovery accepts changed endpoint. No application routing, exclusive priority or loaded-memory attestation.

EXIT0 means collection complete, not acceptance. PCM/clean end PASS, continuity/targets FAIL. Hold B01 adoption and freeze candidate, preserve E02/R5.2 baseline; D01 frozen. Test2 FAIL, Test3/STEP08 prohibited. No additional field task. Independent review requested on results and technical adoption with unchanged targets. Original ZIP preserved at host and in conversation submission; large ZIP itself not uploaded to Git. Report and core receipts are registered in evidence/PhaseB01_A52_20261212-202217_d8066c29/.
