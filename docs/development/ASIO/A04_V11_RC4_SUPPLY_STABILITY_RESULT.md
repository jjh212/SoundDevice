# ASIO v1.1.0-rc.4 — Four-cell supply stability field result and independent review request
[한국어](A04_V11_RC4_SUPPLY_STABILITY_RESULT_KO.md) · [Directive](A04_V11_RC4_SUPPLY_STABILITY_DIRECTIVE.md) · [Preparation](A04_V11_RC4_SUPPLY_STABILITY_PREPARATION.md) · [rc.3](A04_V11_RC3_44100_RECOVERY_RESULT.md)

2026-12-16 KST · Implementer · ASIO_A04_V11_RC4_SUPPLY_STABILITY30_20261216-001646_a843c489. **P01 4/4 PASS (implementer), all final debt zero. Recommend 44.1/384k changes with stated costs; hold 48/88.2k changes and retain earlier successful policies.** No further source modification. Preserve Golden v1.0.0 pending independent review/designer decision.

## Evidence and checks
Direct SHA256 matches Full209620122B and Review4069316B. Complete libarchive extraction Full100/307385543B, Review93/36427262B; internal manifest99/99 size/hash matches, common92/92 identical. 16934901f/180531 records/120.0391439s. All eight P1/P2 PCM files directly compared against deterministic uint32(frame*2654435761) XOR L/R 0x62ed149b/0x93bde741; exact; no separate P0 raw. P0/P1/P2/span generation/seq/frame/half/proof/QPC/epoch/flags cross-checked. Actual H=S, PCM32LE stereo type18, negotiation probes PASS, product/callback fault0, stop/child0, normal terminal. MSVC configure/build and six tests exit0; Rc4WakePolicyTest 32pairs/4changed/28protected/560000 identical observations/32768 selector checks. Reviewed actual diff: NativeDriver/MeasureHost/CMakeLists modified, Rc4WakePolicy.h/Test.cpp new. Five embedded sources and runner directly rehashed. All 21 rc.3 original before/after records identical; 18 unchanged inputs field hash matched; R3Schedule/AdaptiveWake/Rc3RepaymentPolicy unchanged. Actual policy/cap matched; D=0 expansion only 44100/29. No other 28 field tests. Golden and rc.1/2/3 DLLs preserved, rc.4 before/after matched, temporary registration cleanup field-recorded. Binary/full original headers not submitted, identity relies on field hashes. No claim of identical runtime timing for non-targets with common branch cost. Windows NT10.0.26300.0, Balanced, 20 logical, no imposed load/background uncontrolled.

## P01–06 comparison
T=actual H/Fs; steady fit/phase/jitter/latency excluding prefill; all gap >2T; CPU sampled QPC/20 logical. T02 is capture/delivery boundary latency, not physical DAC latency. Detailed CSV separately provided.
| Metric | 44100/29 rc.3→rc.4 | 48000/32 rc.1→rc.4 | 88200/59 rc.1→rc.4 | 384000/256 rc.1→rc.4 |
|---|---:|---:|---:|---:|
| P1 ratio % | 99.998511→99.999837 | 99.999275→99.999396 | 99.999957→99.999341 | 99.999684→99.999203 |
| Peak debt ms | 2.5381→2.1889 | 40.7451→1.8703 | 40.0616→1.6591 | 49.4906→1.6609 |
| Final debt ms | 0→0 | 0→0 | 0→0 | 0→0 |
| Repaid debt ms | 929.0107→224.7570 | 128.6465→75.5883 | 105.3090→83.6821 | 176.4529→74.4160 |
| P1/P2 >2T | 259/326→142/243 | 61/64→124/127 | 34/36→90/96 | 118/128→72/71 |
| P2 >2T excess ms | 36.947166→27.294763 | 10.704667→10.796367 | 3.216335→9.168926 | 16.629733→7.018133 |
| P2 max gap ms | 2.7770→2.1810 | 3.1407→2.1209 | 1.6246→2.0730 | 2.3509→2.1052 |
| P2 short gaps <T/2 | 2510→2093 | 63→125 | 43→196 | 72→155 |
| P2 jitter P99 ms | .657496→.657396 | .396733→.394227 | .393800→.400900 | .409839→.392821 |
| T02 P99/max ms | .164346/1.7558→.301384/.6262 | .044386/2.6921→.038700/.9061 | .035600/.5378→.050300/.4220 | .046000/1.7923→.041900/.3775 |
| CPU % (20 logical) | .689996→.861656 | .296779→.440024 | .377432→.439908 | .328118→.275959 |
| P01 | PASS→PASS | PASS→PASS | PASS→PASS | PASS→PASS |

