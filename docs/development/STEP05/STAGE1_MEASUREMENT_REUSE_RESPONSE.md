# STEP05–07 — Implementer reuse response and scope submission
[한국어](STAGE1_MEASUREMENT_REUSE_RESPONSE_KO.md)

2026-12-11 KST. Follow the [reuse directive](STAGE1_MEASUREMENT_REUSE_MATRIX.md). Preserve research candidate 23cb2db62b1b3050189684434ecc3b778bc15911; documentation only, no source edits/deletions/build/field run.

## Source identity
Repository jjh212/SoundDevice. H = [HQ04 tester](https://github.com/jjh212/SoundDevice/blob/8d6f91a1c6815b6471c8703247e6ca892c1bafe7/product/e02/tools/PcmStep04Test.cpp), blob 2c02f2d51847c05f137d25daed55129dc0ae0bfd; N = [current tester](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/tools/PcmStep04Test.cpp), blob 36b32f0aba02e39ea24608073a56e5b3ce2910d2; E = [experiments/common/SdLabTest_Common.cpp](../../../experiments/common/SdLabTest_Common.cpp), blob 8b4e559cacd12172f71c41e67040060ad2e89852; C = [PcmClient.h](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/consumer/PcmClient.h), blob 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed; S = [SaveData.cpp](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/audio/Acx/Samples/Common/SaveData.cpp), blob b874d6fc2c4c432deb4015d15f2d79d9e6b9dc93; R = [HQ04 runner](https://github.com/jjh212/SoundDevice/blob/37fc13e596cae752efaa8b1546295fb0ac8142ff/docs/development/STEP05/Run_HQ04_RationalFrames.ps1), blob 0be732b9c0a8b810766822dafa85cd85760d6c55. [R52 runner](Run_R52_Clock.ps1) b010c9fcd8367dd0f7bd4171487caaf51be86cf7, [R62 runner](Run_R62_Receiver.ps1) 4acaffaf4eaec82723d2d750a22d024ae134cd16, [STEP04 runner](../STEP04/Run_STEP04_Field.ps1) 9a1e39d88fbc47ccf162c5b73fe39cede3b38edb. Preserve previously reviewed StreamEngine.cpp 65bc9dbd8e0b8dd21dae006647834a20384e57d1, Device.cpp 3bb580dbe5bd34df10be5646dadb0342dda017b7, PcmDelivery.cpp 1e69408a54a8de1737e81fa6a2af5d819466e0c2, RenderCircuit.cpp 24722af2360a963fc6c381d4d3b8b623994c078c.

|Function|Existing function/range|Current range and disposition|
|---|---|---|
|Acquisition/delivery|StreamEngine/PcmDelivery/C|Preserve R5.2/HQ04|
|Stimulus|H108 sampleFrame|N132 same native token, reuse|
|ETL|H192 loadP1/S70–90|N216 existing decoder, cap admission only|
|P2/integrity|C101–165 validate/deliver,224 pump/H310 compare|N641 existing full compare, preserve|
|Negotiation|H121 open|N64–100 configure,145–154 open, minimal native format/mapping/cap/metadata extension|
|T01|E88–172 analyze,141–151 frame-weighted latency|N750–808/1074 hold adoption, locate old postprocessor first; do not transplant E's old PCM16/ETL marker boundary|
|T12/T02|H310 compare/raw P2 and P0; R62/HQ04 report|N762–808 hold adoption, prior exact postprocessor not found; equivalence unverified|
|Percentile|E82–83 Stats/stats higher|N750–761 duplicate candidate; reuse existing stats or original postprocessor, verify weighted-rank equivalence on old raw if minimal extension necessary|
|Jitter/clock|H670–706, R416–433|N1076–1116 retain estimator/index; connect >2T0/MEASURED gates only|
|Phase|R62/HQ04 report full-signal P1 relative nominal P-P|N1079,1095–1096,1113–1114 hold new phase calculation pending prior source/raw comparison|
|CPU/memory|H Resources.csv|N887–900,1035 reuse existing counters; observe cap cost|
|Branch13|R62 231–237 and Boundary|N1075,1123–1124 necessary gate; absence not defect closure|
|Normal stop/restart|C166 destructor,186 status,196 prepare,210 arm,224 pump,252 stopAndDrain; H compare|Reuse existing process/session sequence, no normal STOP rewrite|
|Idle controls|C65 control,84 post,166 cancel/drain,186 status|N338–520 hold/trim duplicated ownership/status/STOP. Direct calls only for malformed IOCTL,8/9 credits, exact cancellation unavailable through normal API|
|No-credit|C123 deliver auto-reposts, prepare headroom|N524–638 actual two-credit/no repost scenario necessary; reuse existing loadP1/sampleFrame; minimize duplicated comparison; never weaken exactNormal for intentional fault|
|EOS/active cancel/power|Existing state machine and public contract|Investigate actual supported submission path, HOLD, no new EOS/KS implementation|
|Build/sign/restore|R/R52/R62/STEP04|Reuse existing source/blob/cache/build/sign/identity/recovery/manifest, minimal stage/deadline/gate orchestration; incomplete|
|Independent evidence|Existing ETL/P2/CSV/manifest|Raw access HOLD, no rerun solely to regenerate|

## Search and limitations
Inspected non-truncated recursive tree of product HEAD c3f3c7a8b7b83d3f6f0f841f435e5ddad932f660 for analysis scripts, Python/notebooks, timing/metrics and common sources; inspected E and [Analyze_E02_Existing_Traces.ps1](../../../experiments/E01_E02/20261210/scripts/Analyze_E02_Existing_Traces.ps1) blob 6c9d1c3148123ca5207062ba2e90124892dac9cb. The latter is old49-frame fixed48k16 10s packet-error analysis, not current T12/T02/phase postprocessor. R/R52/R62 read Clock.csv/Boundary; no original T01/T12/T02/phase percentile postprocessor in inspected runners. [R62 report](R62_RECEIVER_RESULT_KO.md) blob 631a68b98716316ef1a58cf04fea871fcab51b28 line32 and [HQ04 report](HQ04_RATIONAL_FRAMES_RESULT_KO.md) blob 2b81fc97617815a4fa6620ef9670386a427d522e line26 record signal-frame/packet weighting, all-record T12, higher and full-signal P1 phase definitions. Search of accessible prior records/files did not locate exact saved postprocessor or accessible raw ZIP bytes; no claim of exhaustive all-history search. Independent raw replay and new code equivalence unverified. Preserve old E marker/ETL boundary separate from current ABI. Retain HQ04 jitter index min(n-1,floor(p*n)) and E higher ceil(p*(n-1)) as existing definitions until comparison on original raw. No new field run for equivalence.

## Proposed next action
Preserve all fixed design/format/1ms/60-180-180/240s requirements. Hold adoption of duplicate statistics/ownership. Recover original postprocessor first; if unavailable submit minimum reuse of E stats/current raw for review. Trim normal controls to existing C APIs; justify direct fault-only calls. No source deletion/edit yet. Implement only reviewed scope, submit diff and existing-raw equivalence evidence; actual remaining EOS and runner gates before field approval. Product and research sources unchanged in this work.
