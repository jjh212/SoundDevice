# P06 — Resource optimization test result and verification request
[한국어](P06_RESULT_KO.md) | English

**Status: NOT RUN / blank form.** Complete after actual test. [Directive](P06_DIRECTIVE.md). Full 30s TURN, cumulative P01 + P02 + P03 + P04 + P05 + P06.

## Actual change and test identity
Turn number / date / inherited SHA / candidate SHA / change and hypothesis / runner, tester, SYS/INF/CAT hashes / load, format, environment / raw location and hash: pending.

## 32 combinations
| Mode | kHz | frames | Actual s | PCM | Cumulative P verdict | Evidence/notes |
|---|---:|---:|---:|---|---|---|
| U | 44.1 | 48 | — | — | — | — |
| U | 48 | 52 | — | — | — | — |
| U | 88.2 | 96 | — | — | — | — |
| U | 96 | 104 | — | — | — | — |
| U | 176.4 | 191 | — | — | — | — |
| U | 192 | 208 | — | — | — | — |
| U | 352.8 | 382 | — | — | — | — |
| U | 384 | 416 | — | — | — | — |
| L | 44.1 | 66 | — | — | — | — |
| L | 48 | 72 | — | — | — | — |
| L | 88.2 | 132 | — | — | — | — |
| L | 96 | 144 | — | — | — | — |
| L | 176.4 | 265 | — | — | — | — |
| L | 192 | 288 | — | — | — | — |
| L | 352.8 | 529 | — | — | — | — |
| L | 384 | 576 | — | — | — | — |
| M | 44.1 | 441 | — | — | — | — |
| M | 48 | 480 | — | — | — | — |
| M | 88.2 | 882 | — | — | — | — |
| M | 96 | 960 | — | — | — | — |
| M | 176.4 | 1764 | — | — | — | — |
| M | 192 | 1920 | — | — | — | — |
| M | 352.8 | 3528 | — | — | — | — |
| M | 384 | 3840 | — | — | — | — |
| HQ | 44.1 | 4410 | — | — | — | — |
| HQ | 48 | 4800 | — | — | — | — |
| HQ | 88.2 | 8820 | — | — | — | — |
| HQ | 96 | 9600 | — | — | — | — |
| HQ | 176.4 | 17640 | — | — | — | — |
| HQ | 192 | 19200 | — | — | — | — |
| HQ | 352.8 | 35280 | — | — | — | — |
| HQ | 384 | 38400 | — | — | — | — |

## Cumulative decision and submission
- P01: Interruption/B31/normal FAULT/timeout/late 0; normal termination — not judged
- P02: abs ppm/phase P-P: U ≤9.25/4.02ms, L ≤20/6ms, M/HQ ≤5/2ms — not judged
- P03: Adjacent P1 intervals >2T: 0 — not judged
- P04: Jitter P99/max: U ≤.486/.953ms, L/M/HQ ≤.6/1.0ms — not judged
- P05: T01/T12/T02 P50/P99/max: fixed mode targets in overall directive §4 — not judged
- P06: Measured comparable resource improvement; preserve earlier targets. Only if needed — not judged
PCM/termination/recovery, 32/32, actual duration, later P metrics, failure/interruption/unexecuted, preservation of earlier methods, raw links, implementer conclusion and verification request: pending. Append turn records or preserve original links; never overwrite original observations.

## Verifier decision and follow-up directive
Not received/not judged. Record on request using actual evidence and link resulting directive.
