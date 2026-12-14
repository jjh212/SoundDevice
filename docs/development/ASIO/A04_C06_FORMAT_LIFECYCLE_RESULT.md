# ASIO A04 — C06 PCM format, lifecycle and fault recovery field result
[한국어](A04_C06_FORMAT_LIFECYCLE_RESULT_KO.md)

2026-12-14 KST · Implementer · baseline 4661fbeddda27023998d7db0f39e3cbf59218312 · [Preparation](A04_C06_FORMAT_LIFECYCLE_PREPARATION.md) · [Eight-rate performance](A04_C05_RATE_MATRIX_RESULT.md).
**Normal sessions 10/10 and expected-fault/recovery 4/4 PASS.** Keep frozen C03 product DLL; no product modification/build. Not integrated independent A04 approval.

## Evidence and environment
Native 7z single volume6441886B directly matches SHA256, libarchive extraction126files/16dirs/50312759B. All125 manifest entries (excluding manifest itself) match actual sizes/hashes/file set. Directly rehashed existing runner; decoded and rehashed four embedded new test sources, matching preparation and NewTestSources. C03 six/measurement five/A03 C05 thirteen source and two SDK header identities are field hash records compared to prior freeze, not direct rehash of those originals or binary files here. C03 DLL 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 and recorded C02/C01/A03 C05 boundary binaries unchanged. 19:32:27.7974537–19:33:04.7744184 KST, Windows10.0.26300.0, Balanced, QPF10MHz, no imposed external load. Configure/build/lifecycle/boundary exit0, test build zero errors/14 C4324 warnings. Temporary registry cleanup reported, not independently inspected. 400MiB policy applied. Keep raw evidence/SDK/binaries private.

## Normal format and lifecycle
Ten sessions each at least2s, reported total20.06505s. Actual stereo ASIOSTInt32LSB enum18, min32/max4096/preferred128/granularity1, rate-specific H=S. P0 directly generates signed16/24/32-bit signals in left-aligned32-bit representation, f%3 counts989407/989401/989398 frames. Independent Python/NumPy reference generation from FormatFixture.h formula including seed/channel/endpoints, actual P1/P2 full byte comparison:2968206f,23745648B each, zero mismatches. All14181 P0/P1/P2 records and spans respectively checked for generation/half/position/epoch/seq/frame/proof/offset/QPC correspondence. Normal terminal/stop/child exit, data write mapping denied1, callback/product fault0. API contracts369/369 actual equals expected, including initial/recreated init/observer, unprepared start, idle stop, unsupported rate, mono/duplicate/input, prepared/running rate and running dispose rejection, inactive position, stop/dispose and cleared buffer pointers. Same prepared buffer restart epoch2; same-object rate changes epochs3–9; new COM object48k epoch1. 44.1k legacy callback, others time-info per fixture selection records. Does not establish driver-originated kAsioResetRequest or general host compatibility. Separate16/24-bit sample types, float, big endian, mono/input unsupported by current contract; distinct from valid-bit preservation within32-bit container.

## Fault regression
Reuse C05 BoundaryTest/ConsumerTest on C03: partial-write/duplicate/offlane expected faults, not normal commits. Full actual P1 and P2 prefix byte comparison with independent token reference; generation/first frame/seq/span/QPC correspondence checked. First three P1 total512f/P2 prefix340f (difference172f); zero observed modifications but deliberate abnormal termination, not normal lossless PASS. Recovery4096f exact, stop0/child0/normal1. All data write mapping denied1. H128 is existing fault fixture, not a change to representative H68.

## Next
Reuse valid long eight-rate P01–06 and current function/recovery evidence without redundant trials. C03 real-use load continuity remains A04 outstanding; do not substitute WASAPI load evidence for ASIO. Actual apps/optional no-ready/async/late and driver-originated reset, physical output/transition pops/ticks, other-account/remote ACL, A05/A06 cross ownership, licensing/signing remain open as applicable. Prepare integrated A04 review after real-use load verification with explicit unverified scope. No change to C03/68f or previous products.

