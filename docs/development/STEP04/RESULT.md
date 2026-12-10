# STEP 04 — Implementation result (source candidate / runtime HOLD)
English | [한국어](RESULT_KO.md)

2026-12-10 KST. [Directive](DIRECTIVE.md) · [STEP03 approved contract](../STEP03/CONTRACT.md) · [Independent review and authorization](../STEP03/REVIEW.md) · [Evidence](EVIDENCE.md) · [Review request](REVIEW_REQUEST.md).

## Identity
- Repository: jjh212/SoundDevice, branch: codex/e02-product-development.
- Intake/independent approval: `be596949562260d6947472737d87f31089c17123`.
- Prior product: `5cc243f9772d5d39210c4c414c0f359550d76cf8`.
- STEP04 implementation candidate: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02).
- Objective: complete lossless, lowest-latency delivery of acquired PCM from P1 to independent consumer P2.

**Status: source candidate registered, partial static self-check completed, Windows build and actual P1/P2 comparison HOLD. No claim of objective completion or request for STEP05 progression.**

## Actual source changes
| Area | Implementation |
|---|---|
| PcmContract.h | Five public v1 IOCTLs, four fixed-size structures, static assertions for every field offset |
| PcmDelivery.h/.cpp | Separate WDF control device, bounded manual RECEIVE queue, pre-mapped MDLs, authorized single handle/epoch/RUN source, GET_CAPS/STATUS/ARM/STOP, state/error/termination/request ownership |
| StreamEngine.h/.cpp, RenderCircuit.cpp | Existing ACX ProcessPacket connection, submission slots/raw sequence/length/EOS/wrap, actual ACX MDL range check, format metadata, protection callback and stream lifetime |
| Device.cpp, Driver.cpp, AudioCodec.inf | Actual ACX device/D0 lifetime, removal of capture circuit/INF exposure, removal of normal-product ETW registration and PCM file-write path |
| SaveData.cpp, two build projects | Reuse R20 ETW provider for actual P1 records/bytes only in explicitly selected synthetic test build; no normal product registration/call |
| consumer/PcmClient.h, PcmReceiver.cpp | Independent Windows SDK consumer: OVERLAPPED/IOCP, length/format/sequence validation, logical-order consumption, actual P2 QPC, terminal completion drain; no default PCM recording/output |
| tools/PcmStep04Test.cpp | Bounded connection test reusing R20 deterministic stimulus, exclusive/event negotiation, ETW session and QPC; full P1/P2 header and native PCM byte comparison, preservation of failures/raw evidence |

Actual Git tree comparison: 9 modified, 6 added, 0 deleted, 334 unchanged files; zero changes outside product/e02. Frozen original, research/experiments, existing license/provenance and prior independent records preserved.

## Contract application and decisions
- Product payload is written from the authorized P1 slot into the pre-mapped user output buffer with one intended copy. No consumer waits, dynamic allocation or file I/O in the RT path. Actual copy count, latency and stability remain unverified.
- Candidate GET_CAPS: 16,384 payload bytes, 8 requests, 131,840 total output bytes, minimum 2 ARM credits. This is a bounded budget accommodating current E02 44.1/48 kHz PCM16 stereo and the successful 72-frame/288-byte reference; actual ACX packets beyond 16 KiB fault. Worst-case alignment spans six 4 KiB output pages per request, or 192 KiB for eight; I/O-manager pre-pinning and WDF overhead are separate. The example consumer uses six credits below the cap to allow completion/reposting races. These are not measured optimal values or claims of all-format support.
- Approved v1 ABI retained. Control path is distinct from product display name. Default ACL SYSTEM/Administrators, no remote/Everyone grant; user request handle/PID/session validation. Authorized ordinary-consumer SID installation policy and actual access remain subject to installation verification.
- Single CDO coupled to actual ACX attach/detach/D0. Multiple devices/sources, D0 loss, protection denial, no credit and invalid submission terminate explicitly. ARM requires actual D0 and no RUN source; the example test prepares the render client before ARM and starts RUN only afterward. No arbitrary change to the existing power policy.
- WDF queue purge runs in a separate PASSIVE work item; completion outside the spin lock. Protection is serialized before user-page writes, and a previously authorized committed completion is awaited before a protection callback returns. Initially unassigned ACX rights retain ordinary-stream semantics; malformed or prohibiting assigned rights fail closed. Actual WDF/ACX protection and races unverified.
- STEP04 supply admission currently accepts event-driven two-packet slots only. One-packet, larger packet and additional-format compatibility are separately unsupported/unverified for STEP06/08 actual confirmation. No forced shared mode, 64-frame search, DSP or physical output.
- Record P1 acquisition QPC and P2 successful-completion-observation QPC. Do not substitute synthetic ETW test overhead for final product latency; performance evaluation belongs to STEP05.

## Self-check
- Independent natural-layout arithmetic on the actual public ABI blob: 4/4 sizes, 50/50 offsets, 5/5 CTL_CODE values (59/59).
- Same blob compiled and executed on x86_64 Linux g++ 14.2.0 C++17: sizes 16/48/96/104; included size/offset static assertions passed. Not a substitute for Windows WDK/MSVC compilation.
- No actual SYS/INF/CAT, Windows consumer EXE, P1/P2 raw runtime data or measured results. No new driver installed or security settings altered in the environment without WDK/ACX runtime.
- D-STEP02-01/02/03 are source remediation candidates only and remain OPEN until independent review and runtime confirmation. Prior STEP01 OPEN remains. No invented runtime failure or success.

**Actual receipt, full sequence 100% match, zero altered/missing/duplicate/reordered frames and normal stream control remain HOLD.** [Review request](REVIEW_REQUEST.md) identifies missing evidence.
