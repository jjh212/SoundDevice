# ASIO v1.1.0-rc.6 — Two-cell preventive 400us cap field result and independent review request
[한국어](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_RESULT_KO.md) · [Directive](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_DIRECTIVE.md) · [Preparation](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_PREPARATION.md) · [rc.5](A04_V11_RC5_PREVENTIVE_WAKE_RESULT.md)

2026-12-16 KST · Implementer · ASIO_A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE30_20261216-004351_5c085a89. PCM/terminal 2/2 PASS. 48k final D=.1629ms, recovery incomplete HOLD; 88.2k final D=0 P01 PASS. **Recommend not adopting either rc.6 policy and retaining rc.1 successful policies.** Preserve approved rc.4 44.1/384k and rc.2 192k success. No additional modification/trial/automatic integration/Golden promotion.

## Evidence and functional checks
Direct SHA256 matches Full23177666B/Review1970705B. Complete libarchive extraction Full68/83448083B, Review65/18042586B, internal manifest67/67 actual sizes/hashes matched, common64/64 identical. 4087852f/89888 records/60.0256475s. All four P1/P2 PCM files directly compared to deterministic uint32(frame*2654435761) XOR L/R 0x62ed149b/0x93bde741; exact. No separate P0 raw. P0/P1/P2/span generation/seq/frames/half/offset/proof/QPC/epoch/exact flags matched. Actual H=S, 32LE stereo type18, negotiation probes PASS, product/callback fault0, stop/child0, normal terminal. MSVC configure/build and six tests exit0, actual 2changed/30protected/600000 non-target observations/32768 selectors/131072 cap checks. Actual private diff four-file scope inspected, runner and four embedded source SHA256 directly rehashed. rc.5 sources23/23 before/after identical, candidate unchanged19/19 field hashes matched. R3Schedule/Rc3RepaymentPolicy/MeasureHost unchanged. AdaptiveWake optional parameter, minimal existing cap call/diagnostic change in NativeDriver, exact two-target ceiling selection. Actual binaries and complete protected headers not submitted; identities based on field hashes. Golden and rc.1–5 DLL before/after matched, candidate DLL/tools before/after matched, temporary registration cleanup field-recorded. Other30 not rerun. NT10.0.26300.0, Balanced, i9-10900K 20 logical, no imposed load/background uncontrolled.

## P01–06 comparison
T=H/Fs; steady endpoint rate/fit/phase/jitter/latency excluding prefill; all gap >2T and short gap; sampled CPU QPC/20 logical. T02 capture/delivery boundary, not physical DAC latency. Detailed CSV separately provided.
| Metric | 48k rc.1 / rc.4 / rc.5 / rc.6 | 88.2k rc.1 / rc.4 / rc.5 / rc.6 |
|---|---|---|
| P1 ratio % | 99.999275 / 99.999396 / 99.999226 / 99.998387 | 99.999957 / 99.999341 / 100.000003 / 99.999054 |
| P1/P2 >2T | 61/64 / 124/127 / 128/294 / 201/319 | 34/36 / 90/96 / 38/45 / 71/80 |
| P2 >2T excess ms | 10.704667 / 10.796367 / 34.154800 / 39.147267 | 3.216335 / 9.168926 / 3.296818 / 6.867822 |
| P2 max gap ms | 3.1407 / 2.1209 / 2.2095 / 2.1185 | 1.6246 / 2.0730 / 1.6433 / 2.5242 |
| P2 short gaps <T/2 | 63 / 125 / 2664 / 3805 | 43 / 196 / 919 / 308 |
| Peak debt ms | 40.7451 / 1.8703 / 1.2137 / 3.1298 | 40.0616 / 1.6591 / .6432 / 1.6315 |
| Added debt ms | 128.6465 / 75.5883 / 220.5421 / 543.0940 | 105.3090 / 83.6821 / 21.4750 / 56.3337 |
| Final debt ms | 0 / 0 / 0 / .1629 | 0 / 0 / 0 / 0 |
| P2 jitter P99 ms | .396733 / .394227 / .666567 / .666567 | .393800 / .400900 / .405668 / .391266 |
| T02 P99/max ms | .044386/2.6921 / .038700/.9061 / .363593/.7878 / .360582/.7403 | .035600/.5378 / .050300/.4220 / .049050/.4330 / .043134/.4115 |
| CPU % (20 logical) | .296779 / .440024 / .765498 / .731458 | .377432 / .439908 / .601508 / .439916 |
| P01 | PASS / PASS / PASS / HOLD | PASS / PASS / PASS / PASS |

