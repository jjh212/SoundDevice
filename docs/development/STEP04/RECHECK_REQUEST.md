# STEP04 — Independent recheck request for assigned remediation candidates
English | [한국어](RECHECK_REQUEST_KO.md)

2026-12-10 KST. Repository jjh212/SoundDevice, branch codex/e02-product-development.

- Independent review intake HEAD: `da64a51050a5aaa0e66dd6d15d4dd28828ad6b36`
- Fixed amended product: [`05867ec1651afa35396be3f29621fb06ccf02fd5`](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5)
- Pinned preparation commit: [`784b4f8541a449aeff8dd31f02d643cd18468e1d`](https://github.com/jjh212/SoundDevice/commit/784b4f8541a449aeff8dd31f02d643cd18468e1d)
- [Continuation directive](CONTINUE.md) · [Remediation result](CONTINUE_RESULT.md) · [Self-check](CONTINUE_EVIDENCE.md) · **[Single execution preparation](FIELD_RUN.md)**

**Source remediation candidates and build/runtime preparation registered. No actual Windows evidence. Overall HOLD retained.**

Reviewer directly confirms minimal changes for D-STEP04-02: actual D0 loss terminates OPEN and prevents reuse of prior epoch; D-STEP04-03: drain reservation→synchronous purge/start→registration/inFlight/queue settlement→terminal publication and prevention of STOP event reuse race. Confirm preservation of ABI, normal R20 path, P1/P2 comparison and prior assigned remediation.

For D-STEP04-01, first review the pinned identity/build/install/recovery/raw evidence procedure in [integrated command](FIELD_RUN.md). Authorize Field execution only with approved isolated environment and verified existing R20 installation identity. Reviewer consolidates necessary field action into one invocation for the designer. Implementer does not claim authorization, execution or measurements on their behalf.

No request for STEP04 completion approval until actual normal 72-frame delivery/control, full P1/P2 100% match with zero alteration/missing/duplicate/reordering and necessary direct safety checks. Retain D-STEP02-01/02/03 and STEP01 OPEN. Only reviewer decides defect closure/progression. No STEP05 start.
