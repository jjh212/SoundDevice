# P1 timing in six 1cc792f2 low-load Stage 2 cases
[한국어](U01_R2_S2_SELECTED_TIMING_RESULT_KO.md) | English

2026-12-12 KST. Verified the supplied 3,870,690-byte selection ZIP SHA-256 57E39E1976995F95005E7CE423DA572B57F072946B18A1B488FB62EB24F02EAA and CRC for all 31 entries. The collector checked run identity and selected manifest entries in the retained run folder. The complete original ZIP was not rehashed for this analysis. The driver was baseline 1cc792f2, distinct from the later failed 53215489 run. The input has no complete PCM, system ETL, or timer arm and expiration events. [Original Stage 2 report](STAGE2_U01_R2_LOW_LOAD_RESULT_KO.md) · [Derived figures](evidence/U01_R2_S2_SelectedTiming_20261212.csv)

## Observed intervals

Used consecutive full normal signal packets, negotiated frame count, zero flags and 10 MHz QPC. Checked sequence, frame index and timestamp order. Higher-percentile absolute nominal-gap deviation matched the six supplied clock rows. Across 147,306 intervals there were no gaps above 2T. A72 P99/max jitter was 501.1/953.1 us, A480 592.9/1042.7 us, and A4800 629.9/1102.2 us. A480 misses the existing maximum and A4800 misses both P99 and maximum. B05, B12 and B25 are three-second screens. In each case, the frame with the largest positive P1 gap has a P0 pre-ReleaseBuffer record before the prior P1 and T12 of 10.1–71.6 us. P0 does not establish driver slot registration.

In A480, the largest deviation of -1042.7 us followed +610.8 us. In A4800, -1102.2 us followed +1085.3 us, leaving the two intervals a combined -16.9 us from nominal. Neither long run recorded any B53–B58 branch. These observations show a late/short interval pattern with phase returning toward nominal, without directly identifying the arm, expiration or callback boundary.

## B54 and due-time constraints

A72/115923 and B25/611 recorded B54 45.9 and 7.3 us after P1 at the end of the respective long gaps. B05/113 and B12/1486 recorded B54 12.3 and 7.5 us after P1, then B58 519.5 and 512.8 us after P1 for the next generation. In these examples, B54/B58 follow the gap under examination.

Using [baseline ScheduleNextPass](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L729-L800), reconstruction assumes the B54 extension for the next generation used notify return plus 750 us and no debt changed between consecutive nominal deadlines. Including QPC quantization, the inferred P1 lateness bounds are A72 1052.2–1098.1 us, B25 1108.8–1116.1 us, B05 679.2–691.6 us and B12 646.9–654.5 us. These are not direct arm or OS-expiration times. There is no evidence here to isolate the C02 effect from short B25 comparisons or apply Ultra policy to A480/A4800.

The earlier A52 R6.4 trace directly identifies a timer-expiration boundary. These six cases extend the observed P1 variance, while leaving the internal timing boundary unresolved. High-load B31 is outside the data. Keep the approved format and frame mappings and existing gates. This records analysis, without a product change, new playback or test 2/3 approval.
