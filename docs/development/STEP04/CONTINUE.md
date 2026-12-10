# Sound Device — STEP 04 continuation and correction directive
English | [한국어](CONTINUE_KO.md)

## Objective
**Complete lossless, minimum-latency delivery of PCM acquired at P1 to the independent consumer at P2.**
Repository jjh212/SoundDevice, branch codex/e02-product-development. Product intake 8be6e8fa9f1d207958ee165fccac5e8acff19c70, implementer report 3c2b58c02580d9cb01fa2057fcab8a4c44c30018. Verify and inherit HEAD containing this review. [Existing directive](DIRECTIVE.md) · [Approved contract](../STEP03/CONTRACT.md) · [Independent review](REVIEW.md) · [Constitution](../../../AGENTS.md).

## Scope
1. D-STEP04-02: apply approved FAULT/termination/resource cleanup and prohibit previous epoch reuse upon actual D0 loss, including OPEN preposted requests. Preserve normal RUN and existing power policy.
2. D-STEP04-03: establish actual framework cancellation, pending/driver-owned/registration and drain worker termination order; minimally correct to prevent terminal publication, STOP return and new epoch before cleanup. No waits on normal RT path.
3. D-STEP04-01: prepare actual Windows Release x64 WDK/MSVC build and independent receiver/existing PcmStep04Test build from corrected pinned product. Reuse approved build/install/recovery procedures. Minimize designer-required field actions using one integrated execution procedure. First provide reviewer pinned SHA, single execution command, target device/package identity checks, prerequisites, failure stop/recovery and artifact collection. No unapproved installation/system settings/signing changes.
4. Verify actual normal 48kHz PCM16 stereo 72-frame delivery and normal control on an approved isolated host. Reuse synthetic test and preserve complete P1/P2 sequence/metadata/QPC/terminal state/execution errors. Limit partial/zero EOS, wrap, protection, cancellation and power/removal to source contract checks and direct safety checks required for this step; reserve unnecessary broad long-run/load/transition tests for STEP07. Mark unverified items.
5. Preserve specified D-STEP02-01/02/03 remediation, normal product, frozen originals and contract ABI. No new design or later functionality except confirmed direct defects.

## Completion
Actual independent consumer reads PCM; entire P1→P2 sequence matches 100%, zero modifications/missing/duplicates/reordering, normal stream control, approved contract and assigned remediation satisfied. No PASS without actual Windows build/runtime/raw evidence and package identity. Unverified items HOLD; do not regenerate missing historical originals. Register implementer results/evidence/residual issues in Korean and English on GitHub and request independent review. Only reviewer authorizes STEP05.
