# STEP05–07 — P Series dedicated tester duplication and P01 continuation directive
[한국어](P_SERIES_TESTER_DIRECTIVE_KO.md) | English

2026-12-12. Designer decision: do not modify the existing tester; duplicate it for shared P01–P06 use.
[Verification request](https://github.com/jjh212/SoundDevice/blob/84d431d0691d447c3eb5f13d2a7ff185f4d448ed/docs/development/STEP05/PROBLEM_REFINEMENT/P01_RESULT.md).

## Review decision
The regular P01 TURN rejected the first U 44.1k/48f/30s call before ARM; actual PCM tests 0/32. Not a supply interruption failure; P01 not judged. Directly checked fixed f9db0a61 PcmStep04Test.cpp L64–96. Existing configure rejects 30s and restricts multirate mapped 60/180s tests. Admission conflict confirmed. Original ZIP not directly inspected; installation/recovery and hashes are based on submitted report.

## Implementation directive
1. Freeze original PcmStep04Test.cpp (f9db0a61f6a49137d9bf96bfddc85d07f9eae78e), original EXE (SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041), existing build target and invocation contract. No modification or overwrite. Create a separate P Series source/build target from a copy (proposed PcmPSeriesTest.cpp / PcmPSeriesTest.exe). Reuse existing measurement logic; no new measurement algorithms.
2. Minimally extend only the duplicate's admission: PCM16 stereo integer, exclusive/event, internal load0, fixed 8-rate×4-mode 32 frame mappings, 30s per case (individual P), 60s (FINAL full), 180s (FINAL focused). Preserve explicit mapped frames, actual negotiation check, payload/credit caps and safety checks. Do not unnecessarily change prior admissions or expand arbitrary frames/formats/load.
3. Preserve P0/P1/P2 boundaries, synthetic PCM/full comparison, terminal/errors/trace, clock/phase/jitter/T01/T12/T02/resources and original composite exit semantics. Common runner judges cumulative P01 through current P; later metrics recorded only. Actual PCM/supply/safety/evidence failure or unknown exit must not pass. Preserve original exit and measurements. No separate tester for every P.
4. Incrementally build only the duplicate and separate target as needed; record actual diff, original preservation, directly relevant self-check of 32 combinations×30/60/180s admission and existing measurement equivalence, and new EXE SHA. No changes to original tester or product driver source/ABI, mandatory driver rebuild/re-sign, redundant tests or interim approvals. Reuse valid existing package and recovery. Connect dedicated tester to regular common runner and execute P01 32×30s TURN. Reuse it for P02–P06 and FINAL; change only when actually needed.
5. Judge P01 under current contract (PCM100%, interruption/B31/normal FAULT/timeout/late 0, normal termination/recovery). No P02 start before 32/32 pass. Register actual results and change identity in existing P01 result in GitHub and request verification. No additional 180s test or approval gate.

This is an exception authorizing a duplicate and minimal changes to resolve the conflict with the original tester freeze, not a product modification directive. The overall directive's P Series tester reuse requirement applies to this dedicated copy. The verifier has not modified product or tester source.