| rc.6 diagnostic | 48000/32 | 88200/59 |
|---|---:|---:|
| Frames/records | 1440640/45020 | 2647212/44868 |
| Actual seconds | 30.0128371 | 30.0128104 |
| P1/P2 endpoint Hz | 47999.2259221/47998.673047 | 88199.1660633/88199.151076 |
| P1/P2 end phase ms | .484000/.829700 | .283772/.288872 |
| P1 >2T excess/max gap ms | 20.870700/2.0320 | 6.000638/2.5181 |
| Zero-debt plans/expanded | 36261/36261 | 44029/44029 |
| Positive-debt plans/expanded | 8758/8758 | 838/838 |
| Base/expanded cap ticks | 3333/4000 | 3344/4000 |
| Zero/debt peak lead µs | 399.7/399.2 | 392.0/390.8 |
| Zero/debt clipped/samples | 15571/33751;4320/6061 | 14757/43782;434/687 |
| Zero/debt max entry lateness ms | 1.3547/1.3239 | 1.8481/.9956 |
| Overdue/extensions | 1133/4449 | 126/1940 |
| Repaid ms | 542.9311 | 56.3337 |
| Repayment cap ticks/hits/repayments | 833/5799/7343 | 836/602/755 |
| Tail elapsed ms | 3213.3743 | 2094.3663 |
| Host/consumer max WS MiB | 32.539062/25.863281 | 44.113281/37.597656 |

## Per-cell assessment
48k: actual 400us cap and T/8 verified. Compared with rc.5, peak debt1.2137→3.1298ms, added220.5421→543.0940ms, P1/P2 >2T128/294→201/319, short2664→3805. Slight CPU/T02 improvement but costs remain higher than rc.1 and final debt .1629ms. Distinguish PCM/terminal PASS from real-time recovery HOLD. Do not adopt.
88.2k: actual 400us/T/8 verified; final debt0. Compared with rc.5 short919→308, jitter/T02/CPU improve, but P1/P2 >2T38/45→71/80 and peak debt.6432→1.6315ms. P03 regresses vs rc.1 despite peak debt reduction. Hold and retain rc.1.
Single observation cannot establish cap or OS causation. No new numerical acceptance gate. Other30 protection rests on source/function checks, not identical runtime timing or a single-DLL 32-cell field run. Request independent review. No private source/diff/raw publication.
| Artifact | SHA256 |
|---|---|
| Runner | 4ef8e87b64bac1edd9d1cedc79a33c910b1227cfdfbb97e51f0effe7e7c94f0c |
| Candidate DLL (field) | d2dc120c459daab0bc339c15b682b6a9464aa807fc91a025080bcfdd32383d88 |
| MeasureHost.exe (field) | 5d31a076d34c396a0b194b1658aee6b2962f3c1155d1c6c7232427335700693d |
| MeasureConsumer.exe (field) | d850d306ba02c8c5d52abd83a984c1f90efbf64ca79bf0805fcb4ab855ea5c6a |
| Private diff | 3c96a5536727745a376320bc1dafbaba4bfb8bb70b1b376a185c6c5092bbeda3 |
| Full .001 | c58c4b388636c84a92b21b637b0d733429a1d70af37cfd6e8ae66c5da504ca0e |
| Review .001 | 891d08cb0b1f2d8cc0ae3759591f8ed4666f76cd31184bece910de9af91ccc04 |
| Derived P01–06 CSV | d82fd3c0cf2e79b7bac9b744267c2e8e40a7208eb37c634bc2c72206a80c6984 |
