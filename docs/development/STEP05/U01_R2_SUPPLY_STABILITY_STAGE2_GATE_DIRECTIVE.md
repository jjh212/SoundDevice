# STEP05·06·07 — Supply stability refinement and mandatory Stage 2 gate directive
English | [한국어](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md)

2026-12-12 KST. Designer decision: **Skip Stage 1 no-load testing. Proceed to Stage 3 high-load testing only after passing Stage 2 low-load testing.** The predecessor verifier's instruction to advance despite failed low-load supply stability was inappropriate and is withdrawn. Retain technical and preservation requirements of the [preceding refinement directive](U01_R2_STABILITY_LOW_LOAD_REFINEMENT_DIRECTIVE.md); supersede conflicting progression instructions.

## 1. Objective and intake
Complete accurate, stable, lossless, lowest-latency PCM supply under ordinary low and high loads. Performing tests is not itself the objective.
- Repository jjh212/SoundDevice, branch codex/e02-product-development, intake HEAD 4b9da982d4b3164883d0e1c6bfd83e5ff0da26f7.
- Frozen U01-R2 driver 1cc792f2c234e2e0985143571127f1b17b3d6677; rejected C01/C02 candidate f4aeed9a055d5c8e96be52bdca382d199235f5ce. Preserve originals and failed evidence.
- Reuse tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
- Read [constitution](../../../AGENTS.md), [overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [schedule](../../E02_DEVELOPMENT_SCHEDULE.md), [integrated directive](INTEGRATED_05_07.md), [G01–05 directive](U01_R2_INTEGRATED_SUPPLY_STABILITY_DIRECTIVE.md), [candidate review](U01_R2_INTEGRATED_SUPPLY_STABILITY_CANDIDATE_REVIEW.md), [failed result](U01_R2_STABILITY_LOW_LOAD_RESULT.md), [failure decision and correction](U01_R2_STABILITY_LOW_LOAD_REFINEMENT_DIRECTIVE.md), [Ultra targets](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE.md), [replacement verifier request](U01_R2_STABILITY_NEW_VERIFIER_REVIEW_REQUEST_KO.md).

## 2. Integrated correction scope and requirements
G01 A52: >2T 1→1, max jitter 1.109167→1.277467ms, phase P-P 4.4598→8.956033ms. G02 B05: maintain zero short-screen gaps; preserve prior gap history. G03 A72: B53 recurrence, retain protection and resolve actual delay cause. G04 A52: prior Stage 3 B31 unregistered-generation consumption failure at ~172s; complete normal 180s supply; C-S3-01 rejected, C-S3-02 not applied without in-flight evidence. G05: resolve R2/R6.2 jitter/clock/phase/latency misses; improve A4800 jitter P99 .6403ms. New B12/B25: >2T 2/1, max jitter 1.219965/2.3536ms; resolve regression.
Overall low-load >2T 1→4, B53 0→3, PCM exact100% are implementer-reported figures. Retain withdrawal of direct raw verification claims and access limitations. No C01/C02 causal conclusion from single comparison.

1. Separate C01 (removing extra dispatch after guard satisfaction) and C02 (relative timer correction); selectively refine/revert based on evidence. B25 outside C02 scope. Distinguish P0 pre-ReleaseBuffer, actual registration, notify, timer/wake, lock, debt and P1 intervals. B31 root cause unknown; B01 absence does not prove callback non-invocation.
2. Submit one minimal integrated candidate addressing G01–05+B12/B25. Preserve successful R5.2 technology, 52/72/480/4800 at 48kHz, 1ms declaration, 40 PCM representations and 32 frame mappings, ABI and working P1→P2. Where cause cannot be distinguished, submit missing observations and minimum isolation method.
3. Resolve recovery HOLD in parallel: distinguish reported original SYS/INF restoration from unverified live endpoint; prepare existing SetupAPI/read-only identity checks and valid lab recovery. Retain isolation, signing, 60-minute margin and recovery gates.
4. Submit fixed candidate SHA, actual diff, defect/cause/correction mapping, preservation evidence, self-check, tester reuse and safe recovery preparation together. No build, installation or field measurement before independent source review.

## 3. Mandatory test sequence
| Stage | Conditions |
|---|---|
| 1 | Skip no-load (SKIPPED_BY_DESIGNER), not PASS. Preserve existing data; no rerun |
| 2 | YouTube playback + web browsing, external playback through separate physical DAC; record actual environment/routing. After source approval, one incremental driver build and reuse existing tester. 48k16 A52/A72/A480/A4800 each 180s and existing approved B/C supplemental conditions/cap. Validate changed scope |
| 3 | **Only after mandatory Stage 2 pass and explicit verifier approval**, same binary for foobar2000+oxmuseEngine DSD512 real-time conversion+web browsing, existing A4 each 180s and supplemental contract |

Stage 2 pass: complete P1/P2 PCM/metadata/sequence exact100%, alteration/loss/addition/duplication/reordering zero; normal FAULT/timeout/late/B31/interruption/>2T/digital supply defects zero; normal termination/recovery and no regression across changed scope. Retain approved R2/R6.2 mode-specific criteria: common jitter P99≤0.6ms/max≤1ms; Ultra R6.2 P99≤0.486ms/max≤0.953ms, T01 P50/P99/max≤2.04/2.66/3.48ms, T12≤0.036/0.451/0.758ms, T02≤2.09/2.78/3.51ms, absolute rate error≤9.25ppm, phase P-P≤4.02ms. Apply existing approved other-mode criteria. Short B/C screens do not substitute for long-run performance approval. Any mandatory FAIL/HOLD or missed target blocks Stage 3. Nonblocking residuals do not waive final completion requirements.

**If Stage 2 fails: preserve evidence → analyze causes and integrate refinement → independently review new candidate → revalidate Stage 2 under unchanged contract.** No repetitive testing or Stage 3 on failed unchanged candidate. Original Stage1 markers/raw HOLD unchanged. Review minimum runner linkage for Stage 1 skip and actual Stage 2 approval identity only, no general gate relaxation. Do not execute withdrawn Stage 3 linkage draft. If source/binary changes after Stage 2 pass, re-establish Stage 2 qualification before Stage 3.

## 4. Prohibitions and submission
No new measuring tool/tester, frame re-exploration, arbitrary guard/lead/debt/timeout expansion, protection removal/log concealment, silence/stale-slot insertion, late allowance, latency sacrifice, unsupported changes, defect-by-defect builds, or early STEP08. No expired-signature bypass, forced removal, boot/trust changes.
Submit actual source, artifacts, measurement, recovery identities and failure records in paired Korean/English GitHub documents. Independent verifier decides Stage 2 qualification and Stage 3 progression. Verifier does not modify product/tester/runner or build. Overall HOLD; STEP08 pending. Registration authorizes implementation only, not new build, installation or field test.
