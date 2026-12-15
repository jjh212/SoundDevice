# ASIO development schedule — exclusive delivery contract completion
[한국어](SCHEDULE_KO.md) · [Overall directive](IMPLEMENTATION_DIRECTIVE.md) · [A06](A06.md)
2026-12-15 designer confirmed. Previous schedule retained in Git history.
**Objective: Deliver the actual H-frame PCM provided by the host in WASAPI exclusive and ASIO modes unmodified, losslessly and with normal continuity under S=H. Prioritize delivery stability, minimize capture/delivery delay and resource cost, and verify D3 first-active ownership, normal refusal of later arrivals and recovery in a new epoch after release on the same Sound Device.**



## 2026-12-16 latest decision — exclusive algorithm Goldens
[Exclusive algorithm freeze](../EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE.md). ASIO v1.1.0 / WASAPI-EX v1.0.0, each cumulative P01 32/32. Final binary integration/identity and detailed H observations deferred. Preserve successful references. Shared design discussion next; A06-03–06 pending.

## 2026-12-16 latest decision — performance refinement closed
[Selected policies and closure](A04_V11_REFINEMENT_CLOSURE.md). Cumulative P01 32/32, rc.1 29, rc.2 1, rc.4 2 selected. End performance candidates/trials. Single-DLL integration and Golden designation pending. Shared-mode design discussion next; A06-03–06 pending. Preserve existing Goldens. Supersedes earlier restart instructions.

## 2026-12-15 subsequent designer decision — ASIO v1.1.0 first (latest)
**[ASIO rate-dependent negotiation and 32-condition directive](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE.md)**. Preserve A04 Adaptive Golden, Hmin proportional to 32f@48k, actual S=H, eight rates × four families each30s in one run (16min pure). This takes precedence over A06-03-first restart and matrix restriction below. Resume A06-03–06 after independent disposition. WASAPI/shared Golden unchanged.

## Development close and restart — 2026-12-15 (latest)
A06-01 source PASS/no change, A06-02 R3 adopted/frozen. **Next A06-03**, then A06-04→05→06. [Successor handover](../CAPTURE_HANDOVER_20261215.md) and [master schedule](../../E02_DEVELOPMENT_SCHEDULE.md). Reuse prior success first; standalone30s only if integration impact requires. Distinguish R3 0.5ms candidate, prior1ms success protection and actual integration identity. Preserve four Golden versions, no more development/tests today. Supersedes previous status table.

## Latest designer change — 32-combination test
[Latest A06-02 directive](A06_02.md): 32/64/128/256f at 48kHz, eight proportionally mapped rates, 32 combinations each30s (16min pure observation), automated independent WASAPI exclusive host in one command. Neither 256f nor 2048f is a cap. Actual H=S, report unsupported/different negotiations separately. No manual settings/load/intermediate approvals. Overrides prior single30s/matrix prohibition only for this path. Retain A06-01 and 03–06.

| Prior step | Inherited status |
|---|---|
| A01–A03 | Inherit prior approvals/actual verification scope |
| A04 | Inherit adopted adaptive S=H and performance evidence |
| A05 | A-T01 PASS, A-T02 normal actual supply accepted; preserve original/P0 OPEN |
| T03 R2A | 30s observation and PCM exact evidence inherited; transition/actual exclusive H OPEN |

| Order | Step directive | Objective | Status |
|---|---|---|---|
| A06-01 | [WASAPI exclusive S=H correction](A06_01.md) | Complete product delivery of actual completed WASAPI exclusive H-frame host blocks under S=H without alteration, preserving existing shared and ASIO behavior. | Start |
| A06-02 | [WASAPI exclusive 32-combination field test](A06_02.md) | 8 rates × 4 frames each30s, H=S/P01 and P02–06. | Pending |
| A06-03 | [ASIO standalone field test/evidence inheritance](A06_03.md) | Confirm ASIO S=H normal delivery remains valid on the integrated candidate. | Pending |
| A06-04 | [WASAPI exclusive first → late ASIO request](A06_04.md) | Retain WASAPI exclusive ownership, normally refuse late ASIO activation, and confirm unchanged first-owner S=H delivery. | Pending |
| A06-05 | [ASIO first → late WASAPI exclusive request](A06_05.md) | Retain ASIO ownership, normally refuse late WASAPI exclusive activation, and confirm unchanged first-owner S=H delivery. | Pending |
| A06-06 | [Normal supply recovery after ownership release](A06_06.md) | Verify another API activates in a new epoch after normal first-owner release and resumes lossless normal S=H supply. | Pending |
| STEP09–10 | Existing distribution schedule | Final integration/distribution within separately authorized scope | Pending |

Each needed field observation 30s, one condition at a time. Stage01 implementation/self-check (no separate field test), 02–06 field or valid evidence inheritance. Do not repeat completed ASIO standalone/recovery evidence. If both recovery directions remain unknown, execute separately. No separate shared standalone/other-DAC extra tests, load or exhaustive matrix; preserve other-DAC independence policy and unverified release items. Cancel prior T03–T08 current A06 execution authority. This schedule is a plan, not all-stage PASS.

## 2026-12-15 latest decision — A06-02-R1
[Matrix independent review and H32 contract change directive](A06_02_MATRIX_INDEPENDENT_REVIEW_H32_CONTRACT_DIRECTIVE.md). Inherit 24/32 successes at 1ms, eight H32 negotiation rejections. Separate 0.5ms declaration candidate (final adoption pending), H32 eight rates each30s in one execution, no full rerun of prior24 successes. A06-03 pending. Exception to previous 1ms restriction only for this candidate.

## Latest decision — A06-02-R2 (2026-12-15)
[R1 independent review and R5.2/R3 adaptive directive](A06_02_R2_H32_ADAPTIVE_DIRECTIVE.md). R1 negotiation8/8, H=S8/8, P01 0/8 FAIL. Retain0.5ms candidate, one H32 time-proportional adaptive candidate and eight rates each30s in one execution. Preserve prior24 successes. A06-03 pending.

## Latest decision — A06-02-R3
[Independent R2 review and integrated successful-technique refinement](A06_02_R3_H32_RECOVERY_DIRECTIVE.md). R2 not adopted (~65% actual rate). Redesign from R1 using P01/P02-C02 low-latency success and ASIO adaptive principle, separate B54 transient extension/debt, H32 eight rates each30s one command. Retain0.5ms candidate/prior24 results; A06-03 pending.

## Latest decision — A06-02-R3 adoption and current-stage freeze (2026-12-15)
[R3 independent review and ASIO/WASAPI exclusive evidence freeze](A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE.md). R3 H32 P01 8/8, recovered average rate and final debt0, adopt. Together with prior1ms H64/128/25624/24, all32 conditions have success evidence (different binaries). Preserve ASIO adaptive48k4/4 and separate S64 eight-rate8/8. Designer's scope today closed, A06-03–06 pending, no additional tests. Not release or common standard finalization.

## Independent mode Golden versions (2026-12-15)
[Four-mode Golden registry](../CAPTURE_MODE_GOLDEN_REGISTRY.md) assigns ASIO v1.0.0, WASAPI-EX v1.0.0, WASAPI-SH v1.0.0, WIN-SH v1.0.0 separately. See registry for frozen identities, validated scope and protected prior successes. No new field test or product change.
