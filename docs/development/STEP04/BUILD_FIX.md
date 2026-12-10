# STEP04 — Actual compilation defect correction directive
English | [한국어](BUILD_FIX_KO.md)

2026-12-10. Product 519c78c05c3fd7150df8f7b303c9487e4e9e4275. Field run 195236_19ffd2e3. ZIP SHA256 A5D96005538FD8F7BDB7BC5C2BDF46D539A93BCAEC9F20AC1B277605F4405BAF; manifest 15/15 match. SOURCE_RESTORED=43, SOURCE_VERIFIED=44/44, SourceBlobs.csv 44 entries. D-STEP04-04 field source recovery succeeded; reusable original extraction procedure correction remains separate. SYNTHETIC_BUILD exit 1, MSBuild 6.72 seconds, 30 warnings/8 errors. UpdateAttempted=false, Recovery=NOT_NEEDED. No install/measurement.

## Objective
Correct confirmed compilation defects only for actual Release x64 minimum test build. Preserve product functions, public ABI, PCM comparison and naming.

- D-STEP04-05: SamplesCommon VC 14.51.36231 vcruntime.h/stdint.h conflict with WDK 10.0.28000.0 km/crt/crtdefs.h. C4083/C4005 and six C2220 errors. Confirm actual cause including new PcmContract.h stdint.h include route and correct kernel/user header compatibility. No global /WX disabling, warning suppression or changes to installed SDK/VC files.
- D-STEP04-06: StreamEngine.cpp lines 717/720 C2065 undeclared KSDATAFORMAT_SUBTYPE_IEEE_FLOAT / WAVE_FORMAT_IEEE_FLOAT. Use correct WDK declarations/format identity. No FLOAT removal, PCM restriction or ABI changes.

Reuse successful E02 environment. Pin corrected source/script SHA; submit scope and self-checks. Reuse downloaded sources/intermediates where identity can be verified. Designer and verifier perform actual build/install/run; no arbitrary field execution by implementer. Existing HOLD and next-step restriction remain. Reviewer product modifications zero.
