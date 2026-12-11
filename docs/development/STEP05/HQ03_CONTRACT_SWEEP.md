# HQ03 revised — 1–100 ms contract sweep
[한국어](HQ03_CONTRACT_SWEEP_KO.md)

Designer-approved 2026-12-11: compare 1/2/4/8/16/32/64/100ms up to the 100ms nominal period at fixed4800 frames. Supersedes 1/10/50ms plan. 48k PCM16 stereo exclusive/event, 100ms requested period, 19200B payload, max8/actual7 credits, NORMAL/worker0, one common tester, each60s (480s signal total). Reuse exact signed HQ02-B 1ms package; seven variants change only three declaration values and comment in Device.cpp. Existing HQ03 common tester source 527cad1efd600765e598b2d3415afbcb01a4c608, one build. Verify44 cached source blobs, independently clone/build/sign seven variants, prepare and verify all packages before ordered execution 1→2→4→8→16→32→64→100ms. Preserve 30min certificate validity margin, restore original product and verify file/live endpoint. Actual Windows builds/runs unverified.

|ms|HNS|Source SHA|Device.cpp blob|
|---:|---:|---|---|
|1|10000|685165646f13aa9c183a16daf8805594ee697f46|3bb580dbe5bd34df10be5646dadb0342dda017b7|
|2|20000|06f37ae4fc426b15e56c51d89795f595e79390f9|028f14370cfa804c65ce233765b5342c576236bd|
|4|40000|edefaeff82f4767d834ad02db038ddb26408f187|af4d40be96eae5e94d46520f105a768658dc3152|
|8|80000|cb889b0d06f53d28870a8cc063a704d7088b6fdf|c9755d16d40bf126f0aa2e56cea5104352f59d38|
|16|160000|e319aa0e5a5830baff6143cf1f426975466e1147|d6913a58869daef24fc5a0d80c04895b705c1729|
|32|320000|f5597253e30ea640b8f7566ecf3c10546cfd1a95|ad65efd0d4f9f70b08156e3b73ec4f0a06aeebc8|
|64|640000|7e0674afa627b3b61d3ec0fcacff535392b89bfa|0ccd5c2b069ffd0d3d4fe4659f4c44eb6172b3bf|
|100|1000000|e0938d587c8ca9873b5a42237d464671cb348987|eb241f9e8604969773a5175a3877c7d4cea683f7|

Record GetDevicePeriod minimum/default/HRESULT, exact4800 negotiation, preserve mandatory P0/P1/P2 synthetic PCM/metadata/sequence, terminal, ETW, clock, scheduling/resource gates. Distinguish reported and declared values. 100ms is the nominal-period boundary. Stop on negotiation or mandatory gate failure, preserve completed measurements, failure evidence and recovery in ZIP; failed candidate is not quality PASS and later unexecuted candidates remain explicit. Compare jitter P50/P99/max, phase P-P, drift/ppm, >2T, CPU/memory/T01/T12/T02. Actual thread wakes unmeasured; single ordered runs, external load and diagnostics limitations. No final 4800 or raised contract decision; confirm leading candidate180s and actual DSD512 load. Ultra/Low Latency FIX unchanged; Media deferred. Keep old 10/50ms research history but do not execute. Existing security/power/PCM processing/clock/ABI unchanged.
