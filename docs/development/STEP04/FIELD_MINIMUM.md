# STEP04 — Approved naming application and minimum test preparation result
English | [한국어](FIELD_MINIMUM_KO.md)

2026-12-10 KST. [Naming directive](NAMING.md) · [Minimum test scope](FIELD_SCOPE.md) · [Independent recheck](RECHECK.md) · [Recheck request](FIELD_RECHECK_REQUEST.md).

**Source application and execution preparation complete. Actual Windows build, installation, displays and P1/P2 measurements HOLD. Do not execute before reviewer authorization. The prior dual-build command remains disapproved and must not be used.**

## Fixed identity and changes
- Repository jjh212/SoundDevice, branch codex/e02-product-development, intake `0754e875c447d1fe475633b65c690dd4c87846f4`, prior reviewed product `05867ec1651afa35396be3f29621fb06ccf02fd5`.
- Naming product: [`519c78c05c3fd7150df8f7b303c9487e4e9e4275`](https://github.com/jjh212/SoundDevice/commit/519c78c05c3fd7150df8f7b303c9487e4e9e4275).
- Minimum execution script: [`8efcf18130942add0a6cbbc9665539b5ea0d88fd`](https://github.com/jjh212/SoundDevice/blob/8efcf18130942add0a6cbbc9665539b5ea0d88fd/docs/development/STEP04/Run_STEP04_Field.ps1), blob `fde5628c1e50bd0513f9b4f42191de6f4b7bbef1`.
- Objective: lossless lowest-latency PCM delivery from P1 acquisition to independent P2 consumer. No naming-only build; no premature STEP09 final integrated build/package.

| Display target | Previous value | Amended value |
|---|---|---|
| INF ProviderName | VS_Microsoft | DSDPCM |
| INF StdMfg | AudioCodec Device | DSDPCM |
| INF DeviceDesc | AudioCodec Device | DSDPCM (Sound-Device) |
| INF service DisplayName | DeviceDesc reference | Sound-Device (separate DriverDisplayName reference) |
| Render FriendlyName | AudioCodec Speaker | DSDPCM (Sound-Device) |
| Installation disk description | AudioCodec Installation Disk | DSDPCM Sound Device Installation Disk |
| SYS FileDescription | Audio Codec Acx Sample Driver | Sound-Device |
| SYS CompanyName/ProductName | SDK defaults (prior actual binary unverified) | DSDPCM / DSDPCM Sound Device |

Only AudioCodec.inf, Resources.rc and PcmStep04Test.cpp changed. Preserve internal ROOT\AudioCodec, AudioCodec service and AudioCodec.sys/.inf/.cat, Speaker0, interface GUIDs, public ABI, PCM delivery, signing certificate, license/attribution and frozen research. The tester first identifies the actual connected-filter adapter InstanceId, then checks the approved name substring. EndpointIdentity.txt records actual display before case folding. Allow and record OS-added prefixes/suffixes. Existing code from the PCM comparison function through program termination is string-identical.

## Actual self-check
Untruncated Git tree path/blob/mode comparison of intake tree `9efc1cfa5fa929e3885386034a47b92e7657ccbc` and amended tree `1cad2aac242992e5b5004fd2d4a3422ef39f29f8`: 3 modified, 371 identical, 0 added/deleted. PcmDelivery.cpp and PcmContract.h blobs identical.
Static string/region checks on actual stored blobs 13/13: INF approved names/internal identifiers, RC names/internal filenames, adapter-first identity, unchanged comparison and following code, single MSBuild call path, single extraction, three cache reuse paths, single trial invocation, same-run naming check order, recovery identity, fixed product SHA. Not compilation, PowerShell parsing/execution, installation, display or measurements.

## Minimum build and reuse
- Only one synthetic test Release x64 (`SdpcmSyntheticTrace=true`) driver target. Existing MSBuild /t:Build, /nr:false, WDK 10.0.28000.0. No separate normal product build, second source tree, Clean/Rebuild or naming-only build. Prepare only PcmReceiver.exe and PcmStep04Test.exe from same pinned source.
- Persistent STEP04_SyntheticCache_* under SoundDeviceLab. Identity key includes fixed source SHA, configuration, WDK version, VS path/VC version, MSBuild/cl/link hashes. Single source archive, actual product/e02 blob checks, cache lease, source-ready marker. Reuse existing driver SYS/INF and user EXEs only for matching identity and manifest/SHA256. Incomplete builds retain intermediates for /t:Build. Abort on corrupt/mismatched cache instead of arbitrary deletion/rebuild. One initial test build is unavoidable without matching cache. Do not reuse R20 research or pre-naming SHA binaries as the new product.
- Cache is local build evidence, not external trusted build attestation. Key identifies selected tools and versions, not a complete hash of every WDK/environment file. Preserve original build-log paths/manifests, outputs and build path for later reuse of identical test binaries.
- Only Field mode uses existing approved test signing and CAT generation. Reuse valid signed outputs for identical SYS/INF/config/signing tools/certificate if hashes match, without signing/catalog regeneration. One signature/catalog membership verification set on actual install package. Pre-verify recovery package and recheck hashes before recovery. No repeated final distribution packaging/verification.

## Single field command (after reviewer approval)
Existing isolated host, recovery procedure, lab signing/trust and other audio sources stopped. Do not assume actual R20 installation. Require exactly one ROOT\AudioCodec, Running AudioCodec service, current SYS/published INF matching approved rollback package, valid SYS/CAT signatures and membership. Default recovery path existing SoundDeviceLab\E01_E02_1ms_20261210-035959\E02, R20 SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. Use -RollbackPackage for the same package at another path. Stop without changes if current installation differs or approved recovery cannot be verified. No automatic new-device install. No security/boot/trust/power/default-output changes.

Reviewer provides this single administrator PowerShell invocation after approval. Confirmation switches do not substitute for real prerequisite checks. No separate preliminary build. Default Build mode is optional build-only with no signing, installation or measurements.

```powershell
& {
    $rev = '8efcf18130942add0a6cbbc9665539b5ea0d88fd'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne 'fde5628c1e50bd0513f9b4f42191de6f4b7bbef1') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

## Execution, abort, recovery and evidence
1. Preflight recovery/current installation identity → pinned source/cache → necessary single incremental test build or reuse matching artifacts → test signing/CAT only if needed.
2. Recheck prior installation and save Recovery.json → approved existing devcon update on same adapter → verify SYS/INF and PnP/service file identity. Installed file hash, not loaded-memory attestation.
3. On that same installation record DeviceDesc/PnP FriendlyName/manufacturer/provider/service DisplayName and SYS version metadata in InstalledDisplayNames.json and check approved names. Tester checks adapter binding and actual render endpoint name. Mismatch aborts, preserves evidence and restores.
4. One existing 48kHz PCM16 stereo 72-frame three-second synthetic normal input/control and full P1/P2 raw comparison. No automatic retry. No premature STEP05 performance, STEP06 formats, STEP07 power/cancel races/duration/load/transitions, STEP08 apps or STEP09 final build. Retain prior OPEN/HOLD.
5. On success/failure finally recheck original R20 SYS/INF/CAT hashes and attempt recovery on same adapter. Original package unmodified. Skip redundant update if already restored. Record recovered file identity and actual device/service names. Adapter mismatch, recovery failure or reboot requirement HOLD. No forced removal/reboot or automatic retention of installed test product. Recovery assumes functioning OS; not guaranteed across system failure. No automatic deletion of newly staged package.
6. RESULT_FOLDER, EVIDENCE_ZIP and SHA256. Context.json, SourceBlobs.csv, BuildIdentity.json (cache/artifact manifests/reuse decisions), actual build/signing logs, Synthetic SYS/INF/CAT, UserTools EXEs, installation/recovery identity, InstalledDisplayNames.json, Recovery.json, Measurement/P1.etl, P2.bin, TerminalStatus.bin, Submissions.csv, P2_observations.csv, EndpointIdentity.txt, Context.txt, Results.txt/Failure.txt, RunStatus.json, FileHashes.csv. Do not claim uncreated files. Refer to previous successful build logs in original folders; cache intermediates outside ZIP. Preserve originals/HOLD if ZIP fails. Share privately with reviewer because paths and test packages may be private.

**No Windows/PowerShell environment; execution, syntax parsing, build, installation, recovery and actual names unverified.** Register source application, static comparisons and preparation only. Retain actual unverified status for D-STEP04-01/02/03 and prior STEP01/02 items. STEP09 final package/document consistency and STEP10 actual release display verification remain scheduled. No STEP05 approval request.
