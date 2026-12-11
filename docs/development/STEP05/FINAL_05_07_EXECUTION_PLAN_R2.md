# STEP05–07 — 60/180/180 revised execution plan and technique matrix (independent review)
[한국어](FINAL_05_07_EXECUTION_PLAN_R2_KO.md)

2026-12-11 KST. Intake 9aa2b8cd7c2df50dad443e83db57985f2774c350; [designer directive](FINAL_05_07_60_180_180_DIRECTIVE.md), [F-01–05](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md), [integrated directive](INTEGRATED_05_07.md), [consumer contract](../STEP03/CONTRACT.md), [four-mode FIX](MODE_FRAME_SELECTION_FIX.md). Supersede conflicting timing rules, preserve absolute requirements. Implementer-proposed metrics require verifier approval before execution. Not product/field approval.

## 1. Sequence and single artifact
|Stage|Environment|A order|Continuous signal|B/C supplemental total target cap|Entry|
|---|---|---|---:|---:|---|
|1-n|Normal unloaded, no intentional browsing/external audio|52→72→480→4800|4×60=240s|180s|Reviewed integration and gates|
|2|YouTube + browsing|Same|4×180=720s|180s|Stage1 complete and artifact frozen|
|3|Actual foobar+oxmuseEngine DSD512 + browsing|Same|4×180=720s|180s|Stage2 all pass|

28min basic, 37min with supplemental caps (7/15/15); extra Stage1 iteration4min plus up to3min necessary supplement. Excludes build/install/transitions/safe recovery/offline analysis, no time guarantee. Each1-n records cause/hypothesis/mode/improvement and preservation metrics/cost, one fresh unified driver and existing tester build each and one signed package. Test all four modes plus impacted supplemental scope. No blind repeats; freeze source/binary/runner after all Stage1 mandatory gates pass and optimization benefit exhausted. No rebuild2/3; if change required return to Stage1 and re-establish prior valid evidence. Separate intentional faults from normal gates. First mandatory FAIL/HOLD stops safely and recovers; omissions not PASS. One final independent integrated approval.

## 2. Technique selection and source scope
|Technique|Evidence|Select/reject and scope|
|---|---|---|
|STEP04 direct OUT_DIRECT/MDL, prepost, single copy, ABI v1|[STEP04 approval](../STEP04/FINAL_INDEPENDENT_REVIEW.md)|Preserve common path. Intermittent branch13 OPEN; success alone not closure|
|1ms declaration|[HQ03](HQ03_CONTRACT_SWEEP_RESULT.md), [FIX](MINIMUM_PERIOD_CONTRACT_FIX.md)|10000HNS all modes, reported/negotiated periods separate|
|R5.2 lowFrameCandidate|[R5.2](R52_CLOCK_RESULT.md), source7b933bdb447f37055ef82d9d49b01ed0c0976ecb|Preserve 48k16 stereo52 wake excess cap4000HNS, guard7500HNS, T/8 debt repay and scoped rebase. No unproven cross-format expansion|
|72/general frame path|[HQ01](HQ01_FRAME_SCREEN_RESULT.md), [HQ04](HQ04_RATIONAL_FRAMES_RESULT.md)|Preserve L/M/HQ spacing/catch-up/debt; distinguish 72 10s and 480/4800 180s|
|Receiver priority|[R6.2](R62_RECEIVER_RESULT.md), [R64](R64_TIMELINE_RESULT.md)|NORMAL/Pro Audio/7 actual credits. HIGH benefit not reproduced, no OS tuning or inferred wake causality|
|Expanded packet|HQ02-B/HQ04|19200B research cap not final multi-format cap. F-02 proposal for minimum needed capacity, review first|
|Frame/period search|Design FIX|Reject49/sub-ms/16ms/intermediates; keep52/72/480/4800|