## Measurements and identities
| Case | Rate | H=S | Epoch | Frames P0=P1=P2 | Records | Actual ms | P1=P2=reference SHA256 |
|---|---:|---:|---:|---:|---:|---:|---|
|01 start|48000|68|1|96628|1421|2011.2|30bf161c941643f2b9b2807e0a7c2e45db0907d34cb0f80bd37ba72a5460ef8d|
|02 same buffers restart|48000|68|2|96152|1414|2001.12|79e0e9e909a993745d3523f531a43b3cfc1bff7ffae7d84bb6d2d271ba03215f|
|03 rate change|44100|62|3|88288|1424|2001.34|c7cf366bde9c3e59501496755101cab5df8b49718d44a8198492dad7abc91601|
|04 rate change|88200|125|4|177250|1418|2008.29|da5fb05cb80714ed2eabb8132d412b83f4ce470569c7a7170d2ad867fcc13704|
|05 rate change|96000|136|5|192440|1415|2003.98|7f679ba8b01725ee07788aff22255d6e8743cac05963aea6cdb8738411d157f3|
|06 rate change|176400|250|6|355000|1420|2011.16|4ee9476b71ff24360fae28c78ecbce5493898378ad5a1a06d04bb01849e2949a|
|07 rate change|192000|272|7|385424|1417|2006.49|adfd8bf549598d7c8498e806b0f3f0012269b101139475d2860d3e66477980ad|
|08 rate change|352800|500|8|710500|1421|2012.65|7235ab69289ab84aa8a661103b1a6ca0b7abf15de1ad15104cd3dfb933593c87|
|09 rate change|384000|544|9|770304|1416|2004.98|5153d4977a72111e5f99ca76c5aa0d18e2dead98b1898372335c297ae3be7fce|
|10 recreate object|48000|68|1|96220|1415|2003.84|e590b115b33d8c8bf59cd8bd25b31bfd11a51cdbf0dfa500be1d2ca796a8fe30|

| Boundary case | P1 f | P2 prefix f | Stop | Child exit | Driver fault | P1/P2 records/spans | Expected behavior |
|---|---:|---:|---:|---:|---:|---|---|
|partial write|128|68|-999|1|1|1/1/1|PASS|
|duplicate|256|204|-999|1|1|2/3/4|PASS|
|offlane|128|68|-999|1|1|1/1/1|PASS|
|recovery|4096|4096|0|0|0|32/61/91|PASS|

| Evidence | SHA256 |
|---|---|
|ASIO_A04_C06_20261214-193227_a5bb57f0.7z.001|b37fc35b19a8331100bc7a63c8006c44cc5966d40daaf5a14f532403ebedc0aa|
|Run_ASIO_A04_C06.ps1|e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f|
|FileHashes.csv|d439b97b9d1194a78ebc29aed8c80a214c4167e01d602515adce685fdd7d7281|
|Context.txt|56fb8a453f523e49c03077cbd0a718bf240970f3101f23d932bb98c25edccdaf|
|LifecycleSummary.csv|3382d5fd66f6d2a333ebea05a42641f1e4be06590f4ede85ac18994feeaf3bae|
|ContractChecks.csv|411f5122266985f1d11989065e2348e8dd69d5607fbe6c1b55607338f6ee7267|
|BoundarySummary.csv|6d96a3f237e9e6c2fb24b55f22d6d15e8d525e15ff769cd69c14e48394d7c035|
|BinaryHashes.txt|e38e8aadf9798c89fa85e6b9ff285c80ce0289e465f199aaac76b10e90b5bEB2|
|LifecycleHost.exe (reported)|ce1804bc06e252b122a722031ce094697f17853d1c98d0d1fda406635abcc201|
|FormatConsumer.exe (reported)|8ec2e738e408db07d06e8a0a4cef5a2596b2a227cc015d7acd7c4b07844201ef|
