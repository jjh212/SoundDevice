# ASIO A06 — Natural PCM observer preparation and cross-API ownership source audit

[한국어](A06_NATURAL_OBSERVER_AND_OWNERSHIP_AUDIT_KO.md)

Status: partial implementation; no field measurement; integrated runner incomplete.
Directive: [A06 T03–T08](A06_INTEGRATED_30S_DIRECTIVE_KO.md), 102792b01ff844b6ee6acecf31f2390acdd14ad4. Reuse approved A04/A05 evidence. No product change.

## Ownership source audit

Preserved NativeDriver.cpp for adopted ASIO DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6, source SHA256 f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a: the Local DSDPCM-ASIO-A02-81482BB3 event in init reserves the ASIO session, not proof of active PCM; the comment explicitly defers cross-API arbitration to A06. No WASAPI activation check/refusal at start/stop or transport boundary. Approved WASAPI source 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16: PcmDelivery.cpp blob 1212ba84d60d8a82a8c137ba5d6aecb909b4e87d, PcmStartSource/PcmStopSource manage WASAPI-local state; StreamEngine.cpp blob 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47, CRenderStreamEngine::Run calls PcmStartSource then base Run. No activation refusal based on ASIO ownership.

D3 common ownership enforcement is absent at the audited activation boundaries. Runtime contention/refusal is unmeasured. An observer must not mask the product defect by blocking an API. A minimal trusted atomic admission/release boundary can be evaluated separately; frozen SYS/DLL/ABI unchanged.

## Actual implementation and checks

- WASAPI test-only product/e02/tools/PcmA06Natural30Test.cpp (blob a4e6acbf3092e75fe6440f9fa00b6afbeacc9fe5), derived from approved T02 observer blob 11af13e0a45137457f6f348093e4be0fda0d0bf1: removed shared render requester and InitializeSharedAudioStream, natural P2 auto start, 30 seconds, no Enter, reference media or nonzero PCM gate. Retains existing ETW/P1-P2 full comparison and transition/pop-tick evidence logic. AllP2Timeline.csv, actual default route/process records, route and mapping separately adjudicated. No PASS without measurement. Windows build/run unverified.
- Private ASIO test source: removed reference WAV generation/comparison and nonzero gate from A05 Integrated30 observer. Start on first completed callback record including valid silence, retain prefill but exclude it from start. Keep schema2/control3 and actual H=S. Existing WindowTracker boundary tests and 8-rate × 5-H natural silence/continuity tests (40 conditions) passed on GCC and Clang (ASan/UBSan). Actual Windows observer build unverified. Private patch A06_Observer_Natural_Private.patch SHA256 0e77ec7f972a1db6a84970607b4434167fdece6895b514e8c99d0a31381bfcc0, 10784 bytes; applied to the six original A05 runner sources and resulting bytes compared. No publication of private SDK/observer source.
- A06CrossQpcEvidence.py and tests compare publication timing for full single epochs on same host/boot/QPC domain. Six tests passed: interleaving, separate spans, equal tick, missing records, mismatched frequency, sequence validation. No overlap is not proof of rejection. Actual product identity, route, terminal and API request results independently required. Positive-frame records only; rejects zero-frame terminal records pending separate handling. Tested Git blobs f0f1c32dfb197cfd740550d4e8cdcb6b23bb503b and c2ddced87a0e9b8983b689e4f4c1e59da725fda8 match.

## Remaining scope

T03–T08 all unexecuted. One integrated installation/registration/restore, stage-specific multi-app readiness (first PCM alone cannot qualify T04/T05), T06 bidirectional refusal and recovery after release, T07/T08 separate physical paths, combined evidence and native 7z -v400m completion remain unfinished. Standalone 30-second observer logic is not a complete stage controller. Reuse existing A-T02 evidence only for T03 standalone ASIO. Record actual shared mapping and any mismatch from 68f; do not introduce a render requester into ownership tests. Unsupported actual apps/content and access restrictions are OPEN/unexecuted.

No runnable command is issued with this partial implementation because integrated Windows build and safe execution/recovery boundaries have not been verified. No claim of A06 completion or D3 PASS.
