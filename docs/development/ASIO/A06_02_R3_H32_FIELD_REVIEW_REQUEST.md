# A06-02-R3 — H32 eight-rate field success and independent review request
[한국어](A06_02_R3_H32_FIELD_REVIEW_REQUEST_KO.md) · [Directive](A06_02_R3_H32_RECOVERY_DIRECTIVE.md) · [Implementation](A06_02_R3_H32_IMPLEMENTATION.md)
2026-12-15 KST · Implementer · Run 20261215-193301_6464f8a4 · 40c1af2506a141348081195d11a6f4a7741f7967.

**8/8 actual negotiation/S=H, P01 8/8 PASS, normal 30s completion, normal mean rate restored, final debt zero8/8.** R1 0/8→R2 3/8→R3 8/8. Request independent review of R3 as adoption candidate. Preserve prior24 1ms successes/R1/R2/ASIO/shared paths. No new numerical P02–06 gates. Residual instantaneous phase/gap issues; no claim of superiority in every objective. Adoption/A06-03 awaits verifier. No additional experiment/change.

## Evidence
Review19657104B computed SHA256 matches supplied. Extracted296 files/90330309B using libarchive. All eight Complete contract/row/manifest hashes match;192/192 present of216 manifest entries match size/SHA, excluded24 P0.bin/P1.etl/P2.bin. Full1029833181B three volumes console test OK and supplied SHA list only; no independent raw PCM/ETL decode or binary rehash. Three tester source Git blobs recomputed and matched (964d19d903e4b4ba963e350ed67ee227b150d7df, 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed, 4635c4f17110a094595bc2a0a93dab2aa759f5d4). R2 EXE Reused=true receipt, actual driver MSBuild/sign/install once/restore once records successful. Dependent TU recompilation and INF stamping. Distinguish Authenticode digest from whole-file hash. Verified all eight P2 sequence/first_frame/frame_count and successful Submissions HRESULT/H/first_signal_frame continuity. Recomputed all16 P1/P2 clock >2T/P99 absolute jitter/phase pp and matched. Reconstructed B53/55 debt and B67 final8/8. P05/P06 use tester reports; no separate raw delay recalculation.

## P01–06
First-last P2 total240.0145259s. Reported P1=P2 exact41448286f; successful P0 submitted41449207f, valid signal41447365f all observed. Last of two explicit zero drains per case unobserved total921f; full submission exact not established (physical consumption not proven). Unobserved valid signal0. All normal terminal, B11/13/31=0, original P01 PASS. Actual minimum10204→5215→10204hns, default100000; raw property QueryCR37/bytes0 OPEN. P2 rate99.99986755–100.00129254%, ppm -1.3245–12.9254, endpoint drift -.387743 to +.039733ms. Mean cadence restored but residual instantaneous instability. P1/P2 >2T605/14805; P1 jitter P99 .430033–.447304ms, P2 .728033–.742733ms. P2 phase pp2.814967–116.562467ms, notable96k peak debt115.7811ms. P05 T02 P99 1.9730–2.1146ms, max2.8497–3.3099ms. P06 single-core CPU7.2101–8.6657%, peak WS40513536–203583488B, includes host/consumer/trace, not driver-only.
|Hz|H=S|P1=P2 exact frames|P2 rate %|P2 ppm|P1/P2 >2T|P1/P2 jitter P99 ms|P2 phase pp ms|Peak/final debt ms|T01/T12/T02 P99 ms|T02 max ms|CPU one-core %|
|---:|---:|---:|---:|---:|---|---|---:|---|---|---:|---:|
|44100|29|1323125|100.000330|3.300|57/1905|.447304/.736404|13.375959|12.7071/0|1.7518/.4470/1.9730|3.1571|7.2101|
|48000|32|1440128|100.000839|8.395|24/1580|.443633/.729533|2.814967|2.2376/0|1.7212/.4569/1.9855|2.8497|8.2490|
|88200|59|2646209|100.001214|12.139|57/1509|.436366/.729966|32.299474|31.4871/0|1.8137/.4518/2.0276|3.0792|8.6657|
|96000|64|2880256|100.000017|.173|99/1943|.439233/.742733|116.562467|115.7811/0|1.9556/.5181/2.1146|3.3099|7.2128|
|176400|118|5292418|100.001293|12.925|110/1977|.435366/.729066|21.606952|20.7143/0|1.9439/.4506/2.0504|3.1510|8.2481|
|192000|128|5760512|100.001241|12.408|90/1781|.436933/.729533|21.164000|20.6621/0|1.8206/.4482/2.0162|3.2543|7.7331|
|352800|235|10584870|99.999968|-.324|117/2593|.437900/.739500|25.478313|24.8337/0|1.9623/.4526/2.0994|3.2315|7.9909|
|384000|256|11520768|99.999868|-1.325|51/1517|.430033/.728033|20.746533|20.2301/0|1.7293/.4478/2.0080|3.2742|8.6641|

