# ASIO — Device presentation, single ownership and rhythm-game timebase verification
[한국어](RHYTHM_GAME_CONTRACT_KO.md)

2026-12-14 KST. Designer information and verifier technical review. [Overall directive](IMPLEMENTATION_DIRECTIVE.md).

## 1. Device presentation and acquisition
| App/environment | Expected choices |
|---|---|
| ASIO and WASAPI exclusive/shared capable app | [ASIO] DSDPCM (Sound-Device); [WASAPI] DSDPCM (Sound-Device) - Exclusive; [WASAPI] DSDPCM (Sound-Device) |
| WASAPI shared-only app | [WASAPI] DSDPCM (Sound-Device) |
| Windows default output | DSDPCM (Sound-Device) |

Preserve official name DSDPCM (Sound-Device). Prefix/suffix, order and mode UI determined by host; may be separate mode setting. Native ASIO does not separately appear in Windows default output list. ASIO has no standard WASAPI-like shared/exclusive distinction; product designs single-client ownership, no separate ASIO shared mode. Normally refuse second ASIO source and preserve existing owner. Four user routes: ASIO, WASAPI app exclusive, app shared, Windows default shared. Both WASAPI shared routes use common mixer. ASIO>WASAPI exclusive>app shared>Windows shared is verifier proposal; designer decides cross-path preemption/refusal/recovery in A01. Do not infer OS shared-stream priority from explicit app routing.

