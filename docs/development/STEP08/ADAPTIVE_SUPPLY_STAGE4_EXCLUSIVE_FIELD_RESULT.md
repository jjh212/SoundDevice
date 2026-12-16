# STEP 08 first Exclusive field run result

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_RESULT_KO.md)

Run `Adaptive-Exclusive_20261216-181908_8da31d94` completed candidate signing, catalog verification and installed package identity checks. The runner stopped before playback with `D3 sole online device unavailable`. Its exit code was 1 and its disposition was `NOT_STARTED`. The 30-second tester for the planned 48 kHz/32-frame request never ran. [Approved command](https://github.com/jjh212/SoundDevice/blob/e12f532d5d97d3342225b61c33274e9b2bc2e0b1/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_REMOTE_P01_INDEPENDENT_APPROVAL.md#승인-명령) · [Private field Full evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/16f06941810141c54679bb840bf310c513368326/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-181908_8da31d94/3f6e5a5a778f52a6)

| Item | Result |
|---|---|
| Candidate | Product source `1882a64cc357c39b05aa04cc6e0fd31883b06577`. Installed signed SYS SHA-256 `940A831737F115BACD75DE247A794E4B97DA8AF5106D8CEDB3B7BA406D781582`. The installed SYS, INF and CAT matched the signed package. |
| P01 and supply stability | Actual H and S, full-stream PCM, supply rate, intervals and jitter, final debt and resource use are `NOT_MEASURED`. The prior fixed R3 evidence records P01 PASS with 1,440,128 matching frames at 48 kHz/32 frames. |
| Recovery | Original SYS, INF, CAT, default roles and endpoint format matched. The rollback PCM check matched all 144,072 P1/P2 frames with zero changes, missing frames, extra frames or sequence errors and a normal terminal. The recovery journal cleared. |
| Post-recovery application checks | Actual application routing and exclusive priority remain `PENDING`. |
| Remote | The single Full volume contains 1,272,065 bytes with SHA-256 `89B1300FC2723BB386FB6E137A4D9180836AB12CE85B0F5D65893D6B0149A404`. A fresh remote checkout confirmed the three sidecars and publication receipt. All 63 extracted original files matched the manifest sizes and SHA-256 digests. |

[Fixed R3 comparator](https://github.com/jjh212/SoundDevice/blob/a47735d6dfb3f03d37f326a0b0dd13b50e04efe9/docs/development/ASIO/A06_02_R3_H32_FIELD_REVIEW_REQUEST_KO.md)

The guard error means at least one of the `Devices=1` and `Online=1` requirements was unmet. The runner did not record the individual values. The product updates `Online` with device power state, making idle power state one possible explanation. A subsequent approval should distinguish device count, online and running state, and ownership in the rejected D3 snapshot. No further field run was made under this approval. [Runner guard](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L67) · [D3 snapshot source](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L618) · [Device power path](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L873)
