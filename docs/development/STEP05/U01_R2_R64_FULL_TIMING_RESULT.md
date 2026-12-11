# R6.4 full trace analysis
[한국어](U01_R2_R64_FULL_TIMING_RESULT_KO.md) | English

2026-12-12 KST. Verified the supplied 176,398,665-byte ZIP SHA-256 `2AF14F27463FC40AC902BA17F41AEB5D6FF2E9B1D3765E0AE24386ED141D77ED` against the separate delivery CSV. All nine internal manifest entries passed size and SHA-256 verification. The only additional ZIP member was the internal manifest itself. The 2,592,178,082-byte text dump was read from the ZIP without extraction. Git records derived data only. The 10-second R5.2 48 kHz/52-frame recording differs from the 180-second integrated driver runs.

## P1 interval census

Retained all 9,229 contiguous full-signal P1 intervals (52 frames, flags zero, last frame at or below 480000, QPC 10 MHz). Maximum gap 2046.8 μs and zero gaps above 2T. Compared requests on the CPU that emitted the uniquely matched receiver ReadyThread event, using an inferred receiver thread role and a ReadyThread time gate of −8 to +100 μs around ending P1. Main analysis uses a fixed window from 100 to 750 μs after preceding P1, so longer gaps receive no wider search window. Counts cover only KernelChangeInternal events. Fine request values are 5000/5013 HNS and coarse values 9973/10000/10026/15000/15039 HNS. Other values were kept separate, especially 500047, which occurs 162,336 times in the full export. This classifies requests, regardless of effective resolution. P99 uses the nearest-rank quantile.

| Early-window request class | Intervals | Gap > T + 486 μs | Gap P99 μs |
|---|---:|---:|---:|
| Coarse only | 1008 | 75 (7.44%) | 1835.0 |
| Fine only | 2503 | 2 (0.08%) | 1405.9 |
| Both, last fine | 862 | 2 | 1341.3 |
| Both, last coarse | 7 | 0 | 1506.8 |
| No matching event | 4845 | 26 | 1543.3 |
| CPU not mapped | 4 | 0 | 1029.5 |

The coarse-only association remained within CPU 1 (5/35 versus 0/90 fine-only) and CPU 2 (10/115 versus 0/222). Across the earlier feasible alignment endpoints the coarse-only count varied from 979 to 1058 with 75 long intervals at both endpoints. Whole-gap assignments were more alignment-sensitive. Both short and long intervals occur without a matching event. The descriptive counts are not a causal estimate. CPU is the ReadyThread emitter, rather than a directly identified timer CPU. The selected windows are serially correlated and may reflect changes made when another timer was armed. The threshold is a descriptive positive-tail count, separate from the integrated jitter gate. [Derived table](evidence/U01_R2_R64_FullTiming_20261212.csv)

## Timer identity and next offline check

The dump has 608,260 kernel resolution requests and 1,820 decoded TimerDPC rows. Those rows identify a routine but provide no tracked stream timer identity. PerfInfo classic records labeled UnknownEvent include types 0x50 (23,681), 0x53 (7,500), 0x68 (15,738) and 0x69 (13,792). Public hook mappings identify these types as expiration-start, one-shot set, KTimer2 set and KTimer2 expiration. The current text exposes event metadata and MOF length without payload fields for these rows. It does not provide an object match or prove that the Sound Device timer generated them. [PerfInfo GUID](https://learn.microsoft.com/en-us/windows/win32/etw/nt-kernel-logger-constants) · [DPC schema](https://learn.microsoft.com/en-us/windows/desktop/ETW/dpc) · [Hook types](https://geoffchappell.com/studies/windows/km/ntoskrnl/inc/api/ntwmi/wmi_trace_packet/hookid.htm)

Use xperf against the same pinned ETL with the PerfInfo provider and `-add_rawdata` for the high-gap CPU 2 packet 1617 (2083214–2095262 μs) and CPU 2 fine-only control 1872 (2360295–2371380 μs). Test whether that output actually exposes the timer identifier and event payload. Require a consistent timer identity, arm/due/expiration and callback alignment before attributing delay. If unavailable, close this xperf route and keep the direct driver boundary unresolved. No new trace or field replay is needed for this check. [Xperf options](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/dumper)

The pinned product source remains at 1cc792f2. This analysis supports the timing hypothesis but provides no basis to change timing parameters, global resolution or serialization. Test 2 remains failed and test 3 awaits test 2 acceptance.
