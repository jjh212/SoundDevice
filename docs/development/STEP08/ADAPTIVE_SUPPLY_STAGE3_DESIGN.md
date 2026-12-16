# Stage 3 adaptive repayment and lead design

English | [한국어](ADAPTIVE_SUPPLY_STAGE3_DESIGN_KO.md)

The design starts from the fixed Stage 2 variables and the approved 32f reference at 48 kHz, scaled round-half-up by actual sample rate. All four modes retain S=H for the actual negotiated host block. Existing successes are comparison evidence, including the common shared-engine results. [Stage 2 variable baseline](https://github.com/jjh212/SoundDevice/blob/b14b5b61d559e9c1099f50a7e0718ecfb14903a0/docs/development/STEP08/ADAPTIVE_SUPPLY_VARIABLE_BASELINE_KO.md) · [Existing eight-rate evidence](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md) · [Designer-approved sequence](https://github.com/jjh212/SoundDevice/blob/4584284a8b433b2c690f22e750c5d352e0f01e07/docs/E02_DEVELOPMENT_SCHEDULE_KO.md)

## Fixed policy per mode

| Mode | Fixed repayment | Fixed lead and constraints |
|---|---|---|
| ASIO | T/8, except actual 44.1 kHz/29f at T/4 | Existing estimator, 500 µs ceiling and exact three adopted policies. Lead remains a bounded early-wake budget, with no early callback. |
| WASAPI exclusive | R3 T/8 | Existing min(EWMA, T/2, 500 µs, T/8, slack/2) and healthy-return eligibility. |
| WASAPI app shared, Windows default shared | Common T/8, except actual 88.2 kHz/59f at T/4 | Same bounded H32 lead calculation and existing FIFO, refill and guard. No 384 kHz policy expansion. |

The exclusive reference is public R3 `40c1af2506a141348081195d11a6f4a7741f7967`. Both shared routes use the public common path `277573779fe0a0fab1560ccfd28f4319241c65ad`. The ASIO reference is the approved v1.1.0 selected policy using private source `673b95817cc1512c1aec3f3ca0f73aea0223e145`, with SDK 2.3.5 inputs pinned separately by file hash. The two WASAPI candidate trees retain their distinct baselines. Final runtime integration is a separate STEP 08 task.

## Controller and integration points

1. Maintain a streak of qualified generations, saturating at four. A qualified WASAPI sample comes from the original timer dispatch with a plausible QPC interval, successful notify return, registered refill for that generation and no floor/refill rearm. The existing healthy, nonoverdue reservation and current safety slack must also hold. An ASIO sample comes from a non-initial valid deadline entry at or after the selected QPC, within the rounded half-period, followed by an accepted callback return. The existing scheduling floor and nonoverdue reservation must also hold. An invalid observation, safety extension or overdue plan clears the streak.
2. After a reset, the first three qualified generations select a conservative limit; four consecutive qualified generations restore the full fixed limit. In the conservative state the repayment divisor is twice the mode's fixed divisor and the applicable wake-lead budget is halved. WASAPI halves the T/8 component before applying existing EWMA, absolute and slack limits. ASIO halves the output from the existing wake policy before the first timer arm. Existing T/4 limits therefore become T/8 and existing T/8 limits become T/16. Actual repayment still cannot exceed outstanding debt or safe slack. The four-generation interval is a candidate design choice for Stage 4 comparison.
3. On missing/ineligible samples, return to the existing per-mode policy for that generation and clear the streak. Keep all prior denial, guard, notify/refill/overdue and stop behavior. A temporary safety extension contributes no debt. Clear the adaptive state on every start or reinitialization, so no previous epoch can train the next. Release/fault/ownership behavior stays in the existing code.
4. Opt-in build switches isolate the candidate. The ordinary build uses the existing fixed path by default. WASAPI trace builds with the opt-in record the selected divisor and wake divisor alongside existing actual repayment and lead markers. The private ASIO build exposes candidate-only size-checked statistics for the last divisor/lead divisor and counts of conservative and fallback plans. The public PCM contract, buffer validity, debt bookkeeping, callback/packet ownership, D3 arbitration and PCM content/length stay in the existing paths.

## Stage 4 handoff

Compare the opt-in build with the fixed, mode-specific evidence and prove the new branches under qualified, overdue, insufficient slack, invalid-return and epoch-reset conditions. Whole-stream P01 remains required. Keep P02–P06, B53/B54/B55, terminal debt, and CPU/memory as comparisons. Keep P0-dependent measures unmeasured where no matched P0 exists. Existing passing conditions do not require a separate repeat. Independent field review precedes signing, installation and any finding of improvement.
