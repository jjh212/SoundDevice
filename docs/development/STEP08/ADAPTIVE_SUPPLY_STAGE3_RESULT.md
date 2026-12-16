# STEP 08 Stage 3 adaptive supply implementation

English | [한국어](ADAPTIVE_SUPPLY_STAGE3_RESULT_KO.md)

The opt-in candidates compiled and passed the offline checks below. The four modes retain the 32-frame minimum at 48 kHz, proportional rate scaling, and S=H using the actual host period. Existing eight-rate results are inherited. [Design](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_DESIGN.md) · [Prior passing evidence](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md)

| Modes | Fixed reference | Candidate and exact changes |
|---|---|---|
| WASAPI app shared and Windows default-output shared | [Shared common engine](https://github.com/jjh212/SoundDevice/commit/277573779fe0a0fab1560ccfd28f4319241c65ad) | [Source and diff](https://github.com/jjh212/SoundDevice/commit/af974039c17d4f8d83240c7a182f3317be138324) |
| WASAPI exclusive | [Exclusive R3](https://github.com/jjh212/SoundDevice/commit/40c1af2506a141348081195d11a6f4a7741f7967) | [Source and diff](https://github.com/jjh212/SoundDevice/commit/1882a64cc357c39b05aa04cc6e0fd31883b06577) |
| ASIO | [Approved private reference](https://github.com/jjh212/SoundDevice-Evidence/commit/673b95817cc1512c1aec3f3ca0f73aea0223e145) | [Private source and diff](https://github.com/jjh212/SoundDevice-Evidence/commit/6134f8cb579a71529cd42beccc936a80dd11c0be) · [Pinned SDK inputs and build options](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AdaptiveBuildInputs.json) |

The controller halves the approved repayment and advance-wake budgets for the first three consecutive qualifying generations. The fourth qualified generation restores the approved cap. A disqualified or missing observation falls back to the fixed policy and resets the streak. A new epoch resets the state. Existing floors, PCM validation and ownership paths remain in use. The four-generation threshold is provisional pending Stage 4 evidence.

## Build and offline checks

- WDK Release x64 compiled and linked both WASAPI candidates and the exclusive fixed control. Raw exports matched all 64 shared and 68 exclusive blobs. Use `/p:SdpcmAdaptiveSupply=true /p:SdpcmSyntheticTrace=true` for the instrumented adaptive candidates and set `SdpcmAdaptiveSupply=false` for the fixed control. The shared fixed reference is inherited from the previously approved evidence.
- The shared controller test passed 1,000 resets, qualifying sequences, fallbacks and integer cap checks. Both WASAPI source commits retain the same PCM contract blob.
- ASIO Release x64 built with `-DSoundDeviceAdaptiveSupply=ON` and `OFF` after hash-checking the approved SDK 2.3.5 inputs. The candidate diagnostic export was present with ON and absent with OFF. The real scheduler’s T/8 and T/4 checks and four existing offline suites passed. [Private build records](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AsioBuildResults.json) · [Private test records](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AsioTestResults.json)

The [build evidence](ADAPTIVE_SUPPLY_STAGE3_EVIDENCE.json) records the unsigned SYS and DLL SHA-256 identities, source export and log hashes. The mode-specific builds await integration. Signing, installation and field playback have not run. Actual P01, delivery timing, CPU and memory are `NOT_MEASURED`.

## Stage 4 handoff

Compare the new adaptive branches with the inherited fixed references. Observe WASAPI B90 alongside actual repayment B55 and advance wake B62. For ASIO, retain the existing scheduler evidence and collect `SdAdaptiveSupplyStats` after stopping the stream. Record actual H=S, full-stream P01 including continuity and shutdown, P02–P06 where observable, end-of-stream scheduling debt, CPU and memory. Mark P0-dependent values `NOT_MEASURED` when P0 is unavailable. Existing passing conditions are inherited. Field execution requires independent preflight review. [Separate A06 preparation](STEP08_A06_FIELD_PREPARATION.md)
