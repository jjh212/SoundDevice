# SUB07 result — lossless PCM PASS, clock improvement FAIL
English | [한국어](SUB07_PCM_RESULT_KO.md)

2026-12-11 KST. 48k PCM16 stereo exclusive/event, 44 frames, 10 s, existing 7 credits/MMCSS, separate YouTube output and uncontrolled load, concurrent DSD512 untested. Restore SUB05 7500HNS guard and restrict early wake reservation to no earlier than guard for 44 only. Existing PCM/ABI unchanged. Actual build, test signing, installation and original file/live endpoint restoration reported (not loaded-memory attestation). No user-mode rebuild. Multiple translation units recompiled despite incremental build command. Original ZIP/binaries retained on field host, not published.

Runner 312802e6f0695189455c4b5a73c97700d9f2847e; driver 26e0b3f786466e613190d2805dde4b851b06fd99; tester ee09f33690a12d34523383a774398e9b899d177d.
ZIP STEP07_SUB07_PCM_20261211-130712_b11948fc.zip, 5658318 bytes, SHA256 F076B302AEABA67447F8B32783581E04008A435DB803A867C49C91BC330F8DD0.
Manifest 2C1D3536FFFF3302BD9F1BBB40403C44C15396D2D04620CD47C69B74E845CB38; BuildIdentity 5A9FC2F5055BEF21523A1B02DCCC81CE44DAA63714B94BF07BE965C7D8A814BF; RunStatus 3F19455EC4719341D3A3D6C24C982832E6BB5CB19F7F0FF71D2E0C4B3DD92CA6; SourceBlobs B3FD5061C6B5ABADF09D7A1D2F2C3E6146764FF5EE1651C38842AC420CDEC541; Trials BB9D0CBF8DB606768FEE2A5BD6B7456C49E2510A817DD9AE643FE2C2AA6E803F.
Signed SYS 99A6698C5FD89BF5EA124D2E442F3F1C5D055686F4E59928A2A7DBE675E46B55; unsigned SYS 0E92A8084DD66DF32AE5F8A4281EE19617C2C3E1B42125AB3CF24FEDC5D62DC8; INF B5DC68D7D2C33BFD0946A0DC2167106F607159DDAD842939D04565D53AF36CBF; CAT 8298953917815224D5B60DA80344FD69652F1BEC49340A81BA95DC62FBD6E07C; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.

|Metric|SUB05 F44|SUB06 F44|SUB07 F44|
|---|---:|---:|---:|
|Guard HNS|7500|6500|7500|
|Exact frames|480084|480084|480084|
|Effective Hz|43139.7387164|43044.4371716|39772.8369321|
|Drift ms|1126.5194|1151.1516|2068.3313|
|Jitter P99/max ms|.309033333333/.679733333333|.239833333333/.653633333333|.658833333333/1.06213333333|
|Gaps >2T|0|0|8|
|B58|4321|6803|0|
|B56 added ms|1126.729|1153.5397|2081.9633|
|B55 repaid ms|.6441|2.6293|13.4558|
|T01 P50/P99/max ms|2.0077/2.3150/2.8052|1.7576/2.1534/2.7732|2.0944/2.8523/3.2922|
|T12 P50/P99/max ms|.0057/.04533/.4824|.2898/.54526/.7618|.0445/.45279/.7434|
|T02 P50/P99/max ms|2.0154/2.3627/2.8763|2.0228/2.4964/2.9788|2.1640/2.9189/3.3306|
|Process CPU % (one core)|1.9468|6.5179|6.9248|

Independent raw evidence check: all 64 manifest sizes/SHA match, only manifest additional. P2.bin 10911 records, contiguous record_seq/first_frame and matching P1 QPC, all 480000 synthetic tokens and 84 zero-tail frames match. Field P1/P2 exact; no separate independent P1 ETL decoding. B13=0, B40/41=3/3, ETW lost/malformed=0, terminal 5/3, accepted=published=10911 records, pending/inflight=0. T01/T02 map P0 submissions to P1/P2 QPC over 480000 signal frames using frame-weighted linear percentiles; T12 all 10911 records; QPC 10MHz. CPU from first/last Resources difference, not kernel-only. Peak working set 14462976, max private bytes 5234688; long-term leakage not determined.

B54=8386, B55=226, B56=2299, B58=0. B56 minus B55 =2068.5075ms, close to observed drift 2068.3313ms. Clock.csv mean supply interval 1.1062826641ms, target .916667ms. Rearms eliminated, rate and jitter deteriorated; reject candidate. Single uncontrolled trial does not establish causation. Earlier wake may have benefited actual throughput. Hypothesis that rearms alone are the bottleneck not supported.

Implementer judgment: stop unsupported parameter changes or further frame descent for the current WDF timer-based 44 candidate. Freeze SUB05/06/07, distinguish SUB05 36–44 PCM screening success from real-time clock failure. Retain existing R5.2 52-frame 60s result 48000.3076909Hz, drift −.3846ms as real-time candidate (not an equivalent-condition direct comparison or final mode approval). Long-duration/format/load/lifecycle and integrated STEP05–07 completion criteria remain to be checked. New timer architecture research requires separate evidence/plan and design approval as applicable. No product source changes.
