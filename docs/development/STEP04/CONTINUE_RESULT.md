# STEP04 — Continuation implementation result
English | [한국어](CONTINUE_RESULT_KO.md)

2026-12-10 KST. [Independent HOLD](REVIEW.md) · [Continuation directive](CONTINUE.md) · [Evidence](CONTINUE_EVIDENCE.md) · [Integrated field preparation](FIELD_RUN.md) · [Recheck request](RECHECK_REQUEST.md).

- Repository: jjh212/SoundDevice, branch: codex/e02-product-development.
- Intake/independent review HEAD: `da64a51050a5aaa0e66dd6d15d4dd28828ad6b36`.
- Prior product: `8be6e8fa9f1d207958ee165fccac5e8acff19c70`.
- Fixed amended product: [`05867ec1651afa35396be3f29621fb06ccf02fd5`](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5).
- Pinned execution preparation script commit: [`784b4f8541a449aeff8dd31f02d643cd18468e1d`](https://github.com/jjh212/SoundDevice/commit/784b4f8541a449aeff8dd31f02d643cd18468e1d).
- Objective: complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2.

**Source remediation candidates and build/runtime preparation registered. Overall HOLD retained.**

| Assigned item | Remediation and state |
|---|---|
| D-STEP04-02 | On actual D0→non-D0 transition terminate OPEN/ARMED/RUNNING as FAULT. Preserve first terminal reason and existing power policy. Source candidate; OPEN until independent/runtime confirmation |
| D-STEP04-03 | Gate terminal publication from drain reservation through purge/start completion. Retain independent registration, driver-owned completion return and queue-count conditions. Prevent event/epoch reuse until STOP completion. Source candidate; actual races unverified HOLD |
| D-STEP04-01 | Prepared pinned normal/synthetic Release x64 builds, independent consumer and existing test build, exact target identity, approved existing signer/recovery procedure, single invocation and raw artifact collection. Windows execution not performed, HOLD |

## Minimal changes
- Common/PcmDelivery.cpp: `PcmDevicePower` reads prior D0 state and calls `Terminate` on actual loss. The existing termination guard covers OPEN and preserves DRAINING/terminal states. Initial offline or duplicate exit is not a new loss. D0 return does not revert a terminated epoch.
- Replace `drainInProgress` with `drainPending`. Set under gLock before enqueue and clear only after `WdfIoQueuePurgeSynchronously` and `WdfIoQueueStart` in the PASSIVE worker. FinishIfDrained requires cleared drainPending, registrations, driver-owned inFlight and queue count before terminal publication. No RT wait added.
- `stopWaiters` remains held from start of STOP wait until request completion returns. FileCreate permits a new session only without drainPending, registrations, inFlight and stopWaiters. A new epoch cannot reset the previous STOP notification event prematurely. No old-epoch queue operations follow the worker's final lock release. Actual WDF races remain unverified.
- tools/PcmStep04Test.cpp: reuse existing E03 connected-filter/adapter identity approach. Follow actual IDeviceTopology connection and require PKEY_Device_InstanceId to match the specified adapter ID in addition to friendly name. Add EndpointIdentity.txt evidence. Preserve existing normal 72-frame stimulus, comparison function and completion gate.
- Product-source comparison: 2 modified, 0 added/deleted, 357 identical files overall; no non-product changes. Public contract blob and existing acquisition/format/consumer sources retained.
- No modification of frozen research/experiments or reviewer report. Keep D-STEP02-01/02/03 and prior STEP01 OPEN.

## Limitations
No Windows WDK/MSVC/PowerShell execution environment; no actual compilation or script execution. Seven static conditions and Git tree checks do not establish real kernel behavior, STOP race safety, D0 loss behavior, P1/P2 measurements, 100% equality or minimum latency. The field procedure supports only the exactly verified existing R20 installation; otherwise it stops without updating. Prior-package recovery is attempted and checked by hash on a functioning OS, not guaranteed across a system crash or a reboot requirement.

Provide the independent reviewer with the [recheck request](RECHECK_REQUEST.md) and [single execution procedure](FIELD_RUN.md). No STEP05 progression request.
