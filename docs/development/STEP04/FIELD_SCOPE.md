# STEP04 — Minimum test build and execution scope correction
English | [한국어](FIELD_SCOPE_KO.md)

## Objective
Complete lossless, minimum-latency delivery of PCM acquired at P1 to the independent consumer at P2.

Repository jjh212/SoundDevice, branch codex/e02-product-development. Pinned product 05867ec1651afa35396be3f29621fb06ccf02fd5, previous field preparation 784b4f8541a449aeff8dd31f02d643cd18468e1d, report HEAD 9efe439aedff0b6b737addf6cacb9b6d07250711. Inherit HEAD containing this directive. [Independent recheck](RECHECK.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md). This directive limits the build scope of CONTINUE.md.

## Assigned actions
1. Remove separate normal-product full build and second source checkout from Run_STEP04_Field.ps1. Prepare only one synthetic test Release x64 driver, actual receiver and existing P1/P2 comparison tool from pinned product. Reuse approved build environment, incremental build and existing artifacts where source identity/configuration match. Full rebuild only when unavoidable. No unnecessary final packaging/signing/catalog verification repetitions; retain test-install signing/catalog and identity checks necessary for safety.
2. Preserve corrected product, approved contract and comparison gate. Limit product changes to directly necessary defects and record them. Required execution here remains normal 72 frames @48kHz PCM16 stereo, three-second synthetic connection and normal control only. Preserve entire P1/P2 sequence/metadata/PCM and status originals in one run. Track power/cancellation races and sustained/load/transition verification OPEN for necessary STEP07 runtime checks (resolve direct safety blockers first). No premature STEP05 performance, STEP06 formats, STEP08 apps or STEP09 final build/package work.
3. Do not assume actual host installation identity. Within the field command verify target device, current installed identity and recovery package; stop without changes if no matching approved recovery path. No security/boot/trust/power changes. Retain approved isolated host, existing signer and recovery boundaries. No unverified host changes or guarantee of automatic recovery.
4. Prepare one field command for test build, necessary installation, normal connection test, raw evidence collection and safe restoration. Exclude unnecessary normal product build, redundant hashes/logs and formalistic artifacts while preserving source/package identity, essential safety and originals. Preserve artifact identities and build paths for maximum binary reuse in subsequent STEPs. Do not automatically leave test product installed on host.
5. Register revised script's pinned SHA, single command, change scope, unverified items and stop/recovery conditions in Korean/English GitHub documents; request reviewer recheck. Neither old nor revised Field command may execute before reviewer authorization. No separate designer prebuild or repeated commands.

## Completion
Actual independent receipt, full P1/P2 100% match, zero modification/missing/duplicate/reorder, normal control. No unexecuted PASS. Only independent reviewer authorizes STEP05. Final integrated product build and test distribution packaging belong to STEP09.
