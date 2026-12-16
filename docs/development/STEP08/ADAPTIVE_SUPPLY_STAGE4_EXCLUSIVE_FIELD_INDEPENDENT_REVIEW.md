# STEP 08 first WASAPI exclusive field run — independent decision and implementation directive

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_INDEPENDENT_REVIEW_KO.md)

Run `Adaptive-Exclusive_20261216-181908_8da31d94` is **HOLD — NOT_STARTED**. The D3 gate stopped the runner after candidate installation identity was checked and before the 48 kHz/32-frame, 30-second trial was called. Candidate P01, actual H/S, supply stability, end debt, and resource use are all `NOT_MEASURED`. The prior R3 decision remains evidence for its own run. [Pinned execution sequence](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L771) · [Field evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/16f06941810141c54679bb840bf310c513368326/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-181908_8da31d94/3f6e5a5a778f52a6)

`D3 sole online device unavailable` means `Devices != 1` or `Online != 1`. The runner discarded the returned values, so the failed condition is unknown. Driver power transitions can affect Online, but this run does not establish a power-related cause. [Gate condition](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L70) · [Driver power state update](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L873)

Independently checked lengths and SHA-256 for the four files in the private Git publication receipt and all 63 originals extracted from the archive. The restored SYS/INF/CAT binding, default output roles, and format match the baseline records. The active recovery journal was cleared. The recovery test records 144,072 matched synthetic PCM frames, zero changes, missing or extra frames, or sequence errors, and normal termination. Actual application routing and exclusive-priority recovery remain `PENDING`.

## Next implementation directive

1. Record the post-installation D3 snapshot **before** checking and rejecting it. Capture the phase, QPC, device count, online and running state, and active ownership and revocation state. Distinguish query failures by recording their error code or detail. Verify that failed snapshots are included in the remote Full evidence after recovery.
2. Check offline that device-count mismatch, online mismatch, and query failure are distinguishable. Cover a valid result and recovery before activation. Require observations before attributing the failure to power state. Retain the D3 admission, signing, installation, and recovery checks.
3. On completion, submit the pinned remote commit, actual diff, and verification evidence to the verifier chat. This directive covers diagnostic evidence. Field rerun authorization follows independent review of the change.
