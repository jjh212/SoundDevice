# Why we built Sound Device instead of using a virtual cable

English | [한국어](VIRTUAL_AUDIO_COMPARISON_KO.md)

The early Sound Device prototype used VB-CABLE. VB-CABLE and Virtual Audio Cable connect existing applications through playback and recording endpoints. Sound Device serves a different integration need. It gives a local consumer direct access to captured PCM through a versioned WASAPI receiver contract, with frame indices, timestamps and counters for measuring delivery. The public C++ SDK and example show how to use that contract. [VB-CABLE](https://vb-audio.com/Cable/) · [Virtual Audio Cable manual](https://vac.muzychenko.net/en/manual/principles.htm) · [PCM SDK](https://github.com/jjh212/SoundDevice/blob/a9e7677e215bc0b19981854caec8b979644d7646/product/e02/consumer/README.md)

| Project test | Measurement boundary | Result |
| --- | --- | --- |
| **Early VB-CABLE prototype, shared mode** | Test-signal submission → capture, 44.1 kHz | Two reruns averaged **79.68 ms** and **76.69 ms**. Exact sample matches were **77.0685%** and **77.0843%** respectively, with deviation within ±1 LSB at 16-bit precision. A paused TIDAL session was present in the test setup, so the source of the differences was undetermined. |
| **Early VB-CABLE prototype, exclusive mode** | Test-signal submission → capture, 16-bit/44.1 kHz, 300 timing samples | **48.498 / 50.006 / 51.614 ms** minimum / mean / maximum. All **264,600** reference samples matched exactly. |
| **Sound Device, DJMAX WASAPI shared** | Driver capture → independent receiver (P1→P2), 180-second gameplay window | **0.008 / 0.057 / 0.736 ms** minimum / mean / maximum. Mean block interval **10.00 ms**. All **10,482,570** frames in the independently compared run, including preparation and shutdown, matched byte for byte. |
| **Sound Device, DJMAX ASIO** | Driver capture → independent receiver (P1→P2), 180-second gameplay window | **0.003 / 0.015 / 1.198 ms** minimum / mean / maximum. Mean block interval **1.33 ms** at 48 kHz with 64 frames. No missing frames or sequence gaps in the window. One interval exceeded twice the nominal period. Independent byte identity was undetermined for this run. |

The December 9, 2026 prototype used VB-CABLE driver **3.5.2.0**. At a separate exclusive TIDAL test, its **1,536-sample** setting failed to sustain music capture, while **6,144 samples** sustained 51 seconds without panel warnings. Those settings are buffer capacities. TIDAL's absolute capture latency was unmeasured.

The prototype figures start at source submission. The DJMAX latency figures start at driver capture. They establish the project history and the performance of each measured segment. A speed ratio, a current VB-CABLE benchmark or an audible quality ranking would require matched tests. [Sound Device field measurements](https://github.com/jjh212/SoundDevice/blob/d9f7eda03fbb32b8a93cd8eaf4c72bae9fc0bce4/README.md)
