# DSDPCM Sound Device — 2026-12-16 close and verifier handover
[한국어](CAPTURE_HANDOVER_20261216_KO.md) · [Constitution](../../AGENTS.md) · [Schedule](../E02_DEVELOPMENT_SCHEDULE.md) · [Refinement elements](SUPPLY_REFINEMENT_ELEMENT_REGISTRY.md) · [Adaptive roadmap](TRANSIT_ADAPTIVE_RESEARCH_ROADMAP.md)

Designer decision: stop today's development. When the next session asks to continue Sound Device, read this current handover first. Supersedes the resumption order in the 2026-12-15 handover. Verifier branch `codex/asio-v1.1.0-rc.1`, pre-record baseline 852b5d1fc82c055cbcc8aac0c4d3338bff882eb6. No product change or new execution instruction.

## 1. Role and resumption
Successor is independent verifier; implementer owns product implementation/build. Review designer-supplied pinned Git review requests, actual source diffs and evidence; register next authorized directives bilingually in one commit.
**Current step: [SH02-R2 — Select successful H32 policies and isolate P2 delivery boundaries](https://github.com/jjh212/SoundDevice/blob/852b5d1fc82c055cbcc8aac0c4d3338bff882eb6/docs/development/STEP08/SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE.md).** Last issued directive. Do not duplicate or issue new candidate/test instructions before reviewing its result. Last confirmed measurement SH02; R2 results/field execution status not yet verified.

## 2. Completed and protected
| Mode | Baseline | Verified scope |
|---|---|---|
| ASIO | Algorithm Golden v1.1.0 | Cumulative32/32 P01, final debt0; rc.1 29, rc.2 1, rc.4 2 cases; preserve prior v1.0.0 DLL |
| WASAPI exclusive | Algorithm Golden v1.0.0 | R3 0.5ms H32 8/8 + prior1ms H64/128/256 24/24, final debt0 |
| App/Windows shared | Cumulative H32 successful policies8/8, protect prior68f Golden | Six rc.2 + rc.3 88200/59 + rc.5 44100/29; same SH02 trace SYS8/8 exact, P01 5 PASS/3 HOLD; new Golden not frozen |
[Exclusive freeze](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE.md), [ASIO selected policies](ASIO/A04_V11_REFINEMENT_CLOSURE.md), [Shared H32 review](STEP08/SH01_H32_BASELINE_REVIEW.md). Do not label cumulative separate binaries as final release PASS. Retain prior shared68f Golden evidence (DJMAX 48k PCM24 180s and YouTube Windows shared15s etc.).
H32 minimum mapping Fs44.1/48/88.2/96/176.4/192/352.8/384kHz → H29/32/59/64/118/128/235/256; actual S=H, respect host negotiation. Intermediate H (e.g.48k/48f) detailed measurement open. 0.5ms is new H32 candidate declaration; preserve prior1ms Goldens.

## 3. Shared selected policies and pinned identities
[SH02 results](https://github.com/jjh212/SoundDevice/blob/ae9503f97374d790cf2d3b0d32aedf0e0cf5d604/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_RESULT.md). Product 07b8a3128e0ce5f5ae4cf8d93751779ede11f31b, signed trace SYS f93837c11b7e97943a87304de30cd7c6f24fd24c9d22cbf6e7eba107e8c8d93b. Approve separate FIFO commonization commit 277573779fe0a0fab1560ccfd28f4319241c65ad, trace/nontrace compiled; nontrace runtime open. FIFO0/Delay0 for actual H29 PCM16 RAW nonoffload2×116B validated MDL/source; preserve other128/0. RAW is not shared/exclusive discriminator; no automatic exclusive Golden promotion.
| Fs/H | Selected lead | Repayment | Evidence |
|---|---|---|---|
|44100/29|T/8|T/8|rc.5 FIFO0|
|48000/32|T/8|T/8|rc.2|
|88200/59|T/8|T/4|rc.3|
|96000/64|T/8|T/8|rc.2|
|176400/118|T/8|T/8|rc.2|
|192000/128|T/8|T/8|rc.2|
|352800/235|T/8|T/8|rc.2|
|384000/256|SH02 debt-only expansion|T/8|SH02|
rc.2 product 3bab03b503fd7594a49da7c5d745736a104d9a59, rc.3 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3, rc.5 0ba791e890bb8932166fc3f109b17d88a3dcabab. Reject wholesale SH02 lead expansion. 176.4/192/352.8 final debt .3590/.4135/.4138ms HOLD. Retain prior96k due to mixed P2 gains and P1/peak regression. 384k P2>2T1339→886, short1328→146, peak8.4108→2.6279ms, T12 P99 .4389→.1441ms, receiver CPU10.8371→5.49587%, final0; P1 regression561→739 recorded. Adopt only exact384000/H256. SH01 P1/P2>2T4325/9468→SH02 5585/10794; P2-only5487→5485. Restore selected policies and analyze delivery boundaries per R2.
Library SH02_H32_8cell_independent_metrics.csv and SH02_H32_matched_gap_analysis.csv directly compared; raw archive access restricted. Preserve prior rc.2 Full identity mismatch and matching Review. Keep raw/personal data private. SH02 prior-driver functional restoration reported PASS; current installation not newly checked.

## 4. Next sequence
1. Review SH02-R2 result. Analyze existing evidence first; only if needed, 48k/32f float32 30s new boundary diagnostics. Match actual P1, immediately before kernel completion call, user dequeue, original P2, credit re-registration/consumer callback by record_seq/QPC. Preserve P1/P2 definitions. No test for its own sake.
2. Decide minimal evidence-supported correction or closure; protect selected policies and FIFO commonization; no arbitrary repeated candidates, other H or extra load. Shared Golden freeze after stability refinement and separate verdict.
3. Designer-approved follow-up research: adaptive control using individual/combined refinement-element registry and connection-scoped contract management. Detailed design/verification after Golden, not current implementation.
4. Outstanding A06-03–06: standalone natural ASIO playback, cross-API exclusive priority and release recovery. Reuse valid evidence; test only actual gaps. STEP08 remaining integration compatibility, STEP09 distribution package, STEP10 actual installation/run/removal/test release. Single integrated DLL/SYS, nontrace runtime, intermediate H remain open. Future verifier directive determines actual execution sequence.

## 5. Mandatory rules
PCM acquisition and unchanged delivery only; DSP/DAC playback and playback buffering downstream. P01 lossless normal continuous supply mandatory, compare all P02–06, no extra numeric gates. Distinguish terminal internal debt and actual supply faults. T01/T02 NOT_MEASURED without P0 correspondence. One command, necessary same-candidate build/sign/install once, reuse certificate, automatic restoration/collection, native7z -t7z -v400m SHA256. Continue after normal self-recovery. No permanent one-shot locks, needless approvals, user timing or repeated load. Bilingual same-commit directives/verdicts with pinned links. State raw access limitations accurately. Keep implementer/verifier roles distinct.
Today's closure establishes handover baseline only; no additional product modification, test, build, installation or Golden promotion.
