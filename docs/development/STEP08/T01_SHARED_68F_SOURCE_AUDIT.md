# STEP08 — T01 shared-mode 68f conformance source audit and resolution path review request
[한국어](T01_SHARED_68F_SOURCE_AUDIT_KO.md)

2026-12-13 KST. Implementer source audit under [directive](T01_SHARED_68F_CONFORMANCE_DIRECTIVE.md) 60351df4544741e7287d3147d106ca8807242afb. [Stable180 result](T01_STABLE180_FIELD_RESULT.md), [68f decision](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md).
Objective: actual shared P1 acquisition and P2 supply 68f at 48kHz and eight-rate mapping, retain 1ms declaration, exact PCM and successful exclusive path. T01 conformance unmet, T02 held. Historical 12/12 PCM PASS, 11 recovered transitions, 180s and pop/tick evidence unchanged.

## 1. Field boundary and specification
| Hz | Target frames | Observed shared frames | Period |
|---:|---:|---:|---:|
|44100|62|441|10ms|
|48000|68|480|10ms|
|88200|125|unmeasured|unmeasured|
|96000|136|unmeasured|unmeasured|
|176400|250|1764|10ms|
|192000|272|1920|10ms|
|352800|500|unmeasured|unmeasured|
|384000|544|3840|10ms|
Actual P1/P2 headers and payload match, regular packet interval 10ms, >2T zero. Not downstream aggregation or splitting. Epoch1 WindowsMix GetMixFormat float32 stereo/48k, GetDevicePeriod default=100000hns, minimum=10000hns; API minimum refers to exclusive, not proof of shared minimum. P1 actual integer24 valid/32 container, 480 frames. Distinguish mix and device formats. [Original evidence](../../../experiments/STEP08/T01/20261213-182548_9dd50661/original/). 480/68=7.0588. Exclusive success is not shared success.

## 2. Product source audit
Candidate 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0. Three relevant files have identical blobs at candidate and directive HEAD.
- [Device.cpp](../../../product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp#L33-L42) blob 3bb580dbe5bd34df10be5646dadb0342dda017b7. KSAUDIO_PACKETSIZE_CONSTRAINTS2 min10000hns, byte alignment, max bytes0, RAW/DEFAULT each samples0 and duration10000hns. Supported minimum, not fixed 68f request. L252–276 after AcxDeviceAddCircuit, before D0, set audio interface alias property; failure logs and retains device functionality. Live property bytes, successful registration and engine application time not proven. Timing/registration is an audit target, not confirmed defect.
- [StreamEngine.cpp](../../../product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L76-L184) blob 72687caad42fb6980bbd19eb1e9237b4088641b8. ACX input PacketSize retained in allocation, RtPacketSize and m_PacketSize. L931–984 validate MDLs then configure actual source; L603–668 ProcessPacket, ACX completion and next schedule from m_PacketSize/byte rate; L1090–1100 original ring slot. 52f R5.2 condition selects scheduler branch, not allocation size. No legacy 480/4800 forced allocation branch found.
- [PcmDelivery.cpp](../../../product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L749-L876) blob 2615912b574862d2082bb6528c4222766fe7137d. L425–429/601–606 actual source; L674–747 submission; L819–875 frame count from submission.bytes/blockAlign, copies actual header and PCM. L499–501 historical frame sizes only synthetic diagnostic admission. No evidence for forcing smaller upstream packets by altering P01/ABI.
- RenderCircuit.cpp L755–796 RAW callback; CircuitHelper.cpp L98–129 RAW/DEFAULT bridge. Signal processing RAW does not establish exclusive WASAPI mode.
- PcmFinal68f180Test.cpp L158–169 explicit exclusive/event requested period, aligned retry and GetBufferSize; L911–927 device minimum check. PcmAppObserveStable180Test.cpp L49–58 only reads mix/device period. No IAudioClient3 capability/current query or actual Chrome request recorded.
Conclusion: ACX input packet boundary establishes 10ms. Exact match with shared default suggests default negotiation. Whether 68f is legal, engine is locked, property timing/cache causes limitation, or Chrome requests a particular period remains unproven. Shared 68f impossibility is not established.

## 3. Official constraints
Microsoft Learn [Low Latency Audio](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/low-latency-audio): default period without explicit client request, IAudioClient3 queries/request. [KSAUDIO_PACKETSIZE_CONSTRAINTS2](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2) and [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming): KS interface capabilities, not selected period; review documented pre-enable property registration versus ACX lifecycle. Do not impose artificial max cap. [GetDevicePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-getdeviceperiod): shared default/exclusive minimum. [InitializeSharedAudioStream](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream): integral fundamental multiple within min/max, invalid-period/lock status. [GetCurrentSharedModeEnginePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-getcurrentsharedmodeengineperiod): instantaneous current format/period, may change.

## 4. Minimum resolution path and evidence
First extend the existing Stable180 observer with read-only negotiation queries (proposal, not implemented). Reuse 180s/ESC/retry/P01–06/pop-tick, same signed candidate, no rebuild/sign. No extra long run, exhaustive matrix or extra operator input. During same T01 observation with correct candidate active:
1. Exact render KS audio interface identity and live DEVPKEY_KsAudio_PacketSize_Constraints2 bytes/size/RAW DEFAULT fields and status. Read only. Check correct interface and driver, unavailable is unproven; investigate registration order/result.
2. IAudioClient3 GetSharedModeEnginePeriod for actual GetMixFormat, default/fundamental/min/max and target legality (min<=target<=max and fundamental>0 and target%fundamental==0); GetCurrentSharedModeEnginePeriod during active Chrome and after changes. QPC and actual P1/P2 size/interval correlation. No Initialize/Start/SetClientProperties in probe. Do not equate different mix/device rates or processing modes.
3. A: if actual property/application failure and capability mismatch established, minimal supported registration fix; retain 1ms, formats, P01 and ABI, exclusive 68f regression and shared field evidence. No speculative kernel modification.
B: target legal but Chrome current10ms: app/engine selection. Controlled legitimate IAudioClient3 low-latency shared request can distinguish capability (different source/conditions), log HRESULT/current and actual P1/P2. Not T01 success. Additional stream/synthetic PCM only after verifier scope review; product requester lifetime, other apps/exclusive switch, multisource protection, CPU and no silent injection reviewed with designer if required. No unauthorized dummy stream.
C: illegal target/lock or actual packet mismatch after legitimate request: report actual supported range/status/evidence, nearby periods reference only; no relaxation or adoption of 10ms.
D: engine current and ACX P1 mismatch: trace bridge/negotiation, evidence-driven minimum fix only, no forced allocation size/timer.
4. Final T01 must show actual mapped P1/P2 frames and timing, 100% PCM, zero abnormal failure, observed transitions recovered, EOS tail separate. Retain P02–06 and transition/pop-tick reports; unobserved combinations unverified. No post-splitting/aggregation, timer acceleration, sample changes or OS registry override. 7-Zip rule. Reuse certificate/incremental build and relevant exclusive regression only if product modification needed. Observer display/transition overhead separate.

## 5. Status
Source audit and official API comparison complete. No driver or observer code changes, build, install or new field run. Read-only measurement extension proposed, not implemented or tested. Preserve historical evidence. Shared 68f conformance unmet, T02 held. Independent review requested.
