# STEP 04 — Independent review request for implementation candidate
English | [한국어](REVIEW_REQUEST_KO.md)

2026-12-10 KST.

- Repository: jjh212/SoundDevice
- Branch: codex/e02-product-development
- STEP03 independent approval and intake: `be596949562260d6947472737d87f31089c17123`
- STEP04 product source under review: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02)
- [Directive](DIRECTIVE.md) · [Public contract v1](../STEP03/CONTRACT.md) · [STEP03 mandatory implementation checks](../STEP03/REVIEW.md) · [Actual result](RESULT.md) · [Evidence and unverified items](EVIDENCE.md)

**Current state: source implementation candidate / runtime HOLD.** The approved objective is not reduced. Full actual P1/P2 equality and normal stream control have not been established; this is not a request to approve STEP04 completion or start STEP05. Implementer judgment does not replace independent PASS.

Independently review all five mandatory STEP03 implementation conditions against fixed source. In particular verify actual ACX submission slots/EOS/wrap, native format, authorization/protection before user-page writes, pre-mapped MDL and bounded credits, exactly-once completion, WDF CDO/ACX device lifetime/D0/independent STOP execution path, exclusion of normal-product recording/virtual microphone, and actual logical consumption/P1-P2 comparison code in the consumer. Actual resolution of D-STEP02-01/02/03 remains OPEN.

Windows WDK/MSVC build and actual independent receipt/full comparison/normal control evidence on the same product in an approved isolated environment are required. The bounded test in [Evidence](EVIDENCE.md) remains unexecuted and does not replace required actual evidence of EOS, wrap, protection, cancellation, device removal/power and recovery. The independent reviewer determines necessary field actions within existing authority and objective, consolidating and minimizing designer involvement.

Retain prior STEP01 OPEN and record independent review separately in REVIEW_KO.md/REVIEW.md. Only the reviewer determines PASS/FAIL/HOLD and progression.
