# ASIO v1.1.0-rc.4 — 4조건 공급 안정성 실측 결과 및 독립 검증 요청
[English](A04_V11_RC4_SUPPLY_STABILITY_RESULT.md) · [지시](A04_V11_RC4_SUPPLY_STABILITY_DIRECTIVE_KO.md) · [준비](A04_V11_RC4_SUPPLY_STABILITY_PREPARATION_KO.md) · [rc.3 결과](A04_V11_RC3_44100_RECOVERY_RESULT_KO.md)

2026-12-16 KST · 구현자 · ASIO_A04_V11_RC4_SUPPLY_STABILITY30_20261216-001646_a843c489. **P01 4/4 PASS(구현자), 종료 debt0 전부. 44.1/384k 변경 채택 권고(비용 명시), 48/88.2k 변경 보류 및 기존 성공 정책 보존 권고.** 실제 소스 추가 변경 없음. 독립 판정·설계자 확정 전 Golden v1.0.0 유지.

## 원자료 및 자체검수
Full 209620122B 및 Review 4069316B SHA256 직접 일치, libarchive 전량 추출 Full100/307385543B, Review93/36427262B, 내부 manifest99/99 크기·SHA 일치, 공통92/92 일치. 16934901f/180531 records/120.0391439s. P1/P2 8개 PCM 파일 전량 결정적 uint32(frame*2654435761) XOR 좌우 0x62ed149b/0x93bde741 직접 비교 exact; P0 별도 raw 없음. P0/P1/P2/span generation/seq/frame/half/proof/QPC/epoch/flags 일치. 실제 H=S, PCM32LE stereo type18, 협상 probes PASS, product/callback fault0, stop/child0, 정상 terminal. Windows MSVC configure/build 및 6개 기존/신규 기능검사 exit0, Rc4WakePolicyTest 32pairs/4changed/28protected/560000 동일 관측/32768 selector checks. 실제 diff 검토: NativeDriver/MeasureHost/CMakeLists 변경, 신규 Rc4WakePolicy.h/Test.cpp. 로컬 내장 5개/runner 재해시 일치. rc.3 21개 원본 before/after 동일 및 18개 비수정 입력 field hash 일치; R3Schedule/AdaptiveWake/Rc3RepaymentPolicy 불변. 실제 정책과 회수 상한 일치, D=0 확대는 44100/29만. 기존 28조건 신규 실측 없음. Golden 및 rc.1/2/3 DLL 보존, rc.4 before/after 동일, 임시 등록 정리 field 기록. 바이너리 및 전체 원본 헤더 미제출로 field hash 기반. 비대상 공통 코드 분기 비용/실제 타이밍 동일성 증명 아님. Windows NT10.0.26300.0, Balanced, 20 logical, 외부 부하 없음/배경 미통제.

## P01–06 비교
T=actual H/Fs; prefill 제외 steady fit/phase/jitter/latency, all gap >2T, CPU sampled QPC/20 logical. T02 취득·전달 경계(물리 DAC 지연 아님). 세부 CSV 별도.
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

## 조건별 판단 및 채택 권고
44.1k/29: P1 >2T 259→142(-45.17%), P2 326→243(-25.46%), excess36.947→27.295ms, short2510→2093, 최대 debt2.5381→2.1889ms, 누적 debt929.0107→224.7570ms(-75.81%). D=0 preventive 실제 peak lead494.1us. 지터 P99 거의 유지, T02 P99 0.164346→0.301384ms 및 CPU0.689996→0.861656% 회귀, max T02 개선. P03 우선에 따라 비용 수용을 전제로 rc.4 채택 권고.
48k/32: peak debt 95.41% 감소, P2 max gap 및 T02 개선하나 P1/P2 >2T 약 2배, short 증가 및 CPU 비용 증가. P03 우선 원칙으로 기존 rc.1 정책 유지 권고; 순간 부채 감소 증거 보존. 88.2k/59: peak debt95.86% 감소, P1/P2 >2T 및 excess/short 증가, P99 jitter/T02/CPU 회귀. 기존 rc.1 정책 유지 권고. 384k/256: peak debt96.64% 감소, P1/P2 >2T118/128→72/71, excess16.630→7.018ms, jitter/T02/CPU 개선. short72→155 증가 명시, rc.4 채택 권고.
P1 >2T 합계472→428, P2 554→537. 합계 개선으로 개별 회귀 숨기지 않음. 네 조건 종료 debt0 및 실제 공급률 약100%. P1/P2 차이는 전달 경계의 영향 가능성을 나타내지만 OS 원인 단정 불가. 단일 관측으로 재현성/인과 보장 불가. 신규 수치 합격관문 없음. 권고는 실제 제품 적용/승격이 아니며 자동 변경/추가 실험 없음. 누적 성공 32/32는 다른 DLL 증거, 단일 DLL 전수 실측 아님. 비공개 소스/diff/raw 공개 금지.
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
