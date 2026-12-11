# Sound Device STEP 05–07 supply stability handover

2026-12-12 KST · [한국어](U01_R2_SUPPLY_HANDOVER_20261212_KO.md)

## Status

The product control is [1cc792f2](https://github.com/jjh212/SoundDevice/commit/1cc792f2c234e2e0985143571127f1b17b3d6677). The mapped render timing candidate [e2a0cb67](https://github.com/jjh212/SoundDevice/commit/e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7) passed Windows x64 build and lab signing verification. Candidate installation and runtime measurements are pending. The designer skipped Test 1. The latest field run ended with Test 2 **FAIL** and device recovery **HOLD**. Test 3 and STEP 08 are pending. [빌드 검증](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT_KO.md) · [서명 검증](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT_KO.md) · [53215489 현장 독립 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md)

## Implementation contract

STEP 05–07 must deliver native PCM continuously from P1 to independent consumer P2. Verify every sample, format field, and packet position. Meet the approved jitter, delay, long-run supply rate, phase, and high-load criteria. App-exclusive uses the negotiated format. App-shared and Windows-shared use the Sound Device endpoint default. The driver supplies the incoming PCM in its original representation. [전체 구현지시서](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/E02_DEVELOPMENT_SCHEDULE_KO.md) · [STEP 05](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/DIRECTIVE_KO.md) · [STEP 06](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP06/DIRECTIVE_KO.md) · [STEP 07](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP07/DIRECTIVE_KO.md)

| Rate kHz | Ultra | Low Latency | Media | High Quality |
|---:|---:|---:|---:|---:|
| 44.1 | 48 | 66 | 441 | 4410 |
| 48 | 52 | 72 | 480 | 4800 |
| 88.2 | 96 | 132 | 882 | 8820 |
| 96 | 104 | 144 | 960 | 9600 |
| 176.4 | 191 | 265 | 1764 | 17640 |
| 192 | 208 | 288 | 1920 | 19200 |
| 352.8 | 382 | 529 | 3528 | 35280 |
| 384 | 416 | 576 | 3840 | 38400 |

Values are stereo frames per packet. Use `floor((F48 * rate_hz + 24000) / 48000)`. The five registered stereo representations at each rate are integer PCM 16/16, packed 24/24, 32/24, 32/32, and 32/32 float, for 40 registrations. A4 and B39 together schedule all 32 rate/mode mappings. Use individual run evidence for long-duration coverage by representation. Distinguish the declared 1 ms interval from the nominal packet period `T = frames / rate_hz`. Preserve the ABI and existing guards. [B39 매트릭스](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE1_NATIVE_FORMAT_MATRIX.csv)

## Results and open causes

| Evidence | Findings and scope |
|---|---|
| R5.2 and previous candidates | Keep the successful `7b933bdb` record and the `f4aeed9a` C01/C02, `59e20316` C01, `bbb0b60b` B25, and `53215489` follow-up history. Use the designated `1cc792f2` for product comparisons. |
| R6.4 timer census | 48 kHz PCM16 stereo, Ultra 52 frames, 10 seconds. 11,525 sets, 11,524 expirations, one cancellation. Of 9,229 full P1 intervals, 105 exceeded nominal plus 486 μs and none exceeded 2T. There was no B58 rearm in 100 of those 105 intervals. In long intervals, median due-to-expiry was 1,092.3 μs and expiry-to-P1 0.8 μs. Windows internals and long-run performance remain unverified by this trace. |
| Control Test 2 | The full run had one A52 interval above 2T. The six selected cases contained 147,306 intervals with none above 2T. A72/A480/A4800 P99 and max jitter were 0.5011/0.9531, 0.5929/1.0427, and 0.6299/1.1022 ms. B05/B12/B25 were 3-second screens. Some B54 events occurred after the P1 that ended the long gap. The selected export lacks direct arm and expiry timestamps. |
| `53215489` Test 2 | Five A52 intervals exceeded 2T, supply rate was about 47,692.0254 Hz, and drift was about 1.162 seconds. Direct full A52 PCM comparison matched. Eliminating B58 alone did not establish supply stability. Avoid repeating the same clamp that deferred arming to the processing floor. Driver file restoration was reported, but the endpoint GUID changed from `690a…` to `372f…`, leaving routing recovery unverified. |
| Control Test 3 | A52 stopped on B31 at about 172 seconds, after an exact prefix of 8,256,040 frames. B50(158769) to B31 was 953.5 μs and generation 158770 was absent from the slot. P0 precedes `ReleaseBuffer` and B01 follows lock acquisition. The evidence cannot distinguish producer delay from registration in flight. The unconditional C-S3-01 wait was rejected. |

[R6.4](U01_R2_R64_TIMER_CENSUS_RESULT_KO.md) · [S2 selected timing](U01_R2_S2_SELECTED_TIMING_RESULT_KO.md) · [53215489 현장 독립 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md) · [기준 3차 결과](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_RESULT_KO.md) · [C-S3-01 타당성 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY_KO.md) · [실험 및 지시서 보관 트리](https://github.com/jjh212/SoundDevice/tree/c2e5962867d50041afd9e66cdfeb541cd6888e55) · [1cc792f2 조사 브랜치](https://github.com/jjh212/SoundDevice/tree/codex/step05-07-supply-1cc792f2)

## Current candidate and reusable artifacts

The product diff changes `StreamEngine.cpp` and `StreamEngine.h`. In the normal render path with a valid notify timestamp, the code recomputes the relative wait for the previously selected deadline immediately before `WdfTimerStart`. It uses the existing wait when the deadline has passed or the clock falls outside the planned window. The candidate covers Low Latency, Media, and High Quality across eight rates and five representations, for 120 combinations. Ultra A52, low-frame special handling, B53, capture and the 750 μs post-notify guard retain their existing paths. The arithmetic model covered 12,320 cases. A52 expiration delay, non-Ultra measured jitter, and high-load B31 remain open. [Candidate design](U01_R2_MAPPED_RENDER_ARM_CANDIDATE.md)

The owner ran an incremental Release x64 build with WDK 10.0.28000.0 and synthetic trace. All 13 signed ZIP entries passed CRC, and the verification records cover SYS, CAT and SYS/INF catalog membership. A case-sensitive CAT lookup produced the original script message. The fix is [ca163fc1](https://github.com/jjh212/SoundDevice/commit/ca163fc1cf2d74d7a58b1e53d36f3f0ee12da591). The untimestamped lab certificate expires at 2026-12-19 01:43:22 KST according to the receipt. Recheck validity and the existing 60-minute margin at execution time. [빌드 검증](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT_KO.md) · [서명 검증](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT_KO.md)

| Artifact | SHA-256 |
|---|---|
| `SoundDevice_MappedArm_20261212-052504_2c36227a_UnsignedBuild.zip` | `063FBCAAE1413FB211C097EF3DBAC92F95D9E111364CF3E37414AC3E208A75A1` |
| `SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip` | `8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31` |
| `Signed AudioCodec.sys` | `24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8` |
| `AudioCodec.inf` | `0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018` |
| `AudioCodec.cat` | `64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E` |

## Resume in this order

1. Read the current installed SYS and INF, service, endpoint GUID and binding, and actual output routing. Verify that the current recovery path can restore the original endpoint and route. Earlier recovery tools and runners are pinned to their own packages. Prepare the field command after verifying the current package.
2. Review the outstanding A52 and high-load risks. In the Test 2 runner bind the exact candidate SYS/INF/CAT, recovery package, and existing tester identity. Review the ValidBits reporting fix [d2f5e318](https://github.com/jjh212/SoundDevice/commit/d2f5e3184eab10076b73bcf3d8d474be25cc7f66), which prevents an Ultra validation boolean from replacing the format value. Field runner integration is pending. Retain isolation, signature and 60-minute margin checks, disk headroom, single-use marker, and recovery checks. The designer runs the Windows test.
3. Run Test 2 under YouTube playback on a separate physical output and web browsing. Use 48 kHz PCM16 A52/A72/A480/A4800 for 180 seconds each, B39, two C01 runs and three controls under the approved contract. Require complete P1/P2 PCM, metadata and sequence equality, zero supply defects, successful shutdown and recovery. Common P99/max jitter limits are 0.6/1.0 ms. Ultra limits are 0.486/0.953 ms, absolute rate error 9.25 ppm, and phase peak-to-peak 4.02 ms. Ultra P50/P99/max limits in ms are T01 2.04/2.66/3.48, T12 0.036/0.451/0.758 and T02 2.09/2.78/3.51. Apply the existing mode-specific gates.
4. On Test 2 failure, preserve the source evidence, narrow the cause, and apply the same contract to a revised candidate. After independent Test 2 PASS and explicit reviewer approval, use the exact same binary for Test 3 under real foobar2000 + oxmuseEngine DSD512 processing and concurrent browsing, with the existing A/B/C contract.
5. Record run identities, results, hashes, failures, and recovery in Git. The owner delivers raw Windows evidence. Split archives above 500 MB and record SHA-256 for every volume and the restored file.

[2차 필수 관문](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md) · [일괄 수행 지시](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)
