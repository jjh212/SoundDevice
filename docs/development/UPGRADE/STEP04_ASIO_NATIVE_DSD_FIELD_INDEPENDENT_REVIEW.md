# Sound-Device upgrade STEP 04 — Independent Native DSD synthetic verification

English | [한국어](STEP04_ASIO_NATIVE_DSD_FIELD_INDEPENDENT_REVIEW_KO.md)

**Synthetic bit transfer: 12/12 PASS. Timing: HOLD for the four combinations with outstanding scheduling debt at stop.** The designer has scheduled end-to-end testing from a real player to Sound-Scope for **STEP 07 after Sound-Scope is complete**. That integration remains unverified until the test is complete. [Pinned review request and raw evidence manifest](https://github.com/jjh212/SoundDevice/blob/e6b2f9b33c2e75ba96d08dc341ca08444eec7e45/docs/development/UPGRADE/STEP04_ASIO_NATIVE_DSD_FIELD_REVIEW_REQUEST_KO.md)

## Synthetic transfer verdict

Checked sizes and SHA-256 values for all 179 raw files against the pinned manifest. The DLL, host, and receiver matched the STEP 03 candidate before and after the trials. The independent analysis regenerated both channels' reference patterns and verified the complete P1 data, then matched all P2 payload bytes against the corresponding P1 interval. Negotiated and received rates agreed, `S=H`, and valid bits in each channel matched with zero loss or duplication in every combination. Accepted and received totals matched through normal shutdown. Received QPC intervals ranged from 34.948728 to 35.001696 seconds. All six restarts from the 44.1 to the 48 kHz family advanced from epoch 1 to 2 with zero carryover. The PCM/DSD transition and legacy PCM receiver verdicts are carried forward from STEP 03 on the same candidate. [STEP 03 independent verification](STEP03_ASIO_NATIVE_DSD_INDEPENDENT_REVIEW.md)

## Timing verdict

All 12 combinations used the existing baseline adaptive policy, the T/8 threshold, timer observations, and lead within its cap. Intervals and jitter were recalculated from raw observations. All combinations had `2T` events, and eight ended with zero scheduling debt. The four combinations below are **HOLD for timing**. Debt is scheduled delay left unrecovered at stop. Bit loss after receiver connection remained zero in these trials.

| DSD combination | Per-channel bit rate | P1/P2 `>2T` count | Debt at stop | In nominal buffer periods |
| --- | ---: | ---: | ---: | ---: |
| DSD16/48 | 0.768 Mbit/s | 284 / 310 | 13.1186 ms | 19.7 T |
| DSD64/48 | 3.072 Mbit/s | 235 / 270 | 108.1593 ms | 162.2 T |
| DSD256/48 | 12.288 Mbit/s | 300 / 319 | 18.3921 ms | 27.6 T |
| DSD512 | 22.5792 Mbit/s | 122 / 144 | 2.8433 ms | 4.3 T |

The main-run before/after registration JSON files were empty arrays. The manifest separately pins the initial setup snapshot and a post-run registration readback. Those records match on path and the pre-existing registered DLL SHA-256, which also matches the currently registered DLL. This review used retained raw evidence without repeating the live trials. Independent analysis JSON SHA-256: `37B6BAB1230DD3A1FF676DDFDC208362B8AB11E79A3D9D6887571577C6279ADD`.
