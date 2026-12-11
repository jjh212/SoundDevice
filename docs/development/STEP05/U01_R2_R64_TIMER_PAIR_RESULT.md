# R6.4 paired high-resolution timer result
[한국어](U01_R2_R64_TIMER_PAIR_RESULT_KO.md) | English

2026-12-12 KST. The designer compiled and ran the bounded offline ETL reader at 66b4a7b28e282e3ea7f80a6af51ac720e0d7bf90 using Visual Studio 2026 Developer PowerShell v18.10.3. The 45,098-byte CSV SHA-256 `8AB97C6656AB7E80A6BCAA98EB293F2AFFF3C5D6E0677F7ED6363295EAD1E975` matches the reported value. Validated lengths for 566 version-2 PerfInfo rows (274/292). Git contains relative times and results only.

## Stream timer identification and timing

The x64 0x68 payload is 56 bytes; 0x69 is 64 bytes in this trace. The 0x69 body after an additional leading 64-bit field matches the set-event layout. Matched on window, timer key, due/latest due, period, callback context key and flag byte. Chose the repeated CPU 2 timer with flags 0x09 (high-resolution with callback). It has 25 complete set/expiration pairs within the windows. All 27 of its observed expiration events have the leading QPC field at 0–5 us before exactly one driver mark: P1 in 20 cases and B58 rearm in seven. Other keys do not have that consistent signature. This identifies the stream timer from event correlation, without claiming a verified symbol or the semantic name of the extra field on this Windows build. Due values are on the interrupt-time axis. For the 27 clock-interrupt rows whose second value is 25, raw QPC minus the first value spans 1,494,749–1,494,769 ticks (median 1,494,751). Converted due times are approximate to about 2 us within this sample. [Layout reference](https://github.com/winsiderss/phnt/blob/master/ntwmi.h#L2917-L2948)

| Window and step | Set after prior P1 (us) | Due (us) | Expiration leading QPC (us) | Following driver mark (us) | Expiration record header (us) |
|---|---:|---:|---:|---:|---:|
| 1617, supply | 10.2 | ~1054.4 | 2045.4 | P1 2046.8 | 2065.4 |
| 1872, guard | 54.9 | ~473.1 | 566.9 | B58 567.2 | 569.1 |
| 1872, supply | 567.7 | ~798.5 | 1082.0 | P1 1084.1 | 1137.2 |

The measured 1617 tail is approximately 991 us from the armed due time to the leading expiration QPC field, followed by 1.4 us to P1. Using the ETW record header alone would put the expiration event after P1 because the record is emitted later. The timer was armed promptly. The measured 991 us dominates this gap; the identified cause boundary precedes P1. This does not identify why Windows delivered the expiration late, prove that every field failure has this cause, or resolve the test 3 B31 missing-generation boundary.

## Change decisions

Keep the 1cc792f2 product base, R5.2 guard, lossless delivery and thresholds. The released relative high-resolution timer contract allows late expiration around 1 ms. The upstream KMDF high-resolution path already allocates an executive timer and arms it with ExSetTimer, so a wrapper substitution does not provide a different clock. This trace gives no support for changes to P2 priority, P1 lock/serialization or B58 as a fix for window 1617. Advancing the reservation by an arbitrary amount, maintaining a system-wide high resolution or changing the period are outside the adopted path. [Windows timer accuracy](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers) · [KMDF timer primitive](https://github.com/microsoft/Windows-Driver-Frameworks/blob/main/src/framework/shared/inc/primitives/km/mxtimerkm.h#L162-L225)

There is no qualifying product change or repeat-field command in this submission. The remaining design problem is to improve in-scope wake delivery while preserving the existing minimum processing spacing, clock, PCM and lifecycle, and to identify a remedy for B31 separately. Tests 2 and 3 remain unpassed. No additional export of these two windows is needed.
