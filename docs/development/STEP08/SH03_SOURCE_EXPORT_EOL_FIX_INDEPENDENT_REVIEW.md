# SH03 — Independent source-export fix review and field rerun approval

[한국어](SH03_SOURCE_EXPORT_EOL_FIX_INDEPENDENT_REVIEW_KO.md) · 2026-12-16 KST

**Disposition — source-export fix PASS. The submitted `--depth=3` field command FAILS. The pinned command below with `--depth=5` is approved for the single 30-second diagnostic at 48 kHz float32 stereo, H=S=32f.** The designer runs it on the approved isolated Windows test host. [Previous failure review](https://github.com/jjh212/SoundDevice/blob/9b3bd1ed2e6297bbdd4dbfd3d84c357ffbd2cfe1/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE.md) · [Submitted report](https://github.com/jjh212/SoundDevice/blob/ea14be001967f6360786c9abf0d06c55f83c1ecc/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_RESULT.md)

- Fix `a7ee55829019240ed38a9b166e3d98b7da9d3e90` changes the two Git archive invocations used by the driver builder and tester. It applies `core.autocrlf=false` and `core.eol=lf` only to those invocations. It preserves `hash-object --no-filters` raw-byte verification, diagnostic product `738b5569`, test conditions, signing, installation and rollback code. [Runner fix commit](https://github.com/jjh212/SoundDevice/commit/a7ee55829019240ed38a9b166e3d98b7da9d3e90)
- Independently fetched the submitted pinned revision from public GitHub into fresh temporary repositories. `--depth=3` omitted both product `738b5569` and baseline `27757377`. Fetching the same revision with `--depth=5` provided both objects. In a CRLF-configured checkout, fixed exports matched the raw Git blobs for **62/62** product files and **3/3** tester support files. Checked runner, builder and analyzer checkout blobs and syntax, and runner pin `5dcf241190c20ac961ff2620ab5ad653b1d2283e`.
- The implementer corrects the fetch depth to five in the bilingual field command and links the prior submission and review. No further runner or product-source changes are needed. Documentation synchronization is not a prerequisite for the approved command below.
- This independent confirmation covers Git export, syntax and the field command. Actual driver build, signing, installation, capture, recovery, P01 and delivery-boundary disposition await field evidence.

## Designer field rerun command

```powershell
& {
    $revision = 'a7ee55829019240ed38a9b166e3d98b7da9d3e90'
    $runnerBlob = '5dcf241190c20ac961ff2620ab5ad653b1d2283e'
    $checkout = Join-Path $env:TEMP ('SoundDevice-SH03-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch --depth=5 https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 checkout failed' }
    $runner = Join-Path $checkout 'docs/development/STEP08/Run_SH03_Diagnostic.ps1'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Revision $revision -ExpectedRunnerBlob $runnerBlob
    if ($LASTEXITCODE) { throw "SH03 exit code $LASTEXITCODE. See the run directory." }
}
```
