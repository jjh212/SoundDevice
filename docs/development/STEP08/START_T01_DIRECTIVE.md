# STEP08 — Compatibility and real-use performance validation start and T01 directive
[한국어](START_T01_DIRECTIVE_KO.md)

2026-12-13 KST. STEP08 start authorized by direct designer decision. Repository jjh212/SoundDevice, branch codex/step05-07-problem-refinement, intake HEAD 787a6a98e9000c76398aef5a74b0dc3837b753a0.
- [Amended STEP08 directive](DIRECTIVE.md)
- [STEP05–07 final supply-performance PASS report](../STEP05/PROBLEM_REFINEMENT/FINAL_RESULT.md)
- [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [Constitution](../../../AGENTS.md), [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md)

## Objective and intake
Verify actual app acquisition-mode compatibility and 68f supply performance. Product algorithm 1cc792f2c234e2e0985143571127f1b17b3d6677, all modes FIX 68f at 48kHz reference, retain 1ms declaration contract. Final P01 8/8 PASS, all P02–P06 measured. Reuse valid package/instrumentation. No C01/C02/C03 or separate P refinement restart. Product changes only as necessary to resolve actual compatibility defects.

The final 180s test approves PCM16 stereo exclusive/event supply performance. Link existing valid STEP06 format and STEP07 lifecycle/load acceptance evidence in intake record. Disclose unproven mandatory contracts and address actual impact. No blanket raw-evidence re-audit or repeat of completed tests. Designer authorization to start STEP08 does not convert unmeasured items into PASS.

## First test T01 — YouTube Windows shared
1. Set Windows default output to DSDPCM (Sound-Device), Chrome inherits default, use actual unprotected YouTube playback. Record current Windows default format, actual negotiated P1 format, stream mode, frames, app/OS routing and versions. Do not convert PCM based on Sound Control Panel settings.
2. Separate synthetic signal generation and exclusive render opening from existing final tester; reuse external-app observation and independent P2 consumer. Full exact P1 actual PCM versus P2 sequence comparison must be possible. Do not substitute app original or loopback signal for P1 evidence. Reuse ETW/PCM/timing/resource instrumentation and add only necessary observation connections.
3. Compare actual negotiated supply units with 68f reference mapping. If shared audio engine packet sizes/periods differ, record actual values and reasons; assess only necessary connections/supply handling in existing path. No forced OS negotiation, loss/insertion, fabricated nominal values, arbitrary control panel changes or claims of pre-mixer identity.
4. If known shared-mode acquisition failure recurs, identify failure boundary from source/logs and minimally correct/recheck actual behavior. No replacement of product algorithm or wholesale redevelopment before diagnosing.
5. Require P01 100% and zero abnormal supply failure plus T01 compatibility. Measure P02 clock/phase, P03 intervals/>2T, P04 jitter, P05 actual T01/T12/T02, P06 CPU/memory; compare with final 180s baseline. Identify P1/P2 boundaries. Without P0 data/timing evidence mark latency T01/T02 unmeasured, no estimates. No P01 PASS without comparison evidence. Numerical P02–P06 misses alone do not disqualify. Implementer proposes and records practical observation duration; no arbitrary new acceptance-duration gate.

## Remaining tests and progression
Retain eight scenarios in amended STEP08 directive: T02 DJMAX app shared, T03 TIDAL app exclusive, T04 YouTube+DJMAX shared, T05 YouTube+TIDAL shared, T06 YouTube/TIDAL exclusive priority/restoration, T07 TIDAL exclusive with other default DAC playing, T08 foobar2000 D2R exclusive + TIDAL Sound Device exclusive. First confirm T01, then proceed with feasible tests in same authorized scope and fix only actual defects. No unnecessary individual approval gates. No anti-cheat games in test-signing state or protected-content bypass; record restricted apps as unverified.

T08 — Start foobar2000 exclusive playback on D2R, then TIDAL exclusive playback on DSDPCM (Sound-Device). Verify actual exclusive opening and concurrent operation on both endpoints, normal D2R playback, lossless continuous TIDAL PCM delivery P1→P2 on Sound Device, and no foobar2000 PCM contamination. Require P01 100%; measure P02–P06 and compare against baseline. D2R analog measurement and Sound Processor rendering to D2R are out of scope. Distinguish second exclusive opening on the same endpoint (rejected) from concurrent exclusive use on different endpoints. Record actual negotiated formats and playback states; check reverse start order and independent stopping if needed.

## Execution and submission
Implementer reuses code/instrumentation/recovery/saving/automatic splitting, provides necessary settings and one execution command to designer. Designer executes, designer/verifier jointly verify. Preserve failures/recovery and continue after actual recovery. Register bilingual GitHub report with pre/post state, actual change SHA/binaries, configuration/negotiation, P01–P06 raw evidence and comparison; provide title and pinned link for verification. Do not disclose protected audio or personal data. Registration does not itself modify product source or establish STEP08 PASS.
