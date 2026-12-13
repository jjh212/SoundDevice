# STEP08 — T02 runner preflight self-block removal and 180-second retest directive
[Korean](T02_REFERENCE180_PREFLIGHT_RETEST_DIRECTIVE_KO.md)

2026-12-14 KST. Designer direction: execute without our own block.
Basis: [preflight result](T02_REFERENCE180_PREFLIGHT_RESULT.md), 5f50ef2413fe839af7a15c3728bfe68c63b92b84.

## Objective
Distinguish the runner's own interruption from actual external rejection and verify normal, lossless Sound Device PCM delivery.

## Implementation
1. Change the process-name-based self-block at lines 722–723 of Run_STEP08_T02_Reference180.ps1 (8e2e4d4dee4d64e4462b0772ca2a426ba6fbd41b, blob 0108ccaf9ed96d35d6ec4cd1d172475dbb212130) to diagnostic logging. Record observed names and time; do not stop solely on a name match.
2. Preserve product source, successful delivery algorithm, existing signed package and certificate, normal installation/recovery and other mandatory safety conditions. Do not modify game/anti-cheat settings, processes, services or signature policy, or circumvent actual external rejection. If rejection occurs, record actor, stage and original error, then stop.
3. Preserve the independent 180-second reference, single command, settings-complete Enter, P01 100% lossless criterion and automatic P02–06 collection. No unnecessary product rebuild, re-signing or additional approval. Do not substitute reference results for actual DJMAX compatibility PASS.
4. Record runner self-review and pinned SHA; provide one execution command to the designer. Submit measured results in bilingual Git reports.

The verifier writes only the directive. Windows execution and actual external rejection remain unverified.
