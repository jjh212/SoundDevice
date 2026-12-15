# ASIO v1.1.0-rc.2 — H32 두 조건 클럭 회복 실측 결과 및 독립 검증 요청
[English](A04_V11_RC2_H32_RECOVERY_RESULT.md) · [지시](A04_V11_RC2_H32_RECOVERY_DIRECTIVE_KO.md) · [준비](A04_V11_RC2_H32_RECOVERY_PREPARATION_KO.md) · [rc.1](A04_V11_RC1_MATRIX30_RESULT_KO.md)

2026-12-15 KST · 구현자 · 현장 ASIO_A04_V11_RC2_H32_RECOVERY30_20261215-234347_1ddb32e5. 192k/128 정상 시간축 회복 및 종료 debt0. 44.1k/29 최대 및 종료 부채 대폭 감소했으나 종료 0.8201ms 잔존, 회복 목표 미완결(HOLD). PCM exact/정상 terminal/협상 2/2 PASS. 새로운 숫자 합격관문 없음. rc.2 전체 채택 요청하지 않으며 독립 판정 요청. ASIO v1.0.0 Golden 및 rc.1 성공 30조건 보존, 자동 추가 실험 없음.

## 원자료 및 기능검사
Full 104865349B/Review 2095365B SHA256 직접 일치. libarchive 전량 추출 Full60/Review57 파일, 내부 manifest59/59 실제 크기·SHA256 일치, 공통56/56(manifest 포함) 동일, ReviewScope 별도. 4 PCM 파일의 총 논리 7085067f/90651 records/60.0191149s에 대해 500000f 단위 deterministic uint32(frame*2654435761) XOR 좌우 0x62ed149b/0x93bde741 전량 P1/P2 일치; 별도 P0 raw 없음. P0/P1/P2/span generation/seq/half/offset/frame/proof/epoch/QPC/flags 대조 일치. 두 조건 actual H=S, PCM32LE stereo type18, product/callback fault0, stop/child0, normal terminal. 두 rate 실제 getter, Hmin-1 및 4097 거부, Hmin/Hmin+1/4096 수용, prepared rate 변경 거부. MSVC configure/build 및 4개 unit test exit0(40/48/40/32 조합). i9-10900K 20 logical, Windows NT10.0.26300.0, Balanced, 외부 부하 없음/배경 미통제. rc.1 source18개 before/after 동일, 후보 보호14개 현장 hash, 신규 내장 5개 로컬 직접 재해시 일치. private diff 직접 재해시 및 변경 파일 범위 확인(AdaptiveWake/NativeDriver/MeasureHost/CMakeLists 기존4 + RecoveryWakeTest 신규). R3Schedule.h 현장 hash a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b 보존. 후보/rc.1/Golden DLL 전후 일치 및 등록 정리 현장 기록 확인. 실제 바이너리는 제출되지 않아 직접 재해시 아님. 비대상 30조건 신규 실측 없음.

## P01–06 비교
T=actual H/Fs, prefill 제외 steady fit/phase/jitter/latency, all gap >2T, sampled CPU/20 logical. T02는 취득·전달 경계, 물리 DAC 지연 아님. 상세 2행 derived CSV 별도 제공.
| Metric | 44.1k/29 rc.1 → rc.2 | 192k/128 rc.1 → rc.2 |
|---|---:|---:|
| P1 observed Hz | 43962.644709→44097.858086 | 191877.091416→191999.774557 |
| P1 ratio % | 99.688537→99.995143 | 99.935985→99.999883 |
| Added debt ms | 1343.8885→579.1783 | 172.8522→77.1601 |
| Repaid ms | 1250.6102→578.3582 | 154.0150→77.1601 |
| Peak/end debt ms | 104.4865/93.2783→2.2923/0.8201 | 57.1384/18.8372→1.9283/0 |
| P1/P2 end phase ms | 93.4480/93.4726→1.4577/1.4310 | 19.2078/19.2005→.0352/.0609 |
| P1/P2 >2T | 218/228→188/247 | 135/136→91/99 |
| P2 >2T excess ms | 27.789854→28.281792 | 15.004367→8.709100 |
| P2 short gaps <T/2 | 707→1733 | 63→213 |
| P2 jitter P99 ms | .599440→.657124 | .401955→.397733 |
| T02 P99/max ms | .0710/.4509→.128263/1.4474 | .0415/.6690→.0514/.6776 |
| Combined CPU % (20 logical) | .372352→.632554 | .385342→.434797 |
| Host/consumer max WS MiB | 31.406/24.738→31.410/24.734 | 75.797/69.293→75.785/69.293 |

| rc.2 diagnostics | 44.1k/29 | 192k/128 |
|---|---:|---:|
| Frames / records | 1323531 / 45639 | 5761536 / 45012 |
| Actual seconds | 30.0122732 | 30.0068417 |
| Debt-active/expanded plans | 9237/9237 | 1183/1183 |
| Recovery arms / samples | 6830/6830 | 955/955 |
| Recovery clipped | 3083 | 282 |
| Peak applied lead µs | 486.7 | 458.5 |
| Repayment at T/8 cap / repayment plans | 6320/7739 | 828/1026 |
| Overdue / temporary extensions | 1155/4268 | 170/2081 |
| Tail elapsed ms | 2316.2253 | 1674.688 |
| PCM exact / terminal | PASS / PASS | PASS / PASS |
| Implementer recovery assessment | INCOMPLETE / HOLD | PASS |

## 기술 판단
44.1k: 부채 발생량 56.90% 감소, 최대 97.81% 감소, 잔여 99.12% 감소. 회수율 578.3582/579.1783=99.8584%. P2 2T 초과/short gap/지터/전달 tail/CPU 회귀. 종료 위상 약1.46ms, debt .8201ms 구분. 192k: 부채 발생량 55.36% 감소, 최대 96.63% 감소, 종료0, P2 2T 초과 및 P99 jitter 개선, short gap/T02/CPU 비용 증가. 실제 확장 lead가 base cap(328.7/333.3us)을 넘어선 것을 확인; 회계 added=repaid+final. 두 조건 회수 cap 도달 횟수가 많지만 T/8 자체가 실패 원인인지는 확정 불가. 단일 관측이며 OS 원인 및 전 조건 우위 주장 금지. 192k 성공 후보 및 44.1k 개선 증거 보존, 검증자의 후속 판단 대기. rc.1 30조건과 rc.2 결과를 동일 DLL 32조건 실측으로 합산하지 않음. 자동 재시험/추가 후보/Golden 승격 없음.
| Artifact | SHA256 |
|---|---|
| Runner | 6447d246d83a90d8f81adab40fb29048fbae5d00d9702439e01ceae98f2cb698 |
| Candidate DLL (field) | 085a44e533b9472de4815a18906b22890957f70e41863f665620266bb8e1675b |
| MeasureHost.exe (field) | 08a52d79fd3094f1c8bb35caf7d22b803aac396c48ecdebc1e1a9de56c150587 |
| MeasureConsumer.exe (field) | 24042ff3b521233d82e23452ae851f3b29c012d61fb7dfa81e0b52d8b07b0221 |
| Private diff | be6f97a4d5960ee4122293068cddfac347baddb890843f956f737ae449f0edc2 |
| Full .001 | ab6c463f52ee217eea8b1aa6a350afabe263708b9ca6cbe36cff1626b832cf35 |
| Review .001 | 1bf5392be489d9767004765e8b123c592c8aa9a3b5e6198fa9c7ed362a223f2b |
| Derived P01–06 CSV | 8aae1734f59ff8a5960c49f2383b67e9de64887ee5aaae67034c489d7601ddcc |