HQ04 8d6f91a1c6815b6471c8703247e6ca892c1bafe7 vs R5.2 differs in PcmDelivery.cpp/tester only of44 product blobs, StreamEngine.cpp/.h and Device.cpp identical. Product development HEAD vs HQ04 differs PcmDelivery.cpp/.h, StreamEngine.cpp/.h, PcmStep04Test.cpp; compare protection/EOS/termination/authority before integration. Preparation branch codex/e02-unified-four-mode-load @4fade9e35b0dc4336e7ca99f02f0adce6136a648 only admits52/72 180s tester; incomplete integration.
|File|Required change/review|
|---|---|
|Device.cpp|Keep1ms, no change|
|AudioFormats.h / RenderCircuit.cpp|Exact18 stereo formats/raw-pin registration; preserve existing44.1/48 PCM16. Only two actually registered at331–339, header definitions not support. Minimal new entries, verify PCM/float GUID, rate/avg/align/container/valid/mask|
|StreamEngine.cpp/.h|R5.2/HQ04 integration, actual admission/packet alignment/cap, overflow/page-rounded MDL preallocation, lifecycle/epoch/low-frame regression; no RT expansion|
|PcmDelivery.cpp/.h|Preserve direct copy/authority/state machine; cap/credit/retained contract, explicit overflow failure, EOS valid length, cleanup/ownership regression; pre-map and payload copy audit|
|PcmContract.h / PcmClient.h / PcmReceiver.cpp|ABI v1 96B unchanged, test dynamic GET_CAPS; PcmClient cap≤1MiB and dynamic prepare confirmed, audit hard-coded consumers and minimally change only if needed|
|SaveData.cpp/.h|Keep existing8192B synthetic P1 ETL chunk, check max reassembly/overflow, exclude product tracing|
|PcmStep04Test.cpp and existing runner|Reuse metrics/tokens/raw layout. Explicit frames currently limited48k16/10/60/some180s, three hardcoded19200 cap checks and normal STOP. Minimal mapping/3s, actual lifecycle, cap, stage gates/deadline/load evidence extension. No new instrument or fake EOS|

Freeze actual scope and selection in source diff for review. No code change in this plan, runner incomplete.

