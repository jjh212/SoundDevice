# STEP04 — Actual compilation remediation candidate and independent recheck request
English | [한국어](BUILD_FIX_RESULT_KO.md)

2026-12-10 KST. [Directive](BUILD_FIX.md). Intake `5fcf8486451c3534b70e32f2fbe18d2f1f4c82df`, prior product `519c78c05c3fd7150df8f7b303c9487e4e9e4275`.

**Objective: resolve eight actual compiler errors and 30 related warnings. Source candidate registered; actual resolution HOLD until rebuild.**

- Amended product [`73266da35bff3eb7caa43dc8e16f58c2a69b961a`](https://github.com/jjh212/SoundDevice/commit/73266da35bff3eb7caa43dc8e16f58c2a69b961a)
- Revised execution script [`c0efee4aa18f1ab649909d186e6a221f8e39efea`](https://github.com/jjh212/SoundDevice/blob/c0efee4aa18f1ab649909d186e6a221f8e39efea/docs/development/STEP04/Run_STEP04_Field.ps1), blob `626671355bba9f6860ceb81315f9d6208c87e6db`.
- Field run 195236_19ffd2e3: reviewer directive records MSBuild 6.72 s, eight errors/30 warnings, no installation/measurement. Implementer does not claim to recreate the actual log or measure independently.

## D-STEP04-05 — VC/kernel CRT conflict
Unconditional stdint.h/stddef.h in PcmContract.h provides a direct path to VC user CRT headers after WDK kernel headers. Use MSVC /kernel's _KERNEL_MODE branch to exclude both in kernel units. Add namespace-local fixed-width unsigned fundamental types and width static_assert; preserve standard headers/types in the user branch. Unknown retains the maximum 64-bit value (~uint64_t{0}). Use MSVC __builtin_offsetof for kernel offset checks and original offsetof for user. Preserve sizes 16/48/96/104, all 50 offset assertions, states/reasons, five IOCTL values and structure field order. Explicitly qualify only three uint64_t uses in PcmDelivery.cpp with the kernel namespace. No global /WX, warning policy or installed SDK changes.

## D-STEP04-06 — FLOAT identifiers
Replace direct references to the undeclared WAVE_FORMAT_IEEE_FLOAT / KSDATAFORMAT_SUBTYPE_IEEE_FLOAT in StreamEngine.cpp with registered WAVE tag 0x0003 and the identical standard GUID generated via ksmedia.h's DEFINE_WAVEFORMATEX_GUID. Retain encoding=3 for both plain WAVE and WAVEFORMATEXTENSIBLE branches, PCM recognition and all code from formatValid onward. Preserve existing FLOAT32/64 validation; no expanded format support or measured claim.

## Self-check
- Untruncated tree comparison: `8f2194daf858b995b5a65db692c83bc32a37641b` → `e78cd0b104c883b04181fbc8ad92b47b0584ed6e`. Three product sources modified, 381 other files identical, no additions/deletions. All 44 product/e02 files mode 100644.
- Changed blobs: Shared/PcmContract.h `4635c4f17110a094595bc2a0a93dab2aa759f5d4`; Common/PcmDelivery.cpp `f115184081027026c4aaabf586ed11a5b08df07c`; Common/StreamEngine.cpp `7e694ac6b8298743a28ed82e613e24ba7bddd0f9`.
- 18/18 static checks: kernel CRT separation, integer widths, ABI structures/sizes/50 offsets/constants, Unknown, kernel offset, FLOAT GUID/plain tag, validation, delivery unchanged except qualification, existing install/run/recovery region unchanged, source pin, prior cache, raw bytes restore, 44-file verification, revision-specific manifests, single build. Subsequently make only File.Replace null-string passing explicit in script. Not Windows compilation or actual diagnostic resolution.
- Preserve INF, RC, names, tester/full P1/P2 comparison gate, existing product functionality, license, signing boundary and frozen research.
- References checked 2026-12-10: [MSVC /kernel](https://learn.microsoft.com/en-us/cpp/build/reference/kernel-create-kernel-mode-binary?view=msvc-170) (_KERNEL_MODE); [MSVC C++ conformance improvements](https://learn.microsoft.com/en-us/cpp/overview/cpp-conformance-improvements-2017?view=msvc-170) (__builtin_offsetof); [wave tag/GUID mapping](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/converting-between-format-tags-and-subformat-guids); [WAVEFORMATEXTENSIBLE](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-waveformatextensible). Actual WDK 28000/VC 14.51 headers and compilation require field confirmation.

## Incremental build preparation
Retain the prior cache path for matching tool identity from the failed field run. Update fixed SHA, reuse existing Git object store, fetch amended commit only if absent. Check each exact Git blob and restore only mismatches/missing files via binary cat-file stdout, verify temporary-file hash, then verify all 44/44 before updating marker. Retain timestamps of matching files and intermediates. Carry prior D-STEP04-04 recovery method into script (no new field validation). Current-revision-specific manifests/user tools/signed package directories prevent accepting old revision artifacts as new. Preserve /t:Build single synthetic test and previous installation/test/recovery path. Use only matching cache identity; do not delete existing cache/intermediates wholesale. Not comprehensive toolchain integrity attestation.

## Reviewer restart command (designer/reviewer execute)
Retain [FIELD_MINIMUM](FIELD_MINIMUM.md) approved isolated host, original R20 rollback, signing and device identity prerequisites. Supersede old source-SHA command with this correction. Reviewer reviews and approves the revised script before a single field invocation.

```powershell
& {
    $rev = 'c0efee4aa18f1ab649909d186e6a221f8e39efea'
    $p = Join-Path $env:TEMP ('Run_STEP04_Field_' + $rev + '.ps1')
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p -ErrorAction Stop
    $actual = & git hash-object --no-filters $p
    if ($LASTEXITCODE -ne 0 -or "$actual".Trim() -ne '626671355bba9f6860ceb81315f9d6208c87e6db') { throw 'Script identity mismatch' }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
}
```

Implementer did not perform actual build, installation, execution or PowerShell syntax test. Reviewer confirms resolution of eight errors/30 warnings and subsequent required P1/P2 test. D-STEP04-05/06 remediation candidates OPEN, D-STEP04-04 reusable procedure validation OPEN, prior D-STEP04-01/02/03 and other OPEN/HOLD retained. No STEP05 start; STEP09 final integrated build retained.
