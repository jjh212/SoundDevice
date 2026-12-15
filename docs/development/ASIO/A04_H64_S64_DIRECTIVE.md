# ASIO A04 — 48 kHz H64/S64 proportional mapping and field-test directive
[한국어](A04_H64_S64_DIRECTIVE_KO.md)

2026-12-15 KST · Designer decision: ASIO acquisition H64/delivery S64 target, **64 frames at 48 kHz, proportionally scaled at other rates**. Baseline commit `870458923a8d6ad7b75399b042993fc7d4db8b40`.
[Constitution](../../../AGENTS.md) · [Overall directive](IMPLEMENTATION_DIRECTIVE.md) · [A04](A04.md) · [C04 results](A04_C04_FINAL_COMPARISON_RESULT.md) · [C07 results](A04_C07_FINAL_MINIMUM_HOST_RESULT.md).

## 1. Objective
Support the 64-frame ASIO host setting at 48 kHz and test whether matched H=S delivery eliminates reblocking residence. Require 100% lossless PCM and normal continuous delivery; prioritize supply stability and compare latency and resource efficiency. Retain the C03 algorithm; separately freeze the successful H68/S68 source, DLL and evidence. No C02 competition, new algorithm or further minimum-frame candidate search. Preserve WASAPI 68f at 48 kHz, 1 ms declaration, successful SYS/ABI v1, T01/T02 approvals, separate ASIO transport/schema and approved ownership policy.

## 2. Approved target
ASIO representative H and internal delivery S are based on 64 frames at 48 kHz; for negotiated rate R, S=round-half-up(R*64/48000), representative reference-host H=S. Do not fix 64 frames at every rate.

| Rate Hz | Representative H=S (frames) |
|---:|---:|
|44100|59|
|48000|64|
|88200|118|
|96000|128|
|176400|235|
|192000|256|
|352800|470|
|384000|512|

Nominal reference period 1.333333 ms, distinct from measured latency. Actual host H negotiation and S are independent contracts: do not force H=S; retain lossless reblocking/residual/terminal handling for H≠S. Do not arbitrarily change getter policies including advertised min32. Verify actual app compatibility at A05. This directive supersedes previous ASIO S68/representative H68 targets; the constitution's existing WASAPI 68f policy remains intact.

## 3. Implementation and field tests
- Preserve the C03 scheduler, recovery, safe deadlines, ownership, IPC, epoch, normal termination and error-handling algorithms. Minimally change only ASIO delivery mapping, related capacity/boundary/validation constants and required tester contract. Record new candidate source/build/artifact identity. No DSP/SRC/PCM alteration, insertion or deletion.
- First field test: 48 kHz stereo PCM32LE, actual H64/S64, existing explicit synchronous-completion reference host and independent consumer, 180 seconds. Compare with existing C04 H64/S68 and H68/S68 results using equivalent boundaries, signals, load and environment; document differences. Determine reblocking residence elimination and performance improvement by measurement.
- After meeting the first target, test each remaining seven rates for 180 seconds on the proportional representative H=S route in the table. Do not substitute old S68 results for new S64 results. Confirm actual host negotiation, format and P1/P2 units. Reuse valid evidence and consolidate existing A04 real-use load and affected lifecycle, format, H≠S, tail, fault/recovery regression within necessary scope. The old S68 additional confirmations of 88.2k H64 and 96k H68 proposed in C07 are not inherited as mandatory tests for this new target. Preserve prior evidence; no new candidate exploration.
- P01: where reference P0 exists, full P0/P1/P2 exact 100%, zero alteration, missing, duplicate, reordered frames or abnormal interruption; confirm normal terminal and independent consumption. Record actual duration, supplied frames and real-time rate relative to nominal; do not conceal severe timing underdelivery behind exact generated PCM. Measure and compare all P02 clock/phase/recovery/debt, P03 spacing/H and S >2T, P04 jitter, P05 actual QPC T01/T12/T02 and reblocking residence, P06 CPU/memory. P01 is the sole supply-performance gate; no new numeric P02–06 gates. State improvements/regressions versus previous results, prioritizing supply stability.
- Analyze actual failures, minimally correct and continue after successful self-recovery. If changing the C03 algorithm, exploring new candidates or changing WASAPI/ABI is necessary, report evidence and alternatives; do not change them arbitrarily. Do not label missed targets successful; preserve successful baseline. No unnecessary approvals, retests, resigning, one-shot locks or designer timing requirements. Reuse tools and valid certificates. Native 7z -v400m, keep raw evidence private and preserve failures, interruptions and hashes.

## 4. Completion and follow-up
Submit a bilingual consolidated verification request and pinned commit link for the eight representative rates under the new A04 target and required existing functional/load and affected regression evidence. Track existing OPEN items for general hosts, actual apps, cross-API ownership and licensing within existing scope. A05 after independent A04 approval; A06/T03–T08 after independent A05 approval. Approval of the H64/S64 target itself is not a new measured PASS, product adoption or A04 completion approval.
