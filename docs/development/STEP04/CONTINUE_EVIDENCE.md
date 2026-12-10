# STEP04 — Continuation self-check and evidence
English | [한국어](CONTINUE_EVIDENCE_KO.md)

2026-12-10 KST. [Amended product](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5) · [Integrated procedure](FIELD_RUN.md).

## Actual checks
- Bidirectional path/blob/mode comparison of untruncated intake tree `ec78aa321f7978233c4c0a3914108feacc9e894a` and amended product tree `ec0aa37f552c952551f935fac18a916cb2b062ac`: 2 modified, remaining 357 identical, 0 added/deleted, zero changes outside product.
- Changed blobs: PcmDelivery.cpp `deb5a17c12dfed6f04ae06827aca206780ef218a`, PcmStep04Test.cpp `e1f38e410834d15215eea62156211ac61db290e6`.
- Public ABI PcmContract.h blob `4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5` identical. Reuse prior independent static 59/59 without claiming a repeated test.
- String/region comparisons on actual registered blobs, 7/7: (1) actual D0 transition condition, (2) terminal gate with drainPending/registration/inFlight/queue conditions, (3) latch before enqueue, (4) purge→start→latch clear order, (5) new epoch blocked by STOP waiters, (6) compare function byte-string unchanged, (7) connected adapter ID matching condition. Static presence/order checks only, not runtime evidence.

## Termination-path references
Microsoft Learn consulted on 2026-12-10:
- [WdfIoQueuePurgeSynchronously](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuepurgesynchronously): PASSIVE return after unprocessed and driver-owned requests complete or cancel. Queue count alone does not substitute for this.
- [WdfIoQueueStart](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuestart): resume request acceptance/delivery following purge. Separate state gate blocks old epoch acceptance.
- [WdfWorkItemFlush](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfworkitem/nf-wdfworkitem-wdfworkitemflush): waits for queued/running work item completion. Existing passive device-detach flush preserved.

Reviewed order: Terminate sets DRAINING and drainPending under lock→worker synchronously purges/starts→clears latch→publishes terminal only with zero registration/inFlight/queue count. In-progress registration does not forward to the queue in DRAINING; retains inFlight until completion returns. A new FileCreate cannot reset the STOP event while a waiter remains. Actual WDF callback race behavior still requires independent Windows confirmation.

## Not executed
- Windows WDK/MSVC build, PowerShell syntax/runtime confirmation, driver packages and consumer EXE creation/hashes: HOLD.
- Actual D0 loss in OPEN, cancellation/STOP/new epoch races: HOLD. No new measured FAIL/PASS.
- Actual normal 72-frame PCM delivery/control and full P1/P2 raw evidence: HOLD.
- [Integrated procedure](FIELD_RUN.md) is source preparation, not a new Windows measurement or repetition of prior R20 success.
