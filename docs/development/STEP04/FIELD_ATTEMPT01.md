# STEP04 — Field attempt 01 interruption and remediation
English | [한국어](FIELD_ATTEMPT01_KO.md)

2026-12-10 KST. Product 519c78c05c3fd7150df8f7b303c9487e4e9e4275, script blob fde5628c1e50bd0513f9b4f42191de6f4b7bbef1. Designer field run 194856_f30fc904. Reviewer received private ZIP SHA256 EF514B310785D7CCDD837AC7F7C2DAC5C385670C65976FD19A3FDEEA30B515C1; internal manifest 14/14 sizes and SHA256 match; script blob matches. Originals potentially containing personal data not published.

**HOLD / SOURCE interruption / no build, install or test.** RunStatus: ExitCode=2, UpdateAttempted=false, Recovery=NOT_NEEDED, BuildDecision=NOT_REACHED. Existing ROOT\\MEDIA\\0002 AudioCodec Running; SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C and published INF match recovery package. Recovery signature/catalog logs successful.

D-STEP04-04 (field procedure defect): raw blob mismatch for product/e02/Directory.Build.props following git archive/Expand-Archive. Expected blob 7687e392c1f72c2c94fc8edf59ebb6470cdfdddb. Actual extracted bytes not received; precise cause, including possible line-ending conversion, unconfirmed. Script safely stopped on identity mismatch, but incomplete source cache prevents an unchanged standalone retry.

Reviewer action: verify every product/e02 blob from existing exact FETCH_HEAD; restore only mismatched/missing files with binary stdout of git cat-file blob. Write SourceReady marker only after every blob matches. Recheck pinned script blob and syntax, then resume same Field procedure. Do not weaken identity checks. No product Git changes, full cache deletion, repeated download or premature driver replacement. Preserve failed-run originals. Actual remediation unverified; D-STEP04-04 OPEN and prior HOLD retained.
