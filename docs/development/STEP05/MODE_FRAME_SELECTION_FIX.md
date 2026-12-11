# Designer decision — four-mode PCM frame design FIX (R2)
[한국어](MODE_FRAME_SELECTION_FIX_KO.md)

2026-12-11 KST. Designer decision: Ultra52 / Low Latency72 / Media480 / High Quality4800. Supersedes Low Latency52 assignment in e571084a2d393c85c6d7d61bef2e5b6a9986d634. At48kHz research reference; common minimum declaration1ms (10000 HNS) remains FIX.

|Mode|Frames @48k|Nominal period ms|Measured PCM delivery T02 P50 ms|Upsampling processing|EQ|Filter|Soundfield|
|---|---:|---:|---:|---|---|---|---|
|Ultra|52|1.083333|2.047500 (HQ01, 10s)|OFF|OFF|OFF|OFF|
|Low Latency|72|1.500000|3.025200 (HQ01, 10s)|OFF|OFF|OFF|ON|
|Media|480|10|19.979200 (HQ04, 180s)|OFF|ON|ON|ON|
|High Quality|4800|100|199.961900 (HQ04, 180s)|ON|ON|ON|ON|

Processing combinations are upstream engine profiles; SoundDevice is responsible only for PCM acquisition/delivery. [HQ01](HQ01_FRAME_SCREEN_RESULT.md) same driver52/72 each10s PCM PASS; 72 max jitter .797600ms, abs ppm4.271086, phase1.158300ms vs52 .932967ms/56.177256ppm/1.231300ms. 72 P99 .501900 vs52 .482267ms. Single10s comparison does not establish long-run superiority. Preserve existing frozen R5.2 52 branch 7b933bdb447f37055ef82d9d49b01ed0c0976ecb and evidence; replace only former Low Latency52 design assignment. [HQ04](HQ04_RATIONAL_FRAMES_RESULT.md) 480/4800 180s PCM PASS; 480 P99 .639300/max .968100ms/abs ppm .603367; 4800 .677000/.823000ms/.136187ppm. All four frame design values FIX; close additional exploration unless designer reopens. Long-run direct52/72 comparison, actual engine and DSD512 load, Media load, other formats/shared/lifecycle, integrated latency and independent approval remain open. Non48k mapping and final multi-format capacity contract unresolved. Design decision, not completed product implementation/approval. No product source/binary changes.