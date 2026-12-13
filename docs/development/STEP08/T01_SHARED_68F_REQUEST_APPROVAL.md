# STEP08 — T01 shared 68f negotiation independent review and low-latency request test approval
[한국어](T01_SHARED_68F_REQUEST_APPROVAL_KO.md)

2026-12-13 KST. Intake HEAD 8ac03165114c7f568e62f8619417a22459114c0a. [Field report](T01_SHARED_68F_PROBE_RESULT.md), [prior approval](T01_SHARED_68F_SOURCE_AUDIT_APPROVAL.md), [68f conformance directive](T01_SHARED_68F_CONFORMANCE_DIRECTIVE.md).

## Decision
All eight target periods legal in queried shared engine capabilities. At48kHz min48/fundamental1/max480/default480/current480, target68. Approve a controlled legitimate IAudioClient3 request test without changing product. Request success and actual P1/P2 68f remain unproven. T01 conformance unmet; T02 held.

## Direct review
Read CapabilityByRate.csv, EpochSummary.csv and original/Results.txt of Run 20261213-190045_8c8c29eb. Min/target/current (Hz): 44100 45/62/441, 48000 48/68/480, 88200 89/125/882, 96000 96/136/960, 176400 177/250/1764, 192000 192/272/1920, 352800 353/500/3528, 384000 384/544/3840. All fundamental1, all current10ms, 171 snapshots, 151 same-rate queries within P2 spans. DEADLINE180000ms, 24/24 P01, zero failed attempts, 23 notices. Preserve reported 23 restored transitions, 26,828,868 frames/17,085 records, zero P1/P2 >2T, zero pop/tick candidates and recovery evidence. Valid32 not observed this run; retain historical successes. KS property read succeeded but exact interface identity unresolved; prefix similarity alone is not proof. Chrome initialization/lock and property application timing unproven.

## Authorized experiment
- Reuse signed candidate 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 and successful supply algorithm. No product change/rebuild/resigning.
- First at48kHz query actual mix format/capabilities and use separate controlled shared render client to legitimately request68f via IAudioClient3::InitializeSharedAudioStream. Record actual HRESULT, Start/Stop, current engine period, actual P1/P2 packet/frame/timing and P01–P06. Use identifiable permitted unprotected test PCM; distinguish test stream from product functionality. No arbitrary persistent silent/dummy stream.
- Where feasible within same experiment check controlled client alone and with Chrome shared playback, Chrome-first versus requester-first engine selection/lock, period and normal restoration after release. No unnecessary long repeats or exhaustive combinations. Preserve protection, multi-source and exclusive contracts. Verify actual post-mixer P1→P2, not unsupported per-app source exactness or absence of test audio mixing. Distinguish actual app playback/routing and mixer result. Record unsupported concurrent conditions as limitations/failures.
- Request success alone insufficient: verify engine current68 and actual P1/P2 68f and timing conformance, P01 100%, zero abnormal failure. If engine format/device rate differ verify actual time mapping. If not applied, isolate using actual HRESULT/lock/measurements. No post-splitting, timer acceleration, PCM conversion or forced OS changes.
- If successful, assess eight-rate mapping and actual T01 operation (request retention/release, format transitions, exclusive transitions, resources). Persistent requester product adoption outside this approval; designer decision needed. Preserve existing 180s free operation/transitions/pop-tick and 7-Zip rules; no arbitrary new gates apart from necessary controlled observation. Retain T02–T08 scope.

## Limits
Direct review limited to GitHub report, derived capability/epoch CSV and original Results.txt. No independent full 7z/ETL/PCM or individual raw API log audit. No actual low-latency request or product change performed here. Implementer submits actual result, identity/evidence locations and bilingual pinned report.
