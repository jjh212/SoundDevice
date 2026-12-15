# ASIO v1.1.0-rc.5 — 두 조건 예방적 선행 예약 실측 결과 및 독립 검증 요청
[English](A04_V11_RC5_PREVENTIVE_WAKE_RESULT.md) · [지시](A04_V11_RC5_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [준비](A04_V11_RC5_PREVENTIVE_WAKE_PREPARATION_KO.md) · [rc.4 결과](A04_V11_RC4_SUPPLY_STABILITY_RESULT_KO.md)

2026-12-16 KST · 구현자 · 현장 ASIO_A04_V11_RC5_PREVENTIVE_WAKE30_20261216-002926_b8c2baf3. P01 2/2 PASS(구현자), 종료 D=0 전부. **두 조건 rc.5 채택 보류, rc.1 성공 정책 보존 권고.** 44.1/384k rc.4 채택 승인 및 192k rc.2 성공 보존. 자동 통합·수정·추가 실험·Golden 승격 없음.

## 자체검수
Full 23138649B/Review 1923769B SHA256 직접 일치. libarchive 전량 추출 Full68/83415338B, Review65/18030577B, 내부 manifest67/67 실제 크기·SHA256 일치, 공통64/64 동일. 4086556f/89861 records/60.0077252s. 4개 P1/P2 PCM 파일을 결정적 uint32(frame*2654435761) XOR 좌우 0x62ed149b/0x93bde741와 전량 직접 대조 exact. P0 별도 raw 없음. P0/P1/P2/span seq/generation, frame/half/offset/proof/QPC/epoch/flags 일치. actual H=S/PCM32LE stereo, 협상 및 PCM/terminal PASS, stop/child/product/callback fault0. MSVC configure/build 및 6 기능검사 exit0, 실제 32pairs/2changed/30protected/600000 non-target observations/32768 selector checks PASS. 실제 private diff 검토: Rc4WakePolicy.h 선택자 한 줄과 Rc4WakePolicyTest.cpp만 변경. rc.4 before/after source23/23 동일, 후보 보호21/21 동일. 두 내장 파일 및 runner 직접 재해시 일치. NativeDriver/MeasureHost/R3Schedule/AdaptiveWake/Rc3RepaymentPolicy 변경 없음. 실제 DLL 및 전체 원본 헤더는 미제출, 현장 해시로 신원 확인. Golden·rc.1~4 DLL 보존 및 임시 등록 복구 현장 기록 확인. 다른 30조건 재실측 없음. Windows NT10.0.26300.0, 기존 Balanced, 20 logical, 외부 부하 없음/배경 미통제.

## P01–06 비교
T=actual H/Fs, prefill 제외 steady rate/phase/jitter/latency, all gap >2T, CPU sampled QPC/20 logical. T02 취득·전달 경계, 물리 DAC 지연 아님. 상세 CSV 별도.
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

## 조건별 판단
48k: rc.1 대비 peak debt 97.02% 감소, rc.4 대비 peak 개선이나 누적 debt 75.5883→220.5421ms, P2 >2T 127→294, short125→2664, P2 jitter/T02 P99/CPU 크게 악화. P1 128 vs P2 294는 전달 경계 추가 변동의 단서이며 원인 확정 아님. rc.5 미채택, rc.1 baseline 보존 권고.
88.2k: peak debt rc.1 대비98.39% 감소, rc.4 대비 P1/P2 >2T90/96→38/45, added83.6821→21.4750ms. 그러나 rc.1 34/36 대비38/45, excess3.216335→3.296818ms, short43→919, jitter/T02 P99/CPU 증가. P03 우선 규범상 rc.5 보류, rc.1 baseline 보존 권고. 개선된 순간 부채 기술 증거 보존.
두 조건 D=0 preventive 확대 실제 확인, T/8 회수 불변. 단일 관측으로 인과/재현성 보장 불가. 신규 숫자 합격관문 없음. P01 정상 시간축 회복과 P03 비교 채택 판단 구분. 승인된 기존 30조건 및 rc.1 성공 정책 보호 권고는 실제 통합 완료 아님. 독립 판정 및 설계자 결정 대기. 비공개 소스/diff/raw 미게시.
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
