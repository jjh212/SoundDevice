# HQ04 — rational frame grid (designer revision)
[한국어](HQ04_RATIONAL_FRAMES_KO.md)

Designer directive 2026-12-11: 480/1200/2400/3600/4800 frames, rational timing ratios. At48k PCM16 stereo these are10/25/50/75/100ms. Keep fixed1ms declaration10000HNS and4800 exploration limit. Same19200B payload/8 max/7 actual credits, NORMAL/worker0, exclusive/event, each180s once (preserve prior long-duration proposal; implementer duration choice;900s total signal). Same YouTube separate-output condition. Actual concurrent DSD512 deferred to shortlisted candidate validation; not performed here. Prior [HQ04 independent directive](https://github.com/jjh212/SoundDevice/blob/7843c678e500a6e5cc65ecc40083bbcd680c352c/docs/development/STEP05/HQ04_QUALITY_STABILITY_DIRECTIVE.md) covered only4800 reuse/actual load; designer revision changes research scope. Independent approval for new grid unconfirmed; separate verifier review. Not final approval.
Source 8d6f91a1c6815b6471c8703247e6ca892c1bafe7 (parent HQ03 tester source 527cad1efd600765e598b2d3415afbcb01a4c608), cache base 685165646f13aa9c183a16daf8805594ee697f46. Only extend existing PcmDelivery synthetic slot allowlist and PcmStep04Test request allowlist/180s admission for five candidates; retain existing HQ03 GetDevicePeriod. Device.cpp1ms, StreamEngine, PCM copy, ABI, capacity, credits, FIX unchanged. No new instrument/clock algorithm. Verify44 cached blobs, two changed files relative HQ02-B, clone proven HQ02-B cache, one driver/tester build each and one signed diagnostic package for all trials. Actual Windows build/negotiation unverified. Retain signer30min margin and original product recovery gates.

|Frames|Period ms|Packets/s|Payload B|Nominal signal packets/180s|Expected T02 ms|
|---:|---:|---:|---:|---:|---:|
|480|10|100|1920|18000|20|
|1200|25|40|4800|7200|50|
|2400|50|20|9600|3600|100|
|3600|75|13.333333|14400|2400|150|
|4800|100|10|19200|1800|200|

All divide8640000 signal frames exactly; zero tail/terminal separate, actual packets/latencies measured. Stop on first mandatory gate failure, preserve evidence and recover. PCM/metadata/sequence/terminal/ETW/clock/priority/resource/GetDevicePeriod evidence. Jitter P50/P95/P99/max, phase P-P and long-term trend, rate/drift/ppm, >2T, T01/T12/T02, reliable CPU/memory. Different sample counts, avoid maximum-only comparisons; single ordered run/external load limitations. Digital integrity not physical DAC jitter/noise. Actual wakes unmeasured. Select after repeatability/actual load/independent approval. Media deferred; Ultra/Low Latency FIX unchanged. No implicit relaxation of integrated latency limits.
