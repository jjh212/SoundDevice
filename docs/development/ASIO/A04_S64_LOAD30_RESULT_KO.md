# ASIO A04 — S64 30초 실측 P01 PASS 및 DSD512 부하 증거 확인
[English](A04_S64_LOAD30_RESULT.md)

2026-12-15 KST · 구현자 · [30초 지시 반영](A04_S64_LOAD30_PREPARATION_KO.md) · [8rate 결과](A04_S64_RATE_MATRIX_RESULT_KO.md).

## 실제 검수
ASIO_A04_S64_LOAD30_FoobarDSD512_20261215-141242_b56543ef. 양쪽 archive 직접 SHA256 일치 및 libarchive 전량 추출. Full 30파일/27484880B, Review 29파일/4437847B. FileHashes.csv 29/29 실제 길이/해시 일치, Review 공통 manifest 대상27/27 byte 동일, manifest 자체 동일. Runner 직접 해시 일치. Windows10.0.26300.0, i9-10900K/20 logical, Balanced. Configure30/BuildMeasurement30 exit0, C4324 정렬 padding 경고(오류 없음). ProductBuildPerformed=False, 동일 동결 DLL 현장 해시 기록, 측정기만 재빌드, 30초 guard 소스 기록 일치. 바이너리 자체 미제출, 직접 재해시 아님. 임시 등록 정리 기록. 14:12:42~14:13:27 KST.

실제 H=S64, 48000Hz stereo PCM32LE type18, 30.0070027초. P01 PASS: P1/P2 각각11523584B 및 독립 token uint32(frame*2654435761) XOR 채널 상수 전량 직접 byte 비교 exact 1440448f, 22507 blocks/records/spans. generation/half/position/frame/seq/epoch/proof/QPC/flags 및 span 대응 전수 일치, 단일 span/offset0/short tail0, 누락/변조/중복/역순/비정상 중단0, stop0/child0/fault0/terminal1/normal1. P0는 결정적 기준 신호 및 메타, 별도 raw 없음. P1 steady nominal 대비99.9991254%. 정상 종료. C03 변경 없음.

## 부하 증거 구분
Context ExternalLoadDeclared=FoobarDSD512이나 실제 LoadProcessesBefore/After.csv 양쪽 모두 Chrome 19개 PID만 관측. 동일 Chrome PID들의 CPU 누적 차이30.921875 CPU초, 실제 Chrome 활동 확인. foobar2000 프로세스는 양쪽 snapshot에 없음. DSD512 재생 및 물리 DAC 포맷 미확인, DSD512 고부하 검증 완료로 판정하지 않는다. 이 결과는 PCM 공급 P01 통과 증거로 보존. 설계자의 실제 재생 상태 확인 필요; 확인 없이 부하 조건을 충족했다고 주장하지 않는다. 프로세스 명칭 필터가 다른 실행파일을 놓칠 가능성 있음.

## P02~06
기존 180초 비교값 재사용. 동일 QPC 정의, prefill 제외 steady, all gap >2T/max, CPU 32 valid samples/process. 기간 및 계측 버퍼 크기 다름, 단일 관측, 외부 부하 통제되지 않음. 2T 초과 raw count를 직접 우열로 판단하지 않음; P1 약1→4건/분, P2 약2→4건/분. 최대 T02 개선, P99 소폭 악화, CPU 비슷함. 메모리 감소는 짧은 계측 용량에 따른 것으로 제품 최적화 아님.
| Metric | Prior 180s no imposed load | Current 30s declared FoobarDSD512 |
|---|---:|---:|
| Actual acquisition seconds |180.0126235|30.0070027|
| P0=P1=P2 frames |8640704|1440448|
| P1/P2 >2T |3/6|2/2|
| P1/P2 >2T per minute |~1/2|~4/4|
| P1/P2 max gap ms |2.8474/3.9457|3.1313/3.1576|
| P1/P2 jitter P99 ms |.658559/.668267|.684651/.696451|
| T01 p50/p95/p99/max ms |see prior|.0002/.0008/.0011/.0193|
| T12 p50/p95/p99/max ms |see prior|.0135/.0700/.100895/1.1652|
| T02 P99/max ms |.0943/2.8376|.101595/1.1657|
| P1/P2 fitted Hz |47999.991026/47999.990566|47999.872596/47999.860706|
| P1/P2 observed Hz |47999.859076/47999.863849|47999.580204/47999.584843|
| P1/P2 end phase ms |.5285/.5106|.262433/.259533|
| P1/P2 max abs phase ms |3.296333/3.282433|3.299700/3.344300|
| P1/P2 excess >2T ms |.2451/3.7452|.488867/.566967|
| P1/P2 steady gaps <T/2 |0/58|0/7|
| Peak/final debt ms |2.4566/0|2.5308/0|
| Reblock residence proxy ms |0|0|
| Combined CPU % all 20 logical |.138445|.135385|
| Host WS/private sampled max MiB |106.56641/98.36719|31.011719/22.648438|
| Consumer WS/private sampled max MiB |97.04297/92.43750|24.953125/20.195313|

R3 planned/entries22506/22506, overdue109, extensions4081, repayments688, repaid892174ticks, peak25308/end0, max wake late19403ticks, QPF10MHz. 실제 원인 단정 없음. P01만 성능 관문. 추가 알고리즘 경쟁 없음.

## 잔여
S64 변경 영향 C06 포맷/수명주기/H!=S/tail/fault 회귀 필요. 원본 Run_ASIO_A04_C06.ps1(기록 SHA256 e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f) 아직 미제출/미확보. 제품 재빌드 금지, 기존 짧은 기능시험 재사용. DSD512 부하 실제 상태 확인과 회귀 후 통합 검증 요청. A04 완료 승인 아님. 원자료 비공개 보존.

| Artifact | SHA256 |
|---|---|
| Full .7z.001 (12087004 B) |11b472ecdac7cef7d1cabeb1513ccb9181745383edfe6184b6c3aaab2a5ad007|
| Review .7z.001 (562818 B) |67ac44ad353106144ec14829c97d58eb54619c2e8964da8f3229b334841f4496|
| P1=P2=independent reference PCM |a3bfe7259ca6f55cd3b0b4d6a58ff59863d89a7587d1d906973d2bd0b2349864|
| Load30 runner |b29ef7f629ac8e65cd60f0016fd9570691b60a27a0918e358f197f31e92ae845|
| Frozen DLL (field reported) |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
| New MeasureHost.exe (field reported) |3159970b70ea22f0ec84910ff3d8b730a0f243730a3bcc495dc937a2b80b7169|
| New MeasureConsumer.exe (field reported) |4e1c94a73692ef41c79e51681e6fd99a936141358f95742fcc1ba40cfb96f3ec|
