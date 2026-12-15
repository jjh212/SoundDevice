# ASIO v1.1.0-rc.3 — 44.1kHz 29f 단독 T/4 실측 성공 및 독립 검증 요청
[English](A04_V11_RC3_44100_RECOVERY_RESULT.md) · [지시](A04_V11_RC3_44100_RECOVERY_DIRECTIVE_KO.md) · [준비](A04_V11_RC3_44100_RECOVERY_PREPARATION_KO.md) · [rc.2](A04_V11_RC2_H32_RECOVERY_RESULT_KO.md)

2026-12-16 KST · 구현자 · 현장 ASIO_A04_V11_RC3_44100_RECOVERY30_20261216-000110_d5c1f813. **44.1kHz 29f P01 PASS(구현자): PCM exact/정상 terminal, 정상 시간축 공급, 종료 debt0.** rc.1 30조건 + rc.2 192k/128 + rc.3 44100/29 = 성공 증거 32/32(서로 다른 DLL, 단일 DLL 전수 실측 아님). 기존 성공 31조건 신규 현장 실측 없음. 독립 판정 및 설계자 결정 전 Golden v1.0.0 유지.

## 원자료 및 기능검수
Full 11686567B/Review 1114339B 직접 SHA256 일치. libarchive 전량 추출 Full50/30324156B, Review49/9152435B, 내부 manifest49/49 실제 크기·해시 일치, 공통48/48 동일. 실제 30.0047219s, 1323241f/45629 records. P1/P2 두 PCM 파일 결정적 uint32(frame*2654435761) XOR 채널 0x62ed149b/0x93bde741 전량 직접 일치; 별도 P0 raw 없음. P0/P1/P2/span generation/seq/frame/half/offset/proof/epoch/QPC/exact flags 대조. actual rate44100/H=S29/PCM32LE stereo type18, product/callback fault0, stop/child0, terminal/normal1. getter min29/max4096/preferred128/granularity1; Hmin-1/4097 오류 -998, Hmin/Hmin+1/4096 수용 및 정상 해제, prepared rate 변경 -997. PowerShell 구문 검사 및 MSVC configure/build exit0; R3ScheduleTest40, RateAdaptiveContractTest48/142536f, AdaptiveWakeTest40, RecoveryWakeTest32, 실제 R3와 연결된 Rc3RepaymentTest32/49, 전부 exit0. Balanced, NT10.0.26300.0, 20 logical, 외부 인위 부하 없음/배경 미통제.

실제 private diff 직접 검토: R3Schedule.h plan에 기본 false 분기와 optional 진단 추가, 대상만 min(T/4,D,base-safe), 비대상 기존 min(T/8,D,base-safe) 그대로. 실제 overdue/extension/안전 시간축 처리 보존. NativeDriver 실제 negotiated 44100/29만 quarterTarget, rc.2 AdaptiveWake 헤더 동일. 기존 4파일 변경, 신규2, 나머지15개 field hash 동일. rc.2 source19개 before/after 파일 동일. 로컬 내장5개 및 runner 직접 재해시 일치. rc.1/rc.2/Golden DLL 보존 및 후보 전후 일치, 등록 정리 현장 기록. 제출에 바이너리 원본 및 전체 R3 헤더 원문은 없으므로 바이너리 및 전체 헤더 직접 재해시가 아닌 현장 hash/diff 검수. 비대상 로직 보존은 소스/기능검사 근거, 공통 분기 비용에 따른 실행 타이밍 동일성 증명 아님.

## P01–06 비교
T=H/Fs, prefill 제외 steady fit/phase/jitter/latency, all gap >2T, CPU sampled QPC/20 logical. T02 취득·전달 경계, DAC 물리 지연 아님. 상세 derived CSV 별도 제공.
| Metric | rc.1 | rc.2 | rc.3 |
|---|---:|---:|---:|
| P1 rate Hz | 43962.644709 | 44097.858086 | 44099.343246 |
| P1 ratio % | 99.688537 | 99.995143 | 99.998511 |
| Added debt ms | 1343.8885 | 579.1783 | 929.0107 |
| Repaid ms | 1250.6102 | 578.3582 | 929.0107 |
| Peak debt ms | 104.4865 | 2.2923 | 2.5381 |
| Final debt ms | 93.2783 | .8201 | 0 |
| P1/P2 end phase ms | 93.4480/93.4726 | 1.4577/1.4310 | .4468/.5114 |
| P1/P2 >2T | 218/228 | 188/247 | 259/326 |
| P2 >2T excess ms | 27.789854 | 28.281792 | 36.947166 |
| P2 max gap ms | 2.0877 | 2.2358 | 2.7770 |
| P2 short gaps <T/2 | 707 | 1733 | 2510 |
| P2 jitter P99 ms | .599440 | .657124 | .657496 |
| T02 P99/max ms | .0710/.4509 | .128263/1.4474 | .164346/1.7558 |
| Combined CPU % | .372352 | .632554 | .689996 |
| Host/consumer max WS MiB | 31.406/24.738 | 31.410/24.734 | 31.406/24.742 |
| P01 | FAIL | HOLD | PASS (implementer) |

## 실효 회수 및 판단
실제 QPF10MHz, T floor6575ticks, 회수 cap1643ticks(164.3us), 기존821ticks(82.1us). 회수 7150회 중 cap 도달4193, 실제 기존 상한 초과5632회/추가 회수401.8484ms. 현재 cap 초과 min(D,slack) 여유4191회/492.0980ms(실제 추가 회수 아님). overdue1828/extension4822, debtActive/expanded9019/9019, recovery arms/samples5509/5509, recovery clip3496, max applied lead456.7us, tail elapsed2756.9056ms. Added=repaid+final=929.0107ms, 종료 debt0. 44.1k 실제 부채 회수 목표 달성 및 정상 시간축 복구. 위상 잔여 .4468ms는 debt0과 별개. rc.2 대비 부채 발생량/peak 증가, P1/P2 >2T 증가, P2 short gaps/지터/T02 tail/CPU 악화. 한 번의 관측에서 회수 목표 성공이지 모든 지표 개선 또는 T/4가 유일한 원인이라는 증명 아님. 새로운 P02~06 숫자 gate 없음. 전체 후보 독립 판정 요청, Golden 승격이나 추가 후보/재시험 자동 실행 없음. 비공개 raw/diff 공개 금지.
| Artifact | SHA256 |
|---|---|
| Runner | 210f192f9a404dc8677abe63859feb458c21dd84e487de1077be191c77e24491 |
| Candidate DLL (field) | e3f6f19f64abd44c6fc774952c4a5249b4cd664fbd55fc7261b974e6391c7362 |
| MeasureHost.exe (field) | 474ba7c4d622ec755876a740bed3046e4b4d4823822bb619aeb601fbfff594fe |
| MeasureConsumer.exe (field) | 0e2708ca7c9503fb0bb94d75060bf8ea76e3f78639adbb85f28740e454e97ffb |
| R3Schedule.h patched (field) | 8679e59ae34327def59afa040124767838b7a60f317056e5da6cac86a01e14bb |
| Private diff | 2d31684b8b618442d43b78f361d969427a2972cc69720e4907f52aaafa76afd2 |
| Full .001 | b8595e911b75c8a3a3f903f95fb4fd8c8c95f0b1519916218e842fb6d063b4c7 |
| Review .001 | f437c8a118d53adcba6d70f5b877a0973b8f175d7019a90069ab6c2ea6d528b1 |
| Derived P01–06 CSV | 4718af608b62a8038d5948f43152c1178122b723f478b13aa0d07c70a7a10ea3 |
