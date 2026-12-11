# STEP05–07 — Stage1-1 integration candidate source preparation and review request

[한국어](STAGE1_INTEGRATION_CANDIDATE_KO.md)

2026-12-11 KST. Source preparation started following designer approval. Preserve [40 representations/384kHz review](FINAL_05_07_FORMAT_EXTENSION_REVIEW_REQUEST.md), [240s decision](FINAL_05_07_SUPPLEMENT_240_FIX.md), [60/180/180 directive](FINAL_05_07_60_180_180_DIRECTIVE.md), [F-01–05](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md) and R2 plan. Designer progress approval is distinct from independent field execution approval.

## 1. Registered candidate
- Research branch `codex/e02-unified-four-mode-load`, [c68f4dfb4a4092319b1b3baddd4562c70767e6c6](https://github.com/jjh212/SoundDevice/commit/c68f4dfb4a4092319b1b3baddd4562c70767e6c6), tree a8e7b2680e6d2d4b4ba1344af34725358316720a, prior preparation4fade9e35b0dc4336e7ca99f02f0adce6136a648.
- RenderCircuit.cpp blob24722af2360a963fc6c381d4d3b8b623994c078c: preserve original44.1/48k PCM16 registrations, add remaining38 of8 rates ×5 native representations. Explicit PCM/float GUID, container/valid/align/avg/channel mask. Actual ACX/WASAPI negotiation unverified.
- PcmDelivery.cpp blob1e69408a54a8de1737e81fa6a2af5d819466e0c2: cap19200→307200B, v1 header96/8 credits retained2458368B static assertions. Preserve SourceValid/MDL/IOCTL/credit/direct-copy/authority/EOS paths. Actual pinning/retained/RT/resource costs and consumer contract unverified.
- PcmStep04Test.cpp blobf08b7764a0cc2eff3f65a2f338edea4033a1295d: 352.8/384k admission,3s native mapping, preserve existing48k research admission, exact negotiation gate, cap and caps.bin evidence, channel-mask comparison. Preserve P0/P1/P2 token/ETL/clock boundaries. Actual WFX/plain fallback mask semantics require field confirmation.
- Device.cpp blob3bb580dbe5bd34df10be5646dadb0342dda017b7 and StreamEngine.cpp blob65bc9dbd8e0b8dd21dae006647834a20384e57d1 unchanged. Preserve1ms declaration, R5.2 low-frame specialization/general path, no unproven extension to384k. PcmContract.h/PcmClient.h/SaveData.cpp unchanged. Product branch code/successful binaries unchanged.

## 2. Matrix
[STAGE1_NATIVE_FORMAT_MATRIX.csv](STAGE1_NATIVE_FORMAT_MATRIX.csv):39 additional cases,3s each,117s signal. Four48k PCM16 modes covered by A; arithmetic verification covers40 native representations and32 rate-mode mappings, including384k 32-bit integer/float HQ307200B, packed24/24-in-32 and low latency boundaries. Not160 measured combinations. Ftarget=(F48*Fs+24000)/48000 floor integer; mismatch HOLD/explicit failure. Same matrix each stage; Stage1 A4×60s, Stage2/3 A4×180s, supplement max240s (117s signal+123s available for other work). Feasibility unproven, safe stop/recovery first.

## 3. Remaining gates
Partial F-01/F-02/normal tester source preparation. No Windows compile/sign/install/measurement. F-03 actual ACX full/partial/zero EOS, cancel/credit/invalid/close/power/reconnect cases; complete runner with240s deadline and stage gates; F-04 performance/capacity approval; F-05 independent raw replay and full traceability remain open. No claim of measured bit-perfect or performance acceptance. WASAPI Stop/zero-tail is not actual ACX EOS evidence; no fake stimulus/direct function call PASS. Confirm actual supported EOS route, consumer requirements, OS negotiation, full44-blob integration diff and preservation audit, cap costs/consumer compatibility, and prior branch13/termination defects. Request independent review of candidate scope/contract/pretest criteria/remaining items. Field execution HOLD pending complete plan/source/runner review and approval. No STEP08 advance.

Partial implementation progress, not final product/build approval.