## Debt recovery and refill observations
B53 4847; actual debt added=sum(B53)+count*floor(T)=36795852hns=3679.5852ms; B55 47989 repays same, B67 final zero8/8. B54 88022/6442.6932ms temporary extension excluded from debt. B58 zero, B69 3005 bounded refill rearms, B70 zero, B11/13/31 zero. B69 proves snapshot-policy execution, not root cause or atomic host-return ownership. Retain B59–66/71–74 sampled/retained limitations.
|Hz|B53 overdue|B54 temporary count|B54 ms|Actual debt added = repaid ms|B55 count|B69 refill defer|B58/B70|Applied lead max us|
|---:|---:|---:|---:|---:|---:|---:|---|---:|
|44100|368|11461|874.5543|285.2686|3790|207|0/0|82.1|
|48000|370|11571|862.5656|279.9392|3797|256|0/0|83.3|
|88200|459|10863|759.2833|354.8940|4685|243|0/0|83.6|
|96000|1375|10447|791.7939|1031.0464|13121|1088|0/0|83.3|
|176400|554|10901|791.9363|419.1798|5456|239|0/0|83.6|
|192000|451|10891|765.7811|341.9606|4490|206|0/0|83.3|
|352800|851|11090|852.6997|646.9979|8416|515|0/0|83.2|
|384000|419|10798|744.0790|320.2987|4234|251|0/0|83.3|
Comparable 30s successes R2→R3 at96/352.8/384k: mean rate64.905722/64.812173/64.827866→100.000017/99.999968/99.999868%; final debt10529.7295/10558.0615/10552.7287→0/0/0ms; P2 >2T1814/1993/2157→1943/2593/1517; P2 jitter P99 .734033/.727900/.725333→.742733/.739500/.728033; T02 P99 2.4575/2.4483/2.4464→2.1146/2.0994/2.0080ms. Delay improved and real-time mean rate restored, not universal jitter improvement. Failed R1/R2 prefixes not equivalent to 30s; no raw count ranking. Record remaining instantaneous P02/P03/P04 issues without new gates. Independent adoption decision requested.

## Recovery and identity
Restored3s144072/144072 PASS, min10204, journal false, exit0 finalized8/8 archive COMPLETE. Actual app route/priority/raw property OPEN. No extra experiment requested.
|Artifact|SHA256|
|---|---|
|Review .001 computed and supplied match|1C03D0D90A596C300AD702E2A951A8A259DF97E8E6569D1DD5F29CE62E93503F|
|Full .001 declared|0FA534E14A15D57CBF27511C156D3B5E94296D36FADD52A2C19C9EE1CA3153BB|
|Full .002 declared|6D4BCF9CF0DB73E5C82EA61739DA92A7AB4C7B6443EE5B851F29883A0066286C|
|Full .003 declared|B8EFC3E2E825FDBA738BBF68B68317D436633094864BDFD9B8B8A20C875EAFE2|
|Signed SYS receipt|43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10|
|Unsigned SYS receipt|41D87CDCF74125FE2566E56AD8AF132C747A5A4C37EBAEA59D953639E238BB68|
|INF receipt|A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190|
|CAT receipt|F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616|
|Reused tester EXE receipt|7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B|
