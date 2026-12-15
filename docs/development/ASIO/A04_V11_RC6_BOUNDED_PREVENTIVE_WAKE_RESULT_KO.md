# ASIO v1.1.0-rc.6 — 예방적 400us 상한 두 조건 실측 결과 및 독립 검증 요청
[English](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_RESULT.md) · [지시](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_DIRECTIVE_KO.md) · [준비](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_PREPARATION_KO.md) · [rc.5](A04_V11_RC5_PREVENTIVE_WAKE_RESULT_KO.md)

2026-12-16 KST · 구현자 · ASIO_A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE30_20261216-004351_5c085a89. PCM/terminal 2/2 PASS, 48k 종료 D=.1629ms로 정상 시간축 회복 미완결 HOLD, 88.2k 종료 D=0 P01 PASS. **두 조건 rc.6 미채택 권고, rc.1 성공 정책 보존 권고.** 기존 승인된 44.1/384k rc.4 및 192k rc.2 성공 유지. 추가 수정/실험/자동 통합/Golden 승격 없음.

## 원자료 및 기능검사
Full23177666B/Review1970705B 실제 SHA256 직접 일치. libarchive 전량 추출 Full68/83448083B, Review65/18042586B, 내부 manifest67/67 실제 크기·해시 일치, 공통64/64 동일. 4087852f/89888 records/60.0256475s. 4개 P1/P2 PCM 파일 전량 결정적 uint32(frame*2654435761) XOR 좌우 0x62ed149b/0x93bde741 직접 비교 exact. P0 별도 raw 없음. P0/P1/P2/span generation/seq/frames/half/offset/proof/QPC/epoch/exact flags 일치. 실제 H=S, 32LE stereo type18, 협상 probes PASS, product/callback fault0, stop/child0, 정상 terminal. MSVC configure/build 및 6개 기능검사 exit0, 실제 2changed/30protected/600000 non-target observations/32768 selectors/131072 cap checks. 실제 private diff 4파일 범위 확인, runner 및 내장4개 SHA256 직접 재계산 일치. rc.5 source23/23 before/after 동일, 후보 비수정19/19 field hash 일치. R3Schedule/Rc3RepaymentPolicy/MeasureHost 불변. AdaptiveWake 선택 인자와 NativeDriver 기존 cap 호출·진단 최소 변경 및 정확한 두 대상 ceiling 선택. 실제 바이너리 및 전체 보호 헤더 미제출로 신원은 현장 hash 기록 기반. Golden 및 rc.1~5 DLL 전후 일치, 후보 DLL/측정기 before/after 일치, 임시 등록 정리 현장 기록 확인. 다른30조건 실측 없음. NT10.0.26300.0, Balanced, i9-10900K 20logical, 외부 부하 없음/배경 미통제.

## P01–06 비교
T=H/Fs, prefill 제외 steady endpoint rate/fit/phase/jitter/latency, all gap >2T 및 short gap, CPU sampled QPC/20 logical. T02 취득·전달 경계, 물리 DAC 지연 아님. 상세 CSV 별도.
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

## 조건별 판단
48k: 400us 실제 적용 및 T/8 확인. rc.5 대비 최대 부채1.2137→3.1298ms, 발생량220.5421→543.0940ms, P1/P2 >2T128/294→201/319, short2664→3805. CPU 및 T02 소폭 개선이나 rc.1 대비 비용 높고 종료 부채.1629ms 잔존. PCM/terminal PASS와 정상 시간축 회복 HOLD 구분. 채택하지 않는다.
88.2k: 400us 적용과 T/8 확인, 종료 부채0. rc.5 대비 short919→308, jitter/T02/CPU 개선, 그러나 P1/P2 >2T38/45→71/80 및 최대 부채.6432→1.6315ms. rc.1 대비 순간 부채 감소에도 P03 회귀. 채택 보류 및 rc.1 보존 권고.
단일 관측으로 상한과 OS 원인의 인과 확정 불가. 신규 숫자 합격관문 없음. 기존 30조건 보호는 source/function 근거이며 타이밍 동일성 또는 단일 DLL 32조건 실측 아님. 독립 검증 요청. 비공개 소스/diff/raw 미게시.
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
