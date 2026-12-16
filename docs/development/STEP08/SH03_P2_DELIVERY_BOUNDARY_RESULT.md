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
- Runner revision `089c1fb8fd9e52c17c2ef9142aea90e49564ea09` and runner blob `96b58388840585df984f6eacaf7e1b20c7a013e8`. The runner reuses the SH02 tester, its seven credits, Pro Audio MMCSS NORMAL, PCM verification and recovery procedure. [Pinned runner](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Run_SH03_Diagnostic.ps1) · [Reused SH02 tester](https://github.com/jjh212/SoundDevice/blob/ce4635901ed3ca9a9a0f64b36d9e86b8909491a3/product/e02/tools/PcmSH02H32Test.cpp)
- Capture QPC immediately before the successful WDF completion call. The trace-only provider writes session, record sequence and QPC after the existing completion bookkeeping has finished. The tester reads the marker from the existing ETL and joins it to the IOCP timestamp by session and record sequence. The existing P2 observation is the same IOCP timestamp, so the output carries both names for one boundary. No public PCM record field changes.
- Compare the change in the P1→pre-WDF and pre-WDF→IOCP component across matched adjacent records, including which component is sufficient to cross the existing `2T` reporting threshold. The latter boundary includes WDF completion, IOCP queueing and dispatch, and receiver scheduling. Internal attribution within that interval remains open. A single trace-enabled run can locate interval growth in that run. Scheduler changes and any proposed improvement require that evidence.
- The output carries the join rate, missing or malformed markers, ETW loss, distributions and short gaps. It also measures the first marker write every 1,024 records. Probe execution can affect subsequent scheduling. The sample measures the marker-write call with the timer reads, and excludes the extra sample-record write, unrelated trace activity and any whole-run overhead relative to an uninstrumented driver. Historical receiver and renderer CPU and memory are comparison references.
- The runner keeps full PCM equality, sequence continuity, actual H/S and normal terminal evidence, and records B67/B68 internal debt separately when available. It reports T12 and collects P02–P06 comparison evidence. T01 and T02 are `NOT_MEASURED` without matched P0. The procedure adds no product latency target or numeric acceptance threshold.

The MSVC tester build and existing arithmetic self-test ran successfully. The compiler reported the inherited C4996 `sscanf` warning. The PowerShell parsers passed, and an offline fixture confirmed the marker join, threshold classification, cost sample and missing-record handling. The driver build, signing, installation, actual field package hashes, capture and automatic rollback remain pending.

## Single field command

Run this block from Administrator PowerShell on the approved isolated Windows test host. It keeps the existing signer and recovery validation, runs one measurement and creates native 7-Zip Full and Review volumes with SHA-256 manifests and archive test logs. The default evidence root is `D:\SoundDeviceLab\SH03_DIAGNOSTIC_48000_32_30`.

```powershell
& {
    $revision = '089c1fb8fd9e52c17c2ef9142aea90e49564ea09'
    $runnerBlob = '96b58388840585df984f6eacaf7e1b20c7a013e8'
    $checkout = Join-Path $env:TEMP ('SoundDevice-SH03-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch --depth=3 https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 checkout failed' }
    $runner = Join-Path $checkout 'docs/development/STEP08/Run_SH03_Diagnostic.ps1'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Revision $revision -ExpectedRunnerBlob $runnerBlob
    if ($LASTEXITCODE) { throw "SH03 exit code $LASTEXITCODE. See the run directory." }
}
```
