# ASIO A04 — Single R5.2/R3 adaptive supply candidate and four-condition 30-second preparation
[한국어](A04_SH_ADAPTIVE30_PREPARATION_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE.md) · base 9696a73bdb91ba3f60338c9f5d2fb6eb054a5112. [C03 direct matrix](A04_SH30_RESULT.md) · [Later H64 reference](A04_SH_FINAL_REVIEW_REQUEST.md).

All 15 held private C03 direct source digests match field source records; two existing runner hashes match. Inspect actual WASAPI P01 1cc792f2 StreamEngine.cpp: R5.2 EWMA (7/8+1/8) of wake excess, first reservation learning, guard re-arms excluded, R3 floor/debt policy retained. Actual ASIO NativeDriver waits relative to selected with no lead, R3 entered validates deadline. Prior direct P1 gap analysis excluding prefill: H32 nominal .666667ms, mean signed gap excess .0217748ms, mean positive excess .312587ms, 31.885% gaps >T+T/8; H64/128/256 mean signed excess .0000166/.0000189/.0001224ms, conditional positive mean .268172/.287093/.217879ms. Gap statistics are not direct due-to-entry proof, no OS causal claim. H32 end debt948.9614ms despite1088.4936ms repayment motivates preventing new delay. Existing R3Schedule.h unchanged byte-for-byte, rational nominal timeline, completion guard T/2 and existing 650us condition, T/8 repayment, minimum-safe overdue rebase retained.

AdaptiveWake initialized zero per session. First timer only observes actual signal return QPC vs predictedDue, including arm overhead; EWMA (7*estimate+clipped excess+4)/8, cap min(floor(T/2),500us). Activate at floor(T/8), deactivate below floor(T/16), min1tick; disabled when cap below activation. 500us is a bounded engineering candidate based on prior positive-gap magnitudes/recovery budget, not an optimized or proven constant; do not transplant WASAPI 750us floor/400us cap. At 48k H32/64/128/256 caps333.3/500/500/500us; activation83.3/166.6/333.3/666.6us. H256 lead disabled, others adaptive. Keep selected deadline; only first timer subtracts lead. Early return within applied lead budget uses cancellable QPC tail wait (YieldProcessor, stop/fault poll every32 iterations), outside budget rearm to selected. Remaining tail time bounded at start, actual elapsed can exceed due to preemption. No early callback, existing entered check preserved. Initial prefill/first immediate callback, stop/error, guard re-arms, tail waits excluded from learning; early timer signal yields zero excess. Potential CPU increase assessed in field. No global power/timer-resolution/priority or ownership/PCM/IPC change.

NativeDriver reservation loop plus new separate stats export and AdaptiveWake.h; existing SdA04R3Stats unchanged. MeasureHost logs WakeStats.txt (17 fields plus QPF) after stop, original PCM/QPC/CPU measurement definitions retained. Adds steady P1 rate/ratio, labels exact normal terminal and realtime review required separately. Consumer unchanged. Test target added. Three changed and two new files, diff and hashes in private runner/evidence; no restricted source publication. S=H schema2/control3 and WASAPI unchanged.

GCC C++20 O2 strict warnings and Clang O1 strict warnings ASan/UBSan exit0: adaptive EWMA/clipping/hysteresis/exclusion/reset, 40 synthetic deadline cases (8 rates ×5H,160000 reservations), no early entry and existing R3 guards. Both toolchains pass unchanged R3 40 schedules and direct supply 80 cases/5555000f/8080 records. Windows build/timer performance/CPU and PowerShell parser untested, candidate not adopted.

One runner verifies 15 baseline sources/3 binaries/2 SDK headers, separate directory and five changed/new hashes and diff, one build and registration, 48k stereo PCM32LE H=S32/64/128/256 each30s, total120s. Continue after individual performance failure when safe termination allows; no other candidate/load/long/rate trials. Separate exact terminal exit from realtime P01 determination. Record missing wake evidence, preserve original DLL before/after, existing child job/cleanup/failure preservation, native 400MiB full/review and hashes. No playback manipulation. New DLL identity determined on Windows. Compare existing direct matrix and separate later H64 reference, then request independent review. Hold A05.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_SH_Adaptive30.ps1 |917ed1b14f9c3e6af028827404d4eb3192cfa2e5ccc8941c5c72e833a49602ad|
| CandidateDiff.txt |d44da2e62af00be97b5069a16c288de48477dfa922e8151073c3c26353d8c076|
| AdaptiveWake.h |1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e|
| AdaptiveWakeTest.cpp |0a02218d3e506247c512b0e74636524805f416895430fc6f96007b5b9f9f2332|
| NativeDriver.cpp |f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a|
| measure/MeasureHost.cpp |c7553945caa28a1ab4ded9a0cf3fae2e737de8fb26cfb85caa7b5ee0048c6f61|
| CMakeLists.txt |f4c3aeab42b4da7e1d3061298e8374582ac9a5410274c7e9b5395addea961e2c|
| Unchanged R3Schedule.h |a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b|
| Unchanged measure/MeasureConsumer.cpp |b98592d812e0bab16ca1cd380ca4ad482702b7553d712262d5ae5fa7e22c648b|
| Preserved direct C03 DLL (field identity) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
