# DSDPCM Sound Device — STEP05 start directive
[한국어](START_KO.md)

## Objective
**Establish PCM accuracy, actual latency, supply characteristics and resource costs of the integrated acquisition/delivery path.**

Repository jjh212/SoundDevice, branch codex/e02-product-development. Intake product f766e19df9a11219de8543c4594bd9d0513e76e5. STEP04 independent review and progression approval: [final decision](../STEP04/FINAL_INDEPENDENT_REVIEW.md) and this directive's registration commit. Read [STEP05 directive](DIRECTIVE.md), [constitution](../../../AGENTS.md), [overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [schedule](../../E02_DEVELOPMENT_SCHEDULE.md).

1. Reuse successful product, retained installation, public ABI, existing R20/STEP04 measurement and comparison tools and valid evidence. Do not rerun the old E02-preflight success command or roll back the retained installation. Review without modifying product source/success script first; separately report only necessary defect changes.
2. Establish complete PCM comparison at defined P0/P1/P2 boundaries, common/calibrated QPC T01/T12/T02 (only where real P0 evidence exists), sample counts/distributions, supply intervals/jitter, compute/memory costs and conditions from valid evidence; measure only missing items. Do not substitute nominal 1.5ms for measured latency. Distinguish synthetic trace from normal-product performance. Preserve comparable baseline conditions.
3. If field execution is essential, consolidate into minimal safe procedure matched to current retained package identity; designer and implementer perform build/self-check. No unnecessary rebuild/reinstall/resigning. Preserve failures, never remove or mark PASS. Do not bring forward STEP07 stability or the three STEP08 tasks. If an actual blocking defect prevents STEP05 measurement, report evidence to reviewer.
4. Register originals, conditions, actual product/execution identity, limitations and residuals in bilingual GitHub documents; request independent review. Preserve original ZIP access limitation as OPEN/HOLD; no repeat tests merely to regenerate evidence.

Completion criteria unchanged from existing STEP05 directive. No PASS for unverified actual measurements. Independent reviewer decides progression.
