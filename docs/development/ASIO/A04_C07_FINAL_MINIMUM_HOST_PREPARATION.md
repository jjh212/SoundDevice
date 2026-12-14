# ASIO A04 — C07 final minimum-host-frame candidate screen preparation
[한국어](A04_C07_FINAL_MINIMUM_HOST_PREPARATION_KO.md)

Implementer · baseline 7a2f63520a673b7ea54606d5ed97a87f45268747. [C03 freeze](A04_C03_RECOVERY_FIELD_RESULT.md) · [C04 comparison](A04_C04_FINAL_COMPARISON_RESULT.md) · [Eight rates](A04_C05_RATE_MATRIX_RESULT.md) · [Lifecycle](A04_C06_FORMAT_LIFECYCLE_RESULT.md).

## Final designer decision
Keep C03. H=32/48/64/68, eight rates, 30 seconds each, 32 combinations are the last candidate screen. No renewed C02 competition, additional algorithm or frame exploration. Preserve representative H68, S policy, product DLL, WASAPI SYS/ABI v1, prior successes and failures. Distinguish measured usable minimum H from advertised min32. No new product changes or field results in preparation.

## EXP-ASIO-A04-C07
Same stereo PCM32LE, explicit synchronous reference host and independent consumer, token and measurement definitions. Confirm actual H/S. S=floor(rate*68/48000+0.5). No imposed load, uncontrolled background. Ascending rate and H32/48/64/68, fresh processes per trial, 32×30=960s target, retain failures and continue.
| Rate Hz | Host H candidates | Supply S | Seconds per candidate |
|---:|---|---:|---:|
|44100|32/48/64/68|62|30|
|48000|32/48/64/68|68|30|
|88200|32/48/64/68|125|30|
|96000|32/48/64/68|136|30|
|176400|32/48/64/68|250|30|
|192000|32/48/64/68|272|30|
|352800|32/48/64/68|500|30|
|384000|32/48/64/68|544|30|

P01 exact normal supply100% sole performance gate. P02 clock/phase/debt, P03 H/S-specific >2T and intervals, P04 jitter, P05 actual QPC T01/T12/T02 plus reblock residue/residence/burst, P06 CPU/memory under prior definitions. Normal short supply and stable clock cadence are distinct; do not hide severe time-axis delays under P01. Prior C04 H32 at48k failed after118.38s, short pass cannot erase long failure. Select minimum passing candidate per rate; only necessary newly selected candidates undergo 180s confirmation, reusing valid prior evidence. Confirmation is not further candidate exploration. No smaller-H or new algorithm search. If all four candidates fail at a rate, retain proven H=S result and record minimum within four candidates unconfirmed. No general-host compatibility claim or advertised-min change now. Existing real-use load, integrated A04 review and A05/A06 scope remain.

## Runner and self-check
Adapt existing C05 runner. Directly verified embedded C02 MeasureHost.cpp and C01 MeasureConsumer.cpp hashes; changed each single sec!=180 guard to (sec!=30&&sec!=180); reverse substitution byte-identical. Retain180s acceptance for later confirmation without further test source change. All other instrumentation/token/metadata/capacity/QPC/P01/20s post-stop storage wait unchanged. Directly checked five embedded source hashes/round-trips, all32 worst-case ceil((S+H-1)/H) against frozen maxSpans19. Static check of32 combinations/30s/actual S/build targets/400MiB archives. No Windows parser/compilation/field execution in this environment. Verify frozen product and previous binary/source identities on user's machine; build only two separate measurement EXEs, no product CMake target. Reuse SDK and C05 headers, record source/header/new EXE hashes. No manual timing/settings change. Native full 7z and Review excluding raw PCM only, file hashes/volume manifests, -v400m. Nominal raw PCM2652480000B, actual amount depends on failures and excess frames; recommend10GiB free. Submit Review, both manifests and console first; retain full original evidence and provide if needed. No claim of direct PCM byte recheck from Review alone. SDK/raw PCM/restricted source/binaries private.

## Fixed identities
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C07.ps1 | dc65e779ced0d1f8ef8a55f002525fae15132aaefa801692490888ce7c258a5e |
| MeasureHost.cpp (duration guard only) | 90674e5f358e3dcb2fc943eed142ffc070d9336aaaf5e10af257da33fe30ea9a |
| MeasureConsumer.cpp (duration guard only) | 86b000c44c892e56dfd3bf59e52d7c5a9d98d8b97c74659fe90c0eb137c620ed |
| CMakeLists.txt (test-only original C01) | f369fc56e5340e3a99b9b74b5423f93c861c24dc39b650b06b4b2013d1fbcb31 |
| Measure.h (unchanged) | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| R3Schedule.h (unchanged C02 test ABI header) | 2b9a82f0aaa4085c3b09f4b811bbd39468498038ee3f19b46778b83214f1419f |
| Frozen C03 product DLL (prior recorded) | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |