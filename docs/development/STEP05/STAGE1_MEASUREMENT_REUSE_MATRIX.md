# STEP05–07 — existing measurement/analysis reuse matrix and scope control
[Korean (authoritative)](STAGE1_MEASUREMENT_REUSE_MATRIX_KO.md)

2026-12-11 KST. Direct verifier comparison: [HQ04 tester](https://github.com/jjh212/SoundDevice/blob/8d6f91a1c6815b6471c8703247e6ca892c1bafe7/product/e02/tools/PcmStep04Test.cpp), [current research tester](https://github.com/jjh212/SoundDevice/blob/23cb2db62b1b3050189684434ecc3b778bc15911/product/e02/tools/PcmStep04Test.cpp), [E02 common analysis](../../../experiments/common/SdLabTest_Common.cpp), [R6.2 results](R62_RECEIVER_RESULT.md), [HQ04 results](HQ04_RATIONAL_FRAMES_RESULT.md), [STEP04 runner](../STEP04/Run_STEP04_Field.ps1), [R5.2 runner](Run_R52_Clock.ps1), [R6.2 runner](Run_R62_Receiver.ps1). c68f4df→23cb2db:3 commits, tester only +392/-6. No evidence of whole product/driver rewrite. Prior reported metrics confirmed; full external HQ04/R6.2 analysis source not located. Distinguish possible duplication from proven duplication.

|Function|Existing directly checked evidence|Current change/need|Directive|
|---|---|---|---|
|Acquisition/delivery|E02/STEP04 StreamEngine/PcmDelivery/PcmClient.h|Existing normal path|Preserve; no reimplementation|
|Reference signal|HQ04 sampleFrame108+|Already supports native tokens|Reuse|
|P1 ETL|HQ04 loadP1192+, SaveData.cpp chunk|Expanded cap|Reuse decoder/reassembly|
|P2/QPC|PcmClient.h IOCP/record|Existing ABI|Reuse|
|Exactness/metadata/sequence|HQ04 compare310–425|Format/mask and actual EOS boundaries|Preserve full comparison; no new comparator|
|Negotiation/formats|HQ04 open/IsFormatSupported/Initialize/GetBufferSize|40 representations/32 mappings and actual cap|Minimal extension only|
|T01|E02 common analyze141–151 matched-frame weighting; HQ04 P0/P1 evidence/results|Current writeDelayMetrics762+|Locate prior analysis source first; do not transplant E02 PCM16/ETL boundary blindly; preserve actual QPC/weighting|
|T12/T02|HQ04 compare325+ P2_observations.csv; R6.2/HQ04 actual QPC results|Current writeDelayMetrics|Reuse prior analysis first; cross-check same raw data|
|Percentile|E02 stats82–83 ceil(p*(n-1)); HQ04/R6.2 higher, signal-weighted T01/T02, all-record T12|Current weighted delayQuantile751+|Preserve existing definitions; minimal sharing if needed. Audit existing jitter index vs higher difference; no unilateral change|
|Jitter/clock/drift/ppm|HQ04 Clock.csv and R5.2/R6.2 runners|Current clockGate/phase|Reuse measurement; connect >2T0/MEASURED gates|
|Phase P-P|R6.2/HQ04 P1 relative nominal P-P|Current minPhase/maxPhase1095+|Locate previous analysis first; cross-check definition, excluded tails, sample span|
|CPU/memory|HQ04 Resources.csv and existing counters|Cap/reclamation|Reuse; add only missing observations|
|Branch13|Existing Boundary and Run_R62_Receiver.ps1|Normal gate|Reuse trace; normal fault0; absence not root-cause closure|
|Normal STOP/resume|PcmClient.h status/stop/drain and compare|New epoch/repeated scenario|Compose existing consumer and runner|
|Control/EOS/intentional errors|PcmClient.h IOCTL/OVERLAPPED/CancelIoEx and contract|Current ControlRequest/ControlSession335–433/runIdleControls/runNoCredit|Prefer existing functions; minimal direct requests only for malformed/credit cases normal API intentionally prevents. Justify duplicated ownership and safety. Prove real ACX EOS separately; no fake EOS|
|Build/sign/install/recovery|Run_STEP04_Field.ps1, Run_R52_Clock.ps1, Run_R62_Receiver.ps1|Single artifact/60·180·180/240s runner|Reuse identity/safety/cache/manifest; only needed orchestration|
|Independent evidence|Existing ETL/P2/QPC/CSV/manifest/ZIP|Traceability/raw replay|Reuse raw evidence; no reruns merely to regenerate|

## Implementer directive
Hold further new/reimplemented versions of existing successful functions pending response to matrix with actual path/SHA/function, reuse method, essential justification and changed line scope. Not a blanket stop or order to delete existing work. Preserve candidate. Prefer invoking existing script/external analysis if present. If unavailable, document search and prior raw evidence; review only minimal code required for same results. Current new statistics functions not conclusively proven redundant. Do not turn prior ZIP access HOLD into rerun. Compare statistical implementations using existing data; no additional field test required. Do not change measurement boundaries/weights/quantiles/sample population or performance criteria unilaterally. Preserve40 representations/32 mappings/4 modes FIX/1ms/60·180·180/240s/F-01–05. Implement only genuinely missing functions and complete integrated runner. Review completed source/runner before field decision. Results→verifier analysis/briefing→designer adoption/termination. No product source change.
