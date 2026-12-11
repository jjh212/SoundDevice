# R6.3 — fixed 52-frame system-load hypothesis screen
English | [한국어](R63_LOAD52_KO.md)

2026-12-11 KST. Absolute bit-perfect gate, fixed 52 frames. Reanalyze R6.1/R6.2 field ZIPs SHA256 07FA9E71F1DD71FEFBAEE2C2B92BAD9009A7FDE4AE10A5E749FD8DC43583FF53 / 3497FCD7BCAA7468D272025AEA4A096B54B1A89CC0270B0DB79468D0D29BCAA3. First P1 QPC defines t=0, 0≤t<60; T12 from P2_observations (p2_qpc−p1_qpc)/freq, linear percentiles, B58 from Boundary QPC, Resources consecutive deltas (process CPU / elapsed, system busy=1−idle/(kernel+user)), unweighted interval-end samples in each window. Pearson over 48 five-second windows: T12>.3ms fraction vs B58/record +.976545, test CPU +.801702, system busy −.849619. Table uses 30-second windows. CPU is not kernel-only.
|Trial|First 30s T12 P50/P99 ms|T12>.3ms %|B58 count|Test CPU one core %|System CPU %|
|---|---|---:|---:|---:|---:|
|R6.1 NORMAL #1|.0746/.468316|31.8817|7267|7.3778|4.4886|
|R6.1 HIGH #2|.0364/.373008|1.3686|1198|1.5073|7.9023|
|R6.2 HIGH #1|.0817/.498008|33.2322|7716|7.2158|3.9311|
|R6.2 NORMAL #2|.0347/.0848|0|1573|1.8306|9.6692|

|Trial|Last 30s T12 P50/P99 ms|T12>.3ms %|B58 count|Test CPU one core %|System CPU %|
|---|---|---:|---:|---:|---:|
|R6.1 NORMAL #1|.0786/.46415|33.1480|7347|6.7664|4.1369|
|R6.1 HIGH #2|.053/.5136|26.6864|6181|5.2576|5.1020|
|R6.2 HIGH #1|.0834/.509027|34.5443|8026|6.4026|4.0679|
|R6.2 NORMAL #2|.0369/.4583|18.3873|5285|4.2161|6.6198|

Correlation not causation. Balanced power plan, i9-10900K 10C20T, OS26300; actual C-state/core scheduling/timer due-to-callback/external workload evidence not collected. Idle exit hypothesis: https://learn.microsoft.com/en-us/windows-hardware/test/wpt/cpu-analysis. Do not assign cause to order differences.

Tester 517c6722aa15cd9c2731ca085bd98c90263e6b01 changes only guard permitting existing load worker in fixed 52-frame diagnostic. Existing one ordinary-priority worker and join; retain 0/1 limit. No new load implementation, product busy loop, power/BIOS/affinity/global priority changes. Reuse exact R5.2 driver; one user build, zero driver builds/signing. 48k PCM16 stereo exclusive/event, 52 frames, NORMAL/Pro Audio, credits7. 0→1→0 worker, 10s each; stop at first gate failure. Continuous same video requested on separate output, external load uncontrolled. Require actual load_threads and resource_counters_valid evidence. Full PCM/metadata/sequence exact, zero modified/missing/extra/duplicate/out-of-order/slot collision/ETW loss, normal termination and clock evidence. Existing original recovery unchanged. Screen whether one-worker run improves T12 P99/late fraction/B58 against both zero-worker runs and actually raises system CPU; report drift/phase/jitter/T01/T02 regressions. Process CPU includes added worker, not directly comparable cost. Single 10s ABA screen is not 60s acceptance, C-state causality or product adoption evidence. Artificial load is not a product optimization. HOLD if both baselines already fast or load contrast insufficient; no unsupported repeat tuning. Field runtime unconfirmed.
