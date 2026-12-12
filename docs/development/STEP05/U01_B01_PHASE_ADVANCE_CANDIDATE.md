# STEP05–07 — B01 E02-based A52 phase advance experiment
[한국어](U01_B01_PHASE_ADVANCE_CANDIDATE_KO.md)

2026-12-12 KST. [Independent experiment directive](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW.md). Start from fb2bb4f2e0ea51d685c3187a4f7b645b0694fe92 (E02). Freeze baseline and D01 failed branch; separate research branch codex/step05-07-phase-b01. No D01 worker/EX_TIMER/APC code reused.

## Implementation
Retain WDF timer DPC/ACX context, actual notify-return+750us callback floor, original EWMA1/8/cap4000HNS, T/8 debt repayment, exact cumulative bytes-to-HNS arithmetic. Changes limited to A52 arm advance and two private state members in StreamEngine.cpp/h.
- Select only validated MDL/negotiated PCM16 stereo 48k,52 frames,2 packets and matching live E02 cache. All other modes/formats keep original lead.
- Clear prior nominal state at Run/Allocate/Free. Preserve original cumulative absolute nominal deadline for a reservation only when debt is zero at entry and exit. Do not use B54 extension or arm due as nominal.
- Convert existing actual completion QPC (m_CurrentPacketStart, after P1 and before ACX notify) to HNS. Not a direct P1 timestamp, no trace-inferred due in product. Only early completion may add min(early/2,period/8,4000−EWMA lead). Prior/current reservations debt-free and completion inside current RUN and no later than actual notify return. First RUN reservation unchanged.
- Preserve original R5.2 relative arm calculation; add full advance only if resulting wait stays positive and arm+wait is at or after actual notify-return+7500HNS floor. Otherwise original reservation unchanged; do not clamp baseline advance to floor. Do not add extra to EWMA or nominal/debt state. Callback observes actually armed due; feedback/re-arm effects require measurement.
- PCM registration/validation/delivery, ABI,1ms, tester/consumer, priority, timer API, synchronization and lifecycle contracts retained. No new wait/thread/lock/measurement.

## Experiment
Single existing A52 48k16 stereo exclusive/event 180s. Reuse tester, rollback package, signer and field flow. Not full Test2. PCM100%, interruption/>2T zero, jitter P99/max .486/.953ms, abs ppm9.25, phase p-p4.02ms, T01 2.04/2.66/3.48, T12 .036/.451/.758, T02 2.09/2.78/3.51ms and resource records. Prior screen is context, not performance prediction or pass evidence. B31/non-Ultra and delivery unresolved, Test2 FAIL, Test3/STEP08 prohibited. Windows build/sign/install/field not yet performed.

## Self-check and incremental build
Product pinned 6453b2a1876d1ed5f639b869f18f1edad36ec951. Two changed StreamEngine.cpp/h blobs out of44 vs E02;42 unchanged. Four byte-identical sections: timer callback and StreamPassCallback, original B53–56 debt/repayment/spacing arithmetic, SetRenderPacket/ProcessPacket, exact cumulative byte deadline. One A52 geometry out of160. Abstract arithmetic model mirroring branch conditions:72,576 eligibility/debt-before-and-after/previous-nominal/completion/lead/remaining/floor combinations;118 advance,72,458 unchanged. Extra<=1354HNS,total lead<=4000HNS,wait>=1, actual floor respected whenever extra advance applied, no additional advance for debt/invalid/late/other geometry. Abstract arithmetic, not compiled C++ execution, Windows concurrency or performance proof.
Reuse [existing incremental builder](Build_R2_MappedArmCandidate.ps1), changing candidate SHA/two blobs and separate cache/output names only. Frozen R2 and failed D01 caches unchanged. Existing four-member unsigned ZIP contract. After actual build, reuse signing and single A52 180s experiment. No Windows build or field test yet.
