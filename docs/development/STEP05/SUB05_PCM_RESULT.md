# SUB05 result — 36-frame lossless screen PASS, real-time clock shortfall
English | [한국어](SUB05_PCM_RESULT_KO.md)

2026-12-11 KST. Runner 36687d43491dfc6dfbb85abc4e19f29a0387cfce, driver 68b362779b4149eb4e4b9eee56f12ed606ab7575, tester ee09f33690a12d34523383a774398e9b899d177d. Experiment branch codex/e02-sub05-slot-diagnostics. Only the synthetic slot allowlist in PcmDelivery.cpp adds 44/40/36 relative to SUB04; no clock, ABI or PCM-path change.
48k PCM16 stereo exclusive/event, YouTube on separate AMD DP output, uncontrolled load, concurrent DSD512 untested. 44/40/36 each 10 s synthetic signal, 7 credits, Pro Audio MMCSS. Reuse prior 48 evidence.
ZIP STEP07_SUB05_PCM_20261211-124301_a9d1d6b8.zip, 16783417 bytes, SHA256 828F7ED8C6C75821B79A1EDB617521FCFC49DD4976F4896BE1C1B51683EF580C. Manifest 045C5BAC5EAEEEC1310FFE89B0EC42EF3231CC30E7D7EC90CAF92817BAD7D1C7, 98/98 size/hash match, manifest only extra.
BuildIdentity A010781BA71B966ABE51B2CFC9509709FD082041789EFA14D7B6A39B6E21EBB1; RunStatus 8132B9201FDDDA0D153E4DC0B638B7DD3C5FC8E0CBA5740E1C23D4DECF6668A3; SourceBlobs E23FD349B4DC08D21FB031702A67BAAA573F5C58DA71BE754B41E136EB524FDF; Trials.csv 65E935810D906308CD4ECA4D60E7B736EF27F769F5EDF568E78007257FFE87DC.
Signed SYS 617A44AA1161E6E3E89F92C59A354142FA5168CD5A42FC1E98626B4B0C26AD80; unsigned SYS D636BEE4CE3CF863595E1AA65E04BA60466BA77F64A4931EA027A271B8E77196; INF 8B0A58FCD370BCCF03DD6F37F900C07E654646765723190EFC859B938EFCF20B; CAT 79056C9BC85AC45D8A43F6C595B9A933269C8DD89919659E11EF6171CB985B7A; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.
Actual build/test signing/install/recovery reported successful. Original installed SYS/INF and live endpoint restored (not loaded-memory attestation). ZIP/binaries retained on field host, not publicly uploaded. Cloned cache SUB05Build_20261211-124301_a9d1d6b8.

|frames|matched|effective Hz|drift ms|jitter P99/max ms|>2T|B56 added ms|B55 repaid ms|
|---:|---:|---:|---:|---:|---:|---:|---:|
|44|480084|43139.7387164|1126.5194|0.309033333333/0.679733333333|0|1126.729|0.6441|
|40|480040|39084.30353|2280.95493333|0.476666666667/0.811666666667|0|2281.0975|0.1985|
|36|480060|34663.076195|3847.2033|0.6815/0.9378|54|3848.2398|0|

Independent full P2.bin synthetic-token and record_seq/first_frame continuity check 1,440,184/1,440,184 exact; field tester P1/P2 exact, separate independent P1 ETL decoding not performed. All B13=0, B40/B41=3/3, malformed/ETW lost=0, terminal5/3, accepted=published, pending/inflight=0, reported modified/missing/duplicate/reordered/metadata mismatch=0. 3/3 screen PASS, real-time clock shortfall. 36 has 54 >2T intervals. Nominal .75ms is not measured end-to-end latency.

|frames|T01 P50/P99/max ms|T12 P50/P99/max ms|T02 P50/P99/max ms|test process single-core normalized CPU %|
|---:|---|---|---|---:|
|44|2.0077/2.3150/2.8052|.0057/.04533/.4824|2.0154/2.3627/2.8763|1.9468|
|40|2.0077/2.41092/2.6332|.0058/.1084/.6931|2.01515/2.434005/2.9033|2.7732|
|36|2.0111/2.4238/2.8423|.0128/.427/.5953|2.0347/2.5185/2.9795|3.1348|

T01/T02 P0=Submissions.csv submission QPC, P1/P2=P2_observations.csv, full mapping of 480000 signal frames each and frame-weighted percentiles (linear interpolation); T12 all P2.bin records 10911/12001/13335, QPC 10MHz. Phase p2p=1126.5194/2280.95493333/3847.2033ms. CPU is first-to-last Resources.csv delta, not kernel-only. Peak working set 14475264/14594048/14749696 bytes; private max 5251072/5378048/5525504. Long-term leak status unverified.

## Next decision
StreamEngine.cpp line 676 fixed 7500HNS floor, 693–700 B56 accumulated rebase, 743–775 B54/B55 debt repayment; nominal T at 36 equals floor, insufficient repayment slack. Accumulated B56 closely matches observed drift, B55 repayment negligible. Mean actual intervals 1.01994/1.02343/1.03857ms. Separate guard, wake delay and scheduling; do not claim floor as sole cause. Freeze successful 36–44 PCM and focus next investigation on clock debt; first review evidence for safe single-candidate clock improvement at 44, no new floor value selected, preserve 49/52 and product, no unjustified changes or repeated <=32 negotiation. Integrated STEP05–07 approval and format/load/lifecycle checks incomplete.