## 2. Rhythm-game information — initial report and interpretation (correction below prevails)
Designer reports DJMAX minimum buffer64f, EZ2ON minimum32f, some rhythm gamers use128f; reports of music speeding up/slowing down at32f. User reports, not measured prevalence/cause/universal version support. References checked 2026-12-14: [ASIO rhythm-game setup](https://t.bpc.blue/28), [DJMAX/EZ2ON 64/32 user report](https://www.reddit.com/r/djmax/comments/1gucqlt), [DJMAX settings](https://note.com/lahis_d/n/ndeb3e35dbca2), [Steinberg buffer guidance](https://helpcenter.steinberg.de/hc/en-us/articles/206111444-Audio-card-latency). Verify actual supported versions/ASIO selection/request and negotiated buffer. 128f is empirical comparison, not proven optimum.

| frames | 48kHz nominal block time(ms) | blocks/sec |
|---:|---:|---:|
|32|0.666667|1500|
|64|1.333333|750|
|68|1.416667|705.882|
|128|2.666667|375|

Distinguish app buffer setting, negotiated ASIO host buffer, P1 block and P2 mapping. Preserve WASAPI68f FIX. Prioritize 32/64/128f ASIO candidates; compare68f if supported. Never force unsupported negotiation. ASIO supply-policy change requires A01 evidence/designer decision. Nominal period not total latency.

## 3. Hypotheses and methods — initial research proposal (correction below prevails)
H1 cumulative sample clock rate error may cause playback-rate deviation; H2 callback/delivery jitter, deadline misses/underruns and clock recovery may produce local timebase instability or trigger game synchronization; H3 ASIO sample position/timeInfo discontinuity, game A/V synchronization or sample-rate mismatch may be causal. Designer hypothesis, not established cause. Delivery jitter alone does not prove actual playback-speed variation; downstream buffering may absorb it.

A01 verifies independent reference ASIO host and actual DJMAX/EZ2ON support; integrate into A04 existing tester:
- Same 48kHz/format/load/host/product; prioritize actual supported32/64/128f and68f if possible. Minimum necessary exploration, reuse valid observations. Confirm at 180s baseline; avoid duplicate A05 app trials. Disclose unsupported/unexecuted.
- P0 known reference tone/time markers and full P1/P2 exact bytes; common QPC, callback request/completion, samplePosition/timeInfo, host generation, actual packet sizes, cumulative frames and elapsed seconds. Record mean effective rate/ppm, phase P-P, rolling10ms/100ms/1s local frame/time slope (unmeasured when insufficient sampling), jitter P99/MAX, deadline misses, underrun/overrun, queue occupancy, gaps around recovery, drop/duplicate/discontinuity and timebase anomaly count. Integrate existing P01–06, no new numeric gate. Separate host and P2 cadence 2T.
- Actual reference marker/signal time/frequency/sample position and delivery accuracy distinguish PCM timebase defect from scheduling bursts. Check local deviations hidden by 180s mean. Without P0 actual-game original tempo/playback speed unverified; only P1/P2 and host timebase verified. Physical DAC analog/actual audible speed unproven without separate output clock/measurement.
- Evaluate stable32/64f as technical objective subject to absolute lossless/continuous100%; consider128f stable alternative. No selection by minimum buffer alone; compare evidence. Minimum defect fixes, no DSP/SRC/time-stretch, silence insertion/frame deletion/fake samplePosition. Preserve safety/recovery/protection/anti-cheat rules; if actual game environment not permitted, distinguish independent host verification from unexecuted game.

## Correction and designer direction — 2026-12-14
Follow-up user clarification indicates that audio described as "too fast" at 32f refers to game/audio synchronization mismatch, not a music playback-rate fault. Actual PCM loss/repetition, clock error or playback-rate variation is not established. Correct the earlier interpretation. 128f is reported by a user as a rhythm-game default, with FMOD-provided settings mentioned. Do not equate FMOD internal DSP blocks, game settings, negotiated ASIO host buffers, P1 acquisition and P2 delivery units. FMOD official documentation describes platform-dependent internal mixer defaults of 512/1024 in some cases: https://www.fmod.com/docs/2.04/api/managing-resources-in-the-core-api.html and https://www.fmod.com/docs/2.04/api/core-api-system.html (checked 2026-12-14). No evidence supports a universal 128f FMOD default or a 100% game/user adoption claim. Do not publish private conversation or identity.
**ASIO is added for acquisition compatibility, not minimum-buffer competition.** Preserve existing WASAPI 48kHz68f FIX and P01 100%. Target the existing delivery baseline for ASIO separately from actual supported host negotiation; report conflicts for designer decision in A01. Do not require blanket 32/64f latency exploration or 128f comparisons as extra tests/gates. Verify supported buffers as needed for compatibility only; retain potential stable 32/64f as future research without delaying development. Preserve existing P01–P06 measurements and timebase diagnostics when actually needed. Preserve prior concealment/clock hypotheses only as general technical hypotheses, not observed game defects. This correction supersedes prior 32/64f minimum-latency exploration instructions. T02 pass history and integrated T03 resumption after A05 remain unchanged.

## Designer decision confirmation — 2026-12-14 (latest)
The designer explicitly confirmed D2 separate ASIO capture/delivery architecture and D3 first-active ownership across ASIO/WASAPI were already decided. Withdraw duplicate approval requests and correct both to confirmed. This correction supersedes older undecided labels. D2: native x64 ASIO DLL, separate transport/schema and independent consumer adapter; preserve WASAPI ABI v1. D3: retain first normally active API of the same product, deny later arrival normally, resume after release with a new epoch; preserve existing WASAPI internal exclusive/shared policy and other-DAC independence. Determine concrete minimum control changes needed for enforcement; no blanket approval to modify the existing SYS. Retain A02/A03 independent route and A06 integration verification sequence.
D1 remains undecided (designer requested explanation). Rechecked official Steinberg FAQ https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024 on 2026-12-14: individuals eligible; no standard application/execution/download/renewal/developer/product/unit/revenue fees; internal development while processing allowed, both signatures required before external distribution; multiple products covered per licensee; contact before legal-entity transfer. SDK redistribution restrictions apply, actual agreement and trademark guidelines prevail. Latest 2.3.5 agreement/package hash and scope of publishing own source not confirmed. D1 choice and applicable rights confirmation remain before A02 start. Preserve 32/64/68/72f comparison and existing 68f delivery baseline. No product code change or field measurement.
