# Revised HQ04 — designer-selected five-frame real-load comparison
[Korean (authoritative)](HQ04_FRAME_SELECTION_DIRECTIVE_KO.md)

2026-12-11 KST. Designer fixes test frames: 480, 1200, 2400, 3600, 4800. Supersedes the single 4800 trial in [prior HQ04 directive](HQ04_QUALITY_STABILITY_DIRECTIVE.md). Preserve [1ms declaration FIX](MINIMUM_PERIOD_CONTRACT_FIX.md), Ultra/Low Latency FIX and Media deferral. Final HQ frame undecided.

|Frames|Nominal ms @48k|PCM16 stereo payload B|
|---:|---:|---:|
|480|10|1920|
|1200|25|4800|
|2400|50|9600|
|3600|75|14400|
|4800|100|19200|

Reviewer execution choice: retain prior 180s long-duration/real-load condition for each candidate (five runs, 900s signal total). One combined run, once per candidate. Same 48k PCM16 stereo exclusive/event, declared1ms, 19200B cap, eight maximum/seven actual credits, NORMAL/worker0, same synthetic stimulus, concurrent actual foobar2000+oxmuseEngine DSD512 on separate D2R. Preserve evidence, stop/rollback and signer gates. Unloaded control only if necessary to isolate failure.

Source review confirms four new frames absent from HQ02-B PcmDelivery.cpp ObserveSyntheticSlots and HQ03 PcmStep04Test.cpp explicit-frame allowlists; explicit duration 180s disallowed. Preserve diagnostic gates by minimally adding 480/1200/2400/3600 to existing allowlists and allowing 180s for the five designated candidates in separate research source. Preserve measurement, PCM, clock, ABI, 1ms, capacity and credits. Permit one driver build/sign and one tester build as necessary exception to prior 4800-only reuse directive; same binaries for five candidates. No frozen/original product changes or new measurement implementation.

Preserve full PCM/metadata/sequence/terminal/ETW, clock/scheduling/resource gates, zero supply defects absolute. Record jitter P50/P95/P99/max, phase series/P-P, rate/drift/ppm, >2T, T01/T12/T02 and reliable CPU/memory. Account for different sample counts and load variation. Prefer lower delay/cost when quality equivalent. No mandatory adoption of 4800. Raw reproduction, integrated latency, multi-format/shared/lifecycle approval remain incomplete. Record bilingual results, identities, evidence and failure/rollback. Research authorized, not final product approval.
