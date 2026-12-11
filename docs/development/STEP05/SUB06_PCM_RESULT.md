# SUB06 result — lossless PCM PASS, clock improvement FAIL
English | [한국어](SUB06_PCM_RESULT_KO.md)

2026-12-11 KST. 48k PCM16 stereo exclusive/event, 44 frames, 10 s, exact tester reused, 7 credits, Pro Audio MMCSS. Separate YouTube output, uncontrolled load, concurrent DSD512 not tested. Candidate changes only the 44-frame floor from 7500 to 6500 HNS. Actual build, test signing, installation and restoration succeeded; no user-mode rebuild. Incremental build command used, but logs show multiple common/driver translation units rebuilt. Original installed files and live endpoint confirmed restored (not loaded-memory attestation). ZIP/binaries retained on the field host, not publicly uploaded.

Runner e5c50a6d9bcce64b274b23351caa0097d8047e72; driver 406a45e1a1c1822656d1c790e7a4693153286e89; tester ee09f33690a12d34523383a774398e9b899d177d.
ZIP STEP07_SUB06_PCM_20261211-125922_51ab2166.zip, 5719562 bytes, SHA256 E2E84DA3F0D46B928AC7D32E2092E9DDE07A26B8F02DB342B77166FF4F285CD4.
Manifest SHA256 1600CCEC3B8593D55E196705979C19665FF5DB822A3AE82B0FA78D4E01092DA8.
BuildIdentity 97136EE237F180ECB7863F6C1A5CC1ACC0814DCE31668F804628237146A8A6A7; RunStatus 48E7BBA4456DC0C7DCB62F76D4E8B7DB4298BF5EC513E1BF78635A7C67E077F6; SourceBlobs 7F53B491C8FEF4D1468577CFA223B07DB4891DA6CF974BDB4027EC4CE16D1A3D; Trials 96F21FC9DCC55CE5A452F139D2309D295309D84713B8A8BAFA0554BE3DA0135C.
Signed SYS 94D9262D73ADC5B74DEF5EE8B280986E742CEC0D2D1F1841E5E704C7CDEB0259; unsigned SYS 1B4BEA26160532D2E91B4AD8A00C7C54243D214AE7B8558FCC036F23CF8E32F5; INF 3655F89F217165D38DC3D5CB5C9818DB3ADE57D17F81C558AC0FAB71A4502FFE; CAT 5389D4E80C212ECB8A61076108A68E75B8A06A6BA732A6580E63E23C6FAF6CBB; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.

|Metric|SUB05 F44|SUB06 F44|
|---|---:|---:|
|Floor HNS|7500|6500|
|Exact frames|480084|480084|
|Effective Hz|43139.7387164|43044.4371716|
|Drift ms|1126.5194|1151.1516|
|Jitter P99/max ms|.309033333333/.679733333333|.239833333333/.653633333333|
|Gaps >2T|0|0|
|B56 added ms|1126.729|1153.5397|
|B55 repaid ms|.6441|2.6293|
|T01 P50/P99/max ms|2.0077/2.3150/2.8052|1.7576/2.1534/2.7732|
|T12 P50/P99/max ms|.0057/.04533/.4824|.2898/.54526/.7618|
|T02 P50/P99/max ms|2.0154/2.3627/2.8763|2.0228/2.4964/2.9788|
|Process CPU % (one core)|1.9468|6.5179|

Manifest 64/64 sizes and hashes match; only the manifest is additional. Independent P2.bin check: 10911 records, contiguous record_seq and first_frame, all 480000 synthetic tokens and 84 zero-tail frames match. Field P1/P2 exact comparison reported; P1 ETL not independently decoded. B13=0, B40/41=4/3, ETW lost/malformed=0, terminal 5/3, accepted=published, pending/inflight=0. T01/T02 map submission QPC to P1/P2 observations across 480000 signal frames, frame-weighted percentiles; T12 10911 records, QPC 10MHz. CPU from first/last Resources difference, not kernel-only. Peak working set 14462976, maximum private bytes 5234688; long-term leakage not determined.

B54=9217, B55=84, B56=1608, B58=6803; B58 remaining median .1434ms, max .1884ms. Mean supply gap 1.02219944994ms. B56 minus B55 =1150.9104ms, close to observed drift. Despite improved jitter, rate, drift and T12 worsened. 48k target not met; reject .65ms candidate, preserve SUB05. Single uncontrolled run does not establish causation. No further floor descent per plan. Next work must first analyze existing clock/timer and rescheduling boundaries, without unsupported parameter changes. Integrated STEP05–07 approval, format/load/lifecycle verification remain incomplete. No product source changes.
