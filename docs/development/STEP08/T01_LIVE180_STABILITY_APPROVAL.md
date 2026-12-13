# STEP08 — T01 integrated experiment design independent review and implementation/field-test approval
[한국어](T01_LIVE180_STABILITY_APPROVAL_KO.md)

2026-12-13 KST. Intake HEAD c07b1e0d752efa45f35a13e0f3536f9317015b90, [submitted design](T01_LIVE180_STABILITY_PLAN.md). [STEP08 fixed directive](START_T01_DIRECTIVE.md).

## Decision
Design conforms. Approve implementation of the submitted integrated observer and single field experiment. No additional preliminary approval or new numerical gate. This is design approval, not actual product or tester implementation/field PASS.

## Scope
- Implement untimed preparation, independent 180s observation, ESC partial retention, free playback/stop/resume and bit-depth/sample-rate changes, continued observation after capture failures and safe automatic reconnection as proposed.
- Integrate per-transition P1/P2 stop/start/gap/reconnection timing, P01–P06 and pop/tick candidates and attribution in the same test as proposed. Distinguish normal source stop/transition from product failures; retain uncaptured intervals and failure history. Mark actual STOP/START or notification timing unmeasured where evidence is insufficient.
- Reuse successful P01 algorithm and current signed candidate first. Separate observer independent timing/failure continuation/storage stabilization from product B31 defect. Only minimal necessary product changes after actual diagnosis; confirm regression of existing exclusive path. Observer improvement alone cannot establish product PASS.
- Record and investigate observed shared 480f (10ms) versus 68f design reference. No forced OS negotiation or PCM conversion. Cause of prior 32/48 failure remains unresolved; no forced reproduction sequence.
- Only P01 and compatibility are mandatory acceptance gates; P02–P06, transition timing and pop/tick candidates are measurements. Confirmed Device-attributable digital defects fail existing P01/compatibility. Preserve non-audio Review, local raw audio and safety/recovery rules.

## Review limitations
Directly reviewed submitted design text. Intake measurement values and archive checks are implementer-reported; original ZIP and ETL were not independently reverified in this review. No new source implementation or field behavior verified. After implementation register bilingual GitHub report with actual results and failure/recovery evidence, and request verification with title and pinned link. Retain existing T02–T08 authorized scope.
