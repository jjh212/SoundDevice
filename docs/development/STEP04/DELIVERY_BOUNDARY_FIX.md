# STEP04 — Separate E02 acquisition from PCM delivery / Build Preparation
[한국어](DELIVERY_BOUNDARY_FIX_KO.md) | English

2026-12-10 KST. Designer directive: use proven E02 signal generation and acquisition as the baseline; adapt delivery to it. The implementer and designer handle builds and build fixes; the reviewer handles independent verification and progression.

- Known-good E02/STEP02: 5cc243f9772d5d39210c4c414c0f359550d76cf8.
- Inherited: da30ddef05eface2758d6e3f5f1d262b16f489f3.
- Product: c2bf59690ca9f57a3abbeb0d292d126b73c0c5fc.
- Script: cf3d59e2a972b6228023012f5ca3cb20c2aebc34, blob ff8297a1fbceaf2087f756c65d26af2cfab64e49.
- Previous field 06 build: ec2de8585764fe0dda6428db65776081ca561548.
- [Earlier analysis](PCM_FAILURE_CAUSE_ANALYSIS.md). D-STEP04-09 remains FAIL/OPEN.

## Confirmed coupling defect
E02 SetRenderPacket returns its own raw current/next status to ACX; ProcessPacket uses its ring index, actual PCM pointer, first offset and m_PacketSize. The STEP04 candidate returned PcmSubmit's new delivery slot/flags/generation result directly to ACX. This lets a delivery-side error affect the existing render/acquisition control path. The exact first field failure predicate remains unknown. Zero P1 accepted indicates zero accepted by the new validation boundary, not proof that existing acquisition failed.

## Changes
- StreamEngine.cpp: separate ACX return from consumer-side PcmSubmit result. Normal RUN uses E02 current/next semantics with unsigned modulo wrap. The ACX-documented initial packet 0 pre-roll exception from the prior STEP04 candidate is now based on source state independently. That initial exception and wrap differ from the literal frozen E02 <= comparison. Existing 1ms RAW/DEFAULT constraints, ring/offset, base timer, completion, allocation, format and PCM bytes unchanged.
- PcmDelivery.h/.cpp: pass sourceStatus and reject registration if source rejected the packet. Existing slot/generation/flags/EOS/protection/credit/MDL/error gates retained. Delivery faults terminate the consumer session without propagating the delivery result into ACX.
- SaveData.cpp and existing PcmStep04Test.cpp: retain existing synthetic ETW provider, ID2 PCM and comparison gate. ID3 metadata-only trace compiled out in normal builds. Up to 24 initial events, first fault beyond budget retained within active session. Existing test ETL callback decodes ID3 to Boundary.csv and BoundaryStatus.txt. No new meter/tester/ABI/PCM conversion. Branch 1 submit entry, 2 success, 10 state/EOS, 11 late, 12 overrun, 13 duplicate, 14 flags, 15 length, 16 source reject, 20 start entry, 21 source attached, 30/31 publish valid/invalid before update. Diagnostic performance is not normal-path latency evidence.
- Product names, resources, internal identifiers, ABI and receiver unchanged.

## Build
Preserve original cache anchor 519c78c0 and validate previous driver manifest ec2de858. Of 44 product files, six exact differences from successful user build 0deeed89 (five driver inputs, one existing test), other 38 match. Reuse original PcmReceiver.exe after manifest and hash verification. Recompile only changed existing PcmStep04Test.exe, or reuse verified output of same source. Retain existing Release x64 synthetic incremental /t:Build, naming/resources/sign/install/rollback gates. No full rebuild or separate normal product build.

Windows build, PowerShell runtime syntax, local cache, actual PCM supply, callback order and diagnostic trace collection remain unverified. This is a structural coupling correction candidate, not actual closure of D-STEP04-09. Source and script amended under designer continuation instruction; no additional field install/test executed. STEP04 HOLD, STEP05 not approved. Independent review follows actual results.
