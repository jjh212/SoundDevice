# STEP 08 Exclusive retry — post-install D3 snapshot

English | [한국어](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_RESULT_KO.md)

The one approved retry, `Adaptive-Exclusive_20261216-183811_37d766f9`, stopped at the post-install D3 online guard. Exit code was 1 and the runner disposition was `NOT_STARTED`. The successful read in `PostInstallD3.json` shows `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`. The single-device count passed and the `Online=1` condition failed. The snapshot does not establish the cause of the online state. [Independent approval and pinned command](https://github.com/jjh212/SoundDevice/blob/6d772858e34d533d7518578928e3cd15d3cb3f5d/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_INDEPENDENT_APPROVAL.md) · [Private Full evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/84cd6346dfbfca578de6bee755a02148a4412595/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-183811_37d766f9/307f71d13ee2c7fc)

| Item | Result |
|---|---|
| Measurement | The tester for the planned 48 kHz/32-frame, 30-second run was never called. Actual H/S, candidate P01, supply cadence and jitter, final scheduling debt and resource usage are `NOT_MEASURED`. |
| Installed candidate | Signed SYS SHA-256 `940A831737F115BACD75DE247A794E4B97DA8AF5106D8CEDB3B7BA406D781582`. Installed SYS, INF and CAT identities verified. |
| Recovery | Original binding, default roles and format matched. All 144,072 rollback PCM frames matched, with zero modified, missing or extra frames and zero sequence errors. The terminal was normal and the journal cleared. Actual app routing and exclusive priority recovery remain `PENDING`. |
| Remote verification | Verified the four listed publication members in a fresh remote checkout and recomputed the sizes and SHA-256 of all 57 extracted, listed original files. D3 SHA-256 `C61ED1387808726CEEACF3C1A0CBD87208AB50D23CDB888C1F0F92DAE21E4567`. |

[Machine-readable evidence](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_EVIDENCE.json)