| rc.4 diagnostics | 44100/29 | 48000/32 | 88200/59 | 384000/256 |
|---|---:|---:|---:|---:|
| Frames / records | 1323502/45638 | 1440288/45009 | 2647271/44869 | 11523840/45015 |
| Actual seconds | 30.011248 | 30.005466 | 30.0134095 | 30.0090204 |
| Zero debt plans / expanded | 43655/43655 | 43909/0 | 43621/0 | 43876/0 |
| Positive debt plans / expanded | 1982/1982 | 1099/1099 | 1247/1247 | 1137/1137 |
| Zero/debt peak lead µs | 494.1/482.0 | 333.3/470.3 | 334.4/485.8 | 333.3/470.8 |
| Zero/debt first-arm clips | 9347/574 | 20000/156 | 20487/279 | 20812/294 |
| Zero/debt first-arm samples | 40423/941 | 43892/990 | 43595/1036 | 43835/903 |
| Overdue / extension | 508/2841 | 171/2179 | 179/2275 | 159/2370 |
| Added/repaid ms | 224.7570/224.7570 | 75.5883/75.5883 | 83.6821/83.6821 | 74.4160/74.4160 |
| Repayment cap ticks (10MHz) | 1643 | 833 | 836 | 833 |
| Tail elapsed ms | 3769.8864 | 1687.3656 | 1617.9872 | 1632.6342 |

## Per-cell assessment and recommendation
44.1k/29: P1 >2T 259→142(-45.17%), P2 326→243(-25.46%), excess36.947→27.295ms, short2510→2093, peak debt2.5381→2.1889ms, cumulative debt929.0107→224.7570ms(-75.81%). Actual D=0 preventive peak lead494.1us. P99 jitter nearly unchanged; T02 P99 .164346→.301384ms and CPU .689996→.861656% regress, max T02 improves. Recommend rc.4 on P03 priority subject to accepting costs.
48k/32: peak debt -95.41%, max P2 gap and T02 improve, but P1/P2 >2T approximately double, short gaps and CPU rise. Recommend retaining rc.1 policy on P03 priority; preserve peak-debt improvement evidence. 88.2k/59: peak debt -95.86%, P1/P2 >2T, excess, short gaps, P99 jitter/T02 and CPU regress. Retain rc.1 policy. 384k/256: peak debt -96.64%, P1/P2 >2T118/128→72/71, excess16.630→7.018ms, jitter/T02/CPU improve. Short gaps72→155 noted; recommend rc.4.
P1 >2T total472→428, P2 554→537. Aggregate improvement does not conceal individual regressions. All final debt0, actual supply near100%. P1/P2 difference suggests potential delivery-boundary influence, not established OS causation. Single observations do not establish repeatability or causality. No new numerical gate. Recommendations are not applied product changes or promotion. No automatic source changes or additional trials. Cumulative 32/32 evidence across different DLLs is not a single-DLL field matrix. Private source/diff/raw not published.
| Artifact | SHA256 |
|---|---|
| Runner | fc6f755ebba5740ae14f503c3b12cad41990a45a7fbd4eb08d4abe2216c27c4b |
| Candidate DLL (field) | 3305ab77de3de839fdbf52704088e068cc0029df85463c9a15bf2f2e20cb6ca1 |
| MeasureHost.exe (field) | fa68315c9c722d13e651cc178355c19d48c4786aa63839c5bfefbb4879de12a5 |
| MeasureConsumer.exe (field) | a3ee73c56e4b9157bf036883969f5ca851ddbbebc40078ce3669d5645b200efc |
| Private diff | 629f252e37389e830bb1a23885a59ba8fdcfe20c06b1b09209b9424bcf6fc511 |
| Full .001 | 8b5d6967f87cf3a2e356e45250ee9239496ff6f0a6dede70696fd07dcecf37a0 |
| Review .001 | 74cfd29c26ef25f05836f734340484db7db148115499e413944dced2c522f7a5 |
| Derived P01–06 CSV | c770f1f2943451e2b06c05e25ebbdc08ced22122f7807397c0550e10b98b0953 |
