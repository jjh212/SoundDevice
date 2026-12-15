# ASIO A04 — C03 H64/S64 48 kHz 180-second field preparation
[한국어](A04_H64_S64_FIELD_PREPARATION_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_H64_S64_DIRECTIVE.md) · [Public core update](A04_H64_S64_CORE_PROGRESS.md).

Designer-supplied archive and three original runners matched recorded SHA256; all 24 embedded inputs (13+6+5) verified. Change only the multiplier 68→64 in the actual private CaptureCore.h supply mapping. C03 NativeDriver/R3Schedule/R3ScheduleTest and A03 C05 Adapter/Queue/Supply/Identity/Transport byte identical. Original C02 180s Host and C01 180s Consumer byte identical (restore the C07 duration guard to original C01 hash). Keep the C02 measurement R3Schedule.h in its own directory; use the common candidate header. CMake only combines four targets and adjusts include paths. No change to prior DLL/SYS, WASAPI S68, ABI v1, IPC v2/schema v1, H getter, PCM or ownership contract. All 14 candidate embedded files verified; no overwrite of prior successful artifacts.

Self-check using actual candidate SDK-independent private headers: GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror and Clang C++20 -O1 -g with same warnings plus ASan/UBSan both build/run exit0. 56 rate/H cases, 3,788,914 frames / 30,311,312 bytes / 28,348 records exact, H=S single span for eight rates, H!=S tail, sequence, backpressure, abort and restart. Record stays 5024 bytes. Unchanged C03 R3ScheduleTest passes 40 synthetic schedules on both toolchains (includes original S68 representative cases). Not Windows field measurements.

Field runner: isolated Run_ASIO_A04_H64_S64.ps1 derived from C07, single 48kHz H64/S64 stereo PCM32LE 180s. Verify existing SDK/source/DLL identities, build new DLL, Host, Consumer and scheduler unit; temporary COM registration/cleanup; same P01–06 instrumentation, token and full byte comparisons. Check 180s normal termination and actual H/S metadata. Native 7z -v400m full/review plus hashes; keep raw evidence local, submit Review first. No imposed external load; actual background uncontrolled. Analyze first actual P01, realtime supply and P02–06 comparisons before seven remaining rates; no new numerical gate. Windows build, PowerShell parser and field run not performed; no product adoption or A04 approval. Private runner and restricted source delivered only in private chat; GitHub records hashes and documentation only.

| File | SHA256 |
|---|---|
| Input archive | b2c2d57b8adc48d39eff87d149fe10fb35e2bad694afc3a3dc9b7f0bcad43569 |
| A03 C05 runner | c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd |
| A04 C03 runner | b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70 |
| A04 C07 runner | dc65e779ced0d1f8ef8a55f002525fae15132aaefa801692490888ce7c258a5e |
| Candidate CaptureCore.h | 10dcb778c973e1bd7e3ea10a2d304a136512c2f510fc78278cfe66e73cd95059 |
| NativeDriver.cpp | b5bb81ce26435821439d92d9e57ddd4ac229009cf50c4edcc2c2b6797f87bfa2 |
| C03 R3Schedule.h | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
| C02 MeasureHost.cpp | ea1beabe9888a0013de75e85147d238e03e7d56b5265cdad93dedf97c6e72b09 |
| C01 MeasureConsumer.cpp | 6d2da46dc6f64fc2a5e894da3413f7034e5ea7f4d048694f0b083a0ef838b8ec |
| CMakeLists.txt | fa4e33677b835fcd13b518ee55cc41f9cc512ce6c24fc2b7b2a16be85a2beb54 |
| Run_ASIO_A04_H64_S64.ps1 | 15a6b45e682fd0dd50fcc59c54a29caf4e847f357f731da5b17b6aa6295120b5 |