## 3. F-01 mapping and B formats
DSDPCM [operating objectives and total latency](https://github.com/jjh212/DSDPCM/blob/6d764b81d9d4939f5df867720255d87e59a9eb22/R%26D/SoundDevice/OPERATING_MODES_AND_LATENCY_TARGETS_20261209_KO.md) specifies native rate/precision, shared Float32 and44.1/16 and192/24 research. Adopt prior18 priority combinations; final consumer application full format list/API unconfirmed, requirement cross-check HOLD, no arbitrary expansion. Current registration only44.1/48 PCM16 (registration not actual measurement); no guarantee for mono/multichannel/64float or outside table.
Proposed mapping Tref=F48/48000; Ftarget=floor(F48×rate/48000+0.5), integer half-up, request HNS=round(10^7×Ftarget/rate). Record actual frames/period/error. Exact48k FIX immutable. Non48k rounding≤0.5 frame. If negotiated≠target, mode guarantee HOLD with explicit error/evidence and safe stop; no silent fallback. Record alignment differences and separately approve mapping policy. Format/mode change STOP/drain/close→new stream/handle/ARM/epoch/seq0. Consumer request/selection contract integration, no kernel DSP/UX.
|Rate Hz|U|L|M|HQ|
|---:|---:|---:|---:|---:|
|44100|48|66|441|4410|
|48000|52|72|480|4800|
|88200|96|132|882|8820|
|96000|104|144|960|9600|
|176400|191|265|1764|17640|
|192000|208|288|1920|19200|

B00 reuses A four48k PCM16 tests per stage. B01–17 each3s, same matrix per load stage. Proposed representative/low-latency/max-capacity boundaries without duplicate; not all72 combinations PASS.
|ID|Rate Hz|Container/valid|Encoding|Mode|Target frames|Payload B|Signal s|
|---|---:|---|---|---|---:|---:|---:|
|B01|44100|16/16|PCM|U|48|192|3|
|B02|44100|32/24|PCM|M|441|3528|3|
|B03|48000|32/24|PCM|U|52|416|3|
|B04|88200|16/16|PCM|L|132|528|3|
|B05|88200|32/24|PCM|M|882|7056|3|
|B06|96000|16/16|PCM|U|104|416|3|
|B07|96000|32/24|PCM|HQ|9600|76800|3|
|B08|176400|16/16|PCM|L|265|1060|3|
|B09|176400|32/24|PCM|M|1764|14112|3|
|B10|192000|16/16|PCM|U|208|832|3|
|B11|192000|32/24|PCM|HQ|19200|153600|3|
|B12|48000|24/24|PCM|L|72|432|3|
|B13|48000|32/32|PCM|HQ|4800|38400|3|
|B14|48000|32/32|FLOAT|M|480|3840|3|
|B15|96000|24/24|PCM|L|144|864|3|
|B16|96000|32/32|PCM|HQ|9600|76800|3|
|B17|96000|32/32|FLOAT|HQ|9600|76800|3|

Record actual IsFormatSupported/Initialize/GetBufferSize, P1/P2/P0 payload/metadata/sequence/epoch, STOP/drain/resources, QPC timing/resources. Unsupported vs unverified HOLD distinct; missing required support mandatory failure. Common path/arithmetic evidence for untested pairs, explicitly not field PASS. No long-run guarantee from3s.

## 4. F-02 capacity proposal (approval required)
192k stereo32/24-in32 HQ100ms:19200 frames×8=153600B payload, header96, exact RECEIVE153696B,8 credits retained1229568B,7 credits1075872B. Assuming4KiB pages,38 pages/packet155648B,2 packets311296B (metadata/MDL extra); verify actual PAGE_SIZE/count/MDL. Disclose cost vs19200B/154368B research cap, fixed maximum also costs buffers in low modes, compare actual resources. Proposed cap based on target max; greater negotiated packet HOLD/explicit failure, no arbitrary expansion/splitting/truncation/resampling. B11 actual maximum/GET_CAPS/RECEIVE/7–8 credits, C07 oversize/wrong length/9th credit rejection, admission/overflow/MDL offset audit; RT copy1, RT allocation/I/O/consumer wait0, premapping. If actual overcap negotiation possible, safely test explicit rejection/FAULT; otherwise separate source evidence and unmeasured HOLD. No product contract change before consumer compatibility and approval.

## 5. F-03 supplemental automation (every stage)
|ID|Scenario|Expected observation/gate|
|---|---|---|
|C01|B01–17 normal open/ARM/start/stop/drain/close; ≥3 restarts and mode/format switches|New session/epoch/seq0/first0, terminal5/3 or5/2 by trigger, accepted=published, pending/inflight0, no stale|
|C02|Actual ACX full EOS|Full valid packet, single EOS, state4/reason1, no subsequent record|
|C03|Actual ACX partial EOS|Aligned valid bytes, exact prefix, single EOS/4/1, no stale tail|
|C04|Actual ACX zero EOS|One0-byte/0-frame record with valid metadata/seq,4/1, no extra PCM|
|C05|Repeated STOP/drain, close/reconnect/re-ARM|Exact prefix, single completion, stable terminal, new handle/session|
|C06|Pending cancel and intentional credit exhaustion|Exact prefix; acquired packet cancelled6/14, no-credit6/4; legitimate cancel/complete race by contract, no fault as normal PCM|
|C07|Invalid version/length/session/state, overcap/credit|Explicit I/O error, zero PCM, preserve valid state/count, reclaim; source overcap admission/explicit fault|
|C08|Safe power/release/remove and recovery|Reason11/13 or explicit I/O inaccessible, prefix, single completion, zero residual, reconnect. Reuse valid same-path evidence first; HOLD if unsafe|
|C09|D-STEP04-09 branch13, D-STEP04-02/03, D-STEP02-01|Individual prior failure/cause/fix diff and same-path reproduction/normal+intentional transition evidence; absence alone not closure|

Existing tester543–580 WASAPI ReleaseBuffer(o.n,0) with zero tails then Stop is not ACX EOS/partial/zero proof. No separate real EOS producer confirmed in44 product blobs. Review supported way to induce actual submission using existing instrument. Without actual SetRenderPacket flags/length evidence, C02–04 HOLD; no fake direct diagnostic function call or zero-tail-as-EOS. Extend existing tester/PcmClient IOCTL/OVERLAPPED ownership for real cancel/credit/invalid scenarios; no protection bypass. Wrap source/existing valid evidence only.

180s target budget (unmeasured): initial/identity/end logging10s, B17×6s=102s (51s signal+51s transitions/instrument), C01/C05 integrated with B, C02–04 3×7=21s, C06–07 2×12=24s, C08/reclaim/finish23s assuming safe valid evidence reuse, total180s. Record stopwatch and scenario start/end/attempt/pass/hold. No insertion into A continuous tests. Actual runner boundary times/ETL processing feasibility unverified until implementation review. Order A4→B01–17 (C01/C05 at each closure)→C02–08→gate; C09/static/offline separate. At deadline no new scenario; safe STOP/drain/recovery takes precedence, no forced termination/discard, remaining HOLD. No omitted PASS. Additional cycle only separate evidence-based review. Repeat required actual B/C in2/3 loads; reuse only load-independent source evidence. Unsafe power/remove HOLD, no forced removal.

## 6. F-04 proposed pretest thresholds (no field execution before approval)
Common absolute: full P0 where available signal/tail, P1/P2 byte/metadata/seq100%, zero digital residual, altered/missing/extra/duplicate/reversed, normal fault/timeout/discontinuity0, >2T0, ETW lost/malformed0, correct terminal/ownership/residual0. Intentional faults require predefined state/reason/prefix/cleanup. 48k A performance gates:
|Mode|T01 P50/P99/MAX ms|T12 P50/P99/MAX ms|T02 P50/P99/MAX ms|Jitter P99/MAX ms|Abs ppm|Phase P-P ms|
|---|---|---|---|---|---:|---:|
|U 52|3.1/3.5/4.1|.10/.50/1.0|3.2/4.0/5.1|.6/1.0|20|6|
|L 72|3.1/3.5/4.1|.10/.50/1.0|3.2/4.0/5.1|.6/1.0|20|6|
|M 480|20.1/20.5/21.1|.10/.50/1.0|20.2/21.0/22.1|.6/1.0|5|2|
|HQ 4800|200.1/200.5/201.1|.10/.50/1.0|200.2/201.0/202.1|.6/1.0|5|2|
Keep existing U/L T01/T02 and common T12/jitter. M/HQ T01/T02 request adoption of F-04 verifier proposal 2T+margins, not yet approved replacement. Measured P50/P99/max; .6/1.0 jitter maintained: HQ04 M/HQ P99 .6393/.677 are candidate failures requiring improvement. HQ04 M/HQ T01 P99 20.4997/200.4821, T02 P99 20.5822/200.5957 evidence. Absolute ppm/phase implementer proposed research thresholds: R62 NORMAL60s52 abs9.2437ppm/phase4.0193ms, R52 60s abs6.4102ppm/phase4.9397ms; U/L20ppm/6ms provisional margin (72 long-run evidence lacking); HQ04 M/HQ180s abs.603367/.136187ppm and phase1.0084/.9382ms; M/HQ5ppm/2ms provisional margin. Report 60/180s endpoint estimator and sample count differences; not final product values before approval. Drift bound=abs ppm×measured nominal span(ms)/10^6; report signed rate/drift and phase series. Preserve previous10s52 ppm56.177 and >2T cases. Non48k B/C3s exact negotiation/integrity/continuity absolutes, timing/resource observation not long-run guarantee.
Stages2/3 same absolutes and approved performance limits. Proposed regression investigation triggers vs frozen Stage1: P99 jitter increase>.10ms (4800 prior .5878→.677 range .0892), max jitter>.26ms (.6595→.9136 difference .2541), T12 P99>.10ms (common .50 limit separate), phase increase>1ms U/L (R52/R62 52 difference .9204), >.25ms M/HQ (HQ04 range/conservative proposal), abs ppm increase>10 U/L/>2 M/HQ (engineering proposals, insufficient matched long-run evidence). Document comparable boundaries/span and load differences; investigation triggers do not waive absolute gates. Exceed approved limit FAIL/HOLD and analyze; triggers require verifier judgment of unreasonable regression. CPU actual process time/core-normalized, WS/private, available kernel pool/MDL, credit/retained/peak/reclaim, RT copy1 and no RT allocation/I/O/wait. Zero delta=unobserved, no absolute CPU budget; matched comparison and no leak/unnecessary increase, unexplained difference HOLD. Request approval for phase/ppm/relative regression metrics and M/HQ latency replacement; never auto-PASS even if further improvement lacks benefit.

## 7. F-05 traceability and evidence
|Requirement|ID|Raw evidence/gate|
|---|---|---|
|STEP05 A latency/quality/resources|S1-n.A-U/L/M/HQ|P0 submits/P1 ETL/P2.bin/Timing/Clock/Resources/Negotiation/DevicePeriod/Boundary/terminal; same-boundary T01/12/02|
|STEP06 B formats/mapping/capacity|S*.B00–17/C07|Actual format/frame/cap/epoch/raw compare; support/unsupported/HOLD, mapping, MDL/IOCTL/contract audit|
|STEP07 C duration/load|S2/S3.A-U/L/M/HQ|180s continuous, actual external playback/output/activity evidence, baseline regression|
|STEP07 C transitions/errors/reclaim|S*.C01–09|Actual I/O state/reason/seq/prefix/completion/resources/restore and prior defects|
|D independent evaluation|D01–03|D01 source/tree/blob/build/runner/signer/SYS-INF-CAT identity; D02 manifest/raw P1 ETL/P2/P0 replay and per-ID results; D03 F-01–05 traceability/remaining/approval|

Reuse list: STEP04 approval(44/44 blobs and transcribed evidence, original ZIP access HOLD, branch13 OPEN), R5.2/R62/R64 52 optimization/priority, HQ01 52/72 each10s, HQ03 1ms selection, HQ04 five180s comparisons. Reuse as technique/reference evidence; not substitute for changed final artifact/new format/mandatory per-load field evidence. Preserve prior ZIP SHA/manifest links. If accessible from user files, provide verifier read-only raw route and confirm actual open/manifest hash; independent P1 ETL decoding and P2/P0 replay. If restriction persists D02 HOLD, no rerun solely to regenerate evidence. Synthetic only ETL/P2, minimize sensitive host logs, no raw public Git uploads. Results CSV stage/iteration/testID/expected/observed/evidence-path/SHA/result/reason/reuse-id, explicit FAIL/HOLD/SKIP. Signed/unsigned SYS INF CAT tester runner compiler source identity, install/live endpoint/recovery logs and manifest. Preserve original recovery, isolated host, existing signer validity plus30min margin and transition time, no security/power/default-device changes.

Confirm load start/end, same video/resolution/separate output, actual DSD512 D2R output indication/engine evidence and continuous interval/interruption, record comparable browsing activity. Process/CPU not actual DSD output proof. Automatic stage and supplement under same load/build, minimal operator transition, evidence and safe recovery. Separate physical output stress not real app capture/shared/exclusive compatibility (STEP08). Engine DSP/DAC analog excluded.

## 8. Status and review
F-01–05 plan amendments submitted. Final consumer requirements cross-check, actual EOS path, cap/performance approvals, completed integrated source/runner diff, 180s feasibility and independent raw access incomplete. Product and successful branches unchanged. This is not an executable package. Request verifier review of plan, proposed gates and scope. Field execution HOLD; no STEP08 advance.
