# DSDPCM Sound Device — independent version and Golden registry for four acquisition modes
[한국어](CAPTURE_MODE_GOLDEN_REGISTRY_KO.md)
2026-12-15 KST. Designer requested independent versions and current best successful Golden baseline for ASIO, WASAPI exclusive, WASAPI application shared (explicit endpoint), Windows shared (default endpoint).
Initial management version v1.0.0 for each mode. This is a technical baseline version, distinct from product release, INF DriverVer, ABI or Capture Standard version. Golden means current best frozen development baseline in evidenced scope, not universal app/format, integrated release approval or actual installed state.



## 2026-12-16 latest decision — exclusive algorithm Goldens
[Exclusive algorithm freeze and independent versions](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE.md). **ASIO algorithm v1.1.0 / WASAPI-EX algorithm v1.0.0 Golden designated.** Each cumulative P01 32/32. ASIO final single-DLL identity pending; preserve prior v1.0.0 binary Golden. Preserve WASAPI R3 SYS and prior 1ms successes. Earlier Golden table below records binary identities, distinct from this latest algorithm designation. Both shared v1.0.0 unchanged. Detailed H tests deferred; shared design discussion next.

## 2026-12-16 ASIO refinement closure (no Golden change)
[ASIO v1.1.0 selected policies and closure](ASIO/A04_V11_REFINEMENT_CLOSURE.md). Cumulative P01 32/32; rc.1 29, rc.2 1, rc.4 2 selected. Final single-DLL integration/identity and Golden designation remain open. All four existing Goldens below unchanged. Begin shared-mode design discussion; preserve existing 68f successes.

## Current Golden
|Mode|Version|Golden|Product identity|Evidence|
|---|---|---|---|---|
|ASIO|ASIO v1.0.0|A04 R5.2/R3 Adaptive|DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|[A04 approval](ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW.md),48k PCM32 stereo 32/64/128/256 each30s P01 4/4, end debt0; [A05](ASIO/A05_30S_INTEGRATED_RESULT.md) actual app normal delivery observation|
|WASAPI exclusive|WASAPI-EX v1.0.0|A06-02-R3|product40c1af2506a141348081195d11a6f4a7741f7967, SYS SHA256 43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10|[R3 approval](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE.md),0.5ms H32 eight rates each30s P01 8/8|
|WASAPI app shared|WASAPI-SH v1.0.0|T02 FirstRelease|product3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC|[T02 approval](STEP08/T02_68F180_INDEPENDENT_REVIEW_T03_DIRECTIVE.md), DJMAX explicit endpoint48k PCM24 stereo68f180s,9833888 exact frames including preparation/drain, >2T0|
|Windows shared|WIN-SH v1.0.0|T01 FirstRelease|product3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC|[T01 approval](STEP08/T01_FIRST_RELEASE15_INDEPENDENT_REVIEW_DIRECTIVE.md), YouTube default endpoint48k PCM24 stereo68f15s1/1 epoch PASS,1553256 exact frames including preparation/drain|

## Frozen identities and validated scope
- ASIO: submission82ae9c3264082fd7357948de05d23b8fb6509a7d, approval4ae89646e0b6cc999fdc203ac73d07c06ab4e3c6. Private source reported hashes NativeDriver.cpp f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a, AdaptiveWake.h 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e, R3Schedule.h a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b. Report commit not private source commit. 5762016f exact, H=S, zero end debt; H32 transient gaps remain. Preserve prior S64 eight-rate180s8/8 DLL c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e and C03 direct 23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073 as historical recovery references. Not all32 on Golden DLL; app independent raw exact OPEN.
- WASAPI-EX: R3 H32 eight rates H29/32/59/64/118/128/235/256, actual0.5ms declaration, end debt0,41447365 valid signal frames observed,41448286 P1/P2 exact. INF A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190, CAT F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616. submission a47735d6dfb3f03d37f326a0b0dd13b50e04efe9, approval15514966ed6ff2190f9ecb72d9768580bca343f4. **Protected prior success** 1ms H64/128/256 eight rates each24/24, SYS95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8, [matrix](ASIO/A06_02_MATRIX_FIELD_REVIEW_REQUEST.md) 9043a2a867f8bdb7547b0c03b3f4c3d9795dba62. Evidence32/32 across different binaries; do not overwrite prior1ms or claim R3 field PASS in those24. Preserve rejected R1/R2.
- WASAPI-SH: app explicitly selects nonexclusive endpoint, Windows default separate physical DAC. T02 submission39ff5327657edefd947d4645f3db4f784a483f03. Shared FirstRelease INF63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082, CAT BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F. 68f tested with test-only silent requester preparation; not approved permanent requester feature. Direct app Initialize args/source audio/final mixer/format transitions/release compatibility OPEN.
- WIN-SH: Windows default endpoint Sound Device, app inherits default (Chrome/YouTube). Same FirstRelease SYS/INF/CAT as app shared; 68f success15s, full T01 transitions/final mixer OPEN, not180s at68f. Test-only requester included. Preserve earlier Stable180 product1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 [approval](STEP08/T01_STABLE180_INDEPENDENT_REVIEW_T02_DIRECTIVE.md),12/12 epochs and11 format transition recoveries as historical compatibility protection (68f unmet; transition gaps). Do not combine with FirstRelease as same binary. Shared modes remain independently versioned despite shared binary; common0.5ms R3 effect OPEN.

## Management
Independent MAJOR.MINOR.PATCH per mode. Major substantive contract/compatibility changes; minor approved function/algorithm enhancement; patch contract-preserving defect fix. First1.0.0 is numbering start. Candidates separate unique version e.g. ASIO v1.1.0-rc.1, appropriate to actual change. Record mode/version/prior Golden, product/file SHA256, tester/runner/contract/conditions, P01–06 evidence, independent verdict/approval and remaining OPEN/failures. Shared-file changes identify affected modes; no automatic version bump or promotion in other modes. Promote only on actual objective/P01 success and preserved prior successes under independent review and designer decision; no new P02–06 numeric gate. Never automatically replace Golden with latest commit or failure. Append history, preserve old Golden as rollback reference; only necessary approved experiments. No source restructuring, common ABI change, build/sign/install, branch/tag creation or private binary upload from this designation. Registry points to immutable recorded SHA/hashes/approvals; no claim binary copied into Git. Development baselines not standard v1.0 enactment or release.
## History
|Date|Mode|Prior|New|Decision|
|---|---|---|---|---|
|2026-12-15|ASIO|None|ASIO v1.0.0|A04 adaptive approved|
|2026-12-15|WASAPI exclusive|None|WASAPI-EX v1.0.0|R3 approved, prior1ms24 protected|
|2026-12-15|WASAPI app shared|None|WASAPI-SH v1.0.0|T02 approved|
|2026-12-15|Windows shared|None|WIN-SH v1.0.0|T01 FirstRelease successful epoch approved|
|2026-12-16|ASIO algorithm|v1.0.0|v1.1.0|Selected policy Golden freeze; preserve prior binary Golden|
Today's development remains closed; transition to patent review, no additional tests or implementation. Verifier documents only.
