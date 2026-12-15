# ASIO v1.1.0-rc.5 — Two-cell preventive wake field result and independent review request
[한국어](A04_V11_RC5_PREVENTIVE_WAKE_RESULT_KO.md) · [Directive](A04_V11_RC5_PREVENTIVE_WAKE_DIRECTIVE.md) · [Preparation](A04_V11_RC5_PREVENTIVE_WAKE_PREPARATION.md) · [rc.4 result](A04_V11_RC4_SUPPLY_STABILITY_RESULT.md)

2026-12-16 KST · Implementer · field ASIO_A04_V11_RC5_PREVENTIVE_WAKE30_20261216-002926_b8c2baf3. P01 2/2 PASS (implementer), both final D=0. **Recommend holding both rc.5 changes and retaining rc.1 successful policies.** Preserve approved rc.4 44.1/384k and rc.2 192k success. No automatic integration, modification, further trial or Golden promotion.

## Self-check
Direct SHA256 matches Full23138649B/Review1923769B. Complete libarchive extraction Full68/83415338B, Review65/18030577B, internal manifest67/67 sizes/hashes, common64/64 identical. 4086556f/89861 records/60.0077252s. Direct complete comparison of four P1/P2 PCM files against deterministic uint32(frame*2654435761) XOR L/R 0x62ed149b/0x93bde741 exact; no separate P0 raw. P0/P1/P2/span seq/generation, frame/half/offset/proof/QPC/epoch/flags cross-check. Actual H=S/PCM32LE stereo, negotiation and PCM/terminal PASS, stop/child/product/callback fault0. MSVC configure/build and six tests exit0, actual 32pairs/2changed/30protected/600000 non-target observations/32768 selector checks PASS. Actual private diff reviewed: only one selector line in Rc4WakePolicy.h and Rc4WakePolicyTest.cpp changed. rc.4 original before/after23/23 identical; candidate protected21/21 identical. Both embedded files and runner directly rehashed. NativeDriver/MeasureHost/R3Schedule/AdaptiveWake/Rc3RepaymentPolicy unchanged. Actual binaries and complete original headers not submitted; identity from field hashes. Golden and rc.1–4 DLL protection and temporary registration cleanup field-recorded. No other30 field repeats. Windows NT10.0.26300.0, existing Balanced, 20 logical, no imposed load/background uncontrolled.

## P01–06 comparison
T=actual H/Fs; steady rate/phase/jitter/latency excluding prefill; all gap >2T; sampled CPU QPC/20 logical. T02 capture/delivery boundary, not physical DAC latency. Detailed CSV separate.
| Metric | 48k rc.1 / rc.4 / rc.5 | 88.2k rc.1 / rc.4 / rc.5 |
|---|---:|---:|
| P1 ratio % | 99.999275 / 99.999396 / 99.999226 | 99.999957 / 99.999341 / 100.000003 |
| P1/P2 >2T | 61/64 → 124/127 → 128/294 | 34/36 → 90/96 → 38/45 |
| P2 >2T excess ms | 10.704667 / 10.796367 / 34.154800 | 3.216335 / 9.168926 / 3.296818 |
| P2 max gap ms | 3.1407 / 2.1209 / 2.2095 | 1.6246 / 2.0730 / 1.6433 |
| P2 short gaps <T/2 | 63 / 125 / 2664 | 43 / 196 / 919 |
| Peak debt ms | 40.7451 / 1.8703 / 1.2137 | 40.0616 / 1.6591 / .6432 |
| Added/repaid ms | 128.6465 / 75.5883 / 220.5421 | 105.3090 / 83.6821 / 21.4750 |
| Final debt ms | 0 / 0 / 0 | 0 / 0 / 0 |
| P2 jitter P99 ms | .396733 / .394227 / .666567 | .393800 / .400900 / .405668 |
| T02 P99/max ms | .044386/2.6921 → .038700/.9061 → .363593/.7878 | .035600/.5378 → .050300/.4220 → .049050/.4330 |
| CPU % (20 logical) | .296779 / .440024 / .765498 | .377432 / .439908 / .601508 |
| P01 | PASS / PASS / PASS | PASS / PASS / PASS |

| rc.5 diagnostic | 48000/32 | 88200/59 |
|---|---:|---:|
| Frames / records | 1440288/45009 | 2646268/44852 |
| Actual seconds | 30.0049938 | 30.0027314 |
| P1 Hz | 47999.6284873 | 88200.0028818 |
| P1/P2 end phase ms | .232233/.236633 | -.000980/-.005380 |
| Zero-debt plans / expanded | 41679/41679 | 44543/44543 |
| Positive-debt plans / expanded | 3329/3329 | 308/308 |
| Zero/debt peak lead µs | 497.0/497.4 | 496.3/490.6 |
| Zero/debt clipped / samples | 9083/38442;1084/2127 | 6861/43213;68/238 |
| Overdue / extensions | 493/2748 | 51/1706 |
| Repayment cap ticks / cap hits / repayments | 833/2334/3001 | 836/231/296 |
| Tail elapsed ms | 3763.5792 | 2945.4493 |
| Host/consumer max WS MiB | 32.519531/25.855469 | 44.105469/37.578125 |

## Per-cell assessment
48k: peak debt -97.02% vs rc.1, improved vs rc.4, but added debt75.5883→220.5421ms, P2 >2T127→294, short125→2664 and major P2 jitter/T02 P99/CPU regressions. P1 128 vs P2 294 suggests extra delivery-boundary variation, not definitive causation. Do not adopt; retain rc.1 baseline.
88.2k: peak debt -98.39% vs rc.1, improved vs rc.4 P1/P2 >2T90/96→38/45 and added83.6821→21.4750ms. However rc.1 34/36→38/45, excess3.216335→3.296818ms, short43→919, jitter/T02 P99/CPU rise. Hold rc.5 under P03 priority; retain rc.1 baseline. Preserve peak-debt improvement evidence.
Both D=0 preventive expansion observed; T/8 repayment unchanged. Single observations cannot establish causality or repeatability. No new numerical gate. P01 recovery distinct from P03 adoption comparison. Recommendations to protect approved other30 and rc.1 successful policies are not completed integration. Await independent assessment and designer decision. No private source/diff/raw publication.
| Artifact | SHA256 |
|---|---|
| Runner | 1ea8f0833bd86c1a215814c60ba063f46dfd5d4438c3a9a49b60d19599e38c7d |
| DLL (field) | 8019932e2b8187f41115787cf77b6b3890b24c1c0b8f04244621785ee93ff9af |
| MeasureHost.exe (field) | 9bfbb45756657003906edc49425606ec8319f6340dd7d986dfd173f84f667cfe |
| MeasureConsumer.exe (field) | 116e5c771f57092d7ce57f43294a4a271628424fb2f2caf0798b02c36c4cadec |
| Private diff | 066979ac998bac0f6351fb328b18bcdeea4fe15345b3447e1886507bfd0338f6 |
| Full .001 | 25f9169b34a16a0f6f35e0222ca401d4848ae39258b38512e037550110c6fc3b |
| Review .001 | fe4be4e5b1659199165f352bc9f5c88d33c36530d0c063a3b4b9a5c67ac7386b |
| Derived P01–06 CSV | d290cacca0644088ced9f59cfadc5005e92224ddc44de1e1af520bbdcf3ef306 |
