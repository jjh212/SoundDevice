# STEP 04 — Independent source review and continuation verdict
English | [한국어](REVIEW_KO.md)

2026-12-10 KST. Intake be596949562260d6947472737d87f31089c17123, product 8be6e8fa9f1d207958ee165fccac5e8acff19c70, implementer report 3c2b58c02580d9cb01fa2057fcab8a4c44c30018. [Contract](../STEP03/CONTRACT.md) · [Authorization](../STEP03/REVIEW.md) · [Result](RESULT.md) · [Evidence](EVIDENCE.md).

**Overall HOLD. STEP04 incomplete; STEP05 not authorized.** Static public ABI PASS; actual product delivery source exists. One source contract defect and one additional termination-race check. Windows build/runtime delivery/control unverified. No new measured FAIL/PASS.

## Direct checks
- Non-truncated bidirectional Git tree path/blob/mode comparison: 9 product files modified, 6 added, 0 deleted, 334 unchanged overall (29 product), no changes outside product. Subsequent report commit changes documents only. Frozen research originals preserved.
- Independently calculated fixed-width layout of PcmContract.h blob 4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5: sizes 16/48/96/104 (4/4), offsets 50/50, CTL_CODE 5/5 = 59/59. Linux compilation is implementer evidence, not independent Windows build.
- Common/StreamEngine.cpp 697–856, RenderCircuit.cpp 741–815, PcmDelivery.cpp 554–687: actual negotiated ACX format, slot/submission/EOS length/32-bit wrap and ProcessPacket→PcmPublish, MDL bounds, native payload copy and completion exist. Actual submission order, partial/zero EOS and races unverified.
- PcmDelivery.cpp 212–260,333–399,591–687: CDO, five IOCTLs, default SYSTEM/Administrators ACL, owner handle/PID/session checks, pre-mapped MDL, bounded queue, 16KiB/8 credits/131840B and ARM minimum 2, permission gate before writes, completion outside lock. No consumer waits/PCM allocation on normal path. Actual IRQL, permission/protection races, lifetime, resources and minimum latency unverified. WDF DDI references directly consulted: https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueuepurgesynchronously ; https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/canceling-i-o-requests .
- Device.cpp 191–193,251–252,318–352 and AudioCodec.inf 85–87: render-only registration, candidate removal of Capture exposure. Driver.cpp 29–31,46–47,138–139, StreamEngine.cpp 788–792,852–856: normal product excludes PCM file saving and ETW delivery; synthetic-only trace separated. Actual installation verification at STEP09/10.
- consumer/PcmClient.h 65–144,146–266 and PcmReceiver.cpp 19–47: actual DeviceIoControl/IOCP, completion-observed QPC, ordered consumption and terminal drain. tools/PcmStep04Test.cpp 188–289,308–425: actual P1 ETL/P2 native comparison gate, normal 72-frame synthetic test. Unexecuted; not evidence of EOS/power/cancellation behavior.

## Defects and holds
- D-STEP04-01 remains HOLD: no actual Windows WDK/MSVC build, driver/independent receiver execution, full P1/P2 comparison or normal stream-control evidence.
- D-STEP04-02 source contract mismatch OPEN: PcmDelivery.cpp 74–79,448–455. PcmDevicePower(FALSE) faults only Active (ARMED/RUNNING). An OPEN session with preposted RECEIVE survives D0 loss and can ARM the same epoch after D0 return. Conflicts with approved contract §6 power-loss FAULT/termination/resource release. Minimally correct session termination/request drain for actual power loss including OPEN. No newly observed field failure.
- D-STEP04-03 verification HOLD: PcmDelivery.cpp 85–120,136–153. Terminate schedules drain then immediately invokes FinishIfDrained; if queue count is zero terminal may be published before the drain worker runs. Establish that terminal publication, new epoch and STOP return follow all request cleanup across framework cancellation and scheduled/running drain; minimally correct where required. No observed runtime race failure.
- D-STEP02-01/02/03 source remediation candidates confirmed, final resolution OPEN. Prior STEP01 preservation OPEN remains.

## Decision
Follow [continuation directive](CONTINUE.md): correct contract mismatch, establish termination-race safety, prepare and obtain approved actual execution evidence. No candidate research or premature broad later-step testing. Reviewer did not modify product source, build Windows binaries, install or run the product.
