# STEP04 — Independent remediation recheck and build scope correction
English | [한국어](RECHECK_KO.md)

2026-12-10 KST. Intake da64a51050a5aaa0e66dd6d15d4dd28828ad6b36, corrected product 05867ec1651afa35396be3f29621fb06ccf02fd5, field preparation 784b4f8541a449aeff8dd31f02d643cd18468e1d, report HEAD 9efe439aedff0b6b737addf6cacb9b6d07250711.

**Assigned source remediation confirmed, overall HOLD. Existing Field procedure not authorized. STEP05 not authorized.**

- Actual non-truncated bidirectional Git tree comparison: PcmDelivery.cpp and PcmStep04Test.cpp modified, 357 unchanged, zero added/deleted, zero non-product changes. Report HEAD product identical. Public ABI and existing acquisition/receiver preserved.
- D-STEP04-02: PcmDelivery.cpp 462–472,109–124. Actual D0 loss (wasOnline && !online) invokes Terminate including OPEN, DRAINING/terminal unchanged. Source remediation acceptable; actual power-transition verification OPEN.
- D-STEP04-03: PcmDelivery.cpp 86–155,166–190,317–344. drainPending set before enqueue, cleared after synchronous purge/start; terminal publication also gated by registration/inFlight/queue. stopWaiters prevents event reuse through STOP completion return. Source remediation acceptable; actual WDF race verification HOLD.
- PcmStep04Test.cpp 160–231,342–358 adds connected adapter identity via IDeviceTopology. Existing compare function byte-identical. Normal 72-frame gate preserved. Windows compile/runtime unverified.
- D-STEP04-01 HOLD: no actual P1/P2 originals or build/runtime. Prior STEP01/02 OPEN retained.

## Schedule and cost correction
Directly rechecked [schedule](../../E02_DEVELOPMENT_SCHEDULE.md), [STEP04 directive](DIRECTIVE.md), [STEP09 directive](../STEP09/DIRECTIVE.md), [constitution](../../../AGENTS.md). Minimum test build needed for actual STEP04 receipt/full comparison is permitted; final integrated product build/packaging belongs to STEP09. Correct previous reviewer CONTINUE's insufficient restriction of dual normal/synthetic builds.
Run_STEP04_Field.ps1 separately builds Normal and Synthetic with two checkouts, excessive for this objective. Preserve prior preparation but do not authorize its command. Reduce to one test build/run per [scope correction](FIELD_SCOPE.md). Actual host installed identity unverified; do not assume R20 matches. No product source changes, build, installation or runtime by reviewer.
