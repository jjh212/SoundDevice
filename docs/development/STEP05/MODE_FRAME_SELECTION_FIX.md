# Designer decision — mode-specific PCM frame selection FIX
[한국어](MODE_FRAME_SELECTION_FIX_KO.md)

2026-12-11 KST. Designer decision: Media480 / High Quality4800. Freeze frame selection at48kHz research reference; keep common minimum declaration1ms (10000 HNS). Existing Ultra/Low Latency FIX 7b933bdb447f37055ef82d9d49b01ed0c0976ecb unchanged.

|Mode|Frames @48k|Nominal period ms|PCM acquisition/delivery T02 P50 ms|Upsampling processing|EQ|Filter|Soundfield|
|---|---:|---:|---:|---|---|---|---|
|Ultra|52|1.083333|Existing R5.2 evidence|OFF|OFF|OFF|OFF|
|Low Latency|52|1.083333|Existing R5.2 evidence|OFF|OFF|OFF|ON|
|Media|480|10|19.979200|OFF|ON|ON|ON|
|High Quality|4800|100|199.961900|ON|ON|ON|ON|

Processing combinations are upstream engine profile definitions; SoundDevice is responsible only for PCM acquisition/delivery. [HQ04 result](HQ04_RATIONAL_FRAMES_RESULT.md): same1ms/19200B/7 credits, each180s, PCM gate5/5. 480 P99 .639300ms, max .968100ms, abs ppm .603367; 4800 P99 .677000ms, max .823000ms, abs ppm .136187. Close additional frame exploration unless designer reopens. Actual DSD512 load specified in [independent directive](HQ04_FRAME_SELECTION_DIRECTIVE.md) was not performed in HQ04 separate-output YouTube test. Actual DSD512 and Media load, other formats/shared/lifecycle, integrated latency and independent product approval remain open. Selection FIX is a design decision, not completed implementation or product approval. Mapping outside48kHz and final multi-format capacity contract unresolved. No existing product code/binary changes. Prefer reusing HQ04 package/tester for load verification, preserving identity/signing/recovery gates.