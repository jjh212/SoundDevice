# SH03 P2 delivery boundary diagnostic

English | [한국어](SH03_P2_DELIVERY_BOUNDARY_RESULT_KO.md)

**Status on 2026-12-16 KST — historical analysis and diagnostic preparation complete. Field measurement is pending.** The fixed source is ready for one 30-second shared event run at 48 kHz float32 stereo, H=S=32. The linked directive governs the run. [SH03 directive](https://github.com/jjh212/SoundDevice/blob/d64e6c736bd0ad1fa8d218361290e67dcf264f7f/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_DIRECTIVE_KO.md)

## Existing evidence

The three local 48 kHz/32f `P2_observations.csv` files contain adjacent record sequence numbers, the same record's P1 and P2 QPC, and QPC frequency. With `T=32/48000 s`, the long-gap counts below use a strict `>2T` comparison and match identical adjacent record pairs across boundaries. The T12 percentiles are from the corresponding `DelayMetrics.csv`.

| Run | Rows | P1 >2T | P2 >2T | P2 only >2T | Both >2T | P1 only >2T | T12 P99 (ms) |
|---|---:|---:|---:|---:|---:|---:|---:|
| SH01 rc.2 | 45,000 | 497 | 1,365 | 901 | 464 | 33 | 0.4424 |
| SH02 | 45,001 | 641 | 2,258 | 1,652 | 606 | 35 | 0.4575 |
| SH02-R2 | 45,001 | 550 | 1,653 | 1,133 | 520 | 30 | 0.4621 |

For a given pair, the P2 gap minus the P1 gap equals the change in T12 from the earlier record to the later record. A P2-only long gap demonstrates additional interval variation after P1. The existing trace and receiver source place P1 before the P1 ETW write, request retrieval and mapped-buffer copy, and P2 immediately after a successful IOCP return. The missing pre-completion QPC prevents attribution to either side of the WDF call. The single diagnostic is therefore necessary. SH02-R2 data was used only for this local reanalysis of the interval CSV. Its separate adoption and evidence decisions retain their recorded status.

The historical case receipts record exact P1/P2 comparison of 1,440,256, 1,440,288 and 1,440,224 frames, respectively, with zero modified, missing or extra frames, normal terminal and zero reported final internal debt. Receiver single-core CPU was 8.192%, 5.653% and 7.466%, and receiver peak working set was 13,606,912, 13,598,720 and 13,574,144 bytes. These are historical reference values for instrumented runs.

| Run | SHA-256 |
|---|---|
| SH01 rc.2 | `2b1371e6d9756b826574f050e50f32184cd83ab3c2123ae39fa501332724f586` |
| SH02 | `37fd989004946f18ba35ff365b2fd6efb19be52b240a67565bd0336f2778c1ea` |
| SH02-R2 | `3e83bf2ee2c9abf28ab4f4445166fa0bd9298dc4630460b62b720373cae26082` |

## Diagnostic source and interpretation

- Product base `277573779fe0a0fab1560ccfd28f4319241c65ad`. Diagnostic product and audit-reader source `738b55692537c565b2b4f29f31c242e8235dc2e9`. [Fixed base](https://github.com/jjh212/SoundDevice/commit/277573779fe0a0fab1560ccfd28f4319241c65ad) · [Actual source diff](https://github.com/jjh212/SoundDevice/compare/277573779fe0a0fab1560ccfd28f4319241c65ad...738b55692537c565b2b4f29f31c242e8235dc2e9)
- Runner revision `a7ee55829019240ed38a9b166e3d98b7da9d3e90` and runner blob `5dcf241190c20ac961ff2620ab5ad653b1d2283e`. The runner reuses the SH02 tester, its seven credits, Pro Audio MMCSS NORMAL, PCM verification and recovery procedure. [Pinned runner](https://github.com/jjh212/SoundDevice/blob/a7ee55829019240ed38a9b166e3d98b7da9d3e90/docs/development/STEP08/Run_SH03_Diagnostic.ps1) · [Reused SH02 tester](https://github.com/jjh212/SoundDevice/blob/ce4635901ed3ca9a9a0f64b36d9e86b8909491a3/product/e02/tools/PcmSH02H32Test.cpp)
- Capture QPC immediately before the successful WDF completion call. The trace-only provider writes session, record sequence and QPC after the existing completion bookkeeping has finished. The tester reads the marker from the existing ETL and joins it to the IOCP timestamp by session and record sequence. The existing P2 observation is the same IOCP timestamp, so the output carries both names for one boundary. No public PCM record field changes.
- Compare the change in the P1→pre-WDF and pre-WDF→IOCP component across matched adjacent records, including which component is sufficient to cross the existing `2T` reporting threshold. The latter boundary includes WDF completion, IOCP queueing and dispatch, and receiver scheduling. Internal attribution within that interval remains open. A single trace-enabled run can locate interval growth in that run. Scheduler changes and any proposed improvement require that evidence.
- The output carries the join rate, missing or malformed markers, ETW loss, distributions and short gaps. It also measures the first marker write every 1,024 records. Probe execution can affect subsequent scheduling. The sample measures the marker-write call with the timer reads, and excludes the extra sample-record write, unrelated trace activity and any whole-run overhead relative to an uninstrumented driver. Historical receiver and renderer CPU and memory are comparison references.
- The runner keeps full PCM equality, sequence continuity, actual H/S and normal terminal evidence, and records B67/B68 internal debt separately when available. It reports T12 and collects P02–P06 comparison evidence. T01 and T02 are `NOT_MEASURED` without matched P0. The procedure adds no product latency target or numeric acceptance threshold.

The MSVC tester build and existing arithmetic self-test ran successfully. The compiler reported the inherited C4996 `sscanf` warning. The PowerShell parsers passed, and an offline fixture confirmed the marker join, threshold classification, cost sample and missing-record handling. The driver build, signing, installation, actual field package hashes, capture and automatic rollback remain pending.

## Source export correction

Field attempt `20261216-160859_86f01f8f` stopped in preflight because the Windows Git archive changed the bytes of `product/e02/Directory.Build.props`. The extracted file was 1,358 bytes and had blob ID `d330f394a0f0ed6ddcdfef293b6078b6da0776d3`. Its pinned 1,351-byte blob is `7687e392c1f72c2c94fc8edf59ebb6470cdfdddb`. The attempt performed no driver build, signing, installation or field measurement, and created no recovery journal. [Independent failure analysis and directive](https://github.com/jjh212/SoundDevice/blob/9b3bd1ed2e6297bbdd4dbfd3d84c357ffbd2cfe1/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE_KO.md)

Both export commands now set `core.autocrlf=false` and `core.eol=lf` for the individual Git invocation. The extracted sources still pass the original raw-byte `git hash-object --no-filters` check. The product SHA and the test, signing and recovery conditions are unchanged. [Runner and builder diff](https://github.com/jjh212/SoundDevice/compare/94d6364cf44c8d261cea8f39ebf12cfe83cd5717...a7ee55829019240ed38a9b166e3d98b7da9d3e90)

A fresh detached Windows checkout fetched the prior runner revision. With local `core.autocrlf=true`, Windows PowerShell 5.1 reproduced 61 mismatches among 62 product files and 3 mismatches among 3 tester support files. The revised export commands matched all **62/62 product files** and **3/3 tester support files** against the pinned blobs. The same counts passed with local `core.eol=crlf` added, and the repository settings remained intact. Both revised PowerShell scripts passed syntax checks. These checks exercise the source export paths. Driver build, signing, installation, field measurement and recovery are still pending.

**Independent verification request.** Verify that both export paths preserve raw blob identity, that the pinned product and field-test conditions are preserved, and that the command below selects the revised runner with the product base in its Git history. Decide whether to approve the designer's field rerun.

## StampInf package preflight correction

Field attempt `20261216-162500_bd836b53` compiled and linked the trace driver from all 62 pinned source blobs. The built and packaged SYS copies matched, as did the two INF copies. The INF kept the original content but StampInf wrote `12/16/2026,16.25.8.676`, while the pinned historical hash was for `12/16/2026,3.38.56.857`. The old check stopped before signing, installation, playback or a recovery journal. [Independent failure analysis and directive](https://github.com/jjh212/SoundDevice/blob/ae5f18de56c7b7f56b5766ff0163c6104f535a58/docs/development/STEP08/SH03_STAMPINF_PREFLIGHT_INDEPENDENT_REVIEW.md)

The revised builder still compares the raw built and packaged SYS and INF hashes. To compare with the pinned historical INF, it verifies a single valid `DriverVer` in `[Version]`, substitutes only its value in a byte-preserving in-memory copy, and checks the resulting SHA-256 against the existing baseline. Catalog generation and signing use the actual generated INF, whose raw hash and stamp are recorded. The builder records compilation, link and package validation separately, including expected and actual hashes when package validation fails. [Builder correction](https://github.com/jjh212/SoundDevice/commit/3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0)

The fresh unsigned build compiled and linked and passed package preflight with the new stamp `12/16/2026,16.31.10.56`. Its recorded raw INF SHA-256 is `D702AC1EB00725DB31387E219815630B83942A306E1CBBF55C40FA4E346D9FC5`. MSBuild issued MSB8029 for the temporary output path. The same validation function accepted the historical field output and rejected a change to the hardware ID, nonmatching output/package INF copies, nonmatching SYS copies and a duplicate `DriverVer`. [Build and rejection evidence](SH03_STAMPINF_PREFLIGHT_EVIDENCE.json)

For equally ranked packages, Windows uses date and version as selection criteria. The new test INF date is later than the staged rollback date `12/10/2026`. The existing field procedure uses `devcon update` with the specific candidate or staged rollback INF and confirms installed identity, so it does not rely on the automatic ranking order. Actual signing, install, rollback, P01 and P2 timing remain unverified for this revision. [Windows driver selection](https://learn.microsoft.com/en-us/windows-hardware/drivers/install/how-windows-selects-a-driver-package-for-a-device) · [DevCon Update](https://learn.microsoft.com/en-us/windows-hardware/drivers/devtest/devcon-update)

**Independent verification request.** Check the single-field exception, original INF hashes, positive and rejection evidence, and continued signer, catalog and rollback validation. The proposed runner revision is `3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0`, its runner script blob is `5dcf241190c20ac961ff2620ab5ad653b1d2283e`, and its builder blob is `13a1f67ee0392a6379e3af49ccfb55e8ceec1a7b`. Approve the new field rerun before executing the proposed command below.

## Proposed field rerun command

Run this block from Administrator PowerShell on the approved isolated Windows test host. It keeps the existing signer and recovery validation, runs one measurement and creates native 7-Zip Full and Review volumes with SHA-256 manifests and archive test logs. The default evidence root is `D:\SoundDeviceLab\SH03_DIAGNOSTIC_48000_32_30`.

The previous runner's five-commit fetch was approved before the StampInf finding. The new command takes the pinned revision with its ancestry so the builder can reach both the diagnostic product and its checked parent. This revision is pending independent review. [Previous export correction review](https://github.com/jjh212/SoundDevice/blob/f4e071b06b6e319fda794d4f77250f052b9f8719/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_INDEPENDENT_REVIEW.md)

```powershell
& {
    $revision = '3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0'
    $runnerBlob = '5dcf241190c20ac961ff2620ab5ad653b1d2283e'
    $checkout = Join-Path $env:TEMP ('SoundDevice-SH03-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 checkout failed' }
    $runner = Join-Path $checkout 'docs/development/STEP08/Run_SH03_Diagnostic.ps1'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Revision $revision -ExpectedRunnerBlob $runnerBlob
    if ($LASTEXITCODE) { throw "SH03 exit code $LASTEXITCODE. See the run directory." }
}
```
