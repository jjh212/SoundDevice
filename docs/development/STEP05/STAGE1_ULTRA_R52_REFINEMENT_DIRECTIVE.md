# STEP05–07 — Ultra R5.2 generalization and refinement to prior successful performance
[Korean (authoritative)](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md)

Designer decision 2026-12-11: preserve 52 frames at48kHz and proportional mapping, attain prior successful16bit/48kHz Ultra performance across supported PCM representations. Mere negotiation/exactness/continuity is not completion. Preserve working Low/Media/HQ. [Review](STAGE1_FIELD_COLLECTION_REVIEW.md) @ 5c02e7cf2852380bcdd393453e8cad23480c8047; prior field e89ae6f17e03a02aa4c73c9d4f3d1433514cf14e, product/tester2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7, runner328624d1e6ae041f04bc3368060633b8246ceffa. Preserve prior artifacts and frozen R5.2 7b933bdb447f37055ef82d9d49b01ed0c0976ecb; minimal follow-up research-branch commits.

## Targets
[R6.2 NORMAL success](https://github.com/jjh212/SoundDevice/blob/5c02e7cf2852380bcdd393453e8cad23480c8047/docs/development/STEP05/R62_RECEIVER_RESULT.md): 52frames,48k16 stereo exclusive/event,60s,7credits,NORMAL,R5.2 driver. Rounded-up targets from actual prior observations:
|Metric|Reference|Target upper bound|
|---|---:|---:|
|T01 P50/P99/MAX ms|2.0375/2.6525/3.4762|2.04/2.66/3.48|
|T12 P50/P99/MAX ms|.0355/.4503/.7576|.036/.451/.758|
|T02 P50/P99/MAX ms|2.0832/2.7738/3.5080|2.09/2.78/3.51|
|Jitter P99/MAX ms|.485866666667/.952866666667|.486/.953|
|Absolute ppm|9.2436875|9.25|
|Phase P-P ms|4.01926666667|4.02|
|>2T|0|0|
|Exact PCM|100%|100%|
Nominal realtime rate and drift tied to actual span; reference drift -.5546ms/60s, no independent compensation. Exactness/continuity/safety mandatory; performance targets derive from one successful run, reproducibility not guaranteed. Same time/ppm targets across Ultra rates/representations. Record sample-span/conditions/percentile differences.3s screen cannot establish60s performance PASS. Record misses and continue if cleanup safe; no unilateral relaxation/measurement changes. Record existing R2/F04 separately. Compare resource costs at equivalent conditions (reference tester one-core2.9893%,WS29433856B/private20262912B; not driver-only), no arbitrary absolute budget.

## U01
Generalize ScheduleNextPass lowFrameCandidate bytesPerSecond192000/packet208/196/192 and wake-lead packet192 exception using actual negotiated rate/blockAlign/frames/period. Ultra mapping 44.1/48/88.2/96/176.4/192/352.8/384kHz =48/52/96/104/191/208/382/416,5 PCM reps. Preserve legacy48k16 52/49/48 behavior including48 wake exception and non-Ultra paths; no new49/48 research or extending experimental exceptions. Verify format/align/packet, integer rounding/overflow/reset/lifecycle; safe initialization if needed, no RT allocation/I/O/wait/additional copy. Reuse750us floor,400us wake cap,EWMA1/8,debt repay1/8T,callback guard. Branch53/slow clock causal hypothesis, not proven; A52 also failed. Review existing branches53–58/debt/clock evidence. Further parameter changes need measured cause/minimal alternative; no sweeps, frame increase/search or shared48k lock. Static mapping across40 native reps and32 overall rate-mode mappings; preserve legacy exceptions and non-Ultra path. Reuse existing diagnostics/instrument, no new instrument.

## C06
Minimal tester change for activeCancel path delaying normal render event loop after Start/first.complete/status/cancel/evidence. Reuse normal producer and separate cancel observation. Actual RUNNING queued exact cancellation, aborted0 bytes, exact prefix and intended no-credit terminal6/4, pending/inflight0 and P1/P2 evidence. Do not infer product cancel defect or modify product for tester defect; no in-flight proof claim. Reuse idle/no-credit evidence.

## Verification/handoff
Reuse integrated runner/tester and update exact identity/source map; preserve safe preflight/recovery/manifest/unloaded evidence. Preserve52/72/480/4800,1ms,40/32,60/180/180 and240s cap. One existing Stage1 integrated cycle at most (A4×60s,B39×3s,C01 and authorized controls) for changed binary and regression. Focus A52, six failed B01/B20/B24/B28/B32/B35, successful Ultra B05/B06/B12/B16 and active cancel. Short B negotiation/exactness/continuity/observations only, not long-run approval. Additional long validation subject to independent necessity decision, no unilateral expansion/repeated builds. Continue safe trials after performance misses. Preserve72/480, observe HQ4800 ppm miss without arbitrary tuning/relaxation. EOS/in-flight/C08/C09/historical raw HOLD and stages2/3 locks remain. Implementation authorization only, not field unlock/next stage approval. Submit minimal fixed source/diff/self-check/target mapping/runner readiness; verifier pretest review, user+implementer field run, verifier analysis/briefing, designer adoption. No repeated interim docs or rerun to substitute inaccessible historical raw. No verifier product changes.
